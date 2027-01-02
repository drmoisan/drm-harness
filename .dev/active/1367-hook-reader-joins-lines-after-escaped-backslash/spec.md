# hook-reader-joins-lines-after-escaped-backslash (Spec)

- **Issue:** #1367 (closes with the stricter gate rules only; the reader defect continues in #1382)
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 1.0 (fallback B)
- **Work Mode:** full-bug (this file is the sole acceptance-criteria source)

Notation: `BS` is one backslash, `LF` a line feed, `CRLF` a carriage return and a line feed. A "run" is the group of backslashes directly before a line break. "Today" is the code of `main`. `/plain` is a worktree on a feature branch, and `/int` is a worktree on a fast-mode integration branch. In all examples of the merge gate the session proves pull request 99 only.

## Decision

- The shared command reader (`hook-command-payload.ps1`) is **not changed**. It equals `main`. The defect of the issue title is **not fixed** by this change. It continues in issue #1382.
- This change delivers only the stricter gate rules G1 to G4. They add denials and remove none.
- The main session chose this outcome on 2027-01-02, after every measured form of a corrected reader lost at least one correct denial. No other reading of line breaks is designed here.

> **Note of 2027-01-02 (main-session decision).** The reader defect continues in the new issue #1382, and the pull request of this change closes #1367 with the stricter gate rules only. This replaces the earlier decision to leave #1367 open. Records written before this note, including the reviews and the remediation inputs, still state the earlier decision.

### History

The stop records and measurements are in `evidence/other/`.

| Version | What was tried | What was lost | Evidence |
|---|---|---|---|
| Before 0.3 | The reader keeps the break after an even run | Denials in text with a heredoc (first safety stop) | `safety-stop.2027-01-01T20-15.md`, `reader-variant-measurement.2027-01-01T20-23.md` |
| 0.3 | The same, but text with `<<` is read as today | Denials of the merge gate, which proves one target for a text (second safety stop) | `safety-stop-merge-gate.2027-01-01T21-19.md`, `multi-merge-and-crlf-measurement.2027-01-01T21-56.md` |
| 0.4 | G1 to G4 added, and text with a backslash before CRLF is read as today | The denial of a push to `main` (F1). The comparison did not reach the direct leg (F2) | `policy-audit.2027-01-02T01-37.md` in this folder, Appendix B |
| 0.5 | G3 also evaluates each push to `main` | The denial of a text in which a comment ends in one backslash and hides a merge (third safety stop) | `safety-stop-direct.2027-01-02T03-12.md` |
| 0.6, 0.7 | Text with `#` is read as today, and payloads follow the outer text | The denial of a text in which only a payload forms the condition (last stop) | `preflight-limit.2027-01-02T06-35.md`, `safety-stop-payload-condition.2027-01-02T07-05.md` |

**Correction.** The comparison of 2027-01-01T23-55 reported that the direct leg lost no denial. That result has no basis, because its harness never reached the leg. It is not used.

## Context

- The reader replaces a backslash, an optional carriage return, and LF by one space. It does not count the run and does not regard quotes or comments. In `echo a BS BS LF <governed command>` a POSIX shell runs the second line as its own command, but the gates read it as operands of `echo` and admit it. This is the open defect.
- Separately, some gates prove one target and then admit the whole text. The merge gate resolves one pull request number. The direct leg resolves the target of the first merge or pull, and reads a push to `main` only when the text holds no merge or pull. The pull request author gate reads only the first command. A second command in the same text is therefore admitted without its own check, also with a plain `;` between the commands. G1 to G4 close this for commands that the reader reads separately. G1 also closes it across a run before a break; G3 and G4 do not (see Open items).

## Scope

- In scope: the gate scripts under Files to change, for exactly the rules G1 to G4, and their tests.
- Out of scope: the reader, every other hook file, settings, permissions, hook registrations, manifests, dependency lists, skills, rules, `CLAUDE.md`, and `AGENTS.md`. No production file is added. No ledger entry is needed, because no gate or evidence requirement is reduced.

## Gate Rules

A text that the merge gate already denies for missing evidence may now carry the reason of G1 or G2 instead.

### G1 One merge per text (merge gate, Claude and Codex)

A text in scope that holds more than one merge or enqueue action is denied. The reason starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_MULTIPLE_ACTIONS: ` and says that each merge must be its own command.

Actions:

- each `gh pr merge` command in every spelling, with any method flag, `--auto`, `--admin`, or none. A `--disable-auto` command also counts once any action in the text is in scope;
- each `gh api` call on `pulls/<N>/merge`, whatever its method;
- each field `mergePullRequest`, `enqueuePullRequest`, or `enablePullRequestAutoMerge` of a `gh api` GraphQL call. A call that names such a mutation counts at least once;
- when the reader reports a matching command that is not structural, the written merge words of the text. The larger count is used.

Count:

- Order and separator do not matter. The separators are LF, `;`, `&&`, `||`, `|`, `&`, `BS BS LF` with and without a blank before it, `BS BS CRLF`, CRLF, four `BS` before LF, and `&&` followed by LF.
- Wrapping does not matter for these forms: subshell, group, `sh -c`, nested `sh -c`, `eval`, `pwsh -Command`, command substitution, backticks, `timeout`, `env`, function body, redirection, heredoc into `sh`, here-string into `bash`, a variable run by `eval` or `sh -c`, `$GH` as the command word, `gh pr -R o/r merge`, and one GraphQL call with two mutations.
- The count is the largest over three readings of the line breaks: the text as the reader reads it; every run before a break read as a break; and LF read by parity with every CRLF read as a break. The text is in scope when any reading is in scope. G1 makes the second and third reading itself, so it denies two merges separated by `BS BS LF` although the reader joins them.
- A text with only `--disable-auto` commands stays out of scope.

Place: after the review guard, which keeps its own reasons, and before every allow that follows it, including the out-of-scope allow for text that could hold a merge. Text without merge words that the reader can read is admitted earlier, as today; text that it cannot read, such as an open quote, is in scope as today.

### G2 Unreadable merge (merge gate, Claude and Codex)

A text in scope with no structural merge and no resolvable pull request number is denied. The reason starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_UNREADABLE_ACTION: `. Without this rule the gate uses the session evidence for another pull request. A structural merge without a number, such as `gh pr merge --merge`, is not affected. When G1 and G2 both apply, either reason is correct.

### G3 Each direct merge and each push to main evaluated (direct leg, Claude and Codex)

An action of this rule is a `git merge`, a `git pull`, or a push to `main`. A push to `main` is a `git push` whose destination is `main`, or that carries `--all` or `--mirror`, as the leg reads it today.

When the first evaluation of the whole text does not apply and the text holds more than one action, each action is evaluated alone: merges first, then pulls, then pushes. The first evaluation that applies decides.

- A push to `main` from `/int` is denied with the stage X reason, whether it stands before or after another action, and also when the target of a merge cannot be read.
- An action with the same target as the first evaluation may be skipped, because its result is the same.
- The first evaluation is unchanged, so no denial is removed. For a text without a push to `main`, the recorded calls of the session root reader and the worktree listing are unchanged.
- The repeated evaluation cannot admit a text, because the leg admits only a merge that is the whole text. The planner fan-in route of #1331 is unchanged.

### G4 One pull request command (pull request author gate, Claude only)

After the existing checks admit a text, it is denied when it holds more than one `gh pr create` or `gh pr edit` and at least one of them is a create or carries `--body` or `--body-file`. When the reader reports a matching command that is not structural, the written words are counted, and any `--body` in the text counts. The reason starts with `PR_AUTHOR_SKILL_BLOCKED: PR_AUTHOR_MULTIPLE_COMMANDS: ` and says that each command must be submitted on its own.

### Commands that stay admitted

"Stays admitted" means that the new rules do not deny the text. The existing evidence requirements still apply.

| Gate | Command |
|---|---|
| Merge gate | `gh pr merge 99 --merge`, also with `--squash`, `--delete-branch`, `--auto`, or `--match-head-commit` |
| Merge gate | A single merge without a number, by URL, or with `-R`; one merge split by a one-backslash continuation |
| Merge gate | `gh pr merge 99 --disable-auto`, and `--disable-auto` for two pull requests; one REST or GraphQL merge, also when the operation is named like the mutation |
| Merge gate | One merge inside `sh -c`, `bash -lc`, nested `sh -c`, `eval`, `pwsh -Command`, `env`, `timeout`, `nohup`, `time`, a subshell, a group, or a substitution |
| Merge gate | One merge before or after `gh pr checks`, `gh pr view`, `gh run list`, `sleep`, `git fetch`, `git pull`, `echo`, or a GET of `pulls/99` |
| Merge gate | One merge with a `--body` or a heredoc that mentions another merge; prose, `grep`, and commit messages that name merges |
| Direct leg | `git -C /plain merge x; git -C /int merge origin/main`, two merges in `/plain`, and two plain pulls |
| Direct leg | A push from `/plain` that is not a push to `main`, before or after a merge in `/plain` |
| Pull request author gate | Two label or title edits; one create with `git push` before it or `gh pr view` after it |

### Commands newly denied

| Rule | Text | Reason |
|---|---|---|
| G1 | Two merges of different pull requests, of which only one is proven | The other merge runs without evidence |
| G1 | Two merges of the same pull request, or two merges that are both proven | The gate resolves one number for one text; one merge per command is the simplest fail-closed rule |
| G1 | A merge together with `gh pr merge <N> --disable-auto`, in either order | The gate reads the number of the first match |
| G1 | A merge together with any `gh api` call on `pulls/<N>/merge`, also a GET | The gate governs that path whatever the method |
| G1 | A merge with a one-backslash continuation followed by the words of another merge | The count also reads the text with the break kept |
| G1 | A merge inside a text that the reader cannot read in full and that names a second merge in prose | The words are counted |
| G2 | `$GH pr merge 99 --merge` | The command word is a variable |
| G2 | `gh pr merge 99 --merge # it's the merge` | The apostrophe leaves a quote unbalanced |
| G2 | Text with an open quote or an unresolved shell payload and no merge word, such as `echo a # it's`, in a session that holds merge evidence | The gate treats unreadable text as a possible merge. `main` denies it already in a session without evidence |
| G3 | `git -C /plain merge x; git -C /int merge --no-ff <sha>`, and the same with two pulls | The second command alone is denied |
| G3 | `git -C /int push origin HEAD:main; git -C /plain merge x` and the other order, also with a pull | The push alone is denied |
| G3 | The same push beside a merge whose target cannot be read, such as `git -C $B merge y`, in either order, in a session outside the epic | The push alone is denied |
| G3 | `git -C /plain push origin main; git -C /int push origin HEAD:main` | The second push alone is denied |
| G4 | A create together with any edit, two creates, or a body edit together with any other edit | The gate proves only the first command |

A command in this table that is admissible on its own is admitted again when it is written plainly and submitted on its own.

### Texts with a run, a comment, or CRLF

The reader of `main` decides these texts. G3 and G4 use only that reading.

| Text | Result |
|---|---|
| Two merges separated by `BS BS LF` or `BS BS CRLF` | Denied by G1 |
| One merge of 12 on the line after `echo a BS BS LF`, or after an `echo` line whose comment ends in one backslash | Admitted as today (open defect) |
| `pwsh -c 'gh pr merge 12 --merge BS LF --squash'` | Denied as today for missing evidence, not by G2, because the joined text names 12 |
| A merge in `/plain`, `BS BS LF`, then a merge in `/int` that is denied alone; the same with two pulls | Admitted as today (open item), because the leg reads one command |
| A push to `main` from `/int`, then `BS BS LF` after a comment, an option value, or a redirection target, then a merge or pull in `/plain` | Denied as today with the stage X reason, because the push stands first |
| An admissible label or title edit, `BS BS LF`, then a create without any body option, or a create or body edit with a valid body file | Admitted as today (open item), because the gate reads one edit |
| An admissible create or body edit whose body path ends the line, `BS BS LF`, then another create or edit | Admitted as today (open item), because the path is normalized and the gate reads one command |
| An admissible title edit, `BS BS LF`, then an edit with an inline `--body` | Denied as today for the inline body, not by G4 |
| Two commands separated by CRLF without a backslash | Two commands, so G1, G3, and G4 apply |

**The `if` block case.** An earlier version would have admitted `git -C /int push origin topic BS BS LF --mirror LF if true; then git -C /int merge --no-ff <sha>; fi`. With the reader of `main` this text stays denied as today, so nothing is admitted there.

## Files to Change

The change covers 14 copies of four files. Each bundle copy equals its source.

| File | Rules | Directories |
|---|---|---|
| `enforce-epic-merge-gate-command.ps1` | G1 and G2 | all four below |
| `enforce-epic-merge-gate-direct.ps1` | G3 | all four below |
| `enforce-epic-merge-gate.ps1` | G1 and G2 (calls) | all four below |
| `enforce-pr-author-skill.ps1` | G4 | the two Claude directories |

The directories are `.claude/hooks/`, its bundle `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, `.codex/hooks/`, and its bundle `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`. The command helper and the direct helper are identical in all four. The Claude and the Codex merge gate differ from each other.

Limits: the command helper, both merge gates, and the author gate have at most 500 lines, and the direct helper fewer than 700. The new functions are text logic without file, process, or network access of their own. Rollback: revert the listed files in every copy.

## Test Strategy

- Branch test files cover G1 to G4 with the full decision of each gate, on each runtime that has the gate. The two test files of the corrected reader are removed. A row that `main` admits only because of the join is removed and named in the evidence. A row that `main` denies for another reason keeps a denial, with that reason.
- The failing run of AC-37 and the comparison of AC-21 are recorded in the evidence folder.
- Tests start no governed command and create no temporary files. Every line break in a test is an escape sequence.

### Existing test files

Existing test files of `main` are not changed, with one exception. If an existing row asserts that a text G1 to G4 denies is admitted, only the expected value of that row may be updated, and a test that selects rows by expected value may be narrowed so that it covers the same rows as before. The reason is recorded in the evidence folder.

The exception does not cover the following files, because other items change them:

- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`
- `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1`
- `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Observation.Tests.ps1`
- `tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`

### Named texts

- In N1 to M3 each run directly follows the preceding word, except where a blank is stated. N1: `gh api -X PUT repos/o/r/pulls/12/merge -f commit_title=a` BS BS LF `gh pr merge --merge`. N3: N1 with CRLF in place of LF. N4: N1 with `gh pr merge 99 --merge` as the second line. M1: N1 without `-f commit_title=a`.
- M3: `gh pr merge 12 --body x` BS CRLF `--disable-auto`, a blank, BS BS LF `--squash`.
- L1, four lines: `echo a # c` and one BS; `git -C /int merge --no-ff <sha>`; `sh -c 'git -C /int push origin topic`, a blank, BS BS, then `'"`; `--mirror"`.

## Acceptance Criteria

AC-1 to AC-15 and AC-39 are withdrawn, because they describe the corrected reader, which this change does not deliver; their numbers are not used again. Every criterion below is verified locally except AC-20 and the CI to CI comparison of AC-18.

- [x] AC-16: The full PowerShell suite passes. No test file of `main` is changed, except under the exception stated under Existing test files, with the reason recorded, and no file listed there as not writable is changed.
- [x] AC-17: Each of the 14 copies under Files to Change equals its bundle copy, the command helper and the direct helper are byte-identical in the four directories, and the limits stated there hold.
- [x] AC-18: For every changed production file, line coverage is at least 85% for each measured copy and does not drop from the baseline, and every changed executable line is covered. The comparison with the baseline is CI to CI.
- [x] AC-19: The branch diff changes no production file other than the 14 copies, adds no production file, and changes no settings permission, hook registration, manifest, dependency list, skill, rule, `CLAUDE.md`, or `AGENTS.md`.
- [x] AC-20 (CI-dependent): The required CI checks, including the PowerShell tests on Windows and Linux where CI runs them, pass on the pull request head.
- [x] AC-21: In the recorded comparison of `main` and the changed code, for the full decisions of the merge gate and the direct leg in both runtimes and of the pull request author gate on Claude, no text changes from denied to allowed. Positive controls for each gate are effective in the same state on both sides. Every newly denied kind is listed with its rule. One text that changes from denied to allowed stops the work.
- [x] AC-22: In both runtimes, the merge gate denies a text with two actions for every kind of action listed under G1, including two mutation fields in one GraphQL call, also when the session proves one of the pull requests.
- [x] AC-23: In both runtimes, the merge gate denies a merge of 99 and a merge of 12 in both orders with each separator listed under G1.
- [x] AC-24: In both runtimes, the merge gate denies two merges in each wrapped form listed under G1.
- [x] AC-25: In both runtimes, the merge gate denies a merge together with a `--disable-auto` command in both orders.
- [x] AC-26: In both runtimes, a denial under G1 has a reason that starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_MULTIPLE_ACTIONS: ` and says that each merge must be its own command.
- [x] AC-27: In both runtimes, a text that the review guard denies keeps the reason of the review guard when it also holds more than one merge.
- [x] AC-28: In both runtimes, each merge gate row in the table Commands that stay admitted is admitted when the session proves pull request 99.
- [x] AC-29: In both runtimes, each G1 row in the table Commands newly denied is denied.
- [x] AC-30: In both runtimes, `$GH pr merge 99 --merge` and `gh pr merge 99 --merge # it's the merge` are denied with a reason that starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_UNREADABLE_ACTION: `.
- [x] AC-31: In both runtimes, each G3 text in the table Commands newly denied is denied with a reason of the direct leg. For a merge or pull the stage may differ from the one for that command alone. For a push to `main` the reason is that of stage X.
- [x] AC-32: In both runtimes, each direct leg text in the table Commands that stay admitted is admitted.
- [x] AC-33: The existing tests of the planner fan-in route of #1331 pass unchanged in both runtimes.
- [x] AC-34: The pull request author gate denies each G4 text in the table Commands newly denied, when the first command alone is admitted, with a reason that starts with `PR_AUTHOR_SKILL_BLOCKED: PR_AUTHOR_MULTIPLE_COMMANDS: `.
- [x] AC-35: The pull request author gate admits each of its rows in the table Commands that stay admitted when the single command is admissible.
- [x] AC-36: In both runtimes, the texts N1, N3, N4, M1, and M3 are denied by the full merge gate decision.
- [x] AC-37: For each of G1 to G4, including the push cases of G3, the denial cases that `main` admits fail against the gate files of `main` with the unchanged reader, and that run is recorded under `evidence/regression-testing/`.
- [x] AC-38: In both runtimes, by the direct leg and by the full merge gate, a push to `main` from `/int` is denied with the stage X reason in each of these texts: (a) before and after a merge in `/plain`, and before and after a pull in `/plain`, with `HEAD:main` and with `--all`; (b) before and after a merge whose target cannot be read, in a session outside the epic; (c) after a push to `main` from `/plain`; (d) before a merge and before a pull in `/plain`, with `BS BS LF` at the end of a comment, after an option value, and after a redirection target, which are denied today already. A push from `/plain` that is not a push to `main` stays admitted before and after a merge in `/plain`. One admissible fast-mode merge alone is still admitted.
- [x] AC-40: In every directory that holds them, `hook-command-payload.ps1`, `enforce-orchestration-preimplementation-gate-classify.ps1`, `test-execution-command-form.ps1`, `validate-bash.ps1`, and `enforce-orchestration-preimplementation-gate-targets.ps1` equal `main`.
- [x] AC-41: In both runtimes, `gh pr merge 99 --merge`, alone in its command, stays admitted under the existing evidence conditions, and the same merge of 12 stays denied.

## Risks, Rollout, and Open Items

Main risks: a denial is lost in spite of the unchanged reader (AC-21 stops the work); a comparison reports a gate that it did not reach (the controls of AC-21); a new rule blocks ordinary work (AC-28, AC-32, AC-35, AC-41); a copy is missed (AC-17, AC-40). The pull request body also states that the reader defect is not fixed and continues in #1382.

The rules take effect when the branch merges; destination repositories receive them with the next push-down. Agents must then submit each merge, and each pull request create or body edit, as its own command.

Open items, all unchanged by this work:

- **The reader defect (issue #1382).** A command after an even run, after a comment that ends in a backslash, or after a backslash before CRLF is read as part of the command before it. Direction that the measurements support: evaluate each text in today's reading and in a corrected reading, and deny when one of them is denied. Details are in `evidence/other/follow-up-issue-text.2027-01-02T07-15.md`.
- **G3 and G4 across `BS BS LF`.** The admitted rows of the table Texts with a run, a comment, or CRLF.
- **Other wrong readings.** A heredoc terminator that is joined; a heredoc delimiter word with a backslash; a balanced heredoc attached to the last word; a word split by a continuation; a single-quoted PowerShell payload, which is joined although PowerShell does not join it; and a parameter-binding error for an empty wrapper word list.
- **Merges that the merge gate does not govern.** A merge after `if` or `then`, in a `for` loop, piped as text into `sh`, or given to `ssh`, `docker exec`, `sudo`, or `find -exec`; one written merge that runs more than once through `xargs`; and a selector held in a variable.
- **Static findings, not measured.** The author gate does not read `-b` and `-F`. In the parallel abandon gate, a split `--disposition` option and a `--confirm-abandon` on another line appear to be misread. `validate-bash.ps1` appears to miss a blocked phrase split by a continuation. ANSI-C quoting appears to desynchronize quote tracking.
