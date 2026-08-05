# S0-T02 verification — containerized development baseline

## Scope

S0-T02 adds a non-root Node.js workspace and PostgreSQL environment managed by
Docker Compose. No API, Prisma schema or frontend is introduced.

## Acceptance evidence

Run from a clean clone after applying the package:

```bash
./scripts/dev.sh lock
git diff -- package-lock.json
./scripts/dev.sh up
./scripts/dev.sh quality
./scripts/dev.sh verify
```

Expected evidence:

- `docker compose ps` reports healthy `workspace` and `postgres`;
- workspace UID is not `0`;
- PostgreSQL UID is not `0`;
- `pg_isready` reports that the database accepts connections;
- `npm run quality` succeeds inside the workspace container;
- the host repository contains no generated `node_modules`, `dist`, `coverage`,
  `reports`, or PostgreSQL data directory.

## Negative checks

### PostgreSQL health

```bash
docker compose stop postgres
docker compose ps
docker compose start postgres
./scripts/dev.sh verify
```

The stopped service must not be reported as healthy. Verification succeeds again
after PostgreSQL is restarted and its healthcheck passes.

### Destructive reset guard

```bash
./scripts/dev.sh reset
```

The command must refuse to continue without `RESET_VOLUMES=YES`.

## Storage model

Generated artifacts are placed in Compose named volumes. This keeps the working
tree clean, but the volumes and images still occupy Docker-managed disk space.

List this project's resources:

```bash
docker volume ls --filter label=com.docker.compose.project=ebookstore2
docker image ls ebookstore2-workspace
```

Remove only this project's resources:

```bash
RESET_VOLUMES=YES ./scripts/dev.sh reset
```

Global pruning is intentionally excluded because it could remove resources from
unrelated projects.

## Rollback

Revert the S0-T02 commit, then remove its project-scoped resources:

```bash
git revert <merge_sha>
RESET_VOLUMES=YES ./scripts/dev.sh reset
```
