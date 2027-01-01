# Code Review: UX approval capture and write boundaries (#1327)

**Review Date:** 2027-01-01
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `1c48c57cfc8e101fca5e691191dcd9f12c937a2f`)
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327` at `b1a4652fa032ae81b19752e8589db5599ce4c26b`
**Review Type:** Third review, after remediation cycle 2 (previous sets: `code-review.2027-01-01T18-12.md`, `code-review.2027-01-01T19-09.md`)

---

## Executive Summary

Remediation cycle 2 corrected both findings of the second review. The command word is read after the redirections of the segment are removed and after assignments, reserved words, and prefix words are consumed in any order. Input operators are set apart in the scan and their words are removed from the argument list. The records that the scanner splits at `&` are joined again, so `>&word`, `N>&M`, `<&N`, `&>`, and `&>>` are read. The executor probed 332 further forms before the gate, found four more, and corrected them in the same cycle. The change is confined to one file and its three byte copies, adds no suppression, and is covered at 100.00% of lines in both twins.

Probing by input class in this review found one class that is still not read: a modelled write command inside a double-quoted command substitution (F13). It is present at the first-review head as well; the cycle did not introduce it.

**What changed since the second review:** outside the feature folder, 18 files: `ux-write-boundary-command.ps1` in four locations (415 to 479 logical lines), three test suites (130 added lines, none removed), the two Codex gate copies (commit `fc4a29d38`), and nine files changed by the merge `a92222af0`.

**Top 3 risks:**
1. A modelled write command inside a double-quoted command substitution, such as `x="$(mkdir -p src/main/n && cd src/main/n && pwd)"`, writes to a governed path without a denial or a notice (F13).
2. Wrapper programs and `eval` are neither read through nor reported, so the per-run record of uncovered events omits them (F11, narrowed; within the stated limits).
3. The `UserPromptExpansion` capture event and the `Skill` deny path are unverified in a live session (F7, carried forward).

**PR readiness recommendation:** **Needs Revision** — F13 is a correction in the same parser function and its twins; the other findings do not hold the merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Resolved | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Read-UxWriteBoundaryCommandPrefix`, lines 258 to 290; `Get-UxWriteBoundaryCommandTarget`, lines 380 to 407 | F9 (second review). Reserved words, assignments, and prefix words are consumed before the command word, and redirections are removed first. | None. | Every F9 probe returns the operand; a loop header that names `rm` and a read-only command after `then` give no record. | Appendix B of `policy-audit.2027-01-01T21-39.md`; rows R-001 to R-004 and R-013 to R-016 |
| Resolved | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Get-UxWriteBoundaryCommandTarget`, lines 329 to 376 and 385 to 397 | F10 (second review). Input operators end an operand and their words are removed; `>&` with a file name yields the file; a descriptor duplication yields none. | None. | Every F10 probe returns `src/a.ts` only; a file-name pattern now matches. | Appendix B; rows R-005 to R-010, R-017, R-018 |
| Blocker | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Get-UxWriteBoundaryCommandTarget`, line 361 (`Opaque`) and lines 417 to 475 | F13. The scanner does not split a command substitution that stands inside a double-quoted span; it sets `HasLiveSubstitution` on the enclosing record. The parser uses that flag only when the enclosing record is itself a redirection or a modelled command. When the enclosing word is another command or an assignment, the substitution body is never read: `x="$(touch src/main/a.ts)"`, `x="$(mkdir -p src/main/n && cd src/main/n && pwd)"`, an `echo` whose quoted substitution pipes into `tee src/main/a.ts`, and the same forms with backticks yield no target, no unresolvable record, and no uncovered form. The unquoted spelling `x=$(touch src/main/a.ts)` yields the target. | Read the body of a quoted command substitution as commands: for a record with `HasLiveSubstitution`, pass each substitution body through `Read-CommandLineSegment` and process its records as units, or, where a body cannot be delimited, add an unresolvable record when the body holds a modelled command word or an output operator. Keep the result "no record" for a body of read-only commands and for a heredoc body inside the substitution, so that `git commit -m "$(cat <<'X' ... X)"` is not denied. Update the notes. Copy the file to its three copies. | AC-35 requires a denial for a literal operand of each modelled command. The double-quoted form is the usual spelling of a substitution, and neither DD-8, `## Enforcement Limits`, the skill, nor the hook help excludes it. With the shipped profiles (`src/**`, `previews/**`) the write proceeds with no output. | Appendix B, table `Form of F13` |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`, lines 362 to 375 | F14. `echo x >&$(cmd)` and `echo x >& $(cmd)` return the target `cmd` and no unresolvable record. The scanner emits an empty record between `&` and `$(`, the join leaves the pending operator open, and the first word of the substitution is taken as its operand. `>$(cmd)`, `&>$(cmd)`, and `>&$VAR` fail closed. | When the joined record ends at the `$(` or backtick delimiter with an operator pending, add an unresolvable record and do not take the next record's first token. May be corrected in the cycle of F13. | AC-36 names a substitution operand. The `>&word` operator is outside the `>` and `>>` set that DD-8 names, and a substitution after it is rare, so this does not hold the merge. | Appendix B, table `Operators and operand termination` |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandPrefixWord`, line 71; `Get-UxWriteBoundaryCommandUncoveredForm` | F11 (narrowed). `exec`, `nice`, and `builtin` are now prefix words. `timeout`, `stdbuf`, `ionice`, `doas`, `setsid`, `flock`, `busybox`, `watch`, `eval`, and `trap` are neither read through nor reported: `timeout 5 rm src/a.ts` and `eval rm src/a.ts` yield no record. | Report these words as an uncovered form (a new form name, or `inline-program` for `eval` and `trap`), or add `timeout DURATION` and `doas` to the prefix table. Not required for closure. | `## Enforcement Limits` lists subprocesses of allowed commands and interpreters with inline programs as not enforced. A wrapper program runs its argument as a subprocess, and `eval` and `trap` take a program as text, so these forms are within the stated limits and the spec does not require them. Without a notice, the per-run record of DD-10 omits these writes. | Appendix B, last table; `evidence/other/extra-probes.2027-01-01T20-15.md` |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`, scan at lines 336 to 355 | F12 (narrowed). A backslash-escaped space ends an operand: `rm src/a\ b.ts` gives `src/a\` and `b.ts`, and `touch src/my\ dir/a.ts` gives `src/my\` and `dir/a.ts`. The quoted spellings give the full operand. An unquoted `>` with another meaning (`[[ a > b ]]`, arithmetic, a trailing comment) is still read as an operator. | Mark an operand that ends in a backslash as unresolvable, or keep the escaped space in the token. May be corrected in the cycle of F13. | The patterns of both shipped profiles are folder patterns without a space, and the split operand still matches a `**` pattern of a folder above the space (second review, Appendix B), so the write is denied under those profiles. A miss needs a profile pattern that ends in a file name or an extension, or a governed folder whose own name holds a space. The comparison forms cause a denial only when the word resolves to a governed path. | Appendix B |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandValueOption`; `Get-UxWriteBoundaryCommandUncoveredForm` | F3 (carried forward). Write commands outside the modelled set that name a literal target (`dd of=`, `ln`, `truncate`, `install`, `rsync`, `curl -o`, `git mv`, `git rm`, `rmdir`, `unlink`, `find -delete`) are neither denied nor reported. | As in the first review. | DD-8 fixes the modelled set, so this is within the spec. | `code-review.2027-01-01T18-12.md`; Appendix B, last table |
| Minor | `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | `Find-UxApprovalReceipt` | F4 (carried forward). `-Gate`, `-Option`, and `-Workflow` are not validated, and three private helpers are duplicated between the two modules. | As in the first review. | The lookup is read-only and its caller is the coordinator. | `code-review.2027-01-01T18-12.md`; file unchanged |
| Info | `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`, lines 293 to 479 | F15. The function is 186 lines and holds the operator scan, the record join, the redirection loop, and the per-command rules, with several dense regular expressions. The file has 479 of the 500 lines that the parity suite allows. | If F13 needs more than about 15 lines, move the operator scan (lines 329 to 360) or the `cp`, `mv`, and `sed` rules into a helper function of the same file before adding code. | Three review cycles have each found input classes in this function; a smaller unit per rule is easier to probe. No policy limit is exceeded. | Reading; line counts in `policy-audit.2027-01-01T21-39.md` |
| Info | `.claude/hooks/enforce-ux-write-boundary.ps1`, `.codex/hooks/enforce-ux-write-boundary.ps1` | dependency guard | F5 (carried forward). A dependency that fails to load denies every matched tool call, including in a repository with no UX run. | No change. | Fail-closed is the convention of the harness. | Reading |
| Info | `.claude/settings.json` | PreToolUse matcher | F6 (carried forward). The dispatcher matcher admits `Skill`. | No change. | Required by DD-13. | Diff |
| Info | `evidence/other/live-session-verification.2027-01-01T18-05.md` | both checks | F7 (carried forward). The typed-command capture and the model-call denial are unverified in a live session. | The owner runs the two checks after the merge, as the spec states. | The spec excludes the checks from the completion conditions. | The record |
| Info | `evidence/other/orchestrator-deviations.2027-01-01T20-59.md` | DEV-1 to DEV-3 | F8 (extended). Three executor deviations from the rule on refused actions: a wrapper script at the Phase 1 gate of the first run, two re-issued commit subjects, and a respelled word in the second report of the cycle 2 executor. | The owner decides on the process consequences. | None changes the branch content or its evidence; this review checked the content from git and parsed the result files of the confirmation pass. | `policy-audit.2027-01-01T21-39.md`, `## Process Deviations Recorded for Owner Review` |

No file-size Warning: the largest covered file in the diff has 588 logical lines, and the parser file has 479.

### Judgment on the limits the executor reported

| Form | Required by the spec | Reason |
|---|---|---|
| `timeout 5 rm ...`, `stdbuf -o0 rm ...` | No | A wrapper program runs the command as its subprocess; `## Enforcement Limits` lists subprocesses of allowed commands as not enforced. F11, non-blocking |
| `eval rm ...` | No | The argument is program text, which is the class of an interpreter with an inline program in `## Enforcement Limits`. A notice would be consistent with DD-10; F11, non-blocking |
| An escaped space in a redirection operand | No, under the shipped profiles | The operand is literal, so AC-35 applies in principle, but the denial holds for folder patterns. F12, non-blocking |
| `>&$(cmd)` | No | The operand is not literal and the operator is outside the set DD-8 names; AC-36 would expect an unresolvable record. F14, non-blocking |

DD-15 and DD-16 concern the `.dev/ux/` record classification and the path-matching rule; neither changes the Bash command set, which DD-8 and AC-35 to AC-40 define. The judgment above was made against DD-8, DD-10, and `## Enforcement Limits`.

---

## Implementation Audit

### Changes of remediation cycle 2 (`ux-write-boundary-command.ps1`)

- Operator scan. The scan now sets apart `<<<`, `<<-`, `<<`, `<>`, `>>`, `<`, and `>`. An input operator is written as the marker U+0001, and `<>` is written as `>`. A backslash before a line feed is dropped as a line continuation. Descriptor digits at the start of a word stay with the operator.
- Record join. The scanner ends a record at `&`. A record is joined to the previous one when the previous record ends in an operator token or the next record starts with `>`. A descriptor duplication and an input duplication are removed; `2>&1>file` keeps the operator that follows the descriptor. `&>` is read both ways: the words after its operand are also processed as a command of their own. Probes with a background `&` between two commands (`cmd >&2 & rm src/a.ts`, `sleep 1 & rm src/a.ts`) return the later command's operand, so the join does not absorb a following command.
- Redirection loop. Operators and their operands are removed before the command position is read, so a leading redirection no longer hides the command word. A pending output operator at the end of a unit whose delimiter is not `&` gives an unresolvable record.
- Command position. Assignments (`NAME=`, `NAME+=`, `NAME[i]=`), the reserved words `if`, `then`, `else`, `elif`, `while`, `until`, `do`, `!`, and `coproc`, and the prefix words are consumed in one loop. A prefix word is compared by its file name part. `for`, `case`, and `select` are not consumed, which is correct: `for f in rm src/a.ts; do` gives no record.
- Option-carried targets. The target directory of `cp` and `mv` is read in the separate, attached, clustered, inline, and abbreviated spellings; `-S` with an attached value that holds `t` is not mistaken for it. The `sed` in-place and script options are read in their attached, inline, and abbreviated spellings.
- The notes of the file describe the new rules. The help-block section that the skill-contract suite reads is unchanged.

### Remaining defect in the same function

- F13: the body of a command substitution inside a double-quoted span is not read unless the enclosing record is itself a redirection or a modelled command.

### Merge commit `a92222af0`

- `git show --remerge-diff a92222af0` shows two content conflicts: `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` and `quality-tiers.yml`. Both are additive lists. Each resolution removes only the conflict markers, so the entries of this branch (`ux-approval` library, four hook files; the `.claude/lib/ux-approval` tier entry) and the entries of the integration side (`ux-evidence` files and the `task-trial` gate helper; the `.claude/lib/ux-evidence` tier entry) are all kept.
- The Codex `core.json`, the four execution-environment brief copies, and the preimplementation gate files merged without conflict. Against the integration side (`1c48c57cf`), the merged files differ only by this branch's additions (Codex `core.json` +8 lines, brief +9 lines, Claude gate +2 lines, Codex gate 4 lines changed). Against the branch side, they differ only by the integration changes.
- Both `core.json` files parse as JSON and hold no duplicate path in any list.
- Mirrors: the four brief copies have one SHA-256; each `enforce-orchestration-preimplementation-gate*.ps1` file under `.claude/hooks` and `.codex/hooks` equals its bundle copy; the four parser copies have one SHA-256.
- The merge changed no file of the cycle.

Result: both sides' content is kept and the mirrors are byte-identical.

### Commit `fc4a29d38` (cherry-pick of `7066f9bd7` from the #1369 branch)

- The commit changes two files: `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` and its bundle copy under `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`. Each loses one line (2 insertions and 4 deletions in total).
- The change replaces two comment lines with one comment line above the dot-source of `enforce-orchestration-preimplementation-gate-helpers.ps1`. No statement line is added, removed, or changed, so behavior is unchanged.
- The two copies are byte-identical (`cmp`), each has 500 logical lines, and the file parses with 0 errors.
- The suites that pin the bound (`legacy-codex-hook-contracts.Tests.ps1`, `enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1`) report 0 failures in the confirmation pass.

Result: behavior unchanged (comment lines only), both copies identical, 500 lines each, at the bound and not above it.

### Unchanged parts

The receipt library, the capture hooks, the policy file, the entry hooks, the typed-invocation hook, the gate helper, the registrations, and the publishers are unchanged since the first review; its audit of them stands (`code-review.2027-01-01T18-12.md`, `## Implementation Audit`).

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Behavior over implementation | The added rows assert exact operands in call order, kinds, commands, and reason codes |
| Negative cases | Rows for an ungoverned path, a read-only command after a reserved word, a loop header that names `rm`, a descriptor duplication, a closed descriptor, a quoted `<`, and `cp` out of a governed folder |
| Fail-before evidence | Three records under `evidence/regression-testing/` for the cycle; each named case failed before the correction and passes in the confirmation run |
| Twin coverage | Every parser row runs against both twin copies; entry rows exist for both runtimes |
| Existing rows | None removed or weakened; the test diff of the cycle has no deleted line |
| Gaps | No row for a modelled command inside a double-quoted command substitution (F13) |
| Hygiene | No temporary file, no sleep, no environment read in the added lines |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt written only by the capture hook on its accepted event | Confirmed in the first review; files unchanged |
| Store outside the repository | Confirmed in the first review; files unchanged |
| Receipt store writes by agent tools | Denied at all times for visible targets; subject to F13 for a command inside a quoted substitution |
| Fail direction of the cycle's new paths | The clobber operator, an unmodelled prefix option, a directory option with a relative operand, a group or brace beside a modelled command, and a record without scan text fail closed |
| Fail direction of the boundary hook | Unchanged: denies on unreadable state, unreadable profile, and internal error while a run is active; silent with no run |
| Secrets, credentials, network | None in the diff |
| Stated limits | Policy-level control, no cryptographic authentication, direct store writes not prevented: stated in help, skill, and brief. The form of F13 is not stated |

---

## Research Log

- Read in full: the current `ux-write-boundary-command.ps1`; the remediation inputs and the plan of cycle 2 (class table and inventory); the extra-probe record, the integration-sync record, the deviation record, and the five confirmation records.
- Confirmed: outside the feature folder, `git diff 7a58c709d HEAD` lists 18 files, all explained by the cycle, the merge, or `fc4a29d38`; the changed-file set against the merge base is the same 90 paths as in the second review.
- Compared: the four parser copies, the four brief copies, and each gate file with its bundle copy (SHA-256).
- Ran: the evidence-location validator, a parse check of the Codex gate file, logical line counts, and about 250 parser probes in memory.
- Parsed: the Pester coverage and JUnit files of the confirmation pass.
- Not run: any test suite. A second probe batch and a direct analyzer run were refused by hooks and were not repeated (`policy-audit.2027-01-01T21-39.md`, Appendix B). The entry hooks were not run on the form of F13; they build Bash targets from the parser function only.

---

## Verdict

**Needs Revision.** Blocking findings: 1 (F13). Findings F9 and F10 of the second review: resolved. Non-blocking findings: 10 (F3 to F8 carried forward, F11 and F12 narrowed, F14, F15). Remediation inputs: `remediation-inputs.2027-01-01T21-39.md`.
