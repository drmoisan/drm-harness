# Code Review: UX visual evidence and design tools (Issue #1329)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1329-ux-visual-evidence-and-design-tools`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-visual-evidence-and-design-tools-1329`
**Review Type:** Reaudit of remediation cycle 1, full branch diff

---

## Executive Summary

The branch adds the PowerShell library `.claude/lib/ux-evidence/` with HTML-to-PNG evidence capture, a Penpot adapter with an operation journal, a live-check runbook, and preview templates. The reviewer read all six production files, the templates, the runbook, and the tests, read the gate evidence, and ran the adapter in a scratch directory with synthetic observations.

**What changed:**
Six production PowerShell files, five template and guidance files, one runbook, their bundle copies and `core.json` entries, one tier entry, 21 fixtures, and 15 test files. No existing production code changed. Since the prior review, three commits changed the adapter entry, the journal, the runbook, and their tests.

The capture part meets its specification, and no defect was found in it. F1, F2, and F3 are fixed: the recorded reproductions now give `PENPOT_SCOPE_MISMATCH` or `PENPOT_DISCONNECTED`, append nothing, and keep the write open. The executor reported two further observations. The first is a defect of the same guard (F4). The second has two parts: the observation without a tool call is a defect (F5), and the successful observation of the correct target is acceptable with guidance (N7).

**Top 3 risks:**
1. A second copy of a shape in the owner's Penpot file after an interrupted write (F4, F5).
2. A verified scope, an export record, and a live status that rest on an observation without a board (F4).
3. Penpot behavior is known from synthetic fixtures only; assumptions I1 to I3 are open until the owner's live check.

**PR readiness recommendation:** **Needs Revision** - two contained defects in the Penpot adapter need a fix before the merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `.claude/lib/ux-evidence/UxPenpotObservation.psm1` | F4: `Test-UxPenpotScope`, comparison of the three identifiers | An observation with `"board_id": []` (also `[null]`, and also for `file_id` and `page_id`) passes as equal to any target. PowerShell applies `-cne` to a list as a filter, and the empty result counts as no difference. All four users of the function accept it: `verify-scope`, `record -State confirmed`, `export`, and `resume`. | Treat an observed identifier that is not a non-empty text (`Test-UxNonEmptyString`) as different. | The specification says that an absent identifier gives `PENPOT_SCOPE_MISMATCH`. With an empty `marker_op_ids` list, `resume` releases a re-dispatch although no board was identified, which is the effect of F1. The runbook tells the agent to write an empty list when it finds no marker, so the same form for a missing board is a plausible input. | Reviewer runs, target `f1/p1/b1`: `verify-scope` with all three identifiers `[]`, and `record -State confirmed` and `export` with `"board_id": []`, gave `recorded: true`; `resume` gave `next_action: dispatch`; each exit 0. |
| Blocker | `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | F5: `Get-UxObservationRefusal` with `-AllowFailure` | `record -State failed` accepts an observation classified as `PENPOT_NOT_CONFIGURED`, including an empty object. The record closes the write, and `next` then gives `dispatch` without a probe. | Refuse this code in the same way as `PENPOT_DISCONNECTED`. | The observation shows no tool call and no session, so it says nothing about the dispatched write. A server that disconnects after the dispatch can appear to the agent as absent `penpot` tools. This is the case of F3 and of user-story scenario 3 under another code. No valid failed write has this form. | Reviewer runs: `dispatched`, then `record -State failed` with `"tool": null` and with an empty object (`recorded: true`), then `next`: `dispatch`, exit 0. |
| Minor | `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | N7: `record -State failed` with a successful observation of the correct target | The record is accepted, and `next` then gives `dispatch`. | State in the runbook that this form is for a read that shows the missing shape, and that the response of the write itself is not a basis for `failed`. | A successful read is the only observation that can show that a write was not applied, so a refusal would remove a valid use. The adapter cannot tell a read from a write. | Reviewer run: `recorded: true`, then `dispatch`. |
| Minor | `.claude/lib/ux-evidence/penpot-live-check-runbook.md` | N8: `record -State failed` after an unrecognized error | `PENPOT_UNKNOWN_ERROR` is accepted as a failure, as the prior inputs require. An error such as a time limit, with a known session, leaves the outcome open. | Tell the agent to use `resume` when the error does not show that the write was refused. | The tool text is not classified further, so only guidance can separate the cases. | Reviewer run: `recorded: true`, then `dispatch`. |
| Minor | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | N1: `Get-UxPenpotRecordRefusal` | A `dispatched` record is accepted without any `scope_verified` record, and a resumed re-dispatch does not test the latest scope. | Consider the scope rule also for `dispatched` records. | `next` releases a write only after a matching scope, as specified, but an agent that skips `next` is not stopped. | Reviewer run: `record -State dispatched` on an empty journal returned `recorded: true`. |
| Minor | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | N2: `Read-UxPenpotJournalLine` | A read while another process holds the file for an append throws an I/O error without a failure code. | Map the sharing error to `PENPOT_WRITE_LOCKED`, or retry the action. | The append path reports this case as locked; the read path does not. The write stays safe. | Code inspection; not reproduced. |
| Info | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | N3: `Add-UxPenpotJournalLine` | The body (12 lines) has only a source-text test. | Exercise it in an integration lane when one exists for this folder. | Unit tests may not create files. | Coverage XML; reviewer and executor runs appended real lines. |
| Info | `.claude/lib/ux-evidence/UxEvidenceCapture.psm1` | N4: `Invoke-UxEvidenceCaptureRun`, result | `NoSandboxUsed` is true after opt-in even when no source was usable and Chrome was not started. | Report it only after a Chrome start, or document it as the setting. | The specification says the run records that the option was used. | Code inspection. |
| Info | `quality-tiers.yml` | N5: `.claude/lib/ux-evidence` rationale | The rationale names the capture part only, not the Penpot adapter. | Extend the text when the file is next changed. | The T3 classification itself is correct. | Branch diff. |
| Info | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | N6: journal path | The lock covers one workflow slug in one checkout. Two slugs or checkouts that write to one Penpot file do not see each other. | Use one workflow for each Penpot file. | The specification defines this scope. | `spec.md`, lock lifetime; self-review evidence. |

No file is at or above 700 lines (largest: 484), so no file-size Warning applies.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- Process start, byte reads, and directory changes each have one seam.
- An existing PNG is refused and never overwritten, and a capture counts only with a complete PNG of the expected size.
- The append reopens the journal without sharing and compares the line count, so the lock check and the append are one step.
- Removal of the Chrome profile directory needs both the created path and the generated name form.

#### API and safety notes

- Functions use `CmdletBinding`, typed parameters, and approved verbs; functions that change files or directories declare `SupportsShouldProcess`, except `Add-UxPenpotJournalLine`, whose caller declares it.
- Four analyzer suppressions, each with a justification.

#### Error handling and logging

- Documented codes are returned or thrown with a message. Unknown errors keep their text. F4 and F5 are gaps in what an accepted observation proves, not in error propagation.

---

## Test Quality Audit

The tests assert exact codes, states, and paths. The remediation tests cover another file, page, and board, a null identifier, the read-back fallback, both disconnect reasons, and the correct probe afterwards. No test uses an identifier that is not text, and no test records `failed` from an observation without a tool call. F4 and F5 are in these gaps.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/ux-evidence/*.Tests.ps1`: 13 suites; Requirement Test Inventory rows checked in the policy audit
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/pester.2027-01-01T12-12.md`: 37129 passed, 0 failed
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md`: figures equal those in the coverage XML
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/remediation-gate.F1-F3.2027-01-01T13-07.md`: 588 passed, 0 failed; fail-before evidence exists for each fix
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/other/chrome-smoke.2027-01-01T11-51.md`: real capture on Linux; Windows and macOS not exercised with a browser

### Quality assessment

- **Determinism:** injected clock, paths, environment, and process
- **Isolation:** one behavior per case, state rebuilt in `BeforeEach`
- **Speed:** no browser start and no wait
- **Diagnostics:** case names state input and expected code

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff inspection; leak scan 0 failures |
| No unsafe subprocess or command construction | PASS | Argument list without a shell; `--no-sandbox` only on opt-in |
| Input validation at boundaries | PARTIAL | Paths, slugs, and viewports are checked; the type of an observed identifier is not checked (F4) |
| Error handling remains explicit | PARTIAL | F5 accepts an undecided outcome as a failure; N2 |
| Configuration / path handling is safe | PASS | Repository-relative paths without parent segments; no MCP configuration file is read |

---

## Research Log

No external research was required.

---

## Verdict

The capture tool, templates, mirrors, and manifests are ready, and F1 to F3 are closed. The Penpot adapter needs two contained corrections, because an observation without a board or without a tool call can still release a duplicate write. Both fixes use existing functions and codes. The branch is ready for the merge after these corrections and a re-review.
