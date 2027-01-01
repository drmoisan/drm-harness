Timestamp: 2026-12-31T17-25
Command: (extensions/drm-harness) npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"; npx eslint --no-error-on-unmatched-pattern src test; npx tsc -p ./ --noEmit; npx tsc -p tsconfig.jest.json --noEmit
EXIT_CODE: 0
Output Summary:
- prettier --check: exit 0; findings 0 (All matched files use Prettier code style!)
- eslint: exit 0; findings 0
- tsc (src): exit 0; findings 0
- tsc (tsconfig.jest.json): exit 0; findings 0
Duration seconds: 20
