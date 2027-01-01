# Static baseline: TypeScript (extensions/drm-harness)

Timestamp: 2027-01-01T04-11
Command: npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"
EXIT_CODE: 0
Output Summary: All matched files use Prettier code style; finding count 0.

Timestamp: 2027-01-01T04-11
Command: npm run lint
EXIT_CODE: 0
Output Summary: ESLint over src and test reported no finding; finding count 0.

Timestamp: 2027-01-01T04-11
Command: npm run typecheck (tsc -p ./ --noEmit, then tsc -p tsconfig.jest.json --noEmit)
EXIT_CODE: 0
Output Summary: no diagnostics from either project; finding count 0.
