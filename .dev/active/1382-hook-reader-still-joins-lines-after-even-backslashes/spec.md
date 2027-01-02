# 2027-01-02-hook-reader-still-joins-lines-after-even-backslashes (Spec)

- **Issue:** #1382
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 0.3
- **Work Mode:** full-bug (this file is the only source of the #1382 acceptance criteria)

## Context
The shared command reader of the enforcement hooks replaces each backslash that stands directly before a line break, and the break, by one blank. It does not count the backslashes and does not regard quotes, comments, or CRLF. A POSIX shell joins two lines only after an odd run. After an even run the shell runs the next line as its own command, and the gates read that command as arguments of the first one.

The work on #1367 tried corrected readings that replaced the reading of today. Each lost at least one correct denial, so it delivered only stricter gate rules (PR #1374). This change adds a second reading and keeps the first.

Notation: BS is one backslash, LF a line feed, CRLF a carriage return and a line feed. A run is the group of backslashes directly before a line break. T is the command text and T' is its shell reading. `SCRATCH` is the scratch directory of the issue. "The research" is `research/research.2027-01-02T17-10.md` in this folder.

Impact / Severity: Medium. All supported systems are affected, in the Claude and the Codex runtime.

## Combined Item
This item is delivered together with #1391: one plan, one child, and one pull request that closes both issues. "The #1391 spec" is `.dev/active/1391-ux-handoff-input-needs-orchestration-checkpoint/spec.md`. It is the source of the 4 acceptance criteria of #1391, which are checked off in that file.

The #1382 design and the #1391 design are unchanged. Only Phase 0, the `execution-environment` edit, the gates, and the final QA are shared.

Effect of #1391 on the comparison:

- The #1391 admission concerns a file-tool write. `Test-OrchestrationGateUxRecordPath` is reached only through `Test-ImplementationPath`. For a command text, the Claude gate never calls it. The Codex gate calls it only for the path of an `apply_patch` marker line (`*** Add File:`, `*** Update File:`, `*** Delete File:`, or `*** Move to:`) inside the command.
- The pattern change can therefore affect only a command text with such a marker line that names `handoff/handoff-input.json`. When neither T nor T' holds `handoff-input`, #1391 cannot change the decision. Execution verifies this for every text of the set by a recorded count of zero.
- The admitted write is a file-tool call and not a command text. It is not part of the comparison and is proven by the tests of #1391.
- The stop rule has no exception. A command text that changes from denied to allowed stops the work, whatever its cause.

## Repro & Evidence
Each text is `echo a BS BS LF` followed by the command.

| Gate | Second line | Runtimes |
|---|---|---|
| Merge gate | `gh pr merge 12 --merge` | Claude, Codex |
| Direct merge leg | `git -C /int merge --no-ff <sha>`, where `/int` is a fast-mode integration worktree | Claude, Codex |
| Pull request author gate | `gh pr create` without a body file | Claude |
| Preimplementation gate | `git -C /tmp/x commit -m x` | Claude, Codex |
| Worktree removal gates | `git worktree` removal of `/tmp/x` | Claude, and the epic gate on Codex |
| Poetry worktree gate | `poetry install` with an outside `VIRTUAL_ENV` | Claude, Codex |
| Test execution gate | `pytest tests` | Claude, Codex |
| Promotion gate | `gh -R o/r issue create` | Claude, Codex |

Three more wrong joins:

- Comment: in `echo a # c BS LF <command>` the shell ends the comment at the break and runs the command.
- CRLF: in `echo a BS CRLF <command>` the shell ends the command at LF and runs the second line.
- PowerShell payload: in `pwsh -Command 'Set-Location C:BS LF poetry install'` PowerShell does not join the lines.

Expected: in each of these forms the gate evaluates the command that the shell runs, and no denial of today is lost. Actual: the gate does not evaluate it, and the call is admitted when the joined text is admissible.

## Scope & Non-Goals
- In scope: the PreToolUse dispatcher of each runtime, the pr-author allowlist hook, one new helper in each hook tree, tests, bundle copies, pack manifests, and the dispatcher statement in the `execution-environment` skill.
- Out of scope:
  - Removal of the join of today (step 3 of the issue). Measured denials depend on it.
  - Commands after `if`, `then`, `do`, `else`, `!`, or `{` (part of step 1 of the issue): a separate follow-up.
  - Any change of a reader file (`hook-command-*.ps1` of today) or of a gate file, except the allowlist hook and the change of `enforce-orchestration-preimplementation-gate-ux-records.ps1` that the #1391 spec states.
  - Adding the Codex gates that are registered for `Bash` only to `shell_command`. The second run on `shell_command` covers only the hooks already registered for it.
- Known limits, unchanged from today, with no lost denial: a command formed only by concatenated quoted parts; a payload in `-EncodedCommand`; a heredoc delimiter word with an attached even run; comments inside `"$(...)"`; ANSI-C quotes; a command after `if`, `then`, `do`, `else`, `!`, or `{`; a plain line break after a comment with an apostrophe.
- Further limits of the added reading: a command supplied as an array gets no second run, and a hook that exceeds the host timeout does not block the call, as today.

## Root Cause Analysis
`ConvertTo-CommandLineNormalizedText` in `hook-command-payload.ps1` (both trees) matches `\\\r?\n` and replaces the match by one blank.

A correct count alone is not safe. Some denials of today exist only because of a wrong join and cover a second command that the gates do not see:

1. Text with `<<` or a backslash before CRLF: a corrected reading changed which lines belong to a heredoc or a command.
2. Comment: a comment hides a merge, and the join of a later even run adds `--mirror` to an admissible push and so denies the text.
3. Payload: the run or the CRLF forms only when quoted parts are joined, or inside `pwsh -EncodedCommand`.
4. `if` block: the gate does not see the merge after `then`. The text is denied only because the join adds `--mirror` to the push before it.

Of the 15 named direct texts of #1367 that are denied today, 6 are allowed when T' is evaluated alone. T' can therefore be added to T and never replace it.

## Proposed Fix

### Design summary (what changes where):
A new pure helper computes T' from T. It changes T only so that the unchanged reader no longer joins lines where a shell does not join them. Each runtime's PreToolUse dispatcher runs all matching hooks on T, as today. When that run gives no deny and T' differs from T, it runs them once more on the payload with T' as the command. The pr-author allowlist hook is registered outside the dispatcher and applies the same rule itself. The call is denied when either reading is denied.

### Boundaries and invariants to preserve:
1. Every deny on T stays a deny with the same output. No second run takes place after it.
2. The reader files and the gate files stay byte-identical, except the allowlist hook and the copies of `enforce-orchestration-preimplementation-gate-ux-records.ps1`, which change only as the #1391 spec states.
3. When the second run leaves no deny, defer, or ask, the output is byte-identical to the output of today.
4. There is at most one extra run for each tool call.
5. Only the decision uses T'. The command that the host executes is not changed.

### Dependencies or blocked work:
None. PR #1374 is merged. Commands after `if` and the other words above need a separate issue.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
This list covers #1382. The files of #1391 are listed in the #1391 spec.

- New: `.claude/hooks/hook-command-shell-reading.ps1` and an identical `.codex/hooks/hook-command-shell-reading.ps1`.
- Changed: `.claude/hooks/invoke-pretooluse-dispatch.ps1`, `.codex/hooks/invoke-pretooluse-dispatch.ps1`, `.claude/hooks/enforce-pr-author-command-allowlist.ps1`.
- Bundle copies: each new or changed hook file byte-identical under `extensions/drm-harness/resources/claude-customizations/` or `extensions/drm-harness/resources/codex-and-agents-customizations/`.
- Pack manifests: the helper path in `pack-manifests/core.json` of both bundles.
- Explicit Pester lists: the helper name in `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` and in `$SharedModuleNames` of `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1`. An omission there does not fail by itself.
- Documentation: the statement "PreToolUse dispatcher (#1159)" in the four copies of `execution-environment/SKILL.md` (`.agents/skills/`, `.claude/skills/`, and both bundles). It must state that a second run can take place, when it does, that a failure of the shell reading denies with `HOOK_DISPATCH_BLOCKED:`, and that a PreToolUse hook must tolerate a second run for one call. The shared source is edited once, for this statement and for the #1391 statement; then the harness generator is run.
- No change of a hook registration: both dispatcher registrations, both registries, and the frontmatter of `.claude/agents/pr-author.md` stay as they are. Section 4 of the research lists every check that was examined.

#### Functions/classes/CLI commands impacted:
Consumers of the reader by group. Section 2 of the research holds the full list with line numbers.

| Group | Disposition |
|---|---|
| Reader, scanner, and invocation helpers | unchanged; they read T, then T' |
| `validate-bash`, promotion gate, and preimplementation gate family | unchanged by #1382; second run through the dispatcher |
| Merge gate family (direct and review legs, docs-only, docs-complete) and pull request author gate | unchanged; second run through the dispatcher |
| Worktree removal, parallel abandon, test execution, Poetry worktree, and UX write boundary gates | unchanged; second run through the dispatcher |
| `enforce-pr-author-command-allowlist.ps1` | **changed**; evaluates T and T' itself |
| `enforce-model-routing-receipt-docs.ps1` | unchanged; Agent tool only, no second run |
| `.github/hooks`, `scripts`, skill scripts | do not use the reader |

#### Data flow and validation changes:
Trigger:

1. The tool is `Bash`, or on Codex also `shell_command`.
2. The first run gave no deny.
3. The command, read with the parser that the gates use (`ConvertFrom-Json`) and the same property access, holds a backslash directly before LF or CRLF. Otherwise there is no rewrite and no second parser.
4. T' differs from T.

Payload: only `tool_input.command` is replaced. The rebuilt payload is read back with the parser of the gates and must give exactly T'. Otherwise the call is denied.

Combination: each deny of the second run is copied, and a sentence that names the shell reading is added after its reason, so the token of the gate stays first. A `defer` or `ask` of the second run is kept. Its `allow` results and additional context are dropped. The unchanged join function combines the results.

Values: helpers that return a value (pull request number, selector, target path, runner name) follow the two-reading rule. No value crosses readings. Each run is one complete decision with its own values. When the verdicts differ, the call is denied. When both allow, each value was authorized in its own run, and the value of T' is the one that the shell uses. The issue asks for a denial when two results differ; here the result that is compared is the verdict of the gate, because a denial of two values that are each authorized would refuse a correct command and add no protection.

#### Error handling and logging updates:
- The whole second-reading step of each dispatcher (trigger, rewrite, payload, second run) fails closed. Any error returns a deny that starts with `HOOK_DISPATCH_BLOCKED:` and names the shell-reading step of #1382.
- A helper that cannot be loaded gives the dependency-failure deny of today.
- The allowlist hook loads the helper in a guarded statement. A load failure or a rewriter failure denies with `PR_AUTHOR_COMMAND_NOT_ALLOWED:`.
- An input payload that the parser of the gates cannot read keeps the behavior of today. One hook that throws inside a run gives no decision, as today.
- Trace output changes only when a second run took place.

#### Rollback/feature-flag considerations (if applicable):
No flag. #1382 and #1391 are in separate commits, so each part can be reverted alone. Reverting the #1382 commits restores the single reading, because #1382 changes no reader file and no gate file other than the allowlist hook. The shared `execution-environment` edit holds both statements; when one part is reverted, only its statement is restored there.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
"Break" means that the rewriter places one blank between the run and the line break, so that the reader no longer joins there. "Join" means that the text stays as it is.

1. Text without a backslash directly before LF or CRLF is returned unchanged.
2. A run before CRLF always breaks.
3. Outside quotes, an even run breaks and an odd run joins.
4. An unquoted `#` at the start of a word opens a comment that ends at the line break. A comment that ends in a run always breaks, for even and odd runs. Quotes in a comment do not open a quoted span. In such a comment, quote, substitution, grouping, and separator characters are replaced by blanks.
5. In double quotes, an odd run joins and an even run breaks.
6. Exception to rule 5: when the segment is led by a POSIX shell or `eval` and the span so far holds no `#`, backtick, or `$(`, a run whose length leaves the remainder 2 on division by 4 joins. The outer shell halves the run, and the inner shell joins the odd rest.
7. The content of a single-quoted span is rewritten by these same rules, to a nesting depth of 4.
8. Exception to rule 7: in a single-quoted payload of `pwsh` or `powershell`, every run breaks.
9. The body of a heredoc is rewritten by these same rules, to a nesting depth of 4. The terminator line stays as it is. `<<<` is not a heredoc.
10. When the heredoc delimiter is quoted, a run at the end of the last body line always breaks, so that the terminator line stays a line of its own.
11. Outside single quotes and comments, an odd run before a character other than a line break escapes that character. It does not open a quote or a comment.

#### Required configuration keys and defaults:
None.

#### Backward-compatibility expectations:
A new denial is permitted only in these classes: an even run, a comment that ends in a backslash, a backslash before CRLF, a PowerShell payload, and the same forms inside a nested shell payload or a heredoc. Rule 10 belongs to the heredoc class. A denial caused by an error of the second-reading step is a failure and not a command class.

#### Performance constraints (latency/throughput/memory):
- No second run without the trigger, and at most one extra run.
- The rewriter takes at most 1000 ms for a text of 100000 characters and for an adversarial text of 20000 characters.
- The median added time, end to end, is at most 1.0 s for texts below 1000 characters that cause a second run.
- These limits are checked by a recorded measurement, not by a unit test that reads a clock.

Values measured with the prototype on main 5dcb9339e, with equal process settings on both sides:

| Set | allow to deny | deny kept | deny lost |
|---|---|---|---|
| Real commands of this project: 25362 distinct, 12 with a backslash before a line break | 0 | all | 0 |
| Direct leg corpus, 5773 texts, both runtimes equal | 355 | 3024 | 0 |
| Merge corpus, 2472 texts | 44 | 1803 | 0 |
| Author corpus, 1375 texts, Claude | 132 | 690 | 0 |
| 20 named direct texts of #1367 | 3 | 15 | 0 |

A dispatcher run takes about 1.2 s. The second run added 0.24 s median and 0.48 s maximum for short texts, and about 1.0 s for the largest real text on Codex. The largest total was below 6 s. The rewriter took 67 ms for 92000 characters and 101 ms for an adversarial text of 21001 characters.

## Assumptions, Constraints, Dependencies
- Assumptions: hooks registered for `Bash` and `shell_command` tolerate a second run. The research (section 7) found no budget or approval state that a second run would consume. The test-execution hook only probes the machine lock.
- Constraints: the hook timeout is 600 s on Claude by the current documentation and 750 s on Codex. A timed-out hook does not block, so the added time stays limited. External reads of the gates can occur twice.
- External dependencies: none.

## Data / API / Config Impact
- User-facing changes: some calls in the classes above are newly denied, and the reason names the shell reading. #1391 newly admits one file-tool write.
- Data, migration, telemetry, and configuration: none.

## Test Strategy
Unit tests (Pester), in new files below the size limits, with the hook runner mocked, no process, and no temporary file:

- Helper, run against both copies: runs of length 0 to 4 with LF and CRLF, for each rule above, the depth limit, and unchanged text without a run.
- Dispatcher, each runtime: no second run after a deny, for another tool, without the trigger, or when T' equals T; second-run deny with the token first and the added sentence; `ask`, `defer`, context, and trace; an error at each part of the step; non-string command, duplicate keys, a lone surrogate, non-ASCII text, and unchanged other payload fields.
- Allowlist hook: `git log BS BS LF rm x`, `git log BS CRLF rm x`, and `git log # c BS LF rm x` are denied; `git log BS LF --oneline` and a `gh pr create` continued by BS LF are decided as today; helper and rewriter failures.

Comparison requirement for execution:

1. **Fixed text set.** Before any production file changes, commit the set to `evidence/baseline/` of this folder, with a SHA-256 value for each file. It is not changed afterward. It holds:
   - every named text in the records of #1367: the 20 named direct texts of `decision-comparison.2027-01-02T08-09.md`, which include the `if` block text; the merge-gate texts N1, N3, and N4 and the CRLF class; the heredoc-delimiter Poetry texts of `safety-stop.2027-01-01T20-15.md`; the twelve probes in Appendix B of `policy-audit.2027-01-02T01-37.md`; and the probe texts in Appendix B of `policy-audit.2027-01-02T08-57.md`;
   - the table of this issue, for each gate and runtime, including the direct leg;
   - the comment, CRLF, and `pwsh` forms of each governed command, and the same forms nested in `sh -c`, a substitution, and a heredoc;
   - the generated direct, merge, and author corpora.
2. **Sides.** Before is the tree of the merge base. After is the final tree of this change, not the prototype. Both use the same process settings, session state, and environment. No governed command is started.
3. **Controls.** In each process, on both sides and before any text, each governed command alone is denied with the token of its gate, and a harmless command is allowed. A failed control stops that process, and its results are not used.
4. **Stop rule.** One text that changes from denied to allowed stops the work, and the text is recorded. The work does not continue by changing the set.
5. **New denials.** Each text that changes from allowed to denied is assigned to a class in "Backward-compatibility expectations". A text outside these classes is a defect.
6. **Real commands.** The real-command corpus is measured again. Only counts and results are committed, because its texts can hold private paths.
7. **Process check.** A recorded subset runs through the real dispatcher processes of both runtimes on both sides.

Comparison results are stored in `evidence/regression-testing/`. Evidence uses the token `SCRATCH` and holds no absolute path of a real machine and no host name. Toolchain: format, analyze, test, then the bundle, manifest, and generator contract checks. Coverage is measured for each helper copy separately.

## Acceptance Criteria
- [ ] AC-1: For each row of the table in "Repro & Evidence", in each runtime listed there, the combined decision denies the text with the token of the gate. Where another gate already denies the text in the first reading, the named gate is evaluated by itself on T and T' and denies.
- [ ] AC-2: The comment, CRLF, and `pwsh` forms of each governed command in that table are denied in each listed runtime.
- [ ] AC-3: Before the first production change, the fixed text set with all parts listed in "Comparison requirement for execution" is committed under `evidence/baseline/` with its SHA-256 values, and the values are unchanged at the end.
- [ ] AC-4: The comparison on the final files records passed controls on both sides in every process, equal process settings, and no text that changes from denied to allowed, in any gate, runtime, or part of the set.
- [ ] AC-5: Every text that is newly denied in the comparison is assigned to a class in "Backward-compatibility expectations", and none is outside these classes.
- [ ] AC-6: Unit tests cover each numbered rewrite rule, with a text to which it applies and a boundary text to which it does not apply, and pass against both copies of the helper.
- [ ] AC-7: Dispatcher tests in both runtimes show no second run after a deny, for a tool outside the trigger, without a backslash before a line break, or when T' equals T, and never more than one extra run.
- [ ] AC-8: Dispatcher tests in both runtimes show that output without a retained second-run result is byte-identical to today, and that a second-run deny keeps the token of the gate first and adds the sentence that names the shell reading.
- [ ] AC-9: In both dispatchers, an injected error in the trigger, the rewrite, the payload build, the read-back, or the second run gives a deny that starts with `HOOK_DISPATCH_BLOCKED:` and names the shell-reading step, and a missing helper gives the dependency-failure deny.
- [ ] AC-10: The allowlist hook denies `git log BS BS LF rm x`, `git log BS CRLF rm x`, and `git log # c BS LF rm x`, decides `git log BS LF --oneline` and a `gh pr create` continued by BS LF as today, and denies with `PR_AUTHOR_COMMAND_NOT_ALLOWED:` when the helper cannot be loaded or the rewriter fails.
- [ ] AC-11: The branch diff changes no existing `hook-command-*.ps1` file, no gate file other than the allowlist hook and the copies of `enforce-orchestration-preimplementation-gate-ux-records.ps1` in both hook trees and both bundles, which change only as the #1391 spec states, and no hook registration.
- [ ] AC-12: The helper is identical in both hook trees, all bundle copies are byte-identical, both pack manifests and both explicit Pester lists name the helper, and the parity and manifest checks pass.
- [ ] AC-13: The dispatcher statement (#1159) in all `execution-environment` copies describes the second run, its trigger, its failure denial, and the duty of a hook to tolerate a second run, and the harness generator reports no drift.
- [ ] AC-14: The real-command measurement is repeated on the final files and records no changed decision.
- [ ] AC-15: A recorded measurement on the final files meets each limit in "Performance constraints".
- [ ] AC-16: Formatting, analysis, and the full Pester, Python, and TypeScript suites pass, and each new or changed PowerShell production file, with each helper copy counted separately, has line coverage of at least 85% without a regression on changed lines.
- [ ] AC-17: The full CI run on the head of the pull request is green and completes within 15 minutes.
- [ ] AC-18: In that CI run no Pester test file takes more than 60 s in a shard.

## Risks & Mitigations
- A rewrite rule is wrong for a rare form: T is always evaluated, so the result cannot be weaker than today. The comparison shows wrong new denials.
- The second run fails without a decision: the whole step fails closed, and AC-9 tests each part.
- A second run exceeds the host timeout: the call then proceeds, as with any hook timeout. The added time is limited and measured.
- The comparison does not reach a gate, as in an early comparison of #1367: controls in the same process stop it.

## Rollout & Follow-up
- Release: ordinary push-down of both bundles. No migration.
- Follow-up: one issue for commands after `if`, `then`, `do`, `else`, `!`, and `{`. Removal of the join of today stays optional and needs its own comparison.
- Links: #1382, #1391, #1367, PR #1374, `issue.md`, and the research in this folder.
