# Phase 0 static baseline: TypeScript (#1007)

Timestamp: 2027-01-01T01-05
Command: npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs" (working directory `extensions/drm-harness`)
EXIT_CODE: 0
Output Summary: all four static steps are clean on the unmodified tree.

| Step | Command (in `extensions/drm-harness`) | Exit code | Findings |
|---|---|---|---|
| Format | `npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"` | 0 | 0 (`All matched files use Prettier code style!`) |
| Lint | `npx eslint --no-error-on-unmatched-pattern src test` | 0 | 0 |
| Type check (src) | `npx tsc -p ./ --noEmit` | 0 | 0 |
| Type check (test) | `npx tsc -p tsconfig.jest.json --noEmit` | 0 | 0 |
