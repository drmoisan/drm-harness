# Code Review: Parallel admission script loses its JSON reader (Issue #1354)

---

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1354-parallel-admission-script-loses-json-reader`
**Base Branch:** `main`
**Head Branch:** `bug/parallel-admission-script-loses-json-reader-1354`
**Review Type:** Initial full branch review

---

## Executive Summary

The reviewer read the full code and test diff, the import graph of the parallel admission modules, and the execution evidence. The reviewer confirmed the cause in a new PowerShell process: importing the JSON module before `ParallelSchedulingInput.psm1` leaves `ConvertFrom-ParallelAdmissionJson` unavailable, and the reverse order keeps it. The fix is correct for the script start.

**What changed:**
One `Import-Module` statement moves after the `ParallelSchedulingInput.psm1` import in the script and its bundle copy, and a new test file starts the script in a new runspace.

Because the script's last import reloads a module that `ParallelSchedulingInput.psm1` also imports, the reviewer started `scheduling-mode` and `estimate-durations` with `pwsh -File`. Their bodies call the JSON functions from inside that module. Both exited 0.

**Top 3 risks:**
1. Correctness still depends on import order; a later `-Force` import can reintroduce the loss. The command-resolution test detects this for commands the script names.
2. The new test does not exercise a JSON call made from inside an imported module.
3. The script is 24 lines below the hard file-size limit.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding; CI at the pull request head must be green before merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Warning | `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` and its bundle copy | Whole file | The file has 776 logical lines, at or above the 700-line advisory tier (774 before this change). | Split the script by subcommand group in a separate item before further additions. | The hard limit is 800 lines. Non-blocking. | `@(Get-Content -LiteralPath <path>).Count` returns 776 for both copies. |
| Info | `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1` | Both cases | The resolution case covers commands that the entry script names. Neither case covers a JSON call made inside an imported module, such as `scheduling-mode`. | Consider a third case that runs `scheduling-mode` in the new runspace when the file is next edited. No change is required for this item. | AC4 is limited to commands the script names, and the behavior is correct now. | Reviewer `pwsh -File` starts of `scheduling-mode` and `estimate-durations`, both exit 0. |
| Info | Branch `bug/owner-directive-ledger-no-recovery-for-malformed-line-1291` | Preparation receipt | `assess` rejects that receipt because it records stage `preparation`, which the script does not accept. | Record it as a separate item or correct the receipt on its branch. | A data or contract fault outside issue #1354; it can block admission of that item. | `evidence/other/manual-runs.2027-01-01T04-25.md`, Run 2. |
| Info | `.dev/active/1354-parallel-admission-script-loses-json-reader/plan.2026-12-31T22-36.md` | `[P1-T6]` | The task's acceptance was changed after the first run, from exit 0 on the 1291 branch to a third run on the 1292 branch. The plan states this, and the first record is retained. | None required. | The acceptance criterion itself, AC7, is unchanged and is met. | `manual-runs.2027-01-01T04-05.md` and `manual-runs.2027-01-01T04-25.md`. |

No Blocker or Major findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The fix is the smallest change that removes the cause, and the comment states why the order matters.
- The second test case derives the command list from the syntax tree, so a newly lost import also fails it.

#### API and safety notes

- No function, parameter, output, or exit code changed. The test builds its driver script from literals in the test file only.

#### Error handling and logging

- `-ErrorAction Stop` is kept on the moved import.

No Python, TypeScript, or C# file is in the diff.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1`
- `evidence/regression-testing/fail-before.2027-01-01T04-01.md` — both cases failed on the unfixed script for the missing JSON functions.
- `evidence/regression-testing/pass-after.2027-01-01T04-04.md` — 298 passed, 0 failed.
- `artifacts/pester/pester-junit.xml` of the final full run — both new cases passed.

### Quality assessment prompts

- **Determinism:** in-memory checkpoint and fixed clock.
- **Isolation:** one disposed runspace per case.
- **Speed:** no process start and no disk write.
- **Diagnostics:** the failure message names the unresolved commands.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | No process is started by the change or the test. |
| Input validation at boundaries | N/A | Unchanged. |
| Error handling remains explicit | PASS | The moved import stops on error. |
| Configuration / path handling is safe | PASS | `Join-Path` on `$PSScriptRoot`. |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for the normal pull request flow. No remediation cycle is required.
