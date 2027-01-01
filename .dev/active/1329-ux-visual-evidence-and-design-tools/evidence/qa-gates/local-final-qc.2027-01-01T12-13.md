# Local final QC (#1329)

Timestamp: 2027-01-01T12-13
EXIT_CODE: 0
Head: 13aa7625c605d2b2805e5f3b262458105a734bd5

Output Summary: the final loop passed in one pass. Static steps reported 0 findings, and the three full test gates reported 0 failures.

| Gate | Evidence | Gate commit | Result | Phase 0 baseline |
| --- | --- | --- | --- | --- |
| Static, PowerShell and repository | `final-qc-static-powershell.2027-01-01T11-54.md` | `9695700f0e711c462332af83b24c763e46dbe19d` | exit 0, 0 findings | exit 0, 0 findings |
| Pester, full | `pester.2027-01-01T12-12.md` | `ad09b6c6340b17af09c75744afc4ea02f20a2c7a` | 37129 passed, 0 failed, 19 skipped | 36645 passed, 0 failed, 19 skipped |
| Coverage | `coverage-comparison.2027-01-01T12-12.md` | `ad09b6c6340b17af09c75744afc4ea02f20a2c7a` | repository 97.1849%; lowest new file 91.84% | repository 97.1824% |
| pytest, full | `pytest.2027-01-01T12-12.md` | `ad09b6c6340b17af09c75744afc4ea02f20a2c7a` | 17814 passed, 0 failed, 7 skipped | same figures |
| Jest extension, full | `jest-extension.2027-01-01T12-12.md` | `ad09b6c6340b17af09c75744afc4ea02f20a2c7a` | 7795 passed, 0 failed, 1 skipped | same figures |

Scope check: `git diff --name-only` from each of the two gate commits to `Head`, together with `git status --porcelain` (empty), lists only paths under `.dev/active/1329-ux-visual-evidence-and-design-tools/`.

## Deviations

1. Two shared test helpers that the plan does not name: `UxEvidence.Fixtures.ps1` and `UxPenpot.Fixtures.ps1` under `tests/scripts/claude-lib/ux-evidence/`. They hold fixtures that several suites use.
2. The API sections of `spec.md` received notes on exported helper functions, record and payload forms, and refusals. No acceptance-criterion text changed.
3. P2-T4 also changed `UxPenpotJournal.psm1`: a record state in another letter case was not refused. The fix has a test.
4. One task-check run covered P2-T5 and P2-T6.
5. Other worktrees held the test-suite lock several times. Each exit 75 is recorded in the artifact of its gate and was followed by the same command.

## Pending

- Criteria marked `(pending integration CI)` stay open until the integration branch has run.
- The live Penpot check is unverified; the missing prerequisite is `owner_authentication`.
