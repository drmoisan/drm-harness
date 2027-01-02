Timestamp: 2027-01-02T15-34
Command: Checked each criterion against the evidence files named below
EXIT_CODE: 0
Output Summary:
- 20 of 20 criteria met: 10 in `spec.md`, 5 in `user-story.md`, 5 in `issue.md`. None is unchecked.
- All paths are relative to the feature folder. In each name, `*` stands for the timestamp.

## spec.md

| # | Criterion | Evidence |
| --- | --- | --- |
| 1 | Registered ids equal the manifest, no old id, both cases | `evidence/other/task-check.P1-T2.*.md`, `evidence/qa-gates/final-jest-extension.*.md` |
| 2 | The same test fails before the removal when the previous extension is absent | `evidence/regression-testing/registered-command-ids-fail-before.*.md` |
| 3 | Alias file, test, coverage entry, wiring, and exports are gone, and no comment describes them | `evidence/other/task-check.P1-T2.*.md` |
| 4 | Settings migration tests pass and the marker value is unchanged | `evidence/qa-gates/phase-gate.P1.*.md` (runs `settings-migration.test.ts`, which this branch does not change and which includes `AC-25`) |
| 5 | Every file with the old name is listed with its reason | `evidence/other/remaining-old-names.*.md` and the plan section `## Remaining Files With the Old Name` |
| 6 | The push-down check reports an old command id with the new name | `evidence/other/task-check.P1-T3.*.md` |
| 7 | README section and its test | `evidence/other/task-check.P2-T1.*.md` |
| 8 | Changelog entries and unchanged version | `evidence/other/task-check.P2-T2.*.md` |
| 9 | Rename guard passes and the mapping is unchanged | `evidence/qa-gates/rename-guard.*.md` |
| 10 | Format, lint, type check, and unit tests with coverage thresholds in one clean run | `evidence/qa-gates/final-static-typescript.*.md`, `evidence/qa-gates/final-jest-extension.*.md` |

## user-story.md and issue.md

Both files list the same five criteria in the same order.

| # | Criterion | Evidence |
| --- | --- | --- |
| 1 | No old command id is registered, the alias code is removed, and a test guards against a return | `evidence/other/task-check.P1-T2.*.md`, `evidence/regression-testing/registered-command-ids-fail-before.*.md` |
| 2 | The settings migration still copies once per scope and does not overwrite | `evidence/qa-gates/phase-gate.P1.*.md` |
| 3 | Every remaining old name is listed with its reason | `evidence/other/remaining-old-names.*.md` |
| 4 | The push-down check still reports the old name with the new one | `evidence/other/task-check.P1-T3.*.md` |
| 5 | Changelog and README | `evidence/other/task-check.P2-T1.*.md`, `evidence/other/task-check.P2-T2.*.md` |

- Note on criterion 3 of `issue.md`: its text names only migration data and history as reasons to keep the old name. `spec.md` and `user-story.md` also allow tests of the old name and user instructions, which criteria 1 and 5 require. The files were checked against the wording of `spec.md`.
