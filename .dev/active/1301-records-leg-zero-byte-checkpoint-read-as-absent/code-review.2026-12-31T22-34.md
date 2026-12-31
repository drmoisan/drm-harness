# Code Review: records-leg-zero-byte-checkpoint-read-as-absent (#1301)

**Review Date:** 2026-12-31
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent`
**Base Branch:** `main` (merge base `9aec8aca0c049a696bccdf256633b5d6cb268453`)
**Head Branch:** `bug/records-leg-zero-byte-checkpoint-read-as-absent-1301` at `759e9072352319920a881331206c1608ec081f89`
**Review Type:** Initial review

---

## Executive Summary

The change corrects `Get-ModelRoutingRecordsOnlyFileText`, which returned `$null` for an existing zero-byte checkpoint and so caused the model-routing gate to treat a present checkpoint as absent. The full branch diff, the test and coverage output, and the surrounding decision functions were reviewed. The correction is small and matches the stated reader contract.

**What changed:**
The hook and its bundle copy now read into a variable, return an empty string when the read emits nothing, and otherwise return the text. The function help states the contract. One Describe with six rows is added, and one existing absent-path assertion is tightened.

**Top 3 risks:**
1. CI has not run on this head; the Windows shards are the only evidence not yet available for the new rows.
2. The checkpoint file is still treated as absent when the path exists but is not a file, such as a directory. This is outside the spec contract and unchanged by the branch.
3. No further material risk was identified.

**PR readiness recommendation:** **Go** — No blocking finding exists; merge remains subject to green CI on the pull request head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Nit | `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` | row `declines with FOLDER_OPEN for a zero-byte checkpoint in another live worktree` | The row asserts `DenySuffix` but not `Allowed`, unlike the root-checkpoint row. | Optionally add an assertion that `Allowed` is false when the file is next edited. | The two rows would then check the same result shape. AC-5 requires only the suffix, and the function sets the suffix only on declined results. | Inspection of the diff and of `Get-ModelRoutingRecordsOnlyNotApplied` |
| Info | `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/baseline/pester-baseline.2026-12-31T21-24.md` | `## Lock state directory` | Suite runs set `XDG_STATE_HOME` to a worktree directory, so they did not take the shared per-user test-suite lock. The item records attribute this to OD-1, whose class is `scheduling`. | The coordinator should confirm that this method matches the owner's intent, since it changes which lock is held rather than only when suites run. | `test-execution-policy` describes the lock as per user and per machine. No committed file or hook changed, and results were green. | Evidence artifact; `artifacts/orchestration/orchestrator-state.json` directive records |

No Blockers or Major findings. No covered file reaches the 700-line advisory tier.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The fix is at the reader, so both callers keep their existing `$null` checks and receive correct input.
- The explicit null comparison does not depend on the behavior of casting an empty result.
- An empty string reaches `Test-RecordsOnlyFolderOpen`, where text that is not a JSON object counts as open. The result is a denial, which is the intended direction.

#### API and safety notes

- The signature, `CmdletBinding`, and `OutputType` are unchanged. No state-changing operation was added. The analyzer reports no finding.

#### Error handling and logging

- `-ErrorAction Stop` is retained. A failed read throws, and the decision function maps it to `FOLDER_UNRESOLVED`.

---

## Test Quality Audit

The three defect rows failed on the unfixed reader and pass on the fixed one. The reader rows call the real function rather than a mock of it. Independent of the suite, the reviewer ran the committed reader on a real zero-byte file: the result was a non-null string of length 0, and an absent path gave `$null`.

### Reviewed test and QA artifacts

- `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` — reader contract and both callers; no gap against the spec
- `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/regression-testing/fail-before.2026-12-31T21-34.md` — exactly three expected failures before the fix
- `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/final-qc-pester.2026-12-31T22-16.md` — full gate, 0 failures; confirmed by parsing `artifacts/pester/pester-junit.xml`
- `.dev/active/1301-records-leg-zero-byte-checkpoint-read-as-absent/evidence/qa-gates/coverage-comparison.2026-12-31T22-16.md` — changed hook at 100% lines; confirmed by parsing `artifacts/pester/powershell-coverage.xml`

### Quality assessment

- **Determinism:** Git and file access are mocked or injected.
- **Isolation:** Mocks are filtered to synthetic paths and registered per test.
- **Speed:** The new rows start no process.
- **Diagnostics:** The null, type, and length assertions distinguish the failure causes.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Diff inspection |
| No unsafe subprocess or command construction | ✅ PASS | No process call added |
| Input validation at boundaries | ✅ PASS | Mandatory typed `Path`; `-LiteralPath` retained |
| Error handling remains explicit | ✅ PASS | `-ErrorAction Stop`; throwing-read row |
| Configuration / path handling is safe | ✅ PASS | No path construction changed |
| Bundle copy matches the source | ✅ PASS | `cmp` exit 0 |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for the normal pull request flow. The defect is corrected at its source, regression rows prove the failure and the fix, and no blocking finding was identified. The Nit and Info rows do not require a change on this branch.
