# Code Review: UX run state and approval manifest (#1326)

**Review Date:** 2027-01-01
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1326-ux-run-state-and-approval-manifest`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `c5d355656f32fceb72e2393beec6489a30059f7c`)
**Head Branch:** `feature/ux-run-state-and-approval-manifest-1326` at `d39c5a51ececfca6322f5be20db20021a87a8803`
**Review Type:** Re-audit of the full branch after one remediation cycle

---

## Executive Summary

The branch delivers the wave-0 contracts of epic #1325: the `ux-state` validator in two runtimes, and a PowerShell library for approval records, manifests, invalidation, readiness, resumption, gate state, and profiles. The code is cohesive and typed, and its only suppressions are four justified analyzer attributes. The fix of F1 works as specified. One further gap exists in the same function (F9).

**What changed:** 180 files. Production code consists of two Python modules, one TypeScript module, nine PowerShell modules, two profiles, their byte copies, and small registration edits.

**Top 3 risks:**
1. Reuse of a foundation whose approval is invalid by its own content is accepted (F9).
2. Gate scope and invalidation trust the completeness and consistency of the caller's input (F3, F4, F11).
3. A reused record is not checked against the repository, its receipt, or its own reuse entries (F10).

**PR readiness recommendation:** **Needs Revision** — F9 is a contained correction in one function; the other findings do not hold the merge.

---

## Findings Table

Identifiers F2 to F8 are kept from the first review, and each was verified again. F1 is closed.

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `.claude/lib/ux-workflow/UxApprovalRecord.psm1` | `Get-UxReuseBindingDefect`, lines 75 to 79 | F9. A `reuses[]` entry validates when the reused record has `approved_at` equal to or later than `receipt.expires_at`, and when its `gate` differs from the gate in its file name. | After the receipt-reference check, reject `approved_at` that is not earlier than `receipt.expires_at`, and reject a record path whose file name is not `<gate>-<positive integer>.json`. Report `REUSE_INVALID`. Update both stored copies and add `reuse` rows. | S3 states both as field rules of a record. `UxApprovalRecordShape.psm1` documents that it leaves the expiry comparison to its caller; `Resolve-UxApprovalRecordRejection` performs it and the reuse path does not. D11 requires consumption before expiry, and UX-15 permits reuse of an approved foundation only. The result is a silent acceptance in an approval check. | Probes in Appendix B of `policy-audit.2027-01-01T08-08.md`: the same record gives `RECEIPT_EXPIRED` directly and `Valid` true through reuse; no `reuse` row covers either case |
| Minor | `.claude/lib/ux-workflow/UxApprovalRecord.psm1` | `Resolve-UxApprovalRecordRejection`, lines 120 to 124 | F2. The `gate` and `workflow_slug` inside the manifest are never compared with the record, so a G4 record validates against a manifest that declares gate G1 of another workflow. | Decide in the spec whether the fields must match, and then return an existing code. A check is preferable before wave 1 consumes the contract. | The hash still binds the bytes, and the spec states no equality rule, so this is a contract gap and not a deviation. | Probe |
| Minor | `.claude/lib/ux-workflow/UxGateState.psm1` | `Get-UxGateState`, line 68 | F3. `PermittedScope` is read from G4 or G3 alone. A state with G1 `reopened` and G4 `approved` yields `production`, although invariant I1 forbids that state. `Read-UxGateState` checks statuses only, so it accepts the same state. | Derive the scope from an unbroken approved chain, or require the write-boundary hook (#1327) to validate the state first. Record the choice in the spec. | The spec defines the scope by G3 and G4, so the code conforms. The consumer is a write gate, where a partly updated state should give the narrower scope. | Probe of `Get-UxGateState`; reading of `Read-UxGateState` |
| Minor | `.claude/lib/ux-workflow/UxGateState.psm1` | `Get-UxCurrentApproval`, line 170 | F4. An approved gate whose record was not supplied is skipped without a signal, which also cuts the closure. With the G2 record omitted and an input of G1 changed, only G1 is reopened; G3 and G4 stay usable. | Treat an approved gate without a matching record as stale, or fall back to `gates.Gx.depends_on`. | The spec defines the closure over supplied records, so the result is correct for a complete caller. An incomplete caller receives an under-reported result. | Probe |
| Minor | `scripts/dev_tools/validate_ux_state.py` | `validate_ux_state_text`, line 442 | F5. Very deeply nested text raises `RecursionError`, which is not a `ValueError`, so no error list is returned. | Catch `RecursionError` and return the invalid-JSON error. | The function is specified to return a list of errors. Exposure is low, because the artifact is written locally. | Probe with 200,000 nested lists |
| Minor | `.claude/lib/ux-workflow/UxCommon.psm1` | `Test-UxRepositoryPath`, line 279 | F6. A path with `..` segments, such as `../../outside.md`, is accepted as repository-relative in manifests and profiles. A Penpot `export_path` is only required to be non-empty. | Reject `..` segments, or state that the caller's byte reader confines paths. | The library opens no file, so the effect depends on the reader supplied downstream. | Probe for the manifest; reading for the profile and Penpot fields |
| Info | `.claude/lib/ux-workflow/UxResumption.psm1` | line 111 | F7. `NextAction` repeats the state value even when `StaleGates` or `MissingPaths` is not empty. | Have the coordinator in the skills child act on `StaleGates` first. | The contract returns the evidence lists, so the information is available. | Probe |
| Info | `.dev/active/1326-ux-run-state-and-approval-manifest/spec.md` | S3 receipt object | F8. The receipt fields carry no manifest hash, so a valid record shows that the owner approved an option, not which bytes were presented. | Consider whether the capture child (#1327) should hold the manifest hash in the receipt. | This follows the accepted decision D11; it is noted for the next wave. | D11 and S3 compared |
| Warning | `extensions/drm-harness/jest.config.cjs` | whole file | 711 logical lines, above the 700-line advisory tier (710 at the base). | Move a further threshold group into a sibling file in later work. | File-size advisory; non-blocking. | Logical line count |
| Minor | `.claude/lib/ux-workflow/UxApprovalRecord.psm1` | `Get-UxReuseBindingDefect`, lines 66 to 83 | F10. A reused record is accepted when it belongs to another repository, when its receipt is unknown to the lookup, and when its own `reuses[]` entries are invalid. `approval_record_path` may also lie outside `.dev/ux/<workflow_slug>/approvals/`. | Decide each rule in the spec before the skills child relies on reuse. A repository comparison is the simplest addition. | The `reuses[]` schema has no repository field, and the spec does not require receipt lookup or recursion, so these are contract gaps and not deviations. | Probes for the first three; reading for the path |
| Info | `.claude/lib/ux-workflow/UxGateState.psm1` | `Get-UxCurrentApproval`, `Stale` property | F11. An evidence file that changed on disk but is not in `-ChangedPaths` does not make the approval stale in `Get-UxInvalidatedGates`, because only the manifest hash is recomputed. | The coordinator should call `Get-UxResumptionReport` or `Test-UxApprovalManifestCurrent` to detect changes. Document this in the function help. | This matches step 2 of the spec's invalidation semantics. | Probe; the resumption report detects the same change |

---

## Implementation Audit

### Python implementation audit

#### What changed well

- The validator is pure, reports errors in a fixed order, and imports the `blocked_reason` vocabulary.
- Runtime differences are handled explicitly: integers are parsed as floats, NaN is rejected, the whitespace set is named, and lone surrogates are escaped.

#### Typing and API notes

- All functions are annotated. `cast` is used only after an `isinstance` check. The public surface is `validate_ux_state_text`.

#### Error handling and logging

- Expected failures are returned as strings. F5 is the one exception found.

### TypeScript implementation audit

#### What changed well

- The port follows the Python order and text, and `Object.hasOwn` avoids inherited keys.

#### Type safety and maintainability

- Input is `unknown` and narrowed; there is no `any` and no suppression.

#### Error handling and logging

- The bare `catch` covers only `JSON.parse` and returns the specified single error.

### PowerShell implementation audit

#### What changed well

- Files, time, and receipts are reached only through mandatory script blocks. Refusals carry a reason code and a next action. `System.Text.Json` keeps timestamps as strings and keys case-sensitive.
- The F1 fix reuses `Get-UxApprovalRecordDefect` and `Test-UxApprovalManifestCurrent` and changes no exported name, parameter, or code.

#### API and safety notes

- Exported names and parameter sets match the spec and are pinned by tests. F2, F3, F4, F6, F9, and F10 are validation gaps.

#### Error handling and logging

- Programming errors throw with the input named; no catch-all handler is present.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1` — a row for each binding code and each adjacent-order pair. The ten new `reuse` rows assert the code and the message; the F9 cases are absent.
- `tests/scripts/claude-lib/ux-workflow/UxGateState*.Tests.ps1`, `UxResumption.Tests.ps1` — closure, readiness, and resumption scenarios.
- `tests/fixtures/ux_state/` — 51 shared parity cases, each labeled as a fixture.
- `evidence/regression-testing/` — 8 rows failed before the F1 fix and pass after it.

### Quality assessment prompts

- **Determinism:** fixed clocks and in-memory files.
- **Isolation:** table rows with one edit each.
- **Speed:** the 530-test Pester selection reports 12.2 s of test time.
- **Diagnostics:** exact codes and case identifiers.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Leak scan at `8d28ab1c5`, 0 failures; later edits hold synthetic values only |
| No unsafe subprocess or command construction | ✅ PASS | No process start or expression evaluation |
| Input validation at boundaries | ⚠️ PARTIAL | F2, F6, F9, F10 |
| Error handling remains explicit | ⚠️ PARTIAL | F5 |
| Configuration / path handling is safe | ⚠️ PARTIAL | F6; the reader resolves paths |
| Preimplementation gate change | ✅ PASS | One literal appended last in four copies; first element and docs list unchanged and tested |

---

## Research Log

No external research was required. The epic manifest and intake documents under `.dev/epics/ux-gated-workflow/` were searched for the UX-15 wording.

---

## Verdict

The change needs one contained revision (F9) before it merges into the integration branch. The remaining findings are recommendations for this branch or for the consuming children.
