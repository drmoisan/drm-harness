# Code Review: UX approval capture and write boundaries (#1327)

**Review Date:** 2027-01-01
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9`)
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327` at `7a58c709d14858ceedfae24dfad1ea4f89e6ab50`
**Review Type:** Re-review after remediation cycle 1 (previous set: `code-review.2027-01-01T18-12.md`)

---

## Executive Summary

Remediation cycle 1 corrected both findings of the first review. The parser now locates a redirection operator in the scan text of the segment record, so an attached operator is read as the spaced form is and a quoted or escaped `>` is not an operator. The options of the five prefix words are consumed from a table, a directory option makes a relative operand unresolvable, and an unmodelled option before a modelled command fails closed. The change is confined to one file and its three byte copies, adds no suppression, and is covered at 100.00% of lines in both twins.

Probing of the same function beyond the forms of the first review found two further inputs that the parser reads incorrectly. Both exist at the first-review head as well; the cycle did not introduce them.

**What changed since the first review:** outside the feature folder, seven files: `ux-write-boundary-command.ps1` in four locations (312 to 415 logical lines) and three test suites (193 added lines, none removed).

**Top 3 risks:**
1. A modelled write command after a shell reserved word (`then rm ...`, `do touch ...`, `! rm ...`) or after a leading redirection writes to a governed path without a denial or a notice (F9).
2. An operand with an attached input operator is returned with the operator in the path, so a profile pattern that ends in a file name or an extension does not match; `>&` with a file name is skipped (F10).
3. The `UserPromptExpansion` capture event and the `Skill` deny path are unverified in a live session (F7, carried forward).

**PR readiness recommendation:** **Needs Revision** — F9 and F10 are corrections in the same parser function and its twins; the other findings do not hold the merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Resolved | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Get-UxWriteBoundaryCommandTarget`, lines 299 to 325 | F1 (first review). An attached redirection operator is now read. Quote state and backslash pairs come from `TokenText` and `MaskedText`; a record without scan text adds an unresolvable record. | None. | All F1 probes return the target; `echo "a>b"`, `echo 'a>b'`, `echo a\>b`, and `echo x>&2` return none. | Appendix B of `policy-audit.2027-01-01T19-09.md`; rows R-001 to R-009 |
| Resolved | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Read-UxWriteBoundaryCommandPrefix`, lines 223 to 266 | F2 (first review). Options of `env`, `sudo`, `time`, `command`, and `nohup` are consumed before the command word. | None. | All F2 probes return the operand; unmodelled options and `env -S` are unresolvable; read-only commands give no record. | Appendix B; rows R-010 to R-022 |
| Blocker | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Read-UxWriteBoundaryCommandPrefix`, lines 236 to 265; `Get-UxWriteBoundaryCommandTarget`, lines 327 to 330 and 347 to 358 | F9. The token at the start index is read as the command word. The scanner ends a segment at `;`, so a segment that begins with `then`, `do`, `else`, `elif`, `if`, `while`, `until`, or `!` has that word as its command word, and the modelled command after it is not read: `if [ -f x ]; then rm src/main/a.ts; fi`, `for f in a; do rm src/main/a.ts; done`, and `! rm src/main/a.ts` yield no target, no unresolvable record, and no uncovered form. A redirection operator at the start index has the same effect: `>/dev/null rm -rf src/main` yields only `/dev/null`. | Consume reserved words and leading redirections (keeping their operands as redirection targets) before the prefix-word step, so that the command word is the first token that can be one. Add parser rows for each reserved word with governed and ungoverned operands and entry rows for `then rm` and `do touch` on both runtimes. | AC-35 applies to every modelled write command with a literal operand. Conditionals and loops are ordinary shell forms. No limit statement covers them, and no `UX_WRITE_BOUNDARY_UNCOVERED:` text is produced, so the coordinator cannot record the event. | Appendix B, table of F9 |
| Blocker | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Get-UxWriteBoundaryCommandTarget`, scan at lines 301 to 318; duplication rule at line 353 | F10. Only `>` is set apart in the scan, so an input operator attached to an operand stays in it: `cat > src/main/a.ts<<EOF` returns `src/main/a.ts<<EOF`, `cat >src/main/a.ts<in` returns `src/main/a.ts<in`, and `tee src/main/a.ts<<<x` returns `src/main/a.ts<<<x`. The path matcher matches such a path against `src/main/**` and not against `src/main/*.ts`, `src/main/a.ts`, or `**/*.ts`. Separately, `echo x >&src/main/a.ts` returns no target, because every operand that starts with `&` is treated as a descriptor duplication; Bash writes both streams to the file when the word is not a number or `-`. | Set `<`, `<<`, and `<<<` apart in the scan and drop an input operator with its operand from the argument list. Treat `>&word` as a duplication only for a descriptor number or `-`. Add parser rows for each form and one row that fails on the present code for a pattern that ends in an extension. | AC-35 names the literal operand of a `>` or `>>` redirection and of `tee`. The write is not denied for a profile with file-name or extension patterns, and the deny text of a profile with `**` patterns names a path that does not exist. The notes of the file state that an operator with no space around it is read as the spaced form is. | Appendix B, tables of F10 and of the path match |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandPrefixWord`, line 50 | F11. The words `timeout`, `nice`, `exec`, `eval`, and `builtin` are not prefix words and not recognized uncovered forms, so `timeout 5 rm src/main/a.ts` and `exec rm src/main/a.ts` yield no record. The shared scanner lists `timeout` and `eval` in its wrapper set. | Add these words to the prefix table where their options are few (`timeout DURATION`, `nice -n N`, `exec`, `builtin`), and report `eval` as an uncovered form. Alternatively name the class in the hook help and the skill through the generator. | `## Enforcement Limits` lists subprocesses of allowed commands as not enforced, which covers external runner programs; `exec`, `eval`, and `builtin` are shell builtins and fit that statement less well. Without a notice, the per-run record of DD-10 omits these writes. | Appendix B, last table |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `Get-UxWriteBoundaryCommandTarget`, scan at lines 301 to 318 | F12. An unquoted `>` with another meaning is read as an operator: `[[ a > b ]]` gives the target `b`, `echo $((1>0))` gives `0`, and a `>` in a trailing comment gives a target. A backslash-escaped space in an operand ends the operand (`a\ b.ts` gives `a\`). | No change required. If F10 is corrected in the scan, consider skipping text after an unquoted `#` at the start of a word and honoring an escaped space. | The effect is a denial only when the word resolves to a governed path or holds a variable; the remediation plan of cycle 1 states this cost for the comparison forms. The escaped-space operand still matches a `**` pattern of its folder. | Appendix B, last table |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandValueOption`; `Get-UxWriteBoundaryCommandUncoveredForm` | F3 (carried forward). Write commands outside the modelled set that name a literal target (`dd of=`, `ln`, `truncate`, `install`, `rsync`, `curl -o`, `git mv`, `git rm`) are neither denied nor reported. | As in the first review. | DD-8 fixes the modelled set, so this is within the spec. | `code-review.2027-01-01T18-12.md` |
| Minor | `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | `Find-UxApprovalReceipt`, lines 266 to 286 | F4 (carried forward). `-Gate`, `-Option`, and `-Workflow` are not validated, and three private helpers are duplicated between the two modules. | As in the first review. | The lookup is read-only and its caller is the coordinator. | `code-review.2027-01-01T18-12.md`; file unchanged |
| Info | `.claude/hooks/enforce-ux-write-boundary.ps1`, `.codex/hooks/enforce-ux-write-boundary.ps1` | dependency guard | F5 (carried forward). A dependency that fails to load denies every matched tool call, including in a repository with no UX run. The parser now also calls `ConvertTo-CommandLineToken` of the scanner file, which both entries load before it. | No change. | Fail-closed is the convention of the harness. | Reading |
| Info | `.claude/settings.json` | PreToolUse matcher | F6 (carried forward). The dispatcher matcher admits `Skill`. | No change. | Required by DD-13. | Diff |
| Info | `evidence/other/live-session-verification.2027-01-01T18-05.md` | both checks | F7 (carried forward). The typed-command capture and the model-call denial are unverified in a live session. | The owner runs the two checks after the merge, as the spec states. | The spec excludes the checks from the completion conditions. | The record |
| Info | `evidence/other/deviation.P1-T8-gate-start.2027-01-01T11-53.md` | whole record | F8 (carried forward). A phase gate of the first execution was started through a wrapper script after a refusal. The remediation gate of cycle 1 records that no wrapper script started a suite. | The coordinator decides whether the form is acceptable for later runs. | No effect on the reviewed code. | The records |

No file-size Warning: the largest covered file in the diff has 588 logical lines, and the parser file has 415.

---

## Implementation Audit

### Changes of remediation cycle 1 (`ux-write-boundary-command.ps1`)

- Operator scan. For a record with `TokenText` and `MaskedText` of equal length, the function walks the masked text, copies a backslash pair unchanged, and inserts a space before and after each run of one or two `>`. A descriptor number or one `&` directly before the operator stays with it. The spaced text is tokenized again with `ConvertTo-CommandLineToken`, and the existing redirection loop runs on that list. This follows design rules 1 to 3 of the remediation plan.
- Fallback. A record without scan text uses `Tokens` and adds one unresolvable record when a token holds `>` after its start. No scanner record takes this path; a hand-built record does, and a test covers it.
- Prefix options. `Read-UxWriteBoundaryCommandPrefix` consumes assignments, prefix words, and their options: `--`, an inline long value, an attached short value, and a cluster of flags. A directory option sets `Directory`, which makes a relative operand of the same segment unresolvable and does not carry to the next segment. An option outside the table returns its index, and the caller adds an unresolvable record when a later token is named like a modelled command or when the option is the split-string option of `env`.
- When an unmodelled option is returned, the command word is not read, so the uncovered-form check receives an empty word: `sudo -Z bash -c "..."` gives no `inline-program` notice. This is within the fail-closed rule of the plan and is not a separate finding.
- The flag-cluster check and the `$later` filter use pipeline filters inside the per-segment loop; the cost is negligible for command-length input.
- The notes of the file describe the new behavior. The help-block section that the skill-contract suite reads is unchanged.

### Remaining defects in the same function

- F9: the command word is the token at the start index. Reserved words and a leading redirection are not consumed.
- F10: input operators are not set apart, and `>&` followed by a file name is skipped as a duplication.

### Unchanged parts

The receipt library, the capture hooks, the policy file, the entry hooks, the typed-invocation hook, the gate helper, the registrations, and the publishers are unchanged since the first review; its audit of them stands (`code-review.2027-01-01T18-12.md`, `## Implementation Audit`).

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Behavior over implementation | The added rows assert exact operands, kinds, commands, and reason codes |
| Negative cases | Quoted and escaped `>`, descriptor duplication, read-only commands behind prefix options, and ungoverned paths have rows |
| Fail-before evidence | Four records under `evidence/regression-testing/`; each named case failed before the correction and passes in the gate run |
| Twin coverage | Every parser row runs against both twin copies; entry rows exist for both runtimes |
| Existing rows | None removed or weakened; the test diff of the cycle has no deleted line |
| Gaps | No row for a modelled command after a reserved word or a leading redirection (F9), for an attached input operator, or for `>&` with a file name (F10) |
| Hygiene | No temporary file, no sleep, no environment read in the added lines |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt written only by the capture hook on its accepted event | Confirmed in the first review; files unchanged |
| Store outside the repository | Confirmed in the first review; files unchanged |
| Receipt store writes by agent tools | Denied at all times for visible targets; subject to F9 and F10 for the Bash forms named there |
| Fail direction of the cycle's new paths | Unmodelled prefix option, `env -S`, directory option with a relative operand, and a record without scan text all fail closed |
| Fail direction of the boundary hook | Unchanged: denies on unreadable state, unreadable profile, and internal error while a run is active; silent with no run |
| Secrets, credentials, network | None in the diff |
| Stated limits | Policy-level control, no cryptographic authentication, direct store writes not prevented: stated in help, skill, and brief. The forms of F9 and F10 are not stated |

---

## Research Log

- Read in full: the current `ux-write-boundary-command.ps1`; the cycle diff of that file and of the three suites; the remediation inputs, the remediation plan (design rules and inventory), the gate record, the coverage record, and the criteria record of the cycle.
- Confirmed unchanged since `81b658230`: every other file outside the feature folder (`git diff --name-only`).
- Compared: the four copies of the parser file (one SHA-256).
- Ran: the generator check, the evidence-location validator, the analyzer and formatter over the 7 changed PowerShell files, and more than 130 parser probes, four path-match probes included.
- Parsed: the Pester coverage and JUnit files of the remediation gate.
- Not run: any test suite. The entry hooks were not run on the forms of F9 and F10; they build Bash targets from the parser function only.

---

## Verdict

**Needs Revision.** Blocking findings: 2 (F9, F10). Findings F1 and F2 of the first review: resolved. Non-blocking findings: 8 (F3 to F8 carried forward, F11, F12). Remediation inputs: `remediation-inputs.2027-01-01T19-09.md`.
