#!/usr/bin/env bash
set -Eeuo pipefail

REPO="${REPO:-trak2026z/ebookstore2}"
REMOTE="${REMOTE:-origin}"
BASE_BRANCH="${BASE_BRANCH:-main}"
WORK_BRANCH="${WORK_BRANCH:-chore/s0-t01-t02}"
COMMIT_MESSAGE="${COMMIT_MESSAGE:-chore: establish Sprint 0 foundation}"
PR_TITLE="${PR_TITLE:-chore: establish Sprint 0 foundation}"
MERGE_METHOD="${MERGE_METHOD:-squash}"

MAX_STAGED_FILE_BYTES="${MAX_STAGED_FILE_BYTES:-10485760}"
ALLOW_SENSITIVE_FILES="${ALLOW_SENSITIVE_FILES:-NO}"
REQUIRE_CHECKS="${REQUIRE_CHECKS:-AUTO}"

# Colon-separated shell globs. These files stay on disk but are removed from
# the commit and added to .git/info/exclude locally.
COMMIT_EXCLUDE_GLOBS="${COMMIT_EXCLUDE_GLOBS:-scripts/*old*.sh:scripts/*backup*.sh:scripts/*.broken:scripts/git-flow-one-commit-*.sh:*.bak:*~}"

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

warn() {
  printf 'WARNING: %s\n' "$*" >&2
}

need() {
  command -v "$1" >/dev/null 2>&1 || die "Missing command: $1"
}

repo_guard() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    || die "Run this script inside the repository."
}

current_branch() {
  git branch --show-current
}

open_pr_number() {
  gh pr list \
    --repo "$REPO" \
    --head "$WORK_BRANCH" \
    --state open \
    --json number \
    --jq '.[0].number'
}

stage_all_changes() {
  git add -A
}

matches_commit_exclude() {
  local path="$1"
  local pattern
  local old_ifs="$IFS"

  IFS=':'
  for pattern in $COMMIT_EXCLUDE_GLOBS; do
    [[ -n "$pattern" ]] || continue
    if [[ "$path" == $pattern ]]; then
      IFS="$old_ifs"
      return 0
    fi
  done

  IFS="$old_ifs"
  return 1
}

add_to_local_exclude() {
  local path="$1"
  local exclude_file
  exclude_file="$(git rev-parse --git-path info/exclude)"

  mkdir -p "$(dirname "$exclude_file")"
  touch "$exclude_file"

  grep -qxF "/$path" "$exclude_file" 2>/dev/null \
    || printf '/%s\n' "$path" >>"$exclude_file"
}

exclude_local_helper_files() {
  local path
  local excluded=()

  while IFS= read -r -d '' path; do
    if matches_commit_exclude "$path"; then
      excluded+=("$path")

      if git cat-file -e "${REMOTE}/${BASE_BRANCH}:$path" 2>/dev/null; then
        git restore --staged -- "$path"
      else
        git rm --cached -q --ignore-unmatch -- "$path"
      fi

      add_to_local_exclude "$path"
    fi
  done < <(
    git ls-files -co --exclude-standard -z
  )

  if (( ${#excluded[@]} > 0 )); then
    printf 'Excluded local helper/backup files:\n'
    printf '  %s\n' "${excluded[@]}"
  fi
}

is_sensitive_path() {
  local path="$1"

  case "$path" in
    .DS_Store|*/.DS_Store|._*|*/._*)
      return 0
      ;;
    .env|*/.env|.env.*|*/.env.*)
      case "$path" in
        *.example|*.sample|*.template)
          return 1
          ;;
        *)
          return 0
          ;;
      esac
      ;;
    *.pem|*.key|*.p12|*.pfx|*.jks|*.kdbx|*.tfstate|*.tfstate.*)
      return 0
      ;;
    id_rsa|*/id_rsa|id_dsa|*/id_dsa|id_ecdsa|*/id_ecdsa|id_ed25519|*/id_ed25519)
      return 0
      ;;
    node_modules/*|*/node_modules/*|coverage/*|*/coverage/*|dist/*|*/dist/*|reports/*|*/reports/*)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

verify_no_sensitive_files() {
  if [[ "$ALLOW_SENSITIVE_FILES" == "YES" ]]; then
    warn "Sensitive-file guard disabled by ALLOW_SENSITIVE_FILES=YES."
    return
  fi

  local path
  local blocked=()

  while IFS= read -r -d '' path; do
    if is_sensitive_path "$path"; then
      blocked+=("$path")
    fi
  done < <(
    git diff --cached \
      --name-only \
      --diff-filter=ACMR \
      -z
  )

  if (( ${#blocked[@]} > 0 )); then
    printf 'Blocked staged files:\n' >&2
    printf '  %s\n' "${blocked[@]}" >&2
    git restore --staged -- "${blocked[@]}" 2>/dev/null || true
    die "Remove secrets or local artifacts before committing."
  fi
}

verify_staged_file_sizes() {
  local path
  local size
  local oversized=()

  while IFS= read -r -d '' path; do
    size="$(git cat-file -s ":$path")"

    if (( size > MAX_STAGED_FILE_BYTES )); then
      oversized+=("$path (${size} bytes)")
    fi
  done < <(
    git diff --cached \
      --name-only \
      --diff-filter=ACMR \
      -z
  )

  if (( ${#oversized[@]} > 0 )); then
    printf 'Oversized staged files:\n' >&2
    printf '  %s\n' "${oversized[@]}" >&2
    die "Increase MAX_STAGED_FILE_BYTES only after reviewing these files."
  fi
}

verify_stage() {
  git diff --cached --check

  if git diff --cached --quiet; then
    die "No staged changes."
  fi

  verify_no_sensitive_files
  verify_staged_file_sizes

  git diff --cached --stat
  git diff --cached --name-status
}

workflow_exists_in_head() {
  git ls-tree -r --name-only HEAD .github/workflows 2>/dev/null \
    | grep -Eq '\.ya?ml$'
}

checks_required() {
  case "$REQUIRE_CHECKS" in
    YES)
      return 0
      ;;
    NO)
      return 1
      ;;
    AUTO)
      workflow_exists_in_head
      ;;
    *)
      die "REQUIRE_CHECKS must be AUTO, YES or NO."
      ;;
  esac
}

run_pr_checks() {
  local number="$1"
  local watch="${2:-NO}"
  local output
  local args=("$number" --repo "$REPO")

  if [[ "$watch" == "YES" ]]; then
    args+=(--watch)
  fi

  if output="$(gh pr checks "${args[@]}" 2>&1)"; then
    printf '%s\n' "$output"
    return 0
  fi

  printf '%s\n' "$output"

  if grep -qi "no checks reported" <<<"$output"; then
    if checks_required; then
      die "No PR checks were reported, but checks are required."
    fi

    warn "No PR checks reported. Continuing because REQUIRE_CHECKS=$REQUIRE_CHECKS and no workflow is present in HEAD."
    return 0
  fi

  die "PR checks failed or could not be read."
}

status_cmd() {
  repo_guard

  printf 'repo=%s\n' "$REPO"
  printf 'base=%s\n' "$BASE_BRANCH"
  printf 'work=%s\n' "$WORK_BRANCH"
  printf 'require_checks=%s\n' "$REQUIRE_CHECKS"
  printf 'exclude_globs=%s\n' "$COMMIT_EXCLUDE_GLOBS"

  git branch -vv
  git remote -v
  git status --short
  git log --graph --oneline --decorate -8
}

prepare_cmd() {
  repo_guard

  if ! git diff --cached --quiet; then
    die "Staging already contains changes. Use the commit command to resume."
  fi

  git switch "$BASE_BRANCH"
  git fetch --prune "$REMOTE"
  git pull --ff-only "$REMOTE" "$BASE_BRANCH"

  if git show-ref --verify --quiet "refs/heads/$WORK_BRANCH"; then
    git switch "$WORK_BRANCH"
  else
    git switch -c "$WORK_BRANCH"
  fi

  git status --short
}

commit_cmd() {
  repo_guard

  if [[ "$(current_branch)" != "$WORK_BRANCH" ]]; then
    die "Expected branch $WORK_BRANCH; current branch is $(current_branch)."
  fi

  printf 'Staging all added, modified and deleted files.\n'
  stage_all_changes
  exclude_local_helper_files
  verify_stage

  local ahead_count
  ahead_count="$(git rev-list --count "${REMOTE}/${BASE_BRANCH}..HEAD")"

  case "$ahead_count" in
    0)
      git commit -m "$COMMIT_MESSAGE"
      ;;
    1)
      printf 'Amending the existing branch commit.\n'
      git commit --amend -m "$COMMIT_MESSAGE"
      ;;
    *)
      printf '%s commits found; squashing them locally into one commit.\n' "$ahead_count"
      git reset --soft "${REMOTE}/${BASE_BRANCH}"
      git commit -m "$COMMIT_MESSAGE"
      ;;
  esac

  ahead_count="$(git rev-list --count "${REMOTE}/${BASE_BRANCH}..HEAD")"

  if [[ "$ahead_count" -ne 1 ]]; then
    die "Expected exactly one commit ahead of ${REMOTE}/${BASE_BRANCH}; found $ahead_count."
  fi

  git log --oneline "${REMOTE}/${BASE_BRANCH}..HEAD"
  git status --short

  if workflow_exists_in_head; then
    printf 'CI workflow detected in HEAD.\n'
  else
    warn "No .github/workflows/*.yml or *.yaml file is committed."
  fi
}

quality_cmd() {
  repo_guard

  [[ -x scripts/dev.sh ]] || die "scripts/dev.sh is not executable."

  ./scripts/dev.sh up
  ./scripts/dev.sh verify
  ./scripts/dev.sh quality
  docker compose ps
  docker compose exec -T workspace npm audit --audit-level=high
}

push_cmd() {
  repo_guard

  if [[ "$(current_branch)" != "$WORK_BRANCH" ]]; then
    die "Expected branch $WORK_BRANCH."
  fi

  local ahead_count
  ahead_count="$(git rev-list --count "${REMOTE}/${BASE_BRANCH}..HEAD")"

  if [[ "$ahead_count" -ne 1 ]]; then
    die "Push blocked: expected exactly one commit ahead; found $ahead_count."
  fi

  if [[ -n "$(git status --porcelain)" ]]; then
    git status --short
    die "Push blocked: working tree is not clean. Run the commit command again."
  fi

  git log --oneline "${REMOTE}/${BASE_BRANCH}..HEAD"

  if git ls-remote --exit-code --heads "$REMOTE" "$WORK_BRANCH" >/dev/null 2>&1; then
    printf 'Updating existing remote branch with --force-with-lease.\n'
    git push \
      --force-with-lease \
      -u "$REMOTE" "$WORK_BRANCH"
  else
    git push -u "$REMOTE" "$WORK_BRANCH"
  fi
}

pr_create_cmd() {
  need gh

  local number
  number="$(open_pr_number)"

  if [[ -n "$number" ]]; then
    printf 'Open PR already exists: #%s\n' "$number"
    gh pr view "$number" --repo "$REPO"
    return
  fi

  gh pr create \
    --repo "$REPO" \
    --base "$BASE_BRANCH" \
    --head "$WORK_BRANCH" \
    --title "$PR_TITLE" \
    --body-file - <<'EOF'
## Problem

The project lacked deterministic JS/TS quality gates and a containerized
development environment.

## Solution

- npm workspaces and one root lockfile,
- strict TypeScript, ESLint, Prettier and Vitest,
- repository validation and coverage,
- non-root Node.js workspace,
- PostgreSQL healthcheck and named volumes,
- no host-exposed PostgreSQL port,
- containerized QGP through scripts/dev.sh.

## Verification

- `./scripts/dev.sh up`
- `./scripts/dev.sh verify`
- `./scripts/dev.sh quality`
- `docker compose ps`
- `npm audit --audit-level=high`

## Rollback

Revert the merge commit.
EOF
}

pr_view_cmd() {
  need gh

  local number
  number="$(open_pr_number)"
  [[ -n "$number" ]] || die "No open PR for $WORK_BRANCH."

  gh pr view "$number" --repo "$REPO" --web
}

pr_checks_cmd() {
  need gh

  local number
  number="$(open_pr_number)"
  [[ -n "$number" ]] || die "No open PR for $WORK_BRANCH."

  run_pr_checks "$number" YES
}

merge_cmd() {
  need gh

  [[ "${CONFIRM_MERGE:-NO}" == "YES" ]] \
    || die "Set CONFIRM_MERGE=YES to merge."

  case "$MERGE_METHOD" in
    squash|merge|rebase) ;;
    *) die "MERGE_METHOD must be squash, merge or rebase." ;;
  esac

  local number head_sha
  number="$(open_pr_number)"
  [[ -n "$number" ]] || die "No open PR for $WORK_BRANCH."

  head_sha="$(
    gh pr view "$number" \
      --repo "$REPO" \
      --json headRefOid \
      --jq '.headRefOid'
  )"

  run_pr_checks "$number" NO

  gh pr merge "$number" \
    --repo "$REPO" \
    "--$MERGE_METHOD" \
    --match-head-commit "$head_sha"
}

sync_main_cmd() {
  repo_guard

  git switch "$BASE_BRANCH"
  git fetch --prune "$REMOTE"
  git pull --ff-only "$REMOTE" "$BASE_BRANCH"
  git branch -D "$WORK_BRANCH" 2>/dev/null || true

  git status
  git log --oneline --decorate -5
}

usage() {
  cat <<EOF
Usage: $(basename "$0") COMMAND

Commands:
  status
  prepare
  commit
  quality
  push
  pr-create
  pr-view
  pr-checks
  merge
  sync-main

Parameters:
  REPO
  REMOTE
  BASE_BRANCH
  WORK_BRANCH
  COMMIT_MESSAGE
  PR_TITLE
  MERGE_METHOD
  CONFIRM_MERGE=YES
  REQUIRE_CHECKS=AUTO|YES|NO
  COMMIT_EXCLUDE_GLOBS=glob1:glob2
  MAX_STAGED_FILE_BYTES
  ALLOW_SENSITIVE_FILES=YES

The commit command stages every added, modified and deleted file with git add -A.
Local helper and backup files matching COMMIT_EXCLUDE_GLOBS are removed from
the commit and added to .git/info/exclude.

Recovery for an already-pushed single commit:
  $(basename "$0") commit
  $(basename "$0") push
EOF
}

main() {
  need git

  case "${1:-help}" in
    status) status_cmd ;;
    prepare) prepare_cmd ;;
    commit) commit_cmd ;;
    quality) quality_cmd ;;
    push) push_cmd ;;
    pr-create) pr_create_cmd ;;
    pr-view) pr_view_cmd ;;
    pr-checks) pr_checks_cmd ;;
    merge) merge_cmd ;;
    sync-main) sync_main_cmd ;;
    help|-h|--help) usage ;;
    *) usage; die "Unknown command: ${1:-}" ;;
  esac
}

main "$@"
