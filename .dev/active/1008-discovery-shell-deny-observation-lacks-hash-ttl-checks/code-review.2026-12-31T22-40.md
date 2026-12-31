# Code Review: discovery SHELL deny observation hash and freshness checks (#1008)

---

**Review Date:** 2026-12-31
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks`
**Base Branch:** `main` (merge base `9aec8aca0c049a696bccdf256633b5d6cb268453`)
**Head Branch:** `bug/discovery-shell-deny-observation-lacks-hash-ttl-checks-1008` (`96001f3bc95f001204572fca0af8bc78d5ab3c41`)
**Review Type:** Initial review

---

## Executive Summary

The change closes a gap in the discovery capability probe. A `SHELL` deny record used to count as proof when its `agent_id` matched. It must now also carry the registered tool handler hash and a fresh `observed_at`, which are the checks the sentinel-tool record already receives. The implementation is small, keeps the function free of I/O, and changes no signature.

**What changed:**
In `Get-DiscoveryObservationEvidence`, the same-agent `SHELL` denies are collected and then evaluated in order. The first valid record becomes `ShellRef`. If none is valid, each rejected record adds one deficiency. If there is no such record, the existing message is kept. The module is copied to two bundle mirrors. The test-support writer gains an optional `-Shell` override, and 13 tests (21 cases) are added.

**Top 3 risks:**
1. CI had not concluded on the head when this review was written.
2. The hash and freshness conditions exist in two places in one function, so a later change to one could miss the other (CR-1).
3. No further risk was identified. The writer stamps the same hash and clock on both record kinds, so records from a real host remain acceptable.

**PR readiness recommendation:** **Go** — the behavior matches the spec, the regression proof is recorded, and there is no blocking finding. Merge remains subject to the CI gate.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `.claude/lib/discovery-validation/DiscoveryCapability.psm1` | lines 212-213 and 227-228 | CR-1: the hash and freshness conditions and their message texts are repeated in the sentinel and `SHELL` branches. | No action on this branch. Consider one private helper if either rule changes again. | Two copies of one rule can diverge. The spec excludes the helper from this fix, and tests cover both branches. | Reviewer diff inspection; spec.md, Scope & Non-Goals |
| Nit | `.dev/active/1008-discovery-shell-deny-observation-lacks-hash-ttl-checks/spec.md` | Rollout & Follow-up, Links | CR-2: the link `research/research.md` names a file that does not exist. The research note is `research/2026-12-30-discovery-shell-deny-hash-ttl-research.md`. | Correct the link if the file is edited again. | A reader cannot follow the link; behavior is unaffected. | Reviewer listing of the `research/` folder |

No Blocker, Major, or Minor findings. No covered file reaches the 700-line advisory tier (517, 517, 517, 460, and 289 lines).

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- Validity is evaluated before selection. The earlier `Select-Object -First 1` would have let a stale record hide a valid one.
- The check order (hash, then freshness) and the message phrases match the sentinel branch, so a reader sees the same wording for the same cause.
- Rejected records are reported only when no valid record exists, which keeps a supported probe free of findings.

#### API and safety notes

- The signature, returned properties, and exports are unchanged. The only caller, `Get-DiscoveryCapabilityObservation`, needs no edit.
- Comparisons use `-ceq` and `-cne`. A null or empty registered hash rejects the record.
- `observed_at` is handled both as a string and as the `DateTime` that `ConvertFrom-Json` can produce, through the existing `ConvertTo-DiscoveryObservationInstant`.
- The `-Shell` override writes only to the newly built record, not to the shared fixture.

#### Error handling and logging

- An unparseable or missing `observed_at` is reported as stale rather than raising an error, as in the sentinel branch.
- Each message includes the `observation_ref` of the rejected record, so the record can be located in the store.

---

## Test Quality Audit

The regression evidence is direct: ten named cases fail against the unmodified module and pass after the fix. Eleven further cases pass on both sides and fix the boundaries that the change must not move.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/discovery-validation/DiscoveryCapability.Tests.ps1` — covers each rejection reason, both time bounds, letter case, record order, and exact messages. No gap was found.
- `tests/scripts/claude-lib/discovery-validation/DiscoveryGate.TestSupport.ps1` — the optional override leaves existing callers unchanged.
- `evidence/regression-testing/fail-before.2026-12-31T21-36.md` — ten expected failures.
- `evidence/regression-testing/pass-after.2026-12-31T21-56.md` — 69 passed, 0 failed.
- `evidence/qa-gates/pester-final.2026-12-31T22-26.md` — full suite, 34487 passed, 0 failed.

### Quality assessment prompts

- **Determinism:** fixed clock and literal timestamps.
- **Isolation:** one rule per test, with a new in-memory store each time.
- **Speed:** 1.6 s for the 69 cases of the file in the final run.
- **Diagnostics:** the case name identifies the broken rule, and the assertions compare exact references and messages.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | The diff holds only fixture values and a dummy hash of `f` characters |
| No unsafe subprocess or command construction | ✅ PASS | No process start was added |
| Input validation at boundaries | ✅ PASS | The change adds the missing validation of the `SHELL` record |
| Error handling remains explicit | ✅ PASS | One deficiency for each rejected record when none is valid |
| Configuration / path handling is safe | ✅ PASS | No path logic changed |
| Mirrors byte-identical | ✅ PASS | One git blob, `56a708f73785df436e23d5fe5fc72b88446fcbe9`, for all three copies |

---

## Research Log

No external research was required.

---

## Verdict

The change is ready for the normal pull request flow. The two observations are non-blocking and need no change on this branch. The merge decision still depends on a successful CI conclusion on the head, which the orchestrator verifies.
