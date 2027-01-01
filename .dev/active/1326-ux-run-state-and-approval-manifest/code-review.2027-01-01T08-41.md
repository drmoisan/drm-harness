# Code Review: UX run state and approval manifest (#1326)

**Review Date:** 2027-01-01
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1326-ux-run-state-and-approval-manifest`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `c5d355656f32fceb72e2393beec6489a30059f7c`)
**Head Branch:** `feature/ux-run-state-and-approval-manifest-1326` at `1f2d631d2028487e7b6457df75a2cec689ecba2c`
**Review Type:** Re-audit of the full branch after two remediation cycles

---

## Executive Summary

The branch delivers the wave-0 contracts of epic #1325: the `ux-state` validator in two runtimes, and a PowerShell library for approval records, manifests, invalidation, readiness, resumption, gate state, and profiles. The code is cohesive and typed, and its only suppressions are four justified analyzer attributes. The corrections of F1 and F9 work as specified. No blocking finding was found.

**What changed:** 196 files. Production code consists of two Python modules, one TypeScript module, nine PowerShell modules, two profiles, their byte copies, and small registration edits.

**Top 3 risks:**
1. Invalidation can under-report when the caller supplies incomplete records or two records with one manifest hash (F4, F12).
2. Gate scope and readiness trust that the state was validated first (F3, F13).
3. A reused record is not checked against the repository, its receipt, its own reuse entries, or the current workflow (F10).

**PR readiness recommendation:** **Ready** for the merge into the integration branch, after the full Pester run at this head is confirmed. That run was in progress and is not relied on here.

---

## Findings Table

Identifiers are kept from the earlier reviews. F1 and F9 are closed. F12 to F14 are new.

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/lib/ux-workflow/UxGateState.psm1` | `Get-UxCurrentApproval`, lines 167 to 169 | F12. When two supplied records of a gate have the same manifest hash, the first one is used. This can occur when a gate is approved again with unchanged evidence, because a manifest holds no sequence. If only the newer record names a changed input tag and the older one is supplied first, the gate is not reopened. The help text permits any order and says that superseded records are ignored. | State a tie rule in the spec, such as the latest `approved_at` or the union of the tags, and apply it. Until then the coordinator should supply only the record named by `gates.Gx.approval_record_path`. | The spec identifies the current record by gate and hash only, so the code follows the stated rule, and a caller that supplies the current record gets the correct result. The effect needs unchanged evidence and different `depends_on` lists. It should be settled before the skills child uses the function. | Probe: empty result in one order, G3 in the other |
| Minor | `.claude/lib/ux-workflow/UxGateState.psm1` | `Test-UxGateReadiness`, lines 302 to 305 | F13. An open finding for the gate that has no `id`, or an empty one, does not stop readiness, because the test is made on the list of ids. | Test the number of matching findings, and name an unidentified finding in the next action. | S1 requires a non-empty `id`, so only an unvalidated state has this form. The function does not validate its input. | Probe: `Ready` true |
| Minor | `.claude/lib/ux-workflow/UxResumption.psm1` | line 84 | F14. Records and manifests are reread for approved gates only. For a gate already marked `stale` or `reopened`, missing and changed evidence is not listed. | Report the paths for every gate with an `approval_record_path`, or narrow the sentence in the spec. | The spec's Behavior section says "every referenced approval record"; the plan and the `stale-gate` row limit it to approved gates. Such a gate is not approved and is named in `StaleGates`, so no invalid approval is accepted. | Probe; plan task P2-T5 |
| Minor | `.claude/lib/ux-workflow/UxApprovalRecord.psm1` | `Resolve-UxApprovalRecordRejection`, lines 126 to 130 | F2. The `gate` and `workflow_slug` inside the manifest are never compared with the record, so a record validates against a manifest that declares another gate and workflow. | Decide in the spec whether the fields must match, and then return an existing code. | The hash still binds the bytes, and the spec states no equality rule. | Probe |
| Minor | `.claude/lib/ux-workflow/UxGateState.psm1` | `Get-UxGateState`, line 68 | F3. `PermittedScope` is read from G4 or G3 alone. A state with G1 `reopened` and G4 `approved` yields `production`, although invariant I1 forbids that state. `Read-UxGateState` accepts it. | Derive the scope from an unbroken approved chain, or require the write-boundary hook (#1327) to validate the state first. | The code conforms to the spec. The consumer is a write gate, where a partly updated state should give the narrower scope. | Probe |
| Minor | `.claude/lib/ux-workflow/UxGateState.psm1` | `Get-UxCurrentApproval`, line 170 | F4. An approved gate whose record was not supplied is skipped without a signal, which also cuts the closure. | Treat an approved gate without a matching record as stale, or fall back to `gates.Gx.depends_on`. | The closure is defined over supplied records, so the result is correct for a complete caller. | Probe |
| Minor | `scripts/dev_tools/validate_ux_state.py` | `validate_ux_state_text`, line 442 | F5. Very deeply nested text raises `RecursionError`, which is not a `ValueError`. | Catch `RecursionError` and return the invalid-JSON error. | Exposure is low, because the artifact is written locally. | Probe with 200,000 nested lists |
| Minor | `.claude/lib/ux-workflow/UxCommon.psm1` | `Test-UxRepositoryPath`, line 288 | F6. A path with `..` segments is accepted as repository-relative. A Penpot `export_path` is only required to be non-empty. | Reject `..` segments, or state that the caller's byte reader confines paths. | The library opens no file, so the effect depends on the reader supplied downstream. | Probe for the manifest; reading for the other fields |
| Info | `.claude/lib/ux-workflow/UxResumption.psm1` | line 111 | F7. `NextAction` repeats the state value even when `StaleGates` or `MissingPaths` is not empty. | Have the coordinator act on `StaleGates` first. | The evidence lists are returned. | Probe |
| Info | `.dev/active/1326-ux-run-state-and-approval-manifest/spec.md` | S3 receipt object | F8. The receipt fields carry no manifest hash, so a valid record shows that the owner approved an option, not which bytes were presented. | Consider in #1327 whether the receipt should hold the manifest hash. | This follows the accepted decision D11. | D11 and S3 compared |
| Minor | `.claude/lib/ux-workflow/UxApprovalRecord.psm1` | `Get-UxReuseBindingDefect`, lines 68 to 88 | F10. A reused record is accepted when it belongs to another repository, when its receipt is not known to the lookup, when its own `reuses[]` entries are invalid, and when it belongs to the same workflow. Its path may lie outside `.dev/ux/<workflow_slug>/approvals/`. | Decide each rule in the spec before the skills child relies on reuse. | The help documents that the receipt is not looked up. The spec requires none of these checks; it describes the entry as naming another workflow's record. The workflow's own gate still needs its own receipt. | Probes for repository, nested entry, and same workflow; reading for the others |
| Info | `.claude/lib/ux-workflow/UxGateState.psm1` | `Get-UxCurrentApproval`, `Stale` property | F11. An evidence file that changed on disk but is not in `-ChangedPaths` does not make the approval stale in `Get-UxInvalidatedGates`. | Use `Get-UxResumptionReport` or `Test-UxApprovalManifestCurrent` to detect changes. Document this in the help. | This matches step 2 of the invalidation semantics. | Reading |
| Warning | `extensions/drm-harness/jest.config.cjs` | whole file | 711 logical lines, above the 700-line advisory tier (710 at the base). | Move a further threshold group into a sibling file in later work. | File-size advisory; non-blocking. | Logical line count |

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
- The F9 correction adds two comparisons after the existing ones, does not read the clock, and changes no exported name, parameter, or code.

#### API and safety notes

- Exported names and parameter sets match the spec and are pinned by tests. The open findings are contract gaps or unvalidated-input cases.

#### Error handling and logging

- Programming errors throw with the input named; no catch-all handler is present.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/ux-workflow/UxApprovalRecord.Binding.Tests.ps1` — a row for each binding code, each adjacent-order pair, and each reuse defect of F1 and F9, with valid boundary cases.
- `tests/scripts/claude-lib/ux-workflow/UxResumption.Tests.ps1` and `UxWorkflow.Fixtures.ps1` — resumption scenarios and labeled factories.
- `tests/fixtures/ux_state/` — 51 shared parity cases, each labeled as a fixture.
- `evidence/regression-testing/` — 9 rows failed before the F9 correction and pass after it.

### Quality assessment prompts

- **Determinism:** fixed clocks and in-memory files. A variable-name collision in two new rows was found by the executor and corrected.
- **Isolation:** table rows with one edit each.
- **Speed:** the 543-test Pester selection reports 14.1 s of test time.
- **Diagnostics:** exact codes and case identifiers.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | ✅ PASS | Leak scan of the F9 gate, 0 failures |
| No unsafe subprocess or command construction | ✅ PASS | No process start or expression evaluation |
| Input validation at boundaries | ✅ PASS | Record, manifest, profile, and state shapes are checked; F2, F6, F10, and F13 are non-blocking |
| Error handling remains explicit | ✅ PASS | F5 is the one exception, non-blocking |
| Configuration / path handling is safe | ✅ PASS | The library opens no file; the profile id is kebab-case, so it cannot leave the profile root |
| Preimplementation gate change | ✅ PASS | One literal appended last in four copies; first element and docs list unchanged |

---

## Research Log

No external research was required.

---

## Verdict

PASS. No change is required before the merge into the integration branch. F3, F10, and F12 should be settled before the children that depend on them are implemented.
