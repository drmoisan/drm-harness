# Code Review: Parallel admission script loses its JSON reader (Issue #1354)

---

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1354-parallel-admission-script-loses-json-reader`
**Base Branch:** `main`
**Head Branch:** `bug/parallel-admission-script-loses-json-reader-1354`
**Review Type:** Re-audit of remediation cycle 1, full branch diff

---

## Executive Summary

The reviewer read the full code and test diff at head `f0f705813`, the corrected test file, the remediation inputs and plan, and the execution evidence.

**What changed:**
One `Import-Module` statement moves after the `ParallelSchedulingInput.psm1` import in the script and its bundle copy, and a new test file starts the script in a new runspace. In remediation cycle 1, `Get-ReviewFindingReport.Tests.ps1` replaces three mock filters and one negative assertion that resolved variables from an outer scope.

The correction of finding CI-1 addresses the cause. The failing assertion filtered on `{ $Path }` for a call that binds only `-Root`, and `hook-command-invocation.Issue824.Tests.ps1` is the only test file that assigns `$script:Path`. The two replacement assertions (one call in total, one call with `$Root -ceq 'given'`) are stronger than the former assertion.

**Top 3 risks:**
1. CI has not completed on the reviewed head; the correction is verified by a local selection that pairs the two files in one shard.
2. Correctness of the script still depends on import order; the command-resolution test detects a loss for commands the script names.
3. The script is 24 lines below the hard file-size limit.

**PR readiness recommendation:** **Go** — there is no Blocker or Major finding; CI at the pull request head must be green before merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Warning | `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` and its bundle copy | Whole file | The file has 776 logical lines, at or above the 700-line advisory tier (774 before this change). | Split the script by subcommand group in a separate item before further additions. | The hard limit is 800 lines. Non-blocking. | `@(Get-Content -LiteralPath <path>).Count` returns 776 for both copies. |
| Info | `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1` | `RE-SAMPLE`, mock filters | No case sets an outer `$Path` or `$Root` inside this file, so a reintroduced outer-scope filter fails only when another file in the same process sets the variable. The plan inventory rows R-002 and R-004 name tests that exercise the corrected filters and do not by themselves assert independence. | No change required. A future inventory can state `NO-TEST:` for a property of the test source. | The correction is verified by the recorded fail-before and pass-after selection and by reading the file. | `fail-before.2027-01-01T05-06.md`, `pass-after.2027-01-01T05-12.md`. |
| Info | `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1` | Both cases | Neither case covers a JSON call made inside an imported module, such as `scheduling-mode`. | Consider a third case when the file is next edited. | AC4 is limited to commands the script names; the cycle-0 review started `scheduling-mode` with exit 0, and the script is unchanged since. | `code-review.2027-01-01T04-29.md`. |
| Info | `evidence/baseline/ci-baseline.pester.2027-01-01T03-40.md`, `evidence/baseline/test-cadence-tier.2027-01-01T03-40.md` | Lines 6 and 5 | Trailing whitespace after empty field values. | None required. | Evidence records; no gate reads the whitespace. | `git diff --check`. |
| Info | Branch `bug/owner-directive-ledger-no-recovery-for-malformed-line-1291` | Preparation receipt | `assess` rejects that receipt because it records stage `preparation`, which the script does not accept. | Record it as a separate item or correct the receipt on its branch. | Outside issue #1354; it can block admission of that item. | `evidence/other/manual-runs.2027-01-01T04-25.md`, Run 2. |

No Blocker or Major findings.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The import fix is the smallest change that removes the cause, and the comment states why the order matters.
- `$PesterBoundParameters.ContainsKey(...)` selects the mock by the parameters of the call, which no outer variable can affect.
- The cycle changed no production code, shard weight, or the file that sets `$script:Path`.

#### API and safety notes

- No function, parameter, output, or exit code changed.
- The remaining filters compare `$Root`, `$Path`, or `$WorkspaceRoot` with a specific expected value, so an unrelated outer value does not satisfy them.

#### Error handling and logging

- `-ErrorAction Stop` is kept on the moved import.

No Python, TypeScript, or C# file is in the diff.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1`
- `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1`
- `evidence/regression-testing/fail-before.2027-01-01T05-06.md` — 257 passed, 2 failed, both `RE-SAMPLE` cases.
- `evidence/regression-testing/pass-after.2027-01-01T05-12.md` — 259 passed, 0 failed.
- `artifacts/pester/pester-junit.xml` of the final full run — all 19 report cases and both fresh-start cases passed.

### Quality assessment prompts

- **Determinism:** no filter in the corrected file depends on an unbound variable for its outcome on an unrelated call.
- **Isolation:** one behavior per case; one disposed runspace per fresh-start case.
- **Speed:** no process start and no disk write.
- **Diagnostics:** the failure output names the recorded invocation or the unresolved commands.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | No process is started by the change or the tests. |
| Input validation at boundaries | N/A | Unchanged. |
| Error handling remains explicit | PASS | The moved import stops on error. |
| Configuration / path handling is safe | PASS | `Join-Path` on `$PSScriptRoot`. |

---

## Research Log

No external research was required.

---

## Verdict

Finding CI-1 is corrected on the evidence available locally. No further remediation cycle is required by this review. CI on the pull request head remains the confirmation.
