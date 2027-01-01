# Code Review: Owner-directive ledger has no recovery for a malformed line (Issue #1291)

---

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line`
**Base Branch:** `main`
**Head Branch:** `bug/owner-directive-ledger-no-recovery-for-malformed-line-1291`
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The reviewer read the full code, test, and documentation diff at head `46b938902`, the callers of the changed functions, the plan, and the execution evidence.

**What changed:**
The stop-hook sibling no longer returns `OWNER_DIRECTIVE_LEDGER_INVALID` as a block. It writes one stderr line that lists every ledger error and continues to the existing conflict and coverage checks, which use valid entries only. The item path and the parent path receive the same change.

The change removes the cause stated in the issue. The reviewer ran the repro ledger (`OD-PDF-1`, `OD-PDF-2`, `OD-1`, `OD-2`) through the real functions: the decision was null with both valid entries held, and it blocked with `OWNER_DIRECTIVE_RELAY_MISSING` with `OD-1` absent. One warning line was written in each case.

**Top 3 risks:**
1. An invalid line is a directive that is not applied, and the coordinator learns of it only from a stderr warning on an allowed stop. The spec accepts this risk.
2. A Bash append to the ledger is still not validated. The spec records it as a follow-up item.
3. CI had not completed on the reviewed head.

**PR readiness recommendation:** **Go** — there is no Blocker, Major, or Minor finding; CI at the pull request head must be green before merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | Lines 287 and 385 | The warning format string and the join expression occur twice. | When the file is next edited, build the text in one place, for example by passing the error list to the writer. | A later wording change must be made in both places. Both paths have a test, but the exact-text tests use the item path; the parent path is checked with a wildcard that fixes the token, the prefix, and the ending. | Diff read; tests read. |
| Info | `.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1` | `New-OrchestratorOutputOwnerPassDownBlock`, `-Code` | The parameter now has one value at every call site. | None required. | AC-12 prescribes this help text, so the parameter was kept deliberately. | Diff read. |
| Info | `.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectives.psm1` | Line 193, unchanged by this branch | The duplicate-id message repeats the raw id. Two lines with the same malformed id that contains a line break would split the warning over more than one line. | None required for this issue. | The text was used in the former block message in the same way. Only the coordinator writes the ledger, and no decision depends on the text. | Source read. |
| Info | `spec.md` | Implementation strategy, items 3 and 5 | The spec states that the generator writes the two Codex bundle copies; the generator does not, so they were copied byte-identically. | None required. | The plan discloses the difference, and the bundle contract test covers the parity. | `task-check.P3-T4.2027-01-01T07-13.md`; reviewer byte comparison. |
| Info | `evidence/baseline/ci-baseline.pester.2027-01-01T06-21.md` and the pytest counterpart | Field lines | Trailing whitespace after empty field values. | None required. | Evidence records; no gate reads the whitespace. | `git diff --check`. |

No Blocker, Major, or Minor findings. No covered file reaches the 700-line advisory tier.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The correction is at the point of disagreement. The selection module, the append check, and the PreToolUse guard are unchanged.
- The warning is written before the coverage decision, so it is present for both an allowed and a blocked stop.
- The help now states why the line cannot be repaired.

#### API and safety notes

- No existing signature, exit code, or block token for another condition changed.
- The filter still matches only ledger sources. Checkpoint errors remain governed by the issue #1139 check, which runs earlier and blocks.
- No ledger text grants a stop that a coverage gap or a conflict would block.

#### Error handling and logging

- No error is discarded. The former block detail and the new warning carry the same error strings.

No Python, TypeScript, or C# file is in the diff.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1`
- `tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectivePassDown.Tests.ps1`
- `tests/scripts/claude-runtime/owner-directive-ledger-warning-wording.Tests.ps1`
- `evidence/regression-testing/fail-before.2027-01-01T06-38.md` — 24 expected failures and 7 guard passes before the fix.
- `artifacts/pester/pester-junit.xml` of the final full run — 31, 61, and 29 cases, 0 failures.

### Quality assessment prompts

- **Determinism:** the clock and every read are fixed by mocks.
- **Isolation:** each B-rule row violates one rule.
- **Speed:** in-memory only.
- **Diagnostics:** assertions quote the warning or the missing statement.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection. |
| No unsafe subprocess or command construction | PASS | No command added. |
| Input validation at boundaries | PASS | Rules B2-B8 are unchanged, and an invalid line is never selected. |
| Error handling remains explicit | PASS | Every ledger error is reported. |
| Configuration / path handling is safe | N/A | No path code changed. |

---

## Research Log

No external research was required.

---

## Verdict

The implementation matches the specification, and no remediation cycle is required by this review. CI on the pull request head remains the confirmation.
