# ebookstore2

Educational e-library implemented as an npm workspaces monorepo.

## Host requirements after S0-T02

- Git
- Docker Desktop or Docker Engine
- Docker Compose v2

Node.js, npm, TypeScript, Vitest and PostgreSQL run in containers. They are not
required on the host.

## First start

```bash
./scripts/dev.sh lock
git diff -- package-lock.json
./scripts/dev.sh up
```

The `lock` command resolves the single root `package-lock.json` inside the pinned
Node.js workspace image. Review the lockfile before the first deterministic
installation.

The `up` command:

1. builds the workspace image;
2. initializes Docker-managed volumes;
3. starts PostgreSQL and the workspace;
4. runs `npm ci` inside the workspace;
5. verifies that both long-running processes are non-root.

## Quality gate

```bash
./scripts/dev.sh quality
```

The command executes the QGP inside the workspace container:

1. repository structure validation;
2. Prettier format check;
3. TypeScript strict typecheck;
4. ESLint with zero warnings;
5. Vitest with V8 coverage thresholds;
6. workspace build.

## Storage isolation

The source tree is bind-mounted so editors can modify tracked files. Generated
data is stored in project-scoped Docker named volumes:

- `node_modules`;
- npm cache;
- package build output;
- coverage and reports;
- PostgreSQL data.

The project directory therefore does not receive local `node_modules`, `dist`,
`coverage`, `reports`, or database directories. Docker images and named volumes
still consume space in Docker's managed storage.

Stop containers while preserving data:

```bash
./scripts/dev.sh down
```

Delete only this project's containers, volumes and locally built image:

```bash
RESET_VOLUMES=YES ./scripts/dev.sh reset
```

The reset is destructive. It does not run a global `docker system prune`.

## Useful commands

```bash
./scripts/dev.sh status
./scripts/dev.sh verify
./scripts/dev.sh logs
./scripts/dev.sh logs postgres
./scripts/dev.sh shell
```

## Repository layout

```text
apps/
docker/
  workspace.Dockerfile
packages/
  contracts/
  eslint-config/
  test-utils/
  tsconfig/
scripts/
  dev.sh
compose.yaml
```

NestJS, Prisma and the React application are intentionally outside S0-T01 and
S0-T02.

## Documentation

- [Documentation index](docs/README.md)
- [Implementation plan](docs/08-plan-implementacji.md)
- [Sprint 0](docs/project-management/sprints/sprint-0.md)
- [S0-T01 verification](docs/project-management/sprints/s0-t01-verification.md)
- [S0-T02 verification](docs/project-management/sprints/s0-t02-verification.md)
- [Runbook](docs/09-runbook.md)
