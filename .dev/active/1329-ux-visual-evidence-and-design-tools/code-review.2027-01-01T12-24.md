# Code Review: UX visual evidence and design tools (Issue #1329)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1329-ux-visual-evidence-and-design-tools`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-visual-evidence-and-design-tools-1329`
**Review Type:** Initial review

---

## Executive Summary

The branch adds the PowerShell library `.claude/lib/ux-evidence/` with HTML-to-PNG evidence capture, a Penpot adapter with an operation journal, a live-check runbook, and preview templates. The reviewer read all six production files, the templates, the runbook, and the tests, read the gate evidence, and ran the adapter in a scratch directory with synthetic observations.

**What changed:**
Six production PowerShell files, five template and guidance files, one runbook, their bundle copies and `core.json` entries, one tier entry, 21 fixtures, and 15 test files. No existing production code changed.

The capture part meets its specification, and no defect was found in it. The Penpot adapter checks observed identifiers only in `verify-scope`. Later steps do not compare the identifiers that their observation carries with the journaled target. Two paths can therefore release a duplicate write.

**Top 3 risks:**
1. A second copy of a shape in the owner's Penpot file after an interrupted write (F1, F3).
2. A journal, and a `verified` live status, that rests on observations of another board (F2).
3. Penpot behavior is known from synthetic fixtures only; assumptions I1 to I3 are open until the owner's live check.

**PR readiness recommendation:** **Needs Revision** - three contained defects in the Penpot adapter need a fix before the merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | F1: `Resolve-UxPenpotResume`, evaluation of `ProbeObservation` | A successful probe whose `file_id`, `page_id`, or `board_id` differs from the target of the open write is evaluated as if it were a probe of that target. Its empty `marker_op_ids` list (or `read_back`) releases `dispatch`. | Compare the observation with `$open.target` through the existing `Test-UxPenpotScope`, and return `PENPOT_SCOPE_MISMATCH` without a record on a difference. | The marker is absent from another board even when the write succeeded, so the re-dispatch creates a duplicate. A resume from a new session is the case in which another file is likely to be open. | Reviewer run: open write on `f1/p1/b1`, probe of `f1/p1/b2` and of `f2/p1/b9`; both returned `next_action: dispatch`, exit 0. |
| Blocker | `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | F2: actions `record` and `export` | A `confirmed` record and an `export_verified` record are appended with the target of the command line while the observation names another file or board. | Refuse the observation with `PENPOT_SCOPE_MISMATCH`, append nothing, and return no entry. | A wrong observation closes the write and releases its lock. `live-status` reads these records, so `verified` can rest on evidence about another board. | Reviewer run: `record -State confirmed` with an observation of `f2/b9` and `export` with one of `b2`, target `f1/p1/b1`; both `recorded: true`, exit 0. |
| Blocker | `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | F3: action `record`, state `failed` | A `failed` record is accepted with an observation classified as `PENPOT_DISCONNECTED`. It closes the write, and `next` then gives `dispatch` without a probe. | Refuse that combination with the code of the classification, append nothing, and leave the write open for `resume`. Keep `-OwnerDecision` as the way to record a decided failure. | A disconnect after the dispatch does not show that the write failed. User-story scenario 3 requires a probe in this case. | Reviewer run: `dispatched`, then `record -State failed` with a suspended-tab observation (`recorded: true`), then `next`: `dispatch`. |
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

- Documented codes are returned or thrown with a message. Unknown errors keep their text. F1 to F3 are gaps in what an accepted observation proves, not in error propagation.

---

## Test Quality Audit

The tests assert exact codes, states, and paths. No test combines a resume, `record`, or `export` step with a successful observation of another target, and no test records `failed` from a disconnect. F1 to F3 are in these gaps.

### Reviewed test and QA artifacts

- `tests/scripts/claude-lib/ux-evidence/*.Tests.ps1`: 13 suites; Requirement Test Inventory rows checked in the policy audit
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/pester.2027-01-01T12-12.md`: 37129 passed, 0 failed
- `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/qa-gates/coverage-comparison.2027-01-01T12-12.md`: figures equal those in the coverage XML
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
| Input validation at boundaries | PARTIAL | Paths, slugs, and viewports are checked; observed identifiers are not checked after `verify-scope` (F1, F2) |
| Error handling remains explicit | PARTIAL | F3 accepts an undecided outcome as a failure; N2 |
| Configuration / path handling is safe | PASS | Repository-relative paths without parent segments; no MCP configuration file is read |

---

## Research Log

No external research was required.

---

## Verdict

The capture tool, templates, runbook, mirrors, and manifests are ready. The Penpot adapter needs three contained corrections, because it can release a duplicate write after an interruption and can record evidence about another board. The fixes reuse existing functions and codes. The branch is ready for the merge after these corrections and a re-review.
