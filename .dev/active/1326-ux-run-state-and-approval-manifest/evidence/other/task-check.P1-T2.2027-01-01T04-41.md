# Task check: P1-T2

Timestamp: 2027-01-01T04-41
EXIT_CODE: 0

Command: `npx prettier --write <files>`; `npm run lint` (project scope `src test`); `npm run typecheck`; `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension test/lib/validate/ux-state-core`

Files under `extensions/drm-harness/`: `src/lib/validate/ux-state-core.ts` (579 lines), `test/lib/validate/ux-state-core.test.ts` (499), `ux-state-core-types.test.ts` (282), `ux-state-core-vocabulary.test.ts` (60), `ux-state-rule-rows.ts` (389), `ux-state-test-support.ts` (81), `jest.ux-workflow-coverage.json`, `jest.config.cjs`.

Output Summary:

- prettier: no file changed. eslint: 0 findings. tsc: 0 errors.
- Jest: 3 suites, 157 tests passed, 0 failed.
- `ux-state-core.ts` under this selection: 100% line, 100% branch.
- Inventory: every P1-T2 row is present, including the three `mocked-vocabulary` rows and `docs[header-comment-states-contract]`. The Python-only rows `docs[module-docstring-states-contract]` and `vocabulary[imports-by-identity]` have no Jest counterpart by design.
- `jest.config.cjs`: one line added, none removed; 711 lines (limit 800).
- `ux-state-core.ts` is above the 500-line guidance tier and below the 700-line advisory tier; the plan names one module, and the per-file threshold entry covers it.
- ESLint run directly on `jest.config.cjs` reports `no-require-imports` on every `require`, including the existing ones; the file is outside the project lint scope.
