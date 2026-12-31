# Phase gate P1 (P1-T5)

Timestamp: 2026-12-31T18-49
Command: stages 1 to 6 per the phase-gate form: npm@11 ci in both manifests; format:check, lint, typecheck (root); lint, typecheck (extensions/drm-harness); launcher pytest and jest over the union below
EXIT_CODE: 0
Output Summary: One clean pass. All static steps exit 0 with 0 findings; pytest 15 passed; Jest 1 suite, 2 tests passed. Launcher exit 75 (queue timeout, machine lock busy) occurred several times before the runs and was re-run, not counted as a failure.

Union of phase task test selections (rule: mirrored tests and importers of each changed path; for the changed package.json files, the contract tests that read them):
- pytest: tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py (reads root package.json scripts and the jest devDependency; unaffected by override edits)
- Jest: tests/unit/vscode-test-removal.test.ts (reads root package.json scripts; unaffected)
- Pester: no selected tests

| Stage | Step | Exit | Findings |
|---|---|---|---|
| 1 format | npm run format:check (root) | 0 | 0 |
| 2 lint | npm run lint (root) | 0 | 0 |
| 2 lint | npm run lint (extensions/drm-harness) | 0 | 0 |
| 3 type check | npm run typecheck (root) | 0 | 0 |
| 3 type check | npm run typecheck (extensions/drm-harness) | 0 | 0 |
| 4 architecture boundary | no boundary check applies; only package.json and lockfiles changed | n/a | n/a |
| 5 unit | launcher pytest, one file | 0 | 15 passed |
| 5 unit | launcher jest, one file | 0 | 2 passed |
| 6 contract | no contract or schema check applies to these files | n/a | n/a |

Python and PowerShell static steps do not apply: no Python or PowerShell file changed. A poetry install was run once in the worktree to provide the pytest environment.
