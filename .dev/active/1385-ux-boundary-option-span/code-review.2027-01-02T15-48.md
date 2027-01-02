# Code Review: UX boundary option span (Issue #1385)

---

**Review Date:** 2027-01-02 (UTC)
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1385-ux-boundary-option-span`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `3b19e131cdf37286d28b017483b6023838aff5cf`)
**Head Branch:** `bug/ux-boundary-option-span-1385` at `407c81284600eb4a54760160598e4a6413caf0e2`
**Review Type:** First review, over the whole branch diff

---

## Executive Summary

Review-Verdict: PASS

F7 and F8 of #1381 are corrected on both runtimes. In 4000 texts of an independent generator, the head loses no refusal and no receipt-store path against the reader before #1381 or against the merge base, while the merge base loses refusals in 517 texts. The split moves text without a change. The correction of rule U3 and of the handoff writer do what AC-5 and AC-6 state.

No blocking finding was found. Two Minor findings answer the points that the executor reported. The other findings are limits that existed before this item.

**PR readiness recommendation:** Go, for the merge into the integration branch.

SPAN(x) is the word of the specification with the body x, and STORE is a path under the approval receipt store.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` (four copies) | `Get-UxWriteBoundaryCommandTarget`, target directory of `cp` and `mv` | R1, executor point 1. `cp -SPANt DIR a b` is refused by the merge base and admitted by the head when a run is active only in the sibling worktree and `b` lies there. Remediability: autonomous. Finding-Scope: contained. | No change needed for this item. When the reader is next changed, keep both candidates as targets: the folder after `t` and the last operand. | Accepted. For a span with letters without a value, such as `r`, the folder after `t` is the destination, and the head is the more exact reader: it now refuses the same form with `DIR` in the sibling worktree, which the merge base admits. Only for a span that holds the letter `S` is `b` the destination, and then the head misses it. The reader before #1381 admits both, so AC-3 is not touched. With a run in the session root, and for STORE, both are refused. | Reproduced by the reviewer on both forms; the STORE form is refused in every state; `reader-comparison.2027-01-02T15-16.md` |
| Minor | `.dev/active/1385-ux-boundary-option-span/evidence/other/reader-comparison.2027-01-02T13-36.md` | whole record | R2, executor point 2. The test-execution hook refused the first run of the generator because of a sentence in a synthetic pull-request body. The executor changed the sentence and ran the script. No evidence file records the refusal or the change. Remediability: autonomous. Finding-Scope: contained. | Add a short note with the refusal and the changed sentence to the evidence of this item. In a later case, report the refusal before a changed text is run. | The comparison stays valid, for the reasons in `### Validity of the comparison` below. The action itself is a respelling after a refusal, which the plan excludes ("A refused action is not performed another way"). It started no suite, and the refusal concerned text and not an action, so no protected effect occurred. | Report of the executor; a search of the evidence folder finds no statement |
| Minor | `.claude/hooks/ux-write-boundary-command-structure.ps1` (four copies) | help text of rule M, "Not counted" | R3. A span that holds the whole option word with its dash, `sed SPAN(-i) s/a/b/ PATH` or `sed -e s/a/b/ PATH SPAN(-i)`, gives no record. The text "an operand of sed without an in-place option" covers it only indirectly. Remediability: autonomous. Finding-Scope: contained. | Name this limit in the help with the next change of the file. | The reader before #1381 admits it as well, and the word is not recognizable as an option. A refusal would also refuse `sed SPAN FILE`, which AC-4 protects. `cp` and `mv` are refused in this form. | Probe in the policy audit, Appendix B |
| Minor | `.claude/hooks/ux-write-boundary-command-structure.ps1` and `ux-write-boundary-command.ps1` (four copies) | blind read of `sed` | R4, F5 of #1381, unchanged. In a text outside the plain forms, for example beside `${X:-1}` or with the word `\sed`, `sed -SPAN(i) s/a/b/ STORE` gives no record in any state. Remediability: autonomous. Finding-Scope: design. | Keep it as the follow-up that #1381 recorded. | The specification excludes F5. All three readers give the same result. | Spelling comparison in the policy audit, Appendix B |
| Info | `.claude/hooks/enforce-ux-agent-write-scope.ps1` (two copies) | `$script:UxAgentWriteScopeProtectedPath` | R5. U3 does not accept a trailing blank after a fixed segment (`approvals /G1-1.json`), which Windows can also drop. Rule U4 matches the name before a blank. Remediability: autonomous. Finding-Scope: contained. | No change needed. Consider it when the path comparison is next changed. | AC-5 names letter case and trailing dots only, and both are met. | Reading |
| Info | `.claude/hooks/enforce-ux-write-boundary.ps1`, `.codex/hooks/enforce-ux-write-boundary.ps1`, and bundle copies | help text; `ux-write-boundary-command.ps1` line 63 | R6. The merged help paragraph has one short line, and one help line of the command file has more than 120 characters. Remediability: autonomous. Finding-Scope: contained. | Reflow the text with the next change. | Layout only. | Reading |

No covered file has 700 or more logical lines.

### Validity of the comparison

The changed sentence stands in the body of a span.

- The structure reader writes each character of a span as a placeholder, so the exact read and rule M do not depend on the body text.
- The blind read sees the body words, but only a modelled write command, an output operator, or a STORE path changes its result. The name of a package-manager command is none of these.
- A body of a pull request counts as an ordinary text. The reviewer's own generator and curated texts have such bodies with other words and give the same result.
- All readers received the same file of texts, and both controls lose refusals as expected.

The comparison evidence is therefore valid. The open part is the record of the event, not the result.

---

## Implementation Audit

### Split

- The words file holds eight tables and five functions. The record states text identity by a syntax-tree comparison, and the split commit changes no function that stays.
- Each entry file loads the new file directly before the command file, through the dependency guard. Both manifests and every list of the sibling files name it.

### F7

- The name rule tests each token before `--`. It covers a span in a short cluster before the first value letter and in the name of a long option.
- The old-form rule compares counts of matches and not single tokens, so a literal in-place option does not hide a span that adds one.
- The patterns have one character class before the span marker, so they have no nested repetition. A commit message of 140000 characters takes the same time as at the merge base.

### F8

- The targets come from the exact read that existed already. Callers without an exact text do not change.
- Placeholder targets beside a record do not admit anything, because the record is judged as well.

### Rule U3

- The pattern is anchored by `/` at both ends of each fixed segment. The result for names that only resemble a protected path is unchanged.
- The help states that the receipt-store comparison stays case-sensitive.

### Handoff writer

- The predicate reads lists and objects at every depth and stops at the first empty item. An empty list that is a member of an object stays valid.

### Python and TypeScript

- Each language has one changed expected list in a test. There is no new type, suppression, or production line.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Fail-before evidence | 98 reader and decision cases, 96 cases of U3, and 10 handoff cases, each named |
| Moved rows | 21 rows per copy now assert exact operands; none was removed |
| Runtime parity | Equal rows for Claude and Codex; equal decisions in 4000 texts of the reviewer |
| Missing cases | R1 and R3 have no row that fixes the present behavior |
| Hygiene | No temporary file, sleep, environment read, or process start |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| STORE beside or after a span in an option name of `cp`, `mv`, or `sed`, in plain forms | Refused in every state |
| Governed path with a span in such an option name, during a run of the session root before G4 | Refused |
| Ordinary commits, pull-request bodies, and read-only commands with a span | No output |
| Load failure of the new file | Denied through the dependency guard |
| Gate files, matchers, permissions | Unchanged |
| Secrets and personal data | None in the diff |

---

## Research Log

- Read: the reader files, both entry files, the complete diff of the hooks, the library, the tests, and the documents; the specification, the plan, and every evidence file.
- Ran: the generator check, the evidence-location validator, hash comparisons, the in-memory probes, and one Jest selection through the launcher.
- Parsed: the coverage and JUnit files of the final runs.
- Not run: the full suites, a live session, and any Windows host. No approval receipt was read or written.

---

## Verdict

**Ready.** Blocking findings: 0. Other findings: R1 to R4 (Minor), R5 and R6 (Info).
