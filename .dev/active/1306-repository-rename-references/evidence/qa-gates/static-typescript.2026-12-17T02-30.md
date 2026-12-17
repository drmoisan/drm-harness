# Final QC static: TypeScript

Timestamp: 2026-12-17T02-30
Command: npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npx eslint --no-error-on-unmatched-pattern src test; npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit (run in extensions/drm-harness)
EXIT_CODE: 0
Output Summary: all four steps passed in one clean pass with no file rewritten; finding counts equal the baseline (0 each). Host: Linux, Node 20.19.2, npm 9.2.0 (the baseline host differed; the repository baseline is Node 26.13.0).

| Step | Command | Exit code | Finding count | Baseline |
|---|---|---|---|---|
| Prettier check | npx prettier --check (src, test, *.json, *.cjs) | 0 | 0 | 0 |
| ESLint | npx eslint --no-error-on-unmatched-pattern src test | 0 | 0 | 0 |
| tsc | npx tsc -p ./ --noEmit | 0 | 0 | 0 |
| tsc (jest config) | npx tsc -p tsconfig.jest.json --noEmit | 0 | 0 | 0 |
