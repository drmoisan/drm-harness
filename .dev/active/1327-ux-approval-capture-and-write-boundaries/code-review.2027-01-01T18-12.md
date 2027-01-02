# Code Review: UX approval capture and write boundaries (#1327)

**Review Date:** 2027-01-01
**Reviewer:** feature-review agent
**Feature Folder:** `.dev/active/1327-ux-approval-capture-and-write-boundaries`
**Base Branch:** `epic/ux-gated-workflow-integration` (merge base `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9`)
**Head Branch:** `feature/ux-approval-capture-and-write-boundaries-1327` at `81b658230ae228e873775acba156303636e1dd5c`
**Review Type:** Initial review

---

## Executive Summary

The branch delivers the wave-1 controls of epic #1325: a receipt library, a capture hook per runtime, a write-boundary hook per runtime with a shared policy and a shared Bash parser, a Claude hook that denies a model call of the `ux-approve` skill, and a record-path classification in the preimplementation gate. The code is cohesive, uses injected seams for every file, clock, and profile access, and carries two justified analyzer suppressions. All local gates pass, and each new production file has line coverage of 86.08% or higher.

**What changed:** 168 files. Production code consists of two PowerShell modules, nine hook files (five of them twins across the two runtimes), one gate helper, their byte copies, one skill, and small registration, manifest, and publisher edits.

**Top 3 risks:**
1. A redirection with no space before the operator writes to a governed path without a denial or a notice (F1).
2. A modelled write command after `env -u NAME`, `sudo -u NAME`, or `time -p` is not seen by the parser (F2).
3. The `UserPromptExpansion` capture event and the `Skill` deny path are unverified in a live session (F7); a missing event means no receipt can be written on Claude, which fails in the safe direction.

**PR readiness recommendation:** **Needs Revision** — F1 and F2 are corrections in one parser file and its twins; the other findings do not hold the merge.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocker | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Get-UxWriteBoundaryCommandTarget`, lines 244 to 255; notes at lines 39 to 41 | F1. A redirection written with no space before the operator (`echo x>src/main/a.ts`, `echo x>>src/main/a.ts`) yields no target, no unresolvable record, and no uncovered form. The operator pattern is anchored at the start of a token, and the scanner returns `x>src/main/a.ts` as one token. The write is therefore allowed before G3 and G4 with no output. | Recognize an operator inside a token when the raw text shows it outside quotes, and treat the text after it as the operand. Where the quote state cannot be established, record the operand as unresolvable so that the call is denied while a run is active. Add rows for `>` and `>>` in the attached form to the parser suite and to both entry suites. | AC-35 states that a literal operand of a `>` or `>>` redirection on a governed path is denied. DD-8 and the enforcement limits of the spec do not exclude the attached form; only the notes of this file mention it. No `UX_WRITE_BOUNDARY_UNCOVERED:` text is produced, so the coordinator cannot record the event. | Parser probes in Appendix B of `policy-audit.2027-01-01T18-12.md` |
| Blocker | `.claude/hooks/ux-write-boundary-command.ps1` (and its three byte copies) | `Get-UxWriteBoundaryCommandTarget`, lines 232 to 236; `$script:UxWriteBoundaryCommandPrefixWord`, line 44 | F2. After a prefix word, the next token is taken as the command word even when it is an option. `env -u FOO rm -rf src/main`, `sudo -u bob rm -rf src/main`, and `time -p rm src/main/a.ts` yield no target, because the command word is read as `-u` or `-p`. | After a prefix word, skip its option tokens, with their values for the options that take one (`env -u NAME`, `env -C DIR`, `sudo -u NAME`, `sudo -g NAME`), before reading the command word. When an option of a prefix word is not recognized and a modelled command word follows, record an unresolvable operand. Add rows to the parser suite. | AC-35 applies to every modelled write command with a literal operand. The form `env -u NAME <command>` is a standard command form of this repository (`.claude/rules/bash-command-shape.md`). The limit is stated nowhere. | Parser probes in Appendix B of `policy-audit.2027-01-01T18-12.md` |
| Minor | `.claude/hooks/ux-write-boundary-command.ps1` | `$script:UxWriteBoundaryCommandValueOption`, lines 50 to 58; `Get-UxWriteBoundaryCommandUncoveredForm` | F3. Write commands outside the modelled set that name a literal target (`dd of=`, `ln`, `truncate`, `install`, `rsync`, `curl -o`, `git mv`, `git rm`) are neither denied nor reported as an uncovered form. The skill states the covered set as exclusive, but its `## Uncovered Paths` list does not name this class. | Add these words to the recognized uncovered forms so that the coordinator receives the `UX_WRITE_BOUNDARY_UNCOVERED:` text, or name the class in the skill and the hook help. | DD-8 fixes the modelled set, so this is within the spec. Without a notice, the per-run record of uncovered events that DD-10 describes omits these writes. | Parser probes; `spec.md` DD-8 and `## Enforcement Limits` |
| Minor | `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | `Find-UxApprovalReceipt`, lines 266 to 286 | F4. `-Gate`, `-Option`, and `-Workflow` are not validated, while `Get-UxApprovalReceiptByHash` validates its slug and hash. `-Workflow` is joined into the store directory path, so a value with `..` segments lists and reads another directory. Three private helpers (canonical root, SHA-256, UTC conversion) are also duplicated between the two modules of the library. | Validate the three parameters with the patterns already held in `$script:FieldPattern` and return `Missing` or raise an argument error. Export the three helpers from `UxApprovalReceipt.psm1` or move them to one private file. | The lookup is read-only and its caller is the coordinator, so exposure is low. Duplicated canonical-root logic can drift; `AC-75` tests would detect a difference in the key but not in the stored root. | Reading |
| Info | `.claude/hooks/enforce-ux-write-boundary.ps1`, `.codex/hooks/enforce-ux-write-boundary.ps1` | lines 50 to 59 and 203 to 204 | F5. A dependency that fails to load denies every matched tool call, including in a repository with no UX run. This follows the shared dependency-guard convention and is stated in the help. | No change. Note for the distribution child: a damaged `ux-workflow` or `ux-approval` library copy stops `Write`, `Edit`, and `Bash` in every destination until it is repaired. | Fail-closed is the convention of the harness; the effect on repositories without a UX run differs from the inert behavior of AC-29, which covers run-time errors only. | Reading; `hook-dependency-failure.*.Tests.ps1` rows |
| Info | `.claude/settings.json` | PreToolUse matcher | F6. The dispatcher matcher now admits `Skill`, so every skill call starts the dispatcher process. | No change. | Required by DD-13; the cost is one process start per skill call. | Diff |
| Info | `evidence/other/live-session-verification.2027-01-01T18-05.md` | both checks | F7. The typed-command capture and the model-call denial are unverified in a live session. The event name, the matcher, and the payload field names rest on documentation. | The owner runs the two checks after the merge, as the spec states. | The spec excludes the checks from the completion conditions. | The record |
| Info | `evidence/other/deviation.P1-T8-gate-start.2027-01-01T11-53.md` | whole record | F8. The executor started a phase gate through a wrapper script after the preimplementation gate refused the same command text. The refusal came from a word match on `pytest` and from the gate reading the checkpoint of the session checkout. | The coordinator decides whether the form is acceptable for later runs, and whether the gate's word match and worktree resolution need an issue. | The run was a unit-test run of a fixed commit and changed no branch content, so it does not affect the reviewed code. It departs from the rule that a refused action is not performed another way. | The record |

No file-size Warning: the largest covered file in the diff has 588 logical lines.

---

## Implementation Audit

### Receipt library (`UxApprovalReceipt.psm1`, `UxApprovalReceiptLookup.psm1`)

- The parser anchors the whole text with `\z`, compares case-sensitively, and bounds the option at 64 characters. The prefix set depends on the runtime.
- `prompt_sha256` is computed from the delivered string without trimming. `receipt_sha256` is the hash of the bytes written and is not a stored field.
- The store root is asserted to lie outside the repository before any seam is called. The writer checks the existence seam and the default writer opens with `CreateNew`.
- The lookup parses JSON with ordinal keys and keeps non-string kinds distinct, so a wrongly typed field is not read as a string. The effective expiry is the earlier of the stored value and the creation time plus the lifetime, which removes the benefit of editing `expires_at`.
- `Get-UxApprovalReceiptByHash` reads four candidate paths and lists no directory; every error path returns null.
- `Get-UxApprovalReceiptLookup` carries the function body into the closure, with a comment that states why.

### Capture hooks (`record-ux-approval.ps1`)

- The Claude handler checks `expansion_type` and `command_name` itself and builds the matched text from `command_name` and `command_args`.
- Every path returns exit 0 and no block decision. An absent `session_id` fails the mandatory parameter of the builder and ends in the "not written" text.
- The Codex copy was not read line by line in this review.

### Write boundary (`enforce-ux-write-boundary.ps1`, `ux-write-boundary-policy.ps1`, `ux-write-boundary-command.ps1`)

- The entry resolves the worktree from each target and caches the state per worktree root, so the state file is read once per root.
- The policy classifies the receipt store first, then applies forced codes, state codes, and the class by gate scope. Production takes precedence over preview.
- Path matching is segment-based with `**` as a multi-segment wildcard; malformed patterns make the profile unreadable, which denies.
- The command parser handles operator tokens, operand options, `cp` destinations, `sed -i`, directory candidates, and operands after a directory change. F1, F2, and F3 are in this file.

### Gate classification (`enforce-orchestration-preimplementation-gate-ux-records.ps1`)

- One anchored, case-sensitive pattern and an explicit rejection of any `..` segment. The helper is dot-sourced through the dependency guard in both gates. `git add` and `git commit` are not exempted.

### Registration and distribution

- One PreToolUse registration per runtime remains. The Codex dispatcher timeout equals the former sum plus 30.
- `ux-approval` is a virtual resource directory in the TypeScript source and its Python mirror.

---

## Test Quality Audit

| Aspect | Assessment |
|---|---|
| Behavior over implementation | Tests assert statuses, reason codes, deny text, and seam call counts. Source-text tests are limited to the no-write and no-environment rules |
| Boundaries | Expiry is tested at the instant and one tick earlier; option length at 1, 64, and 65; `-NotBefore` at equality |
| Negative cases | One row per malformed condition, per scope field, and per refused hash-lookup input |
| Twin coverage | The policy, parser, and helper suites run against both twin copies |
| Gaps | No row for an attached redirection operator (F1) or for an option after a prefix word (F2) |
| Hygiene | No temporary file, no sleep, no environment read; fixtures are labeled |

---

## Security / Correctness Checks

| Check | Result |
|---|---|
| Receipt written only by the capture hook on its accepted event | Confirmed by reading; the library has one writer function and the lookups take no receipt by value |
| Store outside the repository | Confirmed; asserted before the write |
| Receipt store writes by agent tools | Denied at all times for visible targets; subject to F1 and F2 for the Bash forms named there |
| Hook never blocks the owner's prompt | Confirmed; exit 0 on every path of the Claude capture hook |
| Fail direction of the boundary hook | Denies on unreadable state, unreadable profile, and internal error while a run is active; silent with no run |
| Secrets, credentials, network | None in the diff |
| Stated limits | Policy-level control, no cryptographic authentication, direct store writes not prevented: stated in help, skill, and brief |

---

## Research Log

- Read in full: `UxApprovalReceipt.psm1`, `UxApprovalReceiptLookup.psm1`, the Claude copies of `record-ux-approval.ps1`, `enforce-ux-write-boundary.ps1`, `ux-write-boundary-policy.ps1`, `ux-write-boundary-command.ps1`, `enforce-ux-approve-typed-invocation.ps1`, and the gate helper; the registration, gate, publisher, and tier diffs; the `ux-approve` skill.
- Read as a difference: the Codex boundary entry hook against the Claude copy.
- Compared byte for byte: 21 mirror and twin pairs.
- Ran: the generator check, the evidence-location validator, the analyzer and formatter over 46 changed PowerShell files, one Jest selection with coverage, and 31 parser probes.
- Parsed: the Pester coverage and JUnit files and the Python coverage file of the final pass.

---

## Verdict

**Needs Revision.** Blocking findings: 2 (F1, F2). Non-blocking findings: 6 (F3 to F8). Remediation inputs: `remediation-inputs.2027-01-01T18-12.md`.
