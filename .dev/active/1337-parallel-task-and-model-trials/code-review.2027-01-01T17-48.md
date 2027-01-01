# Code Review: Parallel task and model trials (#1337)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1337-parallel-task-and-model-trials`
**Base Branch:** `origin/main` (merge base `49e2fdcf90266083dd0d7efd4d952909058ae284`)
**Head Branch:** `feature/parallel-task-and-model-trials-1337` (`e2ce874726b318c0ec1c4b6db4956707402551a1`, no pull request yet)
**Review Type:** Re-audit after remediation cycle 2, full branch diff

---

## Executive Summary

The branch changes 92 files. Both trials are off unless the item checkpoint holds `task_trials` with a JSON `true` flag.

**What changed since the second review:**
The gate leg no longer interprets shell syntax. It first applies an allowlist to the raw command text and declines everything else. It then checks each place in an operand where a path outside the trial worktree can start. This corrects F3. The executor also found and corrected one more case itself: npm reads `--prefi` and `-prefix` as `--prefix`.

**This branch changes an enforcement hook.** The pull request description must say so (AC-14).

**Top 3 risks:**
1. No live trial has run. The steps are executed by an orchestrator that reads text.
2. CI failed on `main` at the merge base in the PowerShell job. The same failure can stop this pull request for a cause outside the branch.
3. The allowlist declines some ordinary commands, such as one with an unquoted `*`. The deny text names the accepted forms.

**PR readiness recommendation:** **Go.** No blocking finding remains.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Minor | `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` and its bundle copy | `Test-OrchestrationTaskTrialCommand`, lines 192 to 195 | In `git commit --author -m <path>`, Git reads `-m` as the author, but the leg reads it as the message option and does not check the word after it. The same applies to other `git commit` options with a separate value, such as `--date`. The leg therefore allows a text whose operand can name a path outside W. | No change before the pull request. If this function changes again, accept a `-m` or `-F` only when the word before it is not an option that takes a value, or state the limit in the header. | See "Judgment on `--author -m`" below. The form has no effect outside W. | Code read; `git ls-files -- <path outside the worktree>` ends with "is outside repository"; dry run of the executor in `self-review.2027-01-01T17-42.md` |
| Info | `.claude/hooks/hook-command-payload.ps1` | `ConvertTo-CommandLineNormalizedText` | The shared reader replaces an escaped backslash and a line break with a space. The new leg no longer uses this reader for its decision. The file is not changed by this branch. | Record it as a separate item, because other gates use the reader. | The correction affects many gates and needs its own review. | Second review, "Trace of F3" |
| Info | `scripts/dev-tools/Invoke-TaskTrial.ps1` | default `RunProcess` | Standard error is merged into the output. A Git warning during `git status` therefore counts as an uncommitted change, and one during `rev-list` ends the command with exit 1. | None now. Separate the streams if a live trial shows such a warning. | The result is a fallback or a stop, and no work is lost. | Code read |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | whole file | 507 lines, above the 500-line guidance and below the 700-line tier. | None. | No finding is defined at this tier; it is stated for information only. | Logical line count |

No blocking finding. No changed covered file reaches the 700-line tier.

### Status of the second review

| Earlier row | Status | Evidence |
|---|---|---|
| F3 (a), escaped backslash before a line break | Corrected | `$script:TaskTrialPlainText` permits no backslash and no control character; denied case in the suite; `fail-before.F3.2027-01-01T17-05.md` records it as accepted before the edit |
| F3 (b), escaped absolute path | Corrected | Same rule; denied case; same proof |
| F3 (c), path between escaped quotes, in both forms | Corrected | Same rule; two denied cases; same proof |
| Info, quoted bracket in `-am 'a > b'` declined | Resolved | The bracket is text for the new rule |

### Judgment on `--author -m`

The executor left this point for the reviewer. It is a difference from the letter of the operand rule in `spec.md`. It is not blocking, for these reasons:

1. **The skipped word cannot become a write outside W.** When Git reads the word as a path, it is a pathspec, and Git rejects a pathspec outside the repository. `git commit` has no option that writes its output to a named path.
2. **When the skipped word is an option, it can at most read a file outside W,** for example `--template=<path>`. The spec already permits such a read through `-F <path>`.
3. **It cannot hide a second command.** The plain-text rule is applied to the whole command before any word is read.
4. **F1 and F3 were different.** In those cases, the leg allowed a redirection, a second command, or a tool output path outside W. This form allows none of them.

AC-10 therefore stays PASS. No test fixes this behavior, and none is required now.

### Check of the two new rules

- **Plain text.** The expression covers the whole command with `\z`, so a final line feed is declined. Outside quotes it permits no character that a POSIX shell treats as an operator, expansion, comment, or glob. A tilde is permitted only inside quotes, and the operand rule then declines it.
- **Words.** For text that passes, `ConvertTo-CommandLineToken` and the shell join adjacent quoted parts in the same way and both keep an empty quoted word. The evidence records a comparison of 3547 accepted random texts with `bash` and `sh` without a difference.
- **Paths.** The expression finds a path at the start, after a separator, after the letters of a one-hyphen option, at a drive letter, at a tilde, and at a parent segment. A relative path with several segments is not affected.
- **Tool.** `.claude/settings.json` sends only `Bash` command calls to this hook, so the different quote rules of PowerShell do not apply.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- An allowlist replaces the search for harmful characters. This removes the cause of F1 and F3, not only the reported cases.
- Two script constants state the rules, and the header and the spec give the same rules in words.
- Words are compared by their exact characters, so an invisible character cannot make another option.
- Refusal remains the default for an unreadable input, an unknown signal, a placeholder path, or an undeclared folder.
- Settlement decides from Git which branches are merged.

#### API and safety notes

- `Settle` and `Report` have no writer. `Check` and `Slice` write only after acceptance.
- No generated step contains a reset, rebase, forced push, or branch deletion.
- The gate leg does not apply to delegations or to an injected checkpoint, and an error keeps the earlier deny text.

### Python implementation audit

#### What changed well

- No production change. The tolerance test covers four shapes in both modes, with a control. No `Any` and no suppression.

### TypeScript implementation audit

#### What changed well

- No production change. The test mirrors the Python values and has the same control.

---

## Test Quality Audit

### Reviewed test and QA artifacts

- The gate suite in full, all five new production files, and the diffs of the gate, the skill, and the brief.
- The JUnit and coverage reports of the latest gate, the final gate artifacts, both fail-before proofs of cycle 2, and the three task checks of cycle 2.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or real process.
- **Isolation:** one suite for each unit.
- **Speed:** the gate suite took 9.8 s (JUnit report).
- **Diagnostics:** the failing command or character in `-Because`.
- **Strength:** the character table tests each ASCII code, so the proof does not depend on single reported cases.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; the recorded leak scan has 0 failures |
| No unsafe subprocess or command construction | PASS | Argument array; validated branch names |
| Input validation at boundaries | PASS | Allowlist on the raw command; validated checkpoint, plan, and record |
| Error handling remains explicit | PASS | Exit codes 0 to 3 have one meaning each |
| Configuration / path handling is safe | PASS | Absolute paths, ordinal comparison, and the operand rule, with the limit in the Minor row |
| Committed work is not lost | PASS | The steps and the skill keep each unmerged branch |

---

## Research Log

No external research was required.

---

## Verdict

F1, F2, and F3 are corrected with fail-before proof, and no blocking finding remains. The branch is ready for the pull request. The description must state the gate change.
