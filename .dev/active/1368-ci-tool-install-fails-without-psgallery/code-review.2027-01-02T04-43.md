# Code Review: CI tool install fails without PSGallery (#1368)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1368-ci-tool-install-fails-without-psgallery`
**Base Branch:** `origin/main` (merge base `8ae47115e8fe1efee44c4d5d14f26d2abc15383d`)
**Head Branch:** `bug/ci-tool-install-fails-without-psgallery-1368` (`69268597486a01efa37abf88c97fe80b803ed18f`)
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The branch changes 32 files: one module with its bundle copy, one workflow step, two new test files, and the feature folder.

**What is sound:** in both places success depends on the post-install version check, so a missing or out-of-range module still fails by name. Registration and install errors stay visible as warnings or in the thrown message. The existing failure message formats are unchanged.

**Top 3 risks:**
1. The missing-gallery path is unverified on a Windows runner.
2. An install that errors after writing a module manifest passes the presence check (accepted in the spec).
3. In copy mode a later 6.x Pester passes the install step, and the next step then fails on the exact import (accepted in the spec).

**PR readiness recommendation:** **Go for opening the pull request.** No code defect blocks. The merge waits for the CI run on the head (policy audit, `modified-workflow-needs-green-run`, `awaiting_ci`).

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.github/workflows/harness-powershell.yml` | Install step, Pester version check | The check accepts any 6.x at or above 6.2.0; the copy-mode test step imports exactly 6.2.0. | No change. The spec records the accepted limit. | The failure is still reported, one step later. | `spec.md`, Data / API / Config Impact |
| Info | `.github/workflows/harness-powershell.yml` | Install step, both `throw` statements | The thrown message names the module but does not carry the install error text; the text is in the preceding warning. | No change required. | The diagnostic is in the same step log. The module path does put the text in the message. | Diff read; WF06 to WF09 |
| Info | `scripts/powershell/PoshQC/PoshQC.psm1` | `Install-PoshQCTool`, exit-code restore | A non-zero entry exit code is kept, while the CI rule describes a reset to 0. | No change. | A reusable function must not clear a caller's failure; the spec records this. | IG02; `spec.md`, Risks |
| Info | `.github/workflows/harness-powershell.yml` | Install step on Windows | Usability of PSGallery after the NuGet error is not verifiable locally. | State the limit in the pull request; watch later runs for the registration warning. | An ordinary green run takes the registered-gallery path. | `plan.2027-01-01T14-28.md`, Windows-Only Verification |

No covered file reaches the 700-line tier (192, 192, 161, and 204 logical lines).

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The entry exit code is read with `Get-Variable -ErrorAction Ignore`, which is safe under strict mode when the variable is unset.
- The restore runs only after both modules are verified, so a failing call keeps the failing exit code.
- The workflow step has no `exit` statement and resets the exit code only after both checks.
- The module edit is small and behind the existing seams.

### Python and TypeScript implementation audit

No Python or TypeScript file changed.

---

## Test Quality Audit

- Fail-before evidence shows IG01 to IG05 and ten WF cases failing on the unchanged code, and passing after the fix.
- The workflow tests run the step text read from the YAML file, so a change to the step is exercised.
- The recorded temporary removal of the reset line made WF02 and four other cases fail, which shows that the assertions depend on the step.
- All 22 new cases pass in the full-gate JUnit report.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Recorded leak scan: 0 failures |
| No unsafe subprocess or command construction | PASS | No new process call or string-built command |
| No new dependency, source, or lowered version | PASS | Pester 6.2.0 and PSScriptAnalyzer 1.25.0 unchanged |
| A real install failure is not hidden | PASS | IG06 to IG08, WF08 to WF11, WF14 |
