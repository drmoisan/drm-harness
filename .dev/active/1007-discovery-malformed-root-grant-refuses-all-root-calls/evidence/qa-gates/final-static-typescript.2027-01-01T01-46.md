# Final QC static: TypeScript (P4-T1, #1007)

Timestamp: 2027-01-01T01-46
Command: sh SCRATCH/issue-1007-static-ts.sh (the four steps below, working directory `extensions/drm-harness`)
EXIT_CODE: 0
Output Summary: all four steps are clean in one pass and no file changed.

| Step | Command (in `extensions/drm-harness`) | Exit code | Findings |
|---|---|---|---|
| Format | `npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"` | 0 | 0 files differ (`All matched files use Prettier code style!`) |
| Lint | `npx eslint --no-error-on-unmatched-pattern src test` | 0 | 0 |
| Type check (src) | `npx tsc -p ./ --noEmit` | 0 | 0 |
| Type check (test) | `npx tsc -p tsconfig.jest.json --noEmit` | 0 | 0 |
