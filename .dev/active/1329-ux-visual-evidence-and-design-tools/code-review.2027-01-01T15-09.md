# Code Review: UX visual evidence and design tools (Issue #1329)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1329-ux-visual-evidence-and-design-tools`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-visual-evidence-and-design-tools-1329`
**Review Type:** Reaudit of remediation cycle 2, full branch diff

---

## Executive Summary

The branch adds the PowerShell library `.claude/lib/ux-evidence/` with HTML-to-PNG evidence capture, a Penpot adapter with an operation journal, a live-check runbook, and preview templates. The reviewer read all six production files, the runbook, and the test changes of this cycle, read the gate evidence, and ran the adapter in a scratch directory with synthetic observations.

**What changed:**
Six production PowerShell files, five template and guidance files, one runbook, their bundle copies and `core.json` entries, one tier entry, 21 fixtures, and 15 test files. No existing production code changed. Since the prior review, four commits changed the adapter entry, the journal, the observation module, the runbook, and their tests.

The capture part meets its specification, and no defect was found in it. F4 and F5 are fixed. In the reviewer runs, empty-list identifiers gave `PENPOT_SCOPE_MISMATCH` for `verify-scope`, `record -State confirmed`, and `resume`, and `failed` with a null tool or an empty object gave `PENPOT_NOT_CONFIGURED`. Nothing was appended, and the write stayed open. The same change also refuses malformed marker lists, error texts, sources, and tagging values, and observations without an outcome. The runbook guidance resolves N7 and N8.

The two executor observations were assessed. The `auth_required` observation is a real inconsistency without a plausible input (N9, Minor). The null message is a diagnostic limit (N10, Info). Neither blocks.

**Top 3 risks:**
1. The adapter relies on the facts that the agent writes into an observation. It refuses malformed forms, but it cannot detect a wrong statement.
2. Only runbook guidance separates an undecided error after a dispatch from a refused write.
3. Penpot behavior is known from synthetic fixtures only; assumptions I1 to I3 are open until the owner's live check.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/lib/ux-evidence/UxPenpotObservation.psm1` | N9: `ConvertTo-UxPenpotClassification`, `returned_kind` | An observation with `ok: true`, a session, the whole target, and `returned_kind: auth_required` is a success for `verify-scope`, `record`, and `export`, while `capability` reports `configured_unauthenticated`. | When the file is next changed, classify `auth_required` with `ok: true` as `PENPOT_UNKNOWN_ERROR`, and add one case. | The fields contradict each other. It does not block: a sign-in response has no session and no identifiers, the runbook sets `ok` to `false` for an error, and the labeled fixture of this response is refused. The input needs several wrong statements by the agent, while F4 and F5 each needed one plausible form. `resume` also needs a valid marker list. | Reviewer runs: `verify-scope` and `record -State failed` gave `recorded: true` for this form. With the values of the fixture `configured-unauthenticated`, `record -State failed` gave `PENPOT_DISCONNECTED`, then `next` gave `probe`. |
| Info | `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | N10: `Get-UxObservationRefusal`, message | A refusal of `failed` for an observation without an outcome has the code `PENPOT_UNKNOWN_ERROR` and a null message. Other refusals without an error text have the same form. | Add a short message that names the missing fact when the file is next changed. | The code, the exit code, and `recorded: false` are correct, and the specification requires no message text. The effect is a slower diagnosis. | Reviewer run with `"ok": null`: code set, message null, exit 1, then `probe`. |
| Minor | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | N1: `Get-UxPenpotRecordRefusal` | A `dispatched` record is accepted without any `scope_verified` record, and a resumed re-dispatch does not test the latest scope. | Consider the scope rule also for `dispatched` records. | `next` releases a write only after a matching scope, as specified, but an agent that skips `next` is not stopped. | Reviewer run: `record -State dispatched` on an empty journal returned `recorded: true`. |
| Minor | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | N2: `Read-UxPenpotJournalLine` | A read while another process holds the file for an append throws an I/O error without a failure code. | Map the sharing error to `PENPOT_WRITE_LOCKED`, or retry the action. | The append path reports this case as locked; the read path does not. The write stays safe. | Code inspection; not reproduced. |
| Info | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | N3: `Add-UxPenpotJournalLine` | The body (12 lines) has only a source-text test. | Exercise it in an integration lane when one exists for this folder. | Unit tests may not create files. | Coverage XML; reviewer and executor runs appended real lines. |
| Info | `.claude/lib/ux-evidence/UxEvidenceCapture.psm1` | N4: `Invoke-UxEvidenceCaptureRun`, result | `NoSandboxUsed` is true after opt-in even when no source was usable and Chrome was not started. | Report it only after a Chrome start, or document it as the setting. | The specification says the run records that the option was used. | Code inspection. |
| Info | `quality-tiers.yml` | N5: `.claude/lib/ux-evidence` rationale | The rationale names the capture part only, not the Penpot adapter. | Extend the text when the file is next changed. | The T3 classification itself is correct. | Branch diff. |
| Info | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | N6: journal path | The lock covers one workflow slug in one checkout. Two slugs or checkouts that write to one Penpot file do not see each other. | Use one workflow for each Penpot file. | The specification defines this scope. | `spec.md`, lock lifetime; self-review evidence. |

No file is at or above 700 lines (largest: 511), so no file-size Warning applies.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- Process start, byte reads, and directory changes each have one seam.
- An existing PNG is refused and never overwritten, and a capture counts only with a complete PNG of the expected size.
- The append reopens the journal without sharing and compares the line count, so the lock check and the append are one step.
- The target comparison is one function for `verify-scope`, `confirmed`, `failed` with a success, `export`, and `resume`, so the F4 fix applies to all of them.

#### API and safety notes

- Functions use `CmdletBinding`, typed parameters, and approved verbs; functions that change files or directories declare `SupportsShouldProcess`, except `Add-UxPenpotJournalLine`, whose caller declares it.
- Each analyzer suppression has a justification. This cycle adds no suppression, parameter, or failure code.

#### Error handling and logging

- Documented codes are returned or thrown with a message. Unknown errors keep their text, and an error that is not text is kept as JSON. A refusal without an error text has a code and a null message (N10).

---

## Test Quality Audit

The tests assert exact codes, states, and paths. The tests of cycle 2 cover identifiers that are lists or other types, observations without a tool call or without an outcome, malformed marker lists, and each pair of a classification and a journal action. After each refusal of a write they assert that the write stays open. Fail-before evidence exists for F4, for F5, and for 31 further cases. No assertion was removed.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/ux-evidence/*.Tests.ps1`: 13 suites; Requirement Test Inventory rows checked in the policy audit
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/pester.2027-01-01T12-12.md`: 37129 passed, 0 failed
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md`: repository coverage without a drop
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/remediation-gate.F4-F5.2027-01-01T15-05.md`: 687 passed, 0 failed; the per-file figures equal those in the coverage XML
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/other/observation-class-check.2027-01-01T14-14.md`: compared with the code; the reviewer runs gave the stated results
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
| Input validation at boundaries | PASS | Paths, slugs, viewports, and the types of the observation fields that can lead to a record or a dispatch are checked |
| Error handling remains explicit | PASS | Each refusal of an observation gives a code; N2 and N10 do not block |
| Configuration / path handling is safe | PASS | Repository-relative paths without parent segments; no MCP configuration file is read |

---

## Research Log

No external research was required.

---

## Verdict

The branch is ready for the merge into the integration branch. F1 to F5 are closed, and no blocking finding remains. N1 to N6, N9, and N10 need no change before the merge. The repeated full suites on this head must pass first, because their result was not available to this review.
