# Task check P2-T4 (issue #1364)

Timestamp: 2027-01-01T17-20
Command: launcher `pester -TestPath` with the 10 existing files of the plan's selection and `scoped-coverage-wording.Tests.ps1`; launcher `pytest` with the 6 files of the plan's selection
EXIT_CODE: 0
Output Summary: Pester 1,104 passed, 0 failed, 0 skipped; pytest 203 passed. Every SW case and the ledger chain test pass. Generator `-Check`: no drift.

## Net change of instruction text

| Source text | Words |
|---|---|
| `test-execution-policy`, section `### Scoped Pester runs` | +66 |
| `powershell-qa-gate`, remediation gate | +6 |
| `feature-review-workflow`, reviewer's re-run | +6 |
| Total, counted once | +78 |
| Total over all 4 copies of each text | +312 |

No existing wording was removed. The words of the patch file are not counted.

## Ledger

- Patch 0014 records all three texts in four copies each (12 sections). The definition in `test-execution-policy` is a context line, so both images carry it. The edits in the other two texts are inside text that reduction 0014 added. They are therefore in its new image only; its old image has no `-TestPath` at that place.
- Patches 0001, 0006, and 0009 and entries 0003, 0011, 0012, 0016, and 0018 do not hold an edited text, so they are unchanged. The chain test, which reverts every entry in memory, confirms it.
- The first run failed in the new test file only: its repository root was one folder too high. It was corrected.
