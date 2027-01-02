# Code Review: UX engineering handoff and distribution (Issue #1330)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1330-ux-engineering-handoff-and-distribution`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `338728e336d28c7570d86e341aa3d08595bc322a`)
**Head Branch:** `feature/ux-engineering-handoff-and-distribution-1330` at `cffa7b9b7cca2f13d7844668a1c75d5bbee15bb2`
**Review Type:** Initial review

---

## Executive Summary

The writer applies eight ordered checks, calls the upstream contracts through one adapter each, and writes two deterministic files. The distribution changes are small and covered in both publishers. The hook correction MS-7 closes the relative-name gap.

Two blocking defects are in the renderer `UxHandoffDocument.psm1`. Both lose required content while the writer reports success: one for an object member named `Keys`, one for a `##` line that is not followed by a blank. A third blocking finding is a test name in the plan inventory that does not exist.

**PR readiness recommendation:** No-Go until F1 to F3 are corrected.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/lib/ux-workflow/UxHandoffDocument.psm1` (three copies) | `ConvertTo-UxHandoffBlock`, line 105 | F1. `$Value.Keys` reads the JSON member `Keys` when the object has one. The object `{"Screen":"Editor","Keys":"Ctrl+S saves"}` is rendered as `- Ctrl+S saves: none`; the screen and the member name are lost, and the writer exits 0. | Read `$Value.PSBase.Keys`, as line 36 of the same file does for `Count`. Add a render case. | The mapping and the component list accept objects with free member names, and a shortcut column named `Keys` is plausible. The entry must hold the approved mapping. | Policy audit, Appendix B |
| Blocking | `.claude/lib/ux-workflow/UxHandoffDocument.psm1` (three copies) | `ConvertTo-UxHandoffBlock`, line 100 | F2. The guard changes `^## ` only. The promotion reader ends a section at `^##\s+`, which also matches `##` with a tab and `##` alone on a line. Such a line in the mapping removes the subsections for components, platform boundaries, first slice, and exclusions from the issue body, and the writer exits 0. | Match `^##(?=\s\|$)` and keep the inserted blank. Add a case for the tab and for the bare line, with the promotion reader in the pytest file if practical. | The guard exists so that the promotion copies each section whole. | Policy audit, Appendix B |
| Blocking | `.dev/active/1330-ux-engineering-handoff-and-distribution/plan.2026-12-30T20-19.md` | `## Spec Rule Test Inventory`, row A02 | F3. The row names `test files launch no process and create no temporary file`, which does not exist. `UxAcceptance.Traceability.Tests.ps1` line 110 asserts the requirement under another name. | Write the existing test name into the row. | The review contract requires each named test to exist. Behavior is not affected. | Policy audit, Appendix A |
| Minor | `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | `Test-UxHandoffContent`, line 36 | F4. An object passes when it has any member, also when every value is blank. `[{"screen":"","states":[]}]` is accepted as the mapping, and `{"b":""}` as evidence. | Check the values of an object as the function checks the items of a list, or state the limit in the skill. | The check exists to refuse a missing element. | Writer probe |
| Minor | `.claude/hooks/enforce-ux-agent-write-scope.ps1` | line 62 | F5. A name with a trailing dot is no longer matched: `artifacts/orchestration/ux-state.json.` was refused at the merge base and is admitted at the head. Windows removes a trailing dot, so the text names the run state there. | Let a dot end the name when no word character follows it. Add a row. | The direction is a lost refusal, limited to Windows and to an unusual spelling. Longer names such as `ux-state.json.tmp` are other files. | Base-against-head probe |
| Info | `.claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1` | docs-root resolution | F6. An invalid `development_docs_root` ends the run with an exception and not with a `UX_HANDOFF_REFUSED` line. Nothing is written. | State it in the refusal table of the skill. | The exit-code table of the skill does not name this case. | Writer probe; inventory row I05 |
| Info | `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` | target path | F7. A run on a later date writes a second entry for the same slice. | No change; the skill documents the capture date. | The specification limits the rerun rule to the same clock. | Writer probe |
| Info | `.claude/lib/ux-workflow/UxImplementationHandoff.psm1` | whole file | F8. The file has 499 logical lines. | Consider a split before a later change adds lines. | 500 lines is the guidance tier. | Line count |

No covered file has 700 or more logical lines.

---

## Implementation Audit

### Handoff writer

- The checks stop at the first refusal and precede every write. The citations are written first, so an interrupted run is completed by the next run.
- Hashes are computed over bytes without normalization. Paths in output use `/`, and output uses LF.
- A target path that is a folder is refused with `TARGET_EXISTS_DIFFERENT`.

### Agent write scope (MS-7)

- The names are matched after quotes and line continuations are removed. 40000 generated texts gave 2535 additional refusals. The printed sample of lost refusals held only longer names; the trailing dot of F5 was found by hand.
- A word `approvals` in an unrelated command of these two agents is refused, for example `grep approvals docs/x.md`. This is the documented consequence of the rule.

### Distribution

- The two `ux-evidence` pairs stand before the `ux-workflow` pairs in both publishers. All mirrored copies are byte-identical.
- Q-C selects the Codex profile folder only when the Claude library is absent and the Codex library exists.

### Windows

- Read for separators, line endings, modes, case, drive letters, and quoting. No defect was found apart from F5. The Windows jobs of the integration pull request decide.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Fail-before evidence | Recorded for the hook change and the Codex profile change |
| Refusals | Each code, with zero writes, and each adjacent precedence pair |
| Golden entry | Compared as a whole and promoted through the existing function with fakes |
| Missing inputs | Member named `Keys` (F1), `##` without a blank (F2), objects with blank members (F4) |
| Hygiene | No temporary file, sleep, process start, or network call |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Fixture approvals in a real run | Refused unless the test-only switch is set; the entry script has no argument for it |
| Receipt store | Read only; no receipt is consumed or written |
| Secrets and personal data | None in the diff |
| Command execution | The writer starts no process |

---

## Research Log

- Read in full: the three writer files, the hook and capture diffs, both publisher diffs, the skill and its references, the user documentation, and the new tests.
- Ran: the generator check, the evidence-location validator, one pytest and one Jest selection, and the probes of Appendix B of the policy audit.
- Parsed: coverage and JUnit files of the final runs.
- Not run: any Pester selection, because a scoped run deletes the final coverage reports; the Penpot tools; the live `/ux-approve` check.

---

## Verdict

**Not ready.** Blocking findings: 3 (F1, F2, F3). Non-blocking findings: F4 to F8.
