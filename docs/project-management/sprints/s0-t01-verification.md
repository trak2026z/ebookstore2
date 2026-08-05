# S0-T01 verification record

## Scope

Bootstrap npm workspaces, strict TypeScript, formatter, lint, Vitest, Pull Request template,
and the first GitHub Actions quality gate.

## Local evidence

After S0-T02, run the same S0-T01 gate inside the pinned workspace container:

```bash
./scripts/dev.sh install
./scripts/dev.sh quality
```

Node.js and npm are not required on the host.

Expected result:

- repository validation reports `Repository validation passed`;
- Prettier reports all checked files formatted;
- TypeScript reports no errors;
- ESLint exits with zero warnings;
- Vitest executes real tests and writes coverage to a Docker named volume;
- both buildable workspaces produce `dist/` in Docker named volumes;
- the host source tree remains free of generated dependency and build directories.

## Negative evidence

Before merge, create a temporary local change that breaks one contract test and confirm:

```bash
docker compose exec -T workspace npm run test:ci
```

returns a non-zero exit code. Revert the temporary change before commit.

## GitHub evidence

The Pull Request must show the required check:

```text
qgp / quality-gate
```

Branch protection for `main` should require this check and require Pull Requests.

## NOT_AVAILABLE in S0-T01

The following gates are added by later tasks when their artifacts exist:

- API HTTP tests and readiness against PostgreSQL — S0-T03;
- clean-room Prisma migration and idempotent seed — S0-T04;
- frontend, storage, E2E, and production image scans — later sprints.

These controls are not reported as passed in S0-T01.
