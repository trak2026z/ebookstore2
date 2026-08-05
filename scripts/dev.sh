#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

compose() {
  docker compose "$@"
}

require_docker() {
  command -v docker >/dev/null 2>&1 || {
    echo "ERROR: Docker is required." >&2
    exit 1
  }

  docker compose version >/dev/null 2>&1 || {
    echo "ERROR: Docker Compose v2 is required." >&2
    exit 1
  }
}

wait_for_health() {
  local service="$1"
  local attempts="${2:-60}"
  local container_id
  local health

  container_id="$(compose ps -q "$service")"
  if [[ -z "$container_id" ]]; then
    echo "ERROR: service '$service' has no container." >&2
    return 1
  fi

  for _ in $(seq 1 "$attempts"); do
    health="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$container_id")"
    if [[ "$health" == "healthy" ]]; then
      return 0
    fi
    if [[ "$health" == "unhealthy" ]]; then
      echo "ERROR: service '$service' is unhealthy." >&2
      return 1
    fi
    sleep 2
  done

  echo "ERROR: timed out waiting for '$service' healthcheck." >&2
  return 1
}

build_workspace() {
  compose build workspace
}

initialize_volumes() {
  compose run --rm --no-deps workspace-volume-init
}

generate_lockfile() {
  echo "package-lock.json is missing; generating it inside the workspace container."
  compose run --rm --no-deps \
    -e NPM_CONFIG_CACHE=/tmp/npm-cache \
    workspace npm install \
      --package-lock-only \
      --ignore-scripts \
      --no-audit \
      --no-fund
}

ensure_lockfile() {
  if [[ ! -f package-lock.json ]]; then
    generate_lockfile
  fi
}

start_services() {
  build_workspace
  initialize_volumes
  ensure_lockfile
  compose up -d postgres workspace
  wait_for_health postgres
  wait_for_health workspace
}

install_dependencies() {
  compose exec -T workspace npm ci --no-audit --no-fund
}

verify_runtime() {
  local workspace_uid
  local postgres_uid

  workspace_uid="$(compose exec -T workspace id -u | tr -d '\r')"
  postgres_uid="$(
    compose exec -T postgres sh -ec '
      for process_dir in /proc/[0-9]*; do
        [ -r "$process_dir/comm" ] || continue

        if [ "$(cat "$process_dir/comm")" = "postgres" ]; then
          awk '"'"'/^Uid:/ {print $2; exit}'"'"' "$process_dir/status"
          exit 0
        fi
      done

      echo "PostgreSQL server process was not found." >&2
      exit 1
    ' | tr -d '\r'
  )"

  if [[ "$workspace_uid" == "0" ]]; then
    echo "ERROR: workspace runs as root." >&2
    return 1
  fi

  if [[ "$postgres_uid" == "0" ]]; then
    echo "ERROR: PostgreSQL runs as root." >&2
    return 1
  fi

  compose exec -T postgres sh -ec \
    'pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"'

  echo "workspace UID: $workspace_uid"
  echo "postgres UID: $postgres_uid"
  echo "PostgreSQL: ready"
}

show_disk_scope() {
  echo "Project-scoped Docker volumes:"
  docker volume ls --filter label=com.docker.compose.project=ebookstore2
  echo
  echo "No host node_modules, dist, coverage, reports, or PostgreSQL data directories are used."
}

cmd="${1:-help}"

require_docker

case "$cmd" in
  config)
    compose config --quiet
    ;;
  build)
    build_workspace
    ;;
  lock)
    build_workspace
    initialize_volumes
    generate_lockfile
    ;;
  up)
    start_services
    install_dependencies
    verify_runtime
    compose ps
    ;;
  install)
    start_services
    install_dependencies
    ;;
  quality)
    start_services
    install_dependencies
    compose exec -T workspace npm run quality
    ;;
  verify)
    start_services
    verify_runtime
    compose ps
    show_disk_scope
    ;;
  ci)
    compose config --quiet
    start_services
    install_dependencies
    verify_runtime
    compose exec -T workspace npm run quality
    ;;
  shell)
    start_services
    compose exec workspace sh
    ;;
  logs)
    if [[ -n "${2:-}" ]]; then
      compose logs --no-color --tail=200 "$2"
    else
      compose logs --no-color --tail=200
    fi
    ;;
  status)
    compose ps
    ;;
  down)
    compose down --remove-orphans
    ;;
  reset)
    if [[ "${RESET_VOLUMES:-}" != "YES" ]]; then
      cat >&2 <<'EOF'
ERROR: destructive reset refused.
Run exactly:
  RESET_VOLUMES=YES ./scripts/dev.sh reset
This deletes this project's dependencies, caches, build outputs, coverage, reports,
and PostgreSQL data volumes.
EOF
      exit 1
    fi
    compose down --volumes --remove-orphans --rmi local
    ;;
  help|--help|-h)
    cat <<'EOF'
Usage: ./scripts/dev.sh <command>

Commands:
  config   Validate Compose configuration
  build    Build the development workspace image
  lock     Generate package-lock.json inside a container
  up       Start services, install dependencies, and verify non-root runtime
  install  Start services and run npm ci in the workspace container
  quality  Run the complete QGP inside the workspace container
  verify   Check health, process UIDs, and Docker-managed storage
  shell    Open a shell in the workspace container
  logs     Show service logs; optional second argument selects a service
  status   Show Compose service status
  down     Stop containers without deleting named volumes
  reset    Delete project containers, named volumes, and locally built image

The reset command requires RESET_VOLUMES=YES.
EOF
    ;;
  *)
    echo "ERROR: unknown command '$cmd'." >&2
    exit 1
    ;;
esac
