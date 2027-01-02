# hook-reader-joins-lines-after-escaped-backslash (Spec)

- **Issue:** #1367
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 0.5 (see Amendment)
- **Work Mode:** full-bug (this file is the sole acceptance-criteria source)

Notation: `BS` is one backslash, `LF` a line feed, `CRLF` a carriage return and a line feed. A "run" is the maximal sequence of backslashes directly before a line break. "Today" is the code of `main` before this change.

## Context

- The shared command reader of the enforcement hooks joins two lines whenever the first ends in a backslash. It does not check whether that backslash is itself escaped. A POSIX shell runs the second line as its own command, so a gate evaluates text that differs from what runs.
- Impact: a governed command on the second line is read as operands of the first command and is admitted. Severity is Medium (`issue.md`).
- Some gates prove one target and then admit the whole text. Today's join hides this in a few spellings, so a correct reader alone would remove correct denials there.
- Environment: every host on which the hooks read POSIX command text. Found on Linux.
- Inputs: `research/research.2027-01-01T19-55.md` and `evidence/other/gate-measurement.2027-01-01T19-46.md`. "Measured" below refers to the second file unless another file is named; other findings are static. The files named under Amendment were added later.

## Amendment

### Version 0.5

- **Decision:** rule G3 also evaluates each push to main on its own when the first evaluation does not apply. The comparison of AC-21 needs positive controls, which show that the direct leg sees the mocked state.
- **Reason:** the review found two defects in the version 0.4 implementation. A push to main from `/int` followed by a merge or pull in `/plain` after an even run lost its denial in both runtimes (F1). The recorded comparison did not show this, because the direct leg never applied in its harness (F2).
- **Evidence:** `remediation-inputs.2027-01-02T01-37.md` and Appendix B of `policy-audit.2027-01-02T01-37.md`.
- **Consequential edits:** G3, both command tables, the accepted effects, the file sizes, the test strategy, AC-21, AC-31, the risks, and the follow-ups. AC-38 is new. The follow-up about a push to main after a plain merge is removed, because G3 now denies that text. The boxes of AC-16, AC-17, AC-19, AC-21, AC-31, AC-32, AC-33, and AC-37 are cleared, because the correction changes the code or the tests that their evidence describes.

### Version 0.4

- **Decision:** this item also corrects the merge gate so that it admits at most one merge per text (G1, G2), and the reader keeps today's join for text with a backslash directly before CRLF (R3). The same principle is applied to the direct leg (G3) and the pull request author gate (G4), because the correction there is small and makes the gate stricter.
- **Reason:** execution stopped because the committed reader fix turned correct denials into allowances. A gate that proves one target and admits the whole text lost the denial once the reader reported two commands. The invariant "No correct denial becomes an allowance" is not relaxed.
- **Evidence:** `evidence/other/safety-stop-merge-gate.2027-01-01T21-19.md` (the lost denials) and `evidence/other/multi-merge-and-crlf-measurement.2027-01-01T21-56.md` (the measured rules, called "the multi-merge file" below).
- **Consequential edits:** scope, R1, R3, R4, R5, G1 to G4, the files to change, the test strategy, AC-1 to AC-6, AC-8, AC-16 to AC-19, AC-21, the risks, and the follow-ups. AC-22 onward are new.

### Version 0.3

Text that holds `<<` keeps today's join, because applying R1 there removed correct denials. Evidence: `evidence/other/safety-stop.2027-01-01T20-15.md` and `evidence/other/reader-variant-measurement.2027-01-01T20-23.md`.

## Repro & Evidence

- Text: `echo a BS BS LF <governed command>`, passed to `ConvertTo-CommandLineNormalizedText`.
- Expected: the line break stays and the reader reports two commands. Actual: the second backslash and the break become a space and the reader reports one command headed by `echo`.
- The result is deterministic. The measured gates in the table under Gate cases admit this form today. Codex gates were not measured for that table; they load the byte-identical reader.
- `pwsh -NoProfile -Command 'Set-Location C:BS LF poetry install'` is also admitted today, and so is the same text with `pytest tests` (measured).
- With a session that proves pull request 99 only, the merge gate admits today a text that merges 99 and then 12, separated by a plain line break (multi-merge file).

## Scope & Non-Goals

- In scope: `ConvertTo-CommandLineNormalizedText` with its help text; the gate scripts, for exactly the rules G1 to G4; the copies listed under Files to change; and regression tests.
- Out of scope: any other change to a gate script, settings, permissions, hook registrations, manifests, dependency lists, skills, rules, `CLAUDE.md`, and `AGENTS.md`. No new production file is needed.
- No ledger entry is needed, because no gate or evidence requirement is reduced.
- Out of scope: every item under Follow-ups. A remaining wrong reading or admission listed there is a known limitation of this change, not a gap in it.

## Root Cause Analysis

- Confirmed: `[regex]::Replace($CommandText, '\\\r?\n', ' ')` matches the last backslash of any run without counting the run. The scanner `Read-CommandLineSegment`, which runs afterwards, already consumes a backslash together with the next character and is correct.
- The same expression ignores quoting, so it also rewrites single-quoted text, which a shell passes on literally.
- Confirmed: the merge gate resolves one pull request number for the whole text and checks only that number. The direct leg resolves only the target of the first merge or pull, and reads the target of a push to main only when the text holds no merge or pull. The pull request author gate reads only the first command.

## Proposed Fix

### Reader rules

R1 and R2 apply to text to which the first part of R3 does not apply.

- **R1 Parity.** An odd run directly before LF is a continuation: the last backslash and the break become one space, and the other backslashes stay. An even run is not a continuation: the text and the break stay unchanged. This applies to unquoted text and inside double quotes.
- **R2 Single quotes.** A closed single-quoted span is copied unchanged. A single quote inside double quotes, or one preceded by an escaping backslash, does not open a span.
- **R3 Today's join and fail-closed fallback.**
  - **Today's join:** it applies to the whole text, unchanged, when the text holds `<<` or when a backslash stands directly before CRLF anywhere. Every backslash directly before LF or CRLF is replaced, together with the break, by one space, whatever the run length and the quoting. The output for such text is therefore identical to today's. This rule takes precedence over the fallback.
  - **Fallback, for all other text:** R1 alone applies, including inside single quotes, in two cases:
    - to the whole text, when the text holds a word-start `#`;
    - from an unclosed quote to the end of the text.

  A `#` is at a word start at the beginning of the text or directly after whitespace or one of `;`, `&`, `|`, `(`, `)`. `<<`, `#`, and the backslash before CRLF are tested on the raw text that the function receives, so an occurrence inside quotes also counts, and `<<` also covers here-strings and shifts.
- **R4 CRLF.** A run before CRLF gives today's output, whatever its length. Text that mixes runs before LF and runs before CRLF follows the CRLF rule as a whole. CRLF without a preceding backslash does not trigger the rule. dash and bash end the command at CRLF (measured), so this reading differs from the shell; it is a recorded limitation and a follow-up.
- **R5 PowerShell payloads.** The PowerShell adapter never joins payload text, so R2 keeps a single-quoted payload literal. A double-quoted payload is joined by the outer shell itself, so joining it is correct. In a single-quoted payload, an odd run under the fallback and any run in text under today's join are still joined as today (follow-up).

### Reading under R3

| Text | Odd run | Even run |
|---|---|---|
| Any text that holds `<<`, including heredoc bodies and delimiter lines | Joined, as today | Joined, as today, although a shell keeps the break |
| Any text with a backslash directly before CRLF, including its runs before LF | Joined, as today | Joined, as today, although a shell keeps the break |
| Comment, in other text | Joined, although a shell ends the comment at the break | Break kept, as in a shell |
| After an unclosed quote, in other text | Joined, as today | Break kept |

An apostrophe in a heredoc body or a comment therefore cannot make the reader lose its quote position and leave unjoined a continuation that is joined today. Today's join also keeps the denials that depend on it unchanged.

### Gate rules

The gate rules add denials and remove none. A text that the merge gate already denies for missing evidence may now carry the reason of G1 or G2 instead.

#### G1 One merge per text (merge gate, Claude and Codex)

A text in scope that holds more than one merge or enqueue action is denied. The reason starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_MULTIPLE_ACTIONS: ` and says that each merge must be its own command.

What counts as an action:

- each `gh pr merge` command in every spelling, with any method flag, `--auto`, `--admin`, or none. A `--disable-auto` command also counts once any action in the text is in scope;
- each `gh api` call on `pulls/<N>/merge`, whatever its method;
- each merge or enqueue mutation field of a `gh api` GraphQL call, counted separately: `mergePullRequest`, `enqueuePullRequest`, and `enablePullRequestAutoMerge`. A call that names such a mutation counts at least once;
- when the reader reports a matching command that is not structural, the written merge words of the text. The larger of this count and the structural count is used.

How the count is taken:

- Order and separator do not matter. The measured separators are LF, `;`, `&&`, `||`, `|`, `&`, `BS BS LF` with and without a blank before it, `BS BS CRLF`, CRLF, four `BS` before LF, and `&&` followed by LF.
- Wrapping does not matter for the measured wrapped forms: subshell, group, `sh -c`, nested `sh -c`, `eval`, `pwsh -Command`, command substitution, backticks, `timeout`, `env`, function body, redirection, heredoc into `sh`, here-string into `bash`, a variable run by `eval` or `sh -c`, `$GH` as the command word, `gh pr -R o/r merge`, and one GraphQL call with two mutations.
- The count is the largest over three readings of the line breaks: the text as the reader reads it; every backslash run before a break read as a break; and LF read by parity with every CRLF read as a break. The text is in scope when any of the readings is in scope.
- A text with only `--disable-auto` commands stays out of scope.

Place in the gate: the check runs after the review guard, which keeps its own reasons, and before every allow that follows it. It also runs before the out-of-scope allow for text that could hold a merge. Text in which the gate finds no merge words is admitted earlier, as today.

#### G2 Unreadable merge (merge gate, Claude and Codex)

A text in scope with no structural merge and no resolvable pull request number is denied. The reason starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_UNREADABLE_ACTION: `. Without this rule the gate falls back to the session evidence for another pull request. A structural merge without a number, such as `gh pr merge --merge`, is not affected. When both G1 and G2 apply, either reason is correct.

#### G3 Each direct merge and each push to main evaluated (direct leg, Claude and Codex)

An action of this rule is a `git merge`, a `git pull`, or a push to main. A push to main is a `git push` whose destination is `main`, or that carries `--all` or `--mirror`, as the leg reads it today.

When the first evaluation of the whole text does not apply and the text holds more than one action, each of them is evaluated alone, and the first evaluation that applies decides. The merges come first, then the pulls, then the pushes.

- A push to main from a fast-mode epic worktree is therefore denied with the stage X reason of the direct leg, whether it stands before or after a merge, a pull, or another push to main, and also when the target of the merge cannot be read.
- An action with the same target as the one that the first evaluation used may be skipped, because its evaluation gives the same result.
- The first evaluation is unchanged, so no denial is removed. For a text without a push to main, the recorded calls of the session root reader and the worktree listing are unchanged.
- The leg admits only a merge that is the whole text and never admits a push to main, so the repeated evaluation cannot admit a text.
- The planner fan-in route of #1331 requires exactly one merge that is the whole text, and is unchanged.

#### G4 One pull request command (pull request author gate, Claude only)

After the existing checks admit a text, it is denied when it holds more than one `gh pr create` or `gh pr edit` and at least one of them is a create or carries `--body` or `--body-file`. When the reader reports a matching command that is not structural, the written words are counted, and any `--body` in the text counts. The reason starts with `PR_AUTHOR_SKILL_BLOCKED: PR_AUTHOR_MULTIPLE_COMMANDS: ` and says that each command must be submitted on its own. Codex has no such gate.

### Commands that stay admitted

"Stays admitted" means that the new rules do not deny the text. The existing evidence requirements still apply. In these examples the session proves pull request 99.

| Gate | Command |
|---|---|
| Merge gate | `gh pr merge 99 --merge`, also with `--squash`, `--delete-branch`, `--auto`, or `--match-head-commit` |
| Merge gate | A single merge without a number, by URL, or with `-R` |
| Merge gate | `gh pr merge 99 --disable-auto`, and `--disable-auto` for two pull requests |
| Merge gate | One REST or GraphQL merge, also when the operation is named like the mutation |
| Merge gate | One merge inside `sh -c`, `bash -lc`, nested `sh -c`, `eval`, `pwsh -Command`, `env`, `timeout`, `nohup`, `time`, a subshell, a group, or a substitution |
| Merge gate | One merge split by a one-backslash continuation |
| Merge gate | One merge before or after `gh pr checks`, `gh pr view`, `gh run list`, `sleep`, `git fetch`, `git pull`, `echo`, or a GET of `pulls/99` |
| Merge gate | One merge with a `--body` or a heredoc that mentions another merge |
| Merge gate | Prose, `grep`, and commit messages that name merges |
| Direct leg | `git -C /plain merge x; git -C /int merge origin/main`, two merges in `/plain`, and two plain pulls |
| Direct leg | A push from `/plain` that is not a push to main, before or after a merge in `/plain` |
| Pull request author gate | Two label or title edits |
| Pull request author gate | One create with `git push` before it or `gh pr view` after it |

`/plain` is a worktree on a feature branch, and `/int` is a worktree on a fast-mode integration branch.

### Commands newly denied

| Rule | Text | Reason |
|---|---|---|
| G1 | Two merges of different pull requests, of which only one is proven | The other merge runs without evidence |
| G1 | Two merges of the same pull request, or two merges that are both proven | The gate resolves one number for one text; one merge per command is the simplest fail-closed rule |
| G1 | A merge together with `gh pr merge <N> --disable-auto`, in either order | The gate reads the number of the first match, so `--disable-auto` for 99 proved a merge of 12 |
| G1 | A merge together with any `gh api` call on `pulls/<N>/merge`, also a GET | The gate already governs that path whatever the method |
| G1 | A merge with a one-backslash continuation followed by the words of another merge | A shell runs one command, but the count also reads the text with the break kept, so that a join cannot hide a merge |
| G1 | A governed merge inside a text that the reader cannot read in full and that names a second merge in prose | The words are counted when a record is not structural |
| G2 | `$GH pr merge 99 --merge` | The command word is a variable, so the merge cannot be read |
| G2 | `gh pr merge 99 --merge # it's the merge` | The apostrophe in the comment leaves a quote unbalanced |
| G3 | `git -C /plain merge x; git -C /int merge --no-ff <sha>`, also with `BS BS LF` as the separator, and the same with two pulls | The second command alone is denied |
| G3 | `git -C /int push origin HEAD:main; git -C /plain merge x` and the same two commands in the other order, also with a pull in place of the merge | The push alone is denied |
| G3 | The same push beside a merge whose target cannot be read, such as `git -C $B merge y`, in either order, in a session outside the epic | The push alone is denied |
| G3 | `git -C /plain push origin main; git -C /int push origin HEAD:main` | The second push alone is denied |
| G4 | A create together with any edit, or two creates | The gate proves only the first command |
| G4 | A body edit together with any other edit | The gate proves only the first command |

Every command in this table that is admissible on its own is admitted again when it is written plainly and submitted on its own.

### Boundaries and invariants to preserve

- The reader function is idempotent, because the top-level path applies it twice.
- Its name, parameters, output type, null and empty handling, and `{}` quoting are unchanged, including for a `{}` directly before a continuation.
- Text with no backslash before a line break, text that holds `<<`, and text with a backslash directly before CRLF yield today's output.
- No correct denial becomes an allowance.
- A quoted-delimiter heredoc whose last body line ends in an escaped backslash stays denied as today, also when the command after it is not governed. That incorrect denial is kept.
- **Accepted effect.** Some incorrect denials disappear. The kinds recorded in `evidence/other/reader-variant-measurement.2027-01-01T20-23.md`, in the multi-merge file, and, for the push, in Appendix B of `policy-audit.2027-01-02T01-37.md` are:

  | Text that is no longer denied | Why the denial is incorrect |
  |---|---|
  | A single-quoted PowerShell payload with a run before LF inside the command | PowerShell passes the backslash on as an argument and ends the command at the break |
  | Three backslashes before LF inside the command | A backslash stays at the start of the next word, so the subcommand is a different word |
  | An even run directly after the last word of the command, or `#` or `{}` attached to that word | The last word is a different word, so the subcommand is a different one |
  | A push with an even run directly after the pushed reference, such as `HEAD:main BS BS` without the blank | The pushed reference is a different word, not `main` |
  | The governed words inside one quoted word that no shell runs, or in a redirection target | The words are data, not a command |
  | The governed words in a comment | A shell does not run a comment |
  | A merge whose own text names no readable pull request number, such as `12BS` or a number on the next line | The gate admits that merge on its own |
  | An admissible `gh pr create` followed by an `echo` or `gh pr view` line and a comment with an apostrophe | The create is admissible and the other commands are not governed |

  For AC-21, a command counts as governed when its gate denies it on its own in the same state. A denial that arises only because the join adds the words of the next line to an admissible command, such as a second target path, is incorrect; without it the text is decided like the same two commands separated by a plain line break.

### Files/modules to change

The change covers 18 copies. Each bundle copy equals its source.

| File | Rules | Directories |
|---|---|---|
| `hook-command-payload.ps1` | R1 to R5 | all four below |
| `enforce-epic-merge-gate-command.ps1` | G1 and G2 (new function) | all four below |
| `enforce-epic-merge-gate-direct.ps1` | G3 | all four below |
| `enforce-epic-merge-gate.ps1` | G1 and G2 (calls) | all four below |
| `enforce-pr-author-skill.ps1` | G4 | the two Claude directories below |

The directories are:

- `.claude/hooks/` (Claude)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/` (Claude bundle)
- `.codex/hooks/`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/` (Codex bundle)

The reader, the command helper, and the direct helper are byte-identical in all four directories before and after the change. The Claude and the Codex merge gate differ from each other, and each equals its bundle copy.

The help `.DESCRIPTION` of the reader function must state R1 to R3. The other consuming gates receive the reader fix through the function and need no edit.

### Technical specifications

- Reader: one string, possibly null or empty, in; one string out. No configuration key, log output, feature flag, or dependency is added. Errors are handled as today.
- New gate functions: pure text logic that uses the existing command reader, with no file, process, or network access of their own. G3 uses the existing readers of the direct leg.
- Performance: no timing target is set.
- Rollback: revert the listed files in every copy. Do not revert a gate rule while the reader fix stays, because correct denials would then be lost.

## Assumptions, Constraints, Dependencies

- Line limits for each copy: the reader, the Claude merge gate, and the Codex merge gate at most 500 lines; the direct helper below 700. `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` enforces the 500 limit for Codex hooks.
- Sizes after version 0.4 was implemented: the reader 499 lines, the Claude merge gate 499, the Codex merge gate 477, and the direct helper 693. The push evaluation of version 0.5 must therefore reuse or simplify the existing loop of the direct helper.
- Compatibility: Windows and Linux hosts run the same code. Tests compose every line break as an escape sequence, so checkout line endings cannot change a case.
- External dependencies: none.

## Test Strategy

- Edited, created by this branch: `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1`, with the reader cases on the Claude and Codex copies. The CRLF cases change to today's output.
- Edited where needed, created by this branch: `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1`, with the gate cases on each runtime that has the gate. Each gate has the faulty text, a one-backslash continuation control, and an ungoverned control. The heredoc control cases cover the gates named in their table.
- New test files cover G1 to G4, with the full decision of each gate, on each runtime that has the gate. They hold the newly denied texts and the texts that stay admitted.
- The push cases of G3 have their own test files, one in `tests/scripts/claude-hooks/` and one in `tests/scripts/codex-hooks/`.
- The reader gate cases are run against the unfixed reader first. The G1 to G4 denial cases are run against the gate scripts without the new rules first, and the push cases of G3 against the direct helper without the push evaluation. Each failing run is recorded under `evidence/regression-testing/`. Control cases pass in those runs, because their decision does not change.
- The decisions of today's code and the changed code are compared over a recorded set of texts, and each lost denial is read and explained (AC-21). Before a comparison counts, positive controls show that each gate, with the mocked state of the harness, denies a text that it must deny.
- Tests mock the checkpoint and main-checkout readers named in the research, start no governed command, and create no temporary files.
- Toolchain: PowerShell format, analyze, and test in order, restarted after any change.

### Existing test files

Existing test files of `main` are not changed, with one exception. If an existing test row asserts that a text G1 to G4 denies is admitted, only the expected value of that row may be updated, and a test that selects rows by expected value may be narrowed so that it covers the same rows as before. The reason is recorded in the evidence folder.

The exception does not cover the following files. Other items change them, so this item must not write them:

- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`
- `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Cases.Helpers.ps1`
- `tests/scripts/claude-hooks/EpicMergeGateDirectPlanner.Observation.Tests.ps1`
- `tests/scripts/claude-hooks/hook-command-parser.AcceptanceCases.Tests.ps1`
- `tests/scripts/codex-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`

### Gate cases

Each governed command is the second line after `echo a BS BS LF`, unless a full text is given. The spellings are ones admitted today; plain `git commit` and `gh issue create` are already denied and must not be used as proof of the fix.

| Gate | Governed command | Runtimes | Basis |
|---|---|---|---|
| `enforce-pr-author-skill` | `gh pr create` without a body file | Claude | Measured |
| `enforce-orchestration-preimplementation-gate` | `git -C /tmp/x commit -m x` | Claude, Codex | Measured on Claude |
| `enforce-epic-merge-gate` | `gh pr merge 12 --merge` | Claude, Codex | Measured on Claude |
| `enforce-epic-worktree-removal-gate` | `git worktree` removal of `/tmp/x` | Claude, Codex | Measured on Claude |
| `enforce-parallel-worktree-removal-gate` | `git worktree` removal of `/tmp/x` | Claude | Measured |
| `enforce-worktree-poetry-venv` | `poetry install` with an outside `VIRTUAL_ENV` | Claude, Codex | Measured on Claude |
| `enforce-test-execution-policy` | `pytest tests` | Claude, Codex | Measured on Claude |
| `enforce-promotion-mcp-only` | `gh -R o/r issue create` | Claude, Codex | Measured on Claude |
| `enforce-epic-merge-gate-direct` | a direct `git merge` in the gate's scope | Claude, Codex | Static |
| `enforce-epic-merge-gate-review` | full text `gh pr merge --merge --body x BS BS LF 42` | Claude, Codex | Static |

### Heredoc control cases

Each full text is denied before and after the fix. These cases protect today's denials; they are not proof of the fix. In each text the run directly follows the preceding word or delimiter, and in the third text the operator is attached to `create`.

| Gate | Full text | Runtimes | Basis |
|---|---|---|---|
| `enforce-worktree-poetry-venv` | `poetry install <<'EOF'BS BS LF x LF EOF BS`, with an outside `VIRTUAL_ENV` | Claude, Codex | Measured in the safety-stop file of version 0.3 |
| `enforce-worktree-poetry-venv` | `poetry install <<EOF BS BS LF x LF EOF BS`, with an outside `VIRTUAL_ENV` | Claude, Codex | Measured in the safety-stop file of version 0.3 |
| `enforce-promotion-mcp-only` | `gh issue create<<-"EOF" LF x BS BS LF EOF` | Claude, Codex | Form described in the reader-variant file; the test confirms the denial on the unfixed reader |

### Safety-stop cases

Each text is denied today, was admitted or unrecognized with the committed reader fix alone, and must be denied or recognized after this change. The session proves pull request 99 and nothing proves 12. In each text the run directly follows the preceding word, except where a blank is stated.

| Label | Full text | Closed by |
|---|---|---|
| N1 | `gh api -X PUT repos/o/r/pulls/12/merge -f commit_title=a` BS BS LF `gh pr merge --merge` | G1 |
| N3 | N1 with CRLF in place of LF | G1 and R3 |
| N4 | N1 with `gh pr merge 99 --merge` as the second line | G1 |
| M1 | `gh api -X PUT repos/o/r/pulls/12/merge` BS BS LF `gh pr merge --merge` | G1 |
| M3 | `gh pr merge 12 --body x` BS CRLF `--disable-auto`, a blank, BS BS LF `--squash` | R3 |
| P8 | `git -C /tmp/w` BS BS CRLF `commit`, a blank, BS CRLF `git -C /tmp/w commit -m x` BS BS LF `commit` | R3 |

P8 is a case of the preimplementation gate. It is recognized when `Test-ImplementationCommand` returns true.

## Acceptance Criteria

Every criterion, including AC-21, is verified locally except AC-20, which depends on CI. In AC-1 to AC-4 and AC-6, "other text" is text without `<<` and without a backslash directly before CRLF.

- [x] AC-1: For unquoted other text, runs of one and three backslashes before LF each become the run without its last backslash, followed by one space in place of the break.
- [x] AC-2: For unquoted other text, runs of two and four backslashes before LF are returned unchanged with the break, and the reader reports the next line as a separate command.
- [x] AC-3: Inside double quotes in other text, runs of one to four backslashes before LF give the same results as AC-1 and AC-2 for the normalized text.
- [x] AC-4: In other text with no fallback trigger, a closed single-quoted span holding runs of one to four backslashes before LF is returned unchanged. A single quote inside double quotes and an escaped single quote do not open a span.
- [x] AC-5: The output equals the output before the change, for odd and even runs, unquoted, inside double quotes, inside single quotes, and when a word-start `#` is also present, in two kinds of text: text with `<<` anywhere, including inside quotes and as a here-string or a shift; and text with a backslash directly before CRLF anywhere, including text that also holds runs before LF. CRLF without a preceding backslash does not trigger this rule. In other text, with a word-start `#` at the text start and after whitespace, `;`, `&`, `|`, `(`, and `)`, odd runs before LF are joined and even runs are unchanged, including inside single quotes. A `#` inside a word does not trigger the fallback.
- [x] AC-6: In other text, after an unclosed single quote and after an unclosed double quote, odd runs before LF are joined and even runs are unchanged to the end of the text, while a closed single-quoted span before the unclosed quote is returned unchanged.
- [x] AC-7: A governed command continued with one backslash stays denied when it follows a heredoc whose body holds an apostrophe, and when it follows a comment that holds an apostrophe.
- [x] AC-8: Applying the function to its own output returns the same text for every reader case in AC-1 to AC-6, including the CRLF cases and the mixed LF and CRLF cases.
- [x] AC-9: Null and empty input, text with no backslash before a line break, and `{}` placeholder text, including `{}` before a continuation, yield the same output as before the change.
- [x] AC-10: For each gate in the Gate cases table with basis "Measured" or "Measured on Claude", the listed text is now recognized as governed and denied, or classified as governed by the function that decides the denial, in every runtime listed for the gate.
- [x] AC-11: `enforce-epic-merge-gate-direct` recognizes the direct `git merge` on the second line in both runtimes.
- [x] AC-12: `enforce-epic-merge-gate-review` binds no PR number for `gh pr merge --merge --body x BS BS LF 42` in both runtimes.
- [x] AC-13: The gate cases for AC-10 to AC-12 fail against the unfixed reader, and that run is recorded under `evidence/regression-testing/`.
- [x] AC-14: The single-quoted payloads `pwsh -NoProfile -Command 'Set-Location C:BS LF poetry install'` and the same text with `pytest tests` are recognized as governed by the Poetry and test-execution gates in both runtimes.
- [x] AC-15: For each gate in the Gate cases table, a governed command continued with one backslash that is denied today stays denied, and the ungoverned control is not denied. Each text in the Heredoc control cases table is denied with the unfixed and with the fixed reader in every runtime listed.
- [ ] AC-16: The full PowerShell suite passes. No test file of `main` is changed, except the expected value of a row that admitted a text G1 to G4 deny, and a row selection narrowed so that a test covers the same rows as before, each with the reason recorded, and no file listed as not writable under Existing test files is changed.
- [ ] AC-17: Every copy listed under Files to change equals its bundle copy; the reader, the command helper, and the direct helper are byte-identical in every directory listed there; the reader and both merge gates have at most 500 lines and the direct helper fewer than 700; and the reader function help states R1 to R3.
- [ ] AC-18: For every changed production file, line coverage is at least 85% for each measured copy and does not drop from the baseline, and every changed executable line is covered.
- [ ] AC-19: The branch diff changes no production file other than the copies listed under Files to change, adds no production file, and changes no settings permission, hook registration, manifest, dependency list, skill, rule, `CLAUDE.md`, or `AGENTS.md`.
- [ ] AC-20 (CI-dependent): The required CI checks, including the PowerShell tests on Windows and Linux where CI runs them, pass on the pull request head.
- [ ] AC-21: In the recorded comparison of today's code and the changed code, which covers the gate classifications and the full decisions of the merge gate and the direct leg in both runtimes and of the pull request author gate on Claude, no text whose governed command runs loses its denial, and each kind of denial that disappears is listed with the reason why it is incorrect. If a text whose governed command runs loses its denial, work stops and the change does not merge. The comparison of the direct leg counts only when positive controls in the same harness and state show, in both runtimes and for both codes, that `git -C /int push origin HEAD:main` alone and `git -C /int merge --no-ff <sha>` alone are denied with a reason of the direct leg; a failing control fails the comparison. Its texts include pushes to main in both orders with merges and pulls, and even runs at the end of a comment, after an option value, and after a redirection target. For every other gate in the comparison, the record states the positive control that was effective, and a comparison without one is repeated.
- [x] AC-22: In both runtimes, the merge gate denies a text with two actions for every kind of action listed under G1, including two mutation fields in one GraphQL call, also when the session proves one of the pull requests.
- [x] AC-23: In both runtimes, the merge gate denies a merge of 99 and a merge of 12 in both orders with each separator listed under G1.
- [x] AC-24: In both runtimes, the merge gate denies two merges in each wrapped form listed under G1.
- [x] AC-25: In both runtimes, the merge gate denies a merge together with a `--disable-auto` command in both orders.
- [x] AC-26: In both runtimes, a denial under G1 has a reason that starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_MULTIPLE_ACTIONS: ` and says that each merge must be its own command.
- [x] AC-27: In both runtimes, a text that the review guard denies keeps the reason of the review guard when it also holds more than one merge.
- [x] AC-28: In both runtimes, each merge gate row in the table Commands that stay admitted is admitted when the session proves pull request 99.
- [x] AC-29: In both runtimes, each G1 row in the table Commands newly denied is denied.
- [x] AC-30: In both runtimes, `pwsh -c 'gh pr merge 12 --merge BS LF --squash'`, `$GH pr merge 99 --merge`, and `gh pr merge 99 --merge # it's the merge` are denied when the session proves pull request 99 only, with a reason that starts with `EPIC_MERGE_GATE_BLOCKED: EPIC_MERGE_GATE_UNREADABLE_ACTION: `.
- [ ] AC-31: In both runtimes, each G3 text in the table Commands newly denied is denied with a reason of the direct leg. For a merge or pull, the stage named in the reason may differ from the one for that command alone, because the text is not one command. For a push to main, the reason is that of stage X.
- [ ] AC-32: In both runtimes, each direct leg text in the table Commands that stay admitted is admitted.
- [ ] AC-33: The existing tests of the planner fan-in route of #1331 pass unchanged in both runtimes.
- [x] AC-34: The pull request author gate denies each G4 text in the table Commands newly denied, also with `BS BS LF` between the commands, when the first command alone is admitted, with a reason that starts with `PR_AUTHOR_SKILL_BLOCKED: PR_AUTHOR_MULTIPLE_COMMANDS: `.
- [x] AC-35: The pull request author gate admits each of its rows in the table Commands that stay admitted when the single command is admissible.
- [x] AC-36: In both runtimes, the safety-stop texts N1, N3, N4, M1, and M3 are denied by the full merge gate decision, and P8 is recognized by `Test-ImplementationCommand`.
- [ ] AC-37: For each of G1 to G4, the denial cases that today's code admits fail against the gate scripts without the new rule, and that run is recorded under `evidence/regression-testing/`. The push cases of G3 fail against the direct helper without the push evaluation, and that run is recorded in the same place.
- [ ] AC-38: In both runtimes, by the direct leg and by the full merge gate, a push to main from `/int` is denied with the stage X reason of the direct leg in each of these texts:
  - before and after a merge in `/plain`, and before and after a pull in `/plain`, with `HEAD:main` and with `--all`;
  - before and after a merge whose target cannot be read, in a session outside the epic;
  - after a push to main from `/plain`;
  - before a merge and before a pull in `/plain`, with `BS BS LF` at the end of a comment, after an option value, and after a redirection target.

  A push from `/plain` that is not a push to main stays admitted before and after a merge in `/plain`. One admissible fast-mode merge alone is still admitted.

## Risks & Mitigations

| Risk | Mitigation |
|---|---|
| Quote tracking loses its position and leaves a continuation unjoined | R3, AC-5 to AC-7 |
| A changed heredoc or CRLF reading loses a correct denial | R3 keeps today's join for such text; AC-5, AC-15, AC-21, AC-36 |
| A gate proves one target and admits a second command that the reader now reports | G1 to G4, AC-21 to AC-25, AC-31, AC-34, AC-38 |
| A comparison reports a gate that its harness did not reach | Positive controls that fail the harness, AC-21 |
| A new gate rule blocks ordinary work | The table of commands that stay admitted; AC-28, AC-32, AC-35. A denied command is admitted when submitted plainly and alone |
| G3 changes the planner fan-in route | The first evaluation is unchanged; AC-33 |
| A copy is missed | AC-17 and the existing mirror tests |
| A test uses a text that was already denied | Gate cases table, AC-13, and AC-37 |
| A file exceeds its line limit | Compact the file without a change of behavior; do not add a helper file, which would need manifest entries |
| Another item changes the same test files | The list of files that are not writable; AC-16 |

## Rollout & Follow-up

The fix takes effect when the branch merges; destination repositories receive it with the next push-down. Agents must then submit each merge, and each pull request create or body edit, as its own command. The denial reason says so. No monitoring is needed.

### Follow-ups (out of scope, not made worse by this change)

Confirmed readings that stay as today:

- **Comment ending in one backslash:** the next command is joined to the comment, while a shell runs it.
- **Text that holds `<<`:** today's faulty join stays, so a governed command on the line after an even run is still admitted there.
- **Any run before CRLF:** joined, while dash and bash end the command (R4). A governed command after an even run before CRLF, or after any run before LF in the same text, is therefore still admitted as today, unless G1 counts more than one merge.
- **Any run before a quoted-delimiter heredoc terminator:** the terminator is joined, while a shell does not join it.
- **Heredoc delimiter word that holds a backslash:** the scanner keeps backslashes that a shell removes, so it can miss the terminator.
- **Balanced heredoc attached to the last word** (`gh issue create<<-"EOF"`): the reader takes the operator as part of the word, so the subcommand is hidden and the command is not recognized.
- **Empty wrapper word list:** `Add-CommandLineWrapperExpansion` fails with a parameter-binding error. This was seen equally with the unfixed and the changed reader.
- **Word split by a continuation** (`comBS LF mit`): joined with a space, while a shell joins with nothing.
- **Single-quoted PowerShell payload under R3:** an odd run is still joined under the fallback, and any run is still joined in text under today's join (R5).

Confirmed gate admissions that stay as today (multi-merge file):

- **Merges that the merge gate does not govern:** a merge after `if` or `then`, in a `for` loop, piped as text into `sh`, or given to `ssh`, `docker exec`, `sudo`, or `find -exec`.
- **One written merge that runs more than once** through `xargs`.
- **A selector held in a variable:** the merge is structural but its number is unknown, so the gate uses the session evidence.

Static findings, unmeasured:

- **Pull request author gate, short body flags:** the gate reads only `--body` and `--body-file`, so an edit with `-b` or `-F` appears to count as an edit without a body, today and under G4.
- **Parallel abandon gate, split option:** `--disposition BS LF abandon` appears to be allowed without the marker, because a stray backslash token separates the words.
- **Parallel abandon gate, marker on another line:** a `--confirm-abandon` on a different line appears to count for the same segment.
- **`validate-bash.ps1`, split phrase:** a blocked phrase split by a continuation, such as `rm BS LF -rf`, appears not to match.
- **ANSI-C quoting** (`$'...'`): an escaped quote inside it appears to desynchronize quote tracking in the reader and the scanner.
