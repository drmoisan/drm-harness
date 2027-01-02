# Static baseline: TypeScript (issue #1330)

Timestamp: 2027-01-02T09-12
Head: 12cb815cc4ea7bd85cf765070849dc6dbef35305 (the later commits of Phase 0 add evidence files only)
Source: the static stages of the sync check, run once on this tree before any source file changed
Command: the steps below, run in `extensions/drm-harness/`
EXIT_CODE: 0

| Step | Run at | EXIT_CODE | Findings |
| --- | --- | --- | --- |
| `npx prettier --check "src/**/*.ts" "test/**/*.ts" "*.json" "*.cjs"` | 2027-01-02T09-02 | 0 | 0 files to change |
| `npm run lint` (ESLint over `src` and `test`) | 2027-01-02T09-02 | 0 | 0 |
| `npm run typecheck` (`tsc --noEmit` for source and tests) | 2027-01-02T09-02 | 0 | 0 |

Output Summary: 0 findings in every step.
