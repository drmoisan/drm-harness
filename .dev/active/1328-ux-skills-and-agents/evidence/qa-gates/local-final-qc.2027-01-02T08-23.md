# Local final QC (#1328)

Timestamp: 2027-01-02T08-23
Command: the final gates of [P3-T1] to [P3-T4]: run-test-suite.sh pester, pytest (--cov --cov-branch), and jest-extension (--coverage), and sh SCRATCH/static-all.sh
EXIT_CODE: 0
Output Summary: local final QC passes on one tree for `pester`, `pytest`, and `jest-extension`, with the static stages of the three languages clean.

Head: ed9410edc1401396c9a34c379453645b2b1a18fb

Commits after this head change only files of the feature folder (evidence, plan, and criterion checkboxes).

| Gate | Result | Artifact |
| --- | --- | --- |
| PowerShell static | 0 findings, 0 files to format, leak scan 0 failures | `final-qc.static.powershell.2027-01-02T08-21.md` |
| pester | 44324 passed, 0 failed, 13 skipped; 97.31% lines | `final-qc.pester.2027-01-02T08-21.md` |
| Python static | 0 findings | `final-qc.static.python.2027-01-02T08-21.md` |
| pytest | 18118 passed, 0 failed, 7 skipped; 98.04% lines, 95.60% branches | `final-qc.pytest.2027-01-02T08-21.md` |
| TypeScript static | 0 findings | `final-qc.static.typescript.2027-01-02T08-21.md` |
| jest-extension | 7928 passed, 0 failed, 1 skipped; 97.79% lines, 95.41% branches | `final-qc.jest-extension.2027-01-02T08-21.md` |
| Coverage comparison | PASS, no drop | `coverage-comparison.2027-01-02T08-21.md` |

## Scope note

Each of the 77 files that the branch adds outside the feature folder is listed in `## Scope Note for Wave 3` of spec.md, compared by script with the added files of the branch against the integration branch.

## Unchecked, pending integration CI

- AC-37: `poshqc / PowerShell hook suites (Linux)` passes for `enforce-ux-agent-write-scope.Tests.ps1` on the integration branch (US-18).
- AC-38: `drm-harness-extension-tests` passes on `ubuntu-latest` and `windows-latest`.
- AC-39: `CI Required Gate` is green on the integration pull request into `main` (US-19).

The integration-lane file `PreToolUseDispatch.Parity.Integration.Tests.ps1` also runs in CI only.
