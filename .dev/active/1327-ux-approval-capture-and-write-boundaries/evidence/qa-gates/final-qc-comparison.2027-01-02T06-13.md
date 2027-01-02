# final-qc-comparison (remediation cycle 4, issue #1327)

Timestamp: 2027-01-02T06-13
Command: read of `final-qc-static-powershell.2027-01-02T05-57.md`, `final-qc-static-python.2027-01-02T05-57.md`, `final-qc-static-typescript.2027-01-02T05-57.md`, `pester-final.2027-01-02T06-09.md`, `pytest-final.2027-01-02T06-12.md`, `jest-extension-final.2027-01-02T06-12.md`, and of the Phase 0 baseline artifacts cited in `evidence/remediation-baseline/baseline-citation.2027-01-02T04-43.md`; `git diff --name-only 1fa1f5665 HEAD`; a per-file comparison of the coverage file of the final Pester run with the coverage file of the last full run before the cycle
EXIT_CODE: 0
Output Summary: The three final runs have no failing test. No suite has a repo-wide coverage drop against its Phase 0 baseline, and no changed production file has a per-file drop. The artifacts of P3-T3 to P3-T6 state the same head, and the commits after it change only evidence files and the checkbox state of the plan.

Head: 1fa1f566587b823bc54120cccf0f1e0c6c8d7802

## Suites against the Phase 0 baseline

| Suite | Phase 0 baseline | Final run | New failing tests | Repo-wide coverage drop |
| --- | --- | --- | --- | --- |
| Pester | 36668 tests, 0 failed; line 97.1824% | 43379 tests, 0 failed, 19 skipped; line 97.3016% (58452 of 60073) | 0 | no (+0.1192 points) |
| pytest | 17814 passed, 0 failed; line 96.7412%, branch 92.8777% | 17962 passed, 7 skipped, 0 failed; line 96.7681%, branch 92.9445% | 0 | no (+0.0269 and +0.0668 points) |
| jest-extension | 7795 passed, 0 failed; line 97.7769%, branch 95.3874% | 7920 passed, 1 skipped, 0 failed; line 97.7879% (80942 of 82773), branch 95.4117% (13163 of 13796) | 0 | no (+0.0110 and +0.0243 points) |

Against the last full run before this cycle (the confirmation pass of cycle 3: Pester line 97.2786%, pytest line 96.7681% and branch 92.9445%, Jest line 97.7879% and branch 95.4117%) no figure is lower either.

## Changed production files

| File | Before the cycle | Final run | Drop |
| --- | --- | --- | --- |
| `.claude/hooks/ux-write-boundary-command.ps1` | 223 / 223 (100.00%) | 233 / 233 (100.00%) | no |
| `.codex/hooks/ux-write-boundary-command.ps1` | 223 / 223 (100.00%) | 233 / 233 (100.00%) | no |
| `.claude/hooks/ux-write-boundary-command-scan.ps1` (not edited) | 148 / 148 (100.00%) | 148 / 148 (100.00%) | no |
| `.codex/hooks/ux-write-boundary-command-scan.ps1` (not edited) | 148 / 148 (100.00%) | 148 / 148 (100.00%) | no |
| `.claude/hooks/ux-write-boundary-command-structure.ps1` | new file | 175 / 175 (100.00%) | n/a; above the 85% line threshold |
| `.codex/hooks/ux-write-boundary-command-structure.ps1` | new file | 175 / 175 (100.00%) | n/a; above the 85% line threshold |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 117 / 123 (95.12%) | 139 / 145 (95.86%) | no |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 119 / 128 (92.97%) | 141 / 150 (94.00%) | no |

A comparison of every file of the final Pester coverage file with the coverage file of the confirmation pass of cycle 3 (568 files in both) finds no file with a lower line coverage. The cycle changes no Python or TypeScript production file.

## Head and later commits

- `Head:` is 1fa1f566587b823bc54120cccf0f1e0c6c8d7802 in the three final-QC static artifacts and in `pester-final`, `pytest-final`, and `jest-extension-final`.
- `git diff --name-only 1fa1f5665 HEAD` lists six files under `evidence/qa-gates/` of the feature folder and the plan file, whose diff is checkbox state only.
- No step of P3-T3 to P3-T6 failed or rewrote a file, so the pass did not restart.

## Not run locally

Integration tests (stage 7) run in CI. This fast-mode child has no CI run on its head; AC-59 to AC-62 and the last criterion of `user-story.md` stay unchecked and pending.
