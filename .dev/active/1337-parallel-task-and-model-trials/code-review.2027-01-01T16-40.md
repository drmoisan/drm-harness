# Code Review: Parallel task and model trials (#1337)

**Review Date:** 2027-01-01
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1337-parallel-task-and-model-trials`
**Base Branch:** `origin/main` (merge base `49e2fdcf90266083dd0d7efd4d952909058ae284`)
**Head Branch:** `feature/parallel-task-and-model-trials-1337` (`413d46b71b5378ffd4b4a42a65a4597f8babc4e3`, no pull request yet)
**Review Type:** Re-audit after remediation cycle 1, full branch diff

---

## Executive Summary

The branch changes 75 files. Both trials are off unless the item checkpoint holds `task_trials` with a JSON `true` flag.

**What changed since the first review:**
The gate leg now declines every angle bracket outside quotes, decided with the existing command scanner. The steps for a task in both trials leave the check-off and the fallback to `Settle` and the merge. The orchestrate skill limits the check-off rule in the same way. F1, F2, and the three Minor rows of the first review are corrected.

**This branch changes an enforcement hook.** The pull request description must say so (AC-14).

**Top 3 risks:**
1. The gate leg accepts two commands as one when an escaped backslash stands before the line break, and it misreads escaped characters in operands (F3, Blocking).
2. No live trial has run. The steps are executed by an orchestrator that reads text.
3. The PowerShell job did not pass on `main` at the merge base, so the same job may stop this pull request for a cause outside the branch.

**PR readiness recommendation:** **No-Go** until F3 is corrected. The correction is one condition in one function, with tests and the bundle copy.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Blocking | `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` and its bundle copy | F3: `Test-OrchestrationTaskTrialCommand`, lines 159 to 194 | The leg does not decline a backslash, and the readers that it uses do not read one as the shell does. (a) `git -C <W> commit -m x\\`, a line break, and `git add b.ps1` is read as one command and allowed. The shell runs two commands, the second in the session root. (b) `poetry -C <W> run ruff check -o \/<other>/x a.py` is allowed, although the shell passes an absolute path outside W. (c) The same applies to a path between two escaped quotes. | Decline a command whose unquoted text has a backslash, and a command with an escaped quote inside double quotes. Declining any backslash with `Test-OrchestrationCommandTextUnresolvable`, as the sibling legs do, is not possible unchanged, because that function also declines text that this leg must accept; a check for the backslash alone is sufficient. Add one denied case for each of (a), (b), and (c). Update the header and the bundle copy. | `spec.md` declines a chained command "even when every part names W" and an operand outside W. AC-10 states that the leg keeps the deny when any condition fails, and that a command chained with a session-root segment is denied. The input is unusual, the leg is documented as a policy-level control, and the effect is limited. It is still an allow decision for a call that the gate denied before this branch, which is the standard that the first review applied to F1. The docs-estate, cleanup, release, and foreign-repository legs of the same gate decline every backslash. | Code trace, not executed: see "Trace of F3" below |
| Info | `.claude/hooks/hook-command-payload.ps1` | `ConvertTo-CommandLineNormalizedText` | The shared reader replaces a backslash and a line break with a space, also when that backslash is itself escaped. This is the origin of F3 (a). The file is not changed by this branch. | Record it as a separate item. Do not change the shared reader in this branch, because many gates use it. | The defect affects every gate that counts commands with this reader, so its correction needs its own review. | Regular expression `\\\r?\n` in that function |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1` | `-m`/`-F` handling | `git commit -am 'a > b'` and `git commit --message='a > b'` are declined, although the bracket is quoted. | None required. The deny text names the accepted forms. | A false deny is the safe side. | Code read, lines 184 to 189 |
| Info | `scripts/dev-tools/Invoke-TaskTrial.ps1` | default `RunProcess` | Standard error is merged into the output. A Git warning during `git status` therefore counts as an uncommitted change, and one during `rev-list` ends the command with exit 1. | None now. Separate the streams if a live trial shows such a warning. | The result is a fallback or a stop, and no work is lost. | Code read |
| Info | `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | whole file | 507 lines, above the 500-line guidance and below the 700-line tier. | None. | No finding is defined at this tier; it is stated for information only. | Logical line count |

One Blocking finding. No changed covered file reaches the 700-line tier.

### Status of the first review

| Earlier row | Status | Evidence |
|---|---|---|
| F1, repeated quoted value with a redirection | Corrected | `MaskedText -match '[<>]` with the `#` check, line 163; five new denied cases; `fail-before.F1.2027-01-01T15-47.md` |
| F2, check-off before the merge | Corrected | `Get-TaskTrialNextStep`, result `routine`, task with a branch; new assertions; `fail-before.F2.2027-01-01T15-52.md` |
| Minor, attached absolute path | Corrected | Line 191; denied case for W's sibling and accepted case inside W |
| Minor, skill wording on the check-off | Corrected | Item 2 of the S5 order and the Trial B paragraph; contract test rejects the earlier sentences |
| Minor, wrong file in row R-051 | Corrected | `ac-reconciliation.2027-01-01T16-33.md`, line 92 |

### Trace of F3

An execution of the predicate was planned as in the first review. A hook refused that command (`PREIMPLEMENTATION_GATE_BLOCKED: TARGET_WORKTREE_NOT_DERIVABLE`, and five further gate messages about text inside the probe). It was not repeated in another form. The result therefore rests on reading the code. For case (a), with W as the absolute trial worktree:

1. `ConvertTo-CommandLineNormalizedText` matches the second backslash and the line break and writes a space. The text is now `git -C W commit -m x\ git add b.ps1`.
2. `Read-CommandLineSegment` reads the backslash and the space as an escape pair. It meets no delimiter and returns one record that is balanced and literal.
3. The masked text has no angle bracket and no word that starts with `#`.
4. The tokens are `git`, `-C`, `W`, `commit`, `-m`, `x\`, `git`, `add`, and `b.ps1`. The form is `git -C commit`, `x\` is the message, and the last three are relative operands. The predicate returns true.
5. Earlier in the gate, `Get-OrchestrationGateCommandTargetOperand` uses the same reader and returns only W, so the target is not ambiguous and the leg is reached.

In a POSIX shell, two backslashes are one literal backslash, and the line break ends the command.

For case (b), the token is `\/<other>/x`. It does not match `^(?:/|[A-Za-z]:[\\/]|\\\\|~)`, so neither the gate nor the leg sees an absolute path. For case (c), the tokenizer opens a quoted part at an escaped quote, so the path is inside a token that starts with a backslash.

---

## Implementation Audit

### PowerShell implementation audit

#### What changed well

- The correction of F1 replaces a text search by the existing scanner and adds no second scanner.
- The correction of F2 is one branch in one function. The steps of a task without a branch are unchanged.
- Refusal remains the default for an unreadable input, an unknown signal, a placeholder path, or an undeclared folder.
- Settlement decides from Git which branches are merged.
- The floor signals, signal names, and tier order come from the routing catalog.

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

- The gate suite in full, and the diff of the three suites that the remediation changed.
- The JUnit and coverage reports of the remediation gate, the final gate artifacts, both fail-before proofs, and the three remediation task checks.

### Quality assessment prompts

- **Determinism:** no clock, random value, network, or real process.
- **Isolation:** one suite for each unit.
- **Speed:** the gate suite took 15.1 s and the five command suites of the gate run 7.3 s (JUnit report).
- **Diagnostics:** case names in `-Because`.
- **Gap:** no denied case has a backslash, so full line coverage does not reveal F3.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read; the recorded leak scan has 0 failures |
| No unsafe subprocess or command construction | PASS | Argument array; validated branch names |
| Input validation at boundaries | PARTIAL | F3 in the command predicate; all other inputs are validated |
| Error handling remains explicit | PASS | Exit codes 0 to 3 have one meaning each |
| Configuration / path handling is safe | PARTIAL | F3 (b) and (c); otherwise absolute paths and ordinal comparison |
| Committed work is not lost | PASS | F2 is corrected in the steps and in the skill |

---

## Research Log

No external research was required.

---

## Verdict

The remediation corrected both earlier findings with fail-before proof. One further input class of the same predicate contradicts the specification. Correct F3 before the pull request.
