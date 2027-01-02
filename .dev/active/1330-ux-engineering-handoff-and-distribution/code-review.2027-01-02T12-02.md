# Code Review: UX engineering handoff and distribution (Issue #1330)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1330-ux-engineering-handoff-and-distribution`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `338728e336d28c7570d86e341aa3d08595bc322a`)
**Head Branch:** `feature/ux-engineering-handoff-and-distribution-1330` at `67371384390923e2e61f7aaab957155250604786`
**Review Type:** Review after remediation cycle 1, over the whole branch diff

---

## Executive Summary

The writer applies eight ordered checks, calls each upstream contract through one adapter, and writes two deterministic files. The distribution changes are small and covered in both publishers. The hook change MS-7 closes the relative-name gap.

Findings F1 to F5 of the first review are corrected, and generated inputs found no further loss of content. No blocking defect was found. One Minor finding is new: an empty list or object inside a list ends the writer with an exception instead of a refusal line. It writes nothing in that case.

**PR readiness recommendation:** Go for the integration branch.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/lib/ux-workflow/UxHandoffDocument.psm1` (three copies) | `ConvertTo-UxHandoffBlock`, line 116 | N1. Origin: this branch, also before the remediation cycle. `$line[0]` is read from an empty array when a list holds an empty list or an empty object, and strict mode throws. `{"screen":"Editor","rows":[[]]}` passes check 7, because another member is filled, and then the run ends with `IndexOutOfRangeException`. Exit code 1, no `UX_HANDOFF_REFUSED` line, nothing written. | Read the first line only when the array has one, or refuse such a list in `Test-UxHandoffContent`. Add a case. | The skill states that exit 1 carries a refusal line. The input is unusual, the run fails closed, and no content is lost without notice. | Policy audit, Appendix B |
| Info | `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` | `Get-UxHandoffDocsRoot` | N2. Origin: this branch; F6 of the first review. An invalid `development_docs_root` ends the run with an exception. Nothing is written. | State it in the refusal section of the skill, together with N1. | The exit-code list of the skill does not name this case. | Reading; inventory row I05 |
| Info | `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` | `Get-UxHandoffUpstreamDefect` | N3. Origin: this branch. For G1 to G3 the writer checks the record, its scope, and its manifest, but not its receipt: a G3 record with `approved_at` after `receipt.expires_at` is accepted. | Consider a statement in `## Limits` of the user document that only the G4 receipt is looked up. | The specification requires the receipt conditions for G4 only, so no criterion fails. A reader of the document can expect the same check for each gate. | Writer probe |
| Info | `.claude/hooks/enforce-ux-agent-write-scope.ps1` | rule U3 | N4. Origin: the base (#1328); this branch does not change U3. File-tool paths are compared with letter case and without removal of trailing dots, so on Windows `Approvals/G1-1.json` or `approvals./G1-1.json` names a record that U3 does not match. | Handle it in a separate issue. | U4 now covers both forms for Bash texts. The remediation plan kept U3 out of scope and recorded the observation. | Reading |
| Info | `.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1` | `param` block | N5. Origin: this branch. `-SliceNumber` without a value and a repeated option exit with 1 and the message of PowerShell, because parameter binding fails before the script runs. | No change needed. | A missing argument and an unknown argument exit 2, as the criterion requires. | Command-line probe |
| Info | `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` | target path | N6. Origin: this branch; F7 of the first review. A run on a later date writes a second entry for the same slice. | No change; the skill documents it. | The specification limits the rerun rule to the same clock. | Reading |
| Info | `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` | whole file | N7. Origin: this branch; F8 of the first review. The file has 499 logical lines. | Consider a split before a later change adds lines. | 500 lines is the guidance tier. | Line count |

No covered file has 700 or more logical lines.

---

## Implementation Audit

### Findings of the first review

| Finding | State at the head | Check |
|---|---|---|
| F1, member named `Keys` | Corrected | 1200 generated inputs with members named `Keys`, `Values`, `Count`, `Item`, and `SyncRoot`: each key and text is in the entry |
| F2, section marker without a blank | Corrected | The patterns of both readers count six sections in each generated entry; the real section functions are tested in pytest |
| F3, inventory row A02 | Corrected | The named test exists and passed |
| F4, objects that state nothing | Corrected | Refusal and acceptance cases; the rule also applies to nested objects |
| F5, trailing dots | Corrected | Trailing dots are refused in each probed spelling; the remaining lost refusals are longer names |

### Handoff writer

- The checks stop at the first refusal and precede every write. The citations are written first, so an interrupted run is completed by the next run.
- Hashes are computed over bytes without normalization. Paths in output use `/`, and output uses LF.
- The backslash guard changes the text of a marker line inside a code fence. The module help and the plan state this.

### Agent write scope (MS-7)

- The decision of rule U4 at the merge base and at the head was compared over 11520 texts. The head refuses 3560 more. The lost refusals are longer names and therefore other files.
- A word `approvals` in an unrelated command of these two agents is refused. This is the documented consequence of the rule.

### Distribution (Q-B, Q-C, Q-D, CD-1, CD-2)

- The two `ux-evidence` pairs stand before the `ux-workflow` pairs in both publishers. All mirrored copies are byte-identical.
- Q-C selects the Codex profile folder only when the Claude library is absent and the Codex library exists.
- The pack-mode gap of the Python publisher (Q-B) was in the base and is documented as a limit.

### Windows

- Read for separators, line endings, modes, case, drive letters, and quoting. No defect of this branch was found. The Windows jobs of the integration pull request decide.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Fail-before evidence | Recorded for the hook, the Codex profile folder, and each correction of the cycle |
| Refusals | Each code, with zero writes, and each adjacent precedence pair |
| Golden entry | Compared as a whole and promoted through the existing function with fakes |
| Section guard | 13 input places for two reader patterns, and the two real section functions |
| Missing input | An empty list or object inside a list (N1) |
| Hygiene | No temporary file, sleep, process start, or network call |

The typed Python test code passes Pyright without a suppression. It compares the writer form with the real readers and also proves that a leading blank is not sufficient.

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Fixture approvals in a real run | Refused unless the test-only switch is set; the entry script has no argument for it |
| Receipt store | Read only; no receipt is consumed or written |
| Secrets and personal data | None in the diff; no absolute home path |
| Command execution | The writer starts no process |

---

## Research Log

- Read in full: the three writer files, the upstream record, manifest, and receipt libraries, the write-scope hook, both publisher diffs, the skill, the user documentation, and the changed tests.
- Ran: the generator check, the evidence-location validator, one pytest and one Jest selection, and the probes of Appendix B of the policy audit.
- Parsed: coverage and JUnit files of the final runs.
- Not run: any Pester selection, because a scoped run replaces the final coverage report; the Penpot tools; the live `/ux-approve` check; any Windows host.

---

## Verdict

**Ready.** Blocking findings: 0. Non-blocking findings: N1 (Minor) and N2 to N7 (Info).
