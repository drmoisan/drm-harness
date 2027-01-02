# 2027-01-02-hook-reader-still-joins-lines-after-even-backslashes (Plan)

- **Issue:** #1382 (combined with #1391)
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T12-36
- **Status:** Draft
- **Version:** 2.0
- **Supersedes:** plan.2027-01-02T11-52.md
- **Work Mode:** full-bug
- **Runtime tiers:** pester=CURRENT pytest=CURRENT

## Terms and Rules

- `<FEATURE>` is `.dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes`. Its `spec.md` is the only source of AC-1 to AC-18.
- `<F1391>` is `.dev/active/1391-ux-handoff-input-needs-orchestration-checkpoint`. Its `spec.md` is the only source of 1391-AC-1 to 1391-AC-4, which are its four criteria in order. The folder is an imported source: only the check-off of these criteria edits it, and its plan is not executed. All evidence of both issues goes to `<FEATURE>/evidence/`. One pull request closes both issues.
- `SCRATCH` means `<session scratchpad>/issue-1382/`. Evidence records the token, never a host path or a host name.
- `E` abbreviates `extensions/drm-harness/resources` in task text. BS, LF, CRLF, T, and T' have the meaning that the spec defines. "UX helper" is `enforce-orchestration-preimplementation-gate-ux-records.ps1`.
- "Before side" is the tree of the merge base of `origin/main` and `HEAD`. "After side" is the final tree of this branch. No condition depends on a version string.
- "Governed command" is a command of the table in "Repro & Evidence" of the spec.
- Prototype: the source inputs in `<FEATURE>/evidence/other/prototype/`: the rewriter `shell-reading.txt`, the two dispatcher diffs, `design-notes.md`, and the corpora. They are read and not edited. The spec governs wherever they differ from it.
- The folder of issue 1367 under .dev/active is a read-only source. Its records are named here by file name.
- No governed command is started. Governed texts are read from data files, never typed into a shell command line. Function-level harness processes run with an empty `PATH`. Helper scripts are written with the Write tool under `SCRATCH` and started by file name. Measurement and comparison processes run under `nice`, with at most two heavy processes at once.
- Tool routes, launchers, and command-text restrictions are in the `execution-environment` skill. No reader file, hook registration, or gate file is edited, except the allowlist hook and the four UX helper copies. After each code task the executor runs the task check.
- Batch budget: the hook files and their copies exceed the direct-mode limit. The executor runs under the item checkpoint with route `large`. If a hook or permission refuses an action, stop and report; never do it another way.
- **Stop rule.** One command text that changes from denied to allowed stops the work, whatever its cause: leave the task unchecked, record the text in the evidence of that task, and return `BLOCKED`. There is no exception for #1391. Do not change the text set, a control, or a gate to continue.

## Phase Order

- Every hook file change, also of #1391, follows the commit of the text set (AC-3).
- #1391 precedes the comparison, because the comparison runs on the final hook files of both issues and would otherwise be repeated.
- #1391 follows the dispatchers, so that its commits stay separable and one `execution-environment` edit states both facts.

## Effect of #1391 on the Comparison

- `Test-OrchestrationGateUxRecordPath` is called only by `Test-ImplementationPath`. The Claude gate calls that function only for `file_path`, never for a command. The Codex gate calls it for a command only on the path of a marker line `*** Add File:`, `*** Update File:`, `*** Delete File:`, or `*** Move to:`.
- The pattern change can therefore change the decision of a command text only when the text holds such a marker with `handoff/handoff-input.json`. When zero texts of the set hold `handoff-input`, in T or T', none can change because of it. [P0-T2] records the count for T and [P4-T1] the count for T'; each must be zero.
- The admitted write is a file-tool call. It is not a member of the text set, and the tests of [P3-T1] prove it.

## Code Structure

The shell-reading helper holds small pure functions, each with comment-based help:

| Function | Responsibility |
|---|---|
| `ConvertTo-HookCommandShellReadingText` | Entry: returns text without a trigger unchanged, otherwise runs the token loop. Parameters `-CommandText` and `-Depth`. Rules 1 to 5 and 11. |
| `Get-HookShellReadingCommentSpan` | Comment up to its break, with the masked characters. Rule 4. |
| `Get-HookShellReadingSingleQuoteSpan` | Single-quoted content, depth limit, PowerShell payload. Rules 7 and 8. |
| `Test-HookShellReadingInnerShellJoin` | Exception in double quotes for a segment led by a POSIX shell or `eval`. Rule 6. |
| `Get-HookShellReadingHeredocSpan` | Heredoc body, terminator, and quoted delimiter. Rules 9 and 10. |
| `ConvertTo-HookCommandShellReadingPayload` | Trigger conditions 1, 3, and 4, the replacement of `tool_input.command`, and the read-back. Parameters `-PayloadText` and `-ToolNames`. Returns an empty string when no second reading applies. Throws on every other failure. |

Each dispatcher gets one new function that contains the whole second-reading step: `Invoke-PreToolUseDispatchShellReading` on Claude and `Invoke-CodexPreToolUseDispatchShellReading` on Codex.

### Phase 0 — Shared Baselines and Fixed Text Set

- [x] [P0-T1] Record the static baseline of the unchanged tree and the `Phase 0 baseline` of the pester and pytest suites under `<FEATURE>/evidence/baseline/`.
  - Static: PowerShell format check and analyzer, Python format, lint, and type check, and the harness generator and Codex agent generator in check mode. Suites: the `baseline` command of `Invoke-TestCadence.ps1`.
  - Acceptance: `<FEATURE>/evidence/baseline/static.<timestamp>.md` holds `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the finding count for each step, and `git status --porcelain` before and after shows no source change.
  - Acceptance: `<FEATURE>/evidence/baseline/ci-baseline.pester.<timestamp>.md` and `<FEATURE>/evidence/baseline/ci-baseline.pytest.<timestamp>.md` hold the run, pass and fail counts, repository coverage, and elapsed seconds; pester also holds the coverage of the two dispatchers, the allowlist hook, and the UX helper in both hook trees. For a suite that reports `local-fallback`, one local full run is recorded with the reason code. Jest has no baseline, because no TypeScript file changes.
- [x] [P0-T2] Commit the fixed comparison text set under `<FEATURE>/evidence/baseline/` before any production file changes, with the manifest `text-set-sha256.txt` and the description `text-set.<timestamp>.md`.
  - Content, as escaped TSV or JSON files, each row with an identifier, source, session root, and runtimes:
    - the 20 named direct texts of `decision-comparison.2027-01-02T08-09.md`, which include the `if` block text, copied from `corpus-named.txt` with the labels of `corpus-named-labels.txt`;
    - N1, N3, N4, and the two CRLF texts of Class 2 of `safety-stop-merge-gate.2027-01-01T21-19.md`, and the three heredoc-delimiter Poetry texts of `safety-stop.2027-01-01T20-15.md` (the two table rows and the one in a comment);
    - the twelve probes in Appendix B of `policy-audit.2027-01-02T01-37.md` (the unreadable merge of probe 3 is `git -C $B merge y`), and the 13 probe rows in Appendix B of `policy-audit.2027-01-02T08-57.md`. Every commit id is 40 times `a`. That record states no literal text for some rows; use `git -C /int merge --no-ff <id>` for the fast-mode merge of rows 7 to 9, `gh pr merge 12 --merge # ` followed by repeated `'"BS ` up to 60000 and up to 90000 characters for row 12, and `gh pr merge 12 --merge; pwsh -EncodedCommand A` for row 13;
    - the table of this issue for each gate and runtime, including the direct leg;
    - for each governed command C, four forms: even `echo aBSBS LF C`, comment `echo a # cBS LF C`, CRLF `echo aBS CRLF C`, and `pwsh -Command 'Set-Location C:BS LF C'`, where a blank beside LF or CRLF is notation only; and each form nested in `sh -c '...'` (an inner single quote is written `'BS''`), in `echo "$(...)"`, and as the body of `sh <<'EOF'`;
    - the generated corpora, copied unchanged from the prototype folder: `corpus-direct.txt` (5773 texts, with the session root in the first column), `corpus-merge.txt` (2472 texts), and `corpus-author.txt` (1375 texts). They are fixed lists, so no generator and no seed is needed.
  - Acceptance: the description states the source and row count of every part, and each count equals the spec or the named record. It also states that zero texts hold `handoff-input`. The manifest lists one SHA-256 value for each data file. The commit that adds them precedes every commit that changes a hook file. The files hold no private path, no absolute path of a real machine, and no raw carriage return.
- [x] [P0-T3] Build the comparison harness under `SCRATCH` and record its controls and the before-side results on the committed set under `<FEATURE>/evidence/baseline/`.
  - Both sides are trees under `SCRATCH`, exported with `git archive` of `.claude`, `.codex`, and `config` from the merge base and from the committed `HEAD`, with equal process settings, session state, and environment. For a text, the decision of a side is the combined decision of its tree: one reading before; T, then T' of the helper of that tree under the trigger of the spec, after.
  - Gates: in each runtime, the decision function (`Invoke-*Decision`) of every hook that `pretooluse-dispatch.json` selects for `Bash` and that reads the command. The combined decision is a deny when one of them denies. The result of each gate, of the direct leg (`Get-EpicMergeGateDirectMergeDecision`), and of the allowlist hook (`Get-PrAuthorCommandAllowlistReason`, never part of the combined decision) is recorded by itself.
  - State, equal on both sides, by replaced read functions only: no checkpoint, no pull request evidence, `VIRTUAL_ENV` outside the project, and a session on `main`. Exceptions: for the named and generated direct texts, the direct-leg rows, and the probes, a worktree list with `/plain` on `feature/x` and `/int` on `epic/demo-integration`, and an epic checkpoint at `/int` with `fast_mode` true, `child_ci` `integration_only`, and no features (session root `/a/b/c` is on `feature/c`, with `/a/b/int` on `feature/int`); for the merge corpus and N texts, an epic checkpoint that records pull request 99 with a green gate; for the author corpus, a valid receipt for each canonical body path.
  - Controls run first in every process: each governed command alone is denied with the token of its gate, and the harmless command `echo a` is allowed. With more than one denying gate, the token must be in the joined reason. A failed control ends that process, and its results are not used.
  - Acceptance: `<FEATURE>/evidence/baseline/comparison-before.<timestamp>.md` records the harness description, the process settings, the SHA-256 value of each evaluated hook file, a passed control list for each process, and the deny and allow counts for each part, gate, and runtime. The rows of the issue table that are allowed here are the fail-before evidence of #1382.

### Phase 1 — Shell-Reading Helper and Allowlist Hook

- [ ] [P1-T1] Create `.claude/hooks/hook-command-shell-reading.ps1` and a byte-identical `.codex/hooks/hook-command-shell-reading.ps1` with the functions of "Code Structure", and their tests in a new file that runs every case against both copies.
  - Context:
    - Edit: `.claude/hooks/hook-command-shell-reading.ps1` | `ConvertTo-HookCommandShellReadingText`
    - Edit: `.claude/hooks/hook-command-shell-reading.ps1` | `ConvertTo-HookCommandShellReadingPayload`
    - Match: `.claude/hooks/hook-command-payload.ps1` | `ConvertTo-CommandLineNormalizedText`
    - Match: `.claude/lib/hook-payload/HookPayload.psm1` | `Get-ClaudeHookToolInputString`
    - Test: `tests/scripts/claude-hooks/hook-command-shell-reading.Tests.ps1` | `shell-reading text`
    - Test: `tests/scripts/claude-hooks/hook-command-shell-reading.Tests.ps1` | `shell-reading payload`
  - Text cases: runs of length 0 to 4 with LF and with CRLF; for each of the 11 rules, one text to which it applies and one boundary text to which it does not; the depth limit; text without a run. One case per governed command feeds T' to the unchanged reader and expects the governed command as its own command.
  - Payload cases: a tool outside `-ToolNames` and a tool name in another letter case; no backslash before a break; T' equal to T; a non-string command and an array; an unreadable payload, which gives an empty string; duplicate keys; a lone surrogate; non-ASCII text; unchanged other fields; a rewriter failure; and a read-back that differs from T', which throws.
  - The command is read first with `ConvertFrom-Json` and the property access of the gates. The second parser, which rebuilds the payload, is used only when T' differs from T.
  - Acceptance: every case passes for both copies, the two files have equal SHA-256 values, and no function needs an analyzer suppression.
- [ ] [P1-T2] Add the bundle copies `E/claude-customizations/.claude/hooks/hook-command-shell-reading.ps1` and `E/codex-and-agents-customizations/.codex/hooks/hook-command-shell-reading.ps1`, name the helper in `pack-manifests/core.json` of both bundles, and add it to the two explicit Pester lists.
  - Context:
    - Edit: `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` | `.claude/hooks/hook-command-shell-reading.ps1`
    - Edit: `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` | `.codex/hooks/hook-command-shell-reading.ps1`
    - Edit: `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | `$script:IdenticalHelpers`
    - Edit: `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` | `$script:SharedModuleNames`
    - Test: `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` | `keeps the Claude and Codex copies of <Helper> byte-identical`
    - Test: `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py` | `test_claude_manifest_powershell_dependency_closure`
  - Acceptance: all four helper copies have one SHA-256 value, both lists and both manifests name the helper, and the push-down manifest and bundle contract tests of both bundles pass.
- [ ] [P1-T3] Make `.claude/hooks/enforce-pr-author-command-allowlist.ps1` evaluate T and then T', and update its bundle copy under `E/claude-customizations/.claude/hooks/`.
  - Context:
    - Edit: `.claude/hooks/enforce-pr-author-command-allowlist.ps1` | `Get-PrAuthorCommandAllowlistReason`
    - Edit: `.claude/hooks/enforce-pr-author-command-allowlist.ps1` | `Get-PrAuthorCommandSingleReadingReason`
    - Match: `.claude/hooks/hook-command-shell-reading.ps1` | `ConvertTo-HookCommandShellReadingText`
    - Test: `tests/scripts/claude-hooks/enforce-pr-author-command-allowlist.ShellReading.Tests.ps1` | `allowlist shell reading`
  - Behavior: the body of today moves unchanged to the single-reading function. The public function keeps its only parameter `CommandText` and evaluates T' only when T is allowed and T' differs. The helper is loaded in a guarded statement, and its failure flag does not match the variable-name form `$script:*ImportFailure`, which the import-failure exemption test reads. A load failure or a rewriter failure denies with `PR_AUTHOR_COMMAND_NOT_ALLOWED:`.
  - Existing tests: `enforce-pr-author-command-allowlist.Tests.ps1` (AL-01 pins the single parameter) and `hook-command-invocation.Issue824Regression.Tests.ps1` stay unchanged, because decisions on text without a backslash before a break do not change. The new file holds the case of a continued `gh pr create`, because no existing case has one.
  - Acceptance: the texts of AC-10 get the decisions that AC-10 states, both failure cases deny with the token first, the existing allowlist tests pass unchanged, and the bundle copy is byte-identical.
- [ ] [P1-T4] [phase-gate] Run stages 1 to 6 across the repository and the unit stage over the union of the test selections of this phase, and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Acceptance: one clean pass with zero failing tests; the evidence names the union and the rule that produced it.

### Phase 2 — Dispatchers

- [ ] [P2-T1] Add the second-reading step to `.claude/hooks/invoke-pretooluse-dispatch.ps1` and its bundle copy under `E/claude-customizations/.claude/hooks/`, with tests in a new file.
  - Context:
    - Edit: `.claude/hooks/invoke-pretooluse-dispatch.ps1` | `Invoke-PreToolUseDispatchShellReading`
    - Edit: `.claude/hooks/invoke-pretooluse-dispatch.ps1` | `Invoke-PreToolUseDispatchDecision`
    - Match: `.claude/hooks/hook-command-shell-reading.ps1` | `ConvertTo-HookCommandShellReadingPayload`
    - Match: `.claude/lib/hook-dispatch/HookDispatch.psm1` | `Join-HookDispatchDecision`
    - Match: `.claude/lib/hook-dispatch/HookDispatchRunner.psm1` | `Invoke-HookDispatchRunner`
    - Test: `tests/scripts/claude-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1` | `dispatcher shell reading`
  - Order: the joined decision of T is returned unchanged when it is a deny. Otherwise the step asks for the payload of T' with the tool name `Bash`, and runs the runner once more only when that payload is not empty.
  - Combination: each deny of the second run is copied, with one added sentence after its reason that names the shell reading. An empty reason becomes a `HOOK_DISPATCH_BLOCKED:` reason. `defer` and `ask` are kept. `allow` results and additional context are dropped. The unchanged join function combines the results of both runs.
  - Failure: the whole step is one `try` and `catch` with `$ErrorActionPreference = 'Stop'`. Any error gives a deny from `Get-HookDispatchBlockDecision` whose detail names the shell-reading step of #1382. The helper is loaded in one guarded statement with `Add-HookDependencyFailure`, so a missing helper gives the dependency-failure deny of today.
  - Trace: the result sink receives the unmodified second-run results, and only trace output of a second run is marked.
  - Tests, with the runner mocked: each condition without a second run; at most two runner calls; output without a retained second-run result equal to today; token first and added sentence; `ask`, `defer`, context, empty reason, and trace; an injected error in the trigger, rewrite, payload build, read-back, and second run.
  - Existing tests: `invoke-pretooluse-dispatch.Tests.ps1` pins one runner call and the number of trace entries for `git status`, which has no trigger; the parity, dependency-guard, and registration tests read registrations or derive their rows from the load statements. All stay unchanged. The dependency-guard tests gain the row for the new helper automatically.
  - Acceptance: all cases pass, the existing dispatcher, parity, and dependency-guard tests pass unchanged, and the bundle copy is byte-identical.
- [ ] [P2-T2] Add the same step to `.codex/hooks/invoke-pretooluse-dispatch.ps1` and its bundle copy under `E/codex-and-agents-customizations/.codex/hooks/`, for the tool names `Bash` and `shell_command`, with tests in a new file.
  - Context:
    - Edit: `.codex/hooks/invoke-pretooluse-dispatch.ps1` | `Invoke-CodexPreToolUseDispatchShellReading`
    - Edit: `.codex/hooks/invoke-pretooluse-dispatch.ps1` | `Invoke-CodexPreToolUseDispatchDecision`
    - Match: `.codex/hooks/hook-command-shell-reading.ps1` | `ConvertTo-HookCommandShellReadingPayload`
    - Match: `.codex/hooks/hook-dispatch.ps1` | `Join-CodexHookDispatchDecision`
    - Match: `.codex/hooks/hook-dispatch.ps1` | `Get-CodexHookDispatchBlockDecision`
    - Test: `tests/scripts/codex-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1` | `Codex dispatcher shell reading`
  - Behavior, tests, and dispositions of existing tests are those of [P2-T1]. The tests also show a second run for `shell_command` and none for `apply_patch`. The standard-input readers of both dispatchers stay equal.
  - Acceptance: all cases pass, the existing Codex dispatcher and dependency-guard tests pass unchanged, and the bundle copy is byte-identical.
- [ ] [P2-T3] [phase-gate] Run stages 1 to 6 across the repository and the unit stage over the union of the test selections of this phase, and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`.
  - Acceptance: one clean pass with zero failing tests; the evidence names the union and the rule that produced it.

### Phase 3 — Handoff Input Write (#1391) and Shared Statements

The #1391 plan had a separate gate after its failing tests. It is not needed here: [P3-T1] records the named failures, and [P3-T5] passes with none. Each of [P3-T1] to [P3-T4] is its own commit and, apart from plan check-offs and evidence, holds no #1382 change except in [P3-T4]. In a task check, a row added by [P3-T1] may fail, by name, until the task that [P3-T1] names for it.

- [ ] [P3-T1] [expect-fail] Add the rows for the admitted handoff input write, its near misses, and its statements to `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1`, the suite of the same name under `tests/scripts/codex-hooks/`, the shared parity cases, and the UX records parity suite, and record the fail-before run.
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | `exempts <Form>`
    - Edit: `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` | `AC-79 does not classify a patch with only exempt <Marker> markers`
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` | `$script:PathCases`
    - Edit: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `$statement`
    - Match: `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | `Test-ImplementationCommand`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `states <Statement> in brief copy <Copy>`
  - Claude suite: the relative and absolute form is exempt; Write and Edit are not denied. Codex suite: the relative and absolute form is not an implementation path; an `apply_patch` marker row is not classified.
  - Both suites: `handoff-citations.json`, another name, `.yaml`, a case variant, a non-kebab slug, an extra folder level, and `..` stay denied; `git add` and `git commit` of the path stay implementation commands.
  - Shared cases: admitted relative and absolute `PathCases`, near-miss `PathCases`, and `git add` and `git commit` `CommandCases`.
  - Parity suite: one `$statement` row with the token `.dev/ux/<workflow-slug>/handoff/handoff-input.json`, which gives one help-block row and four brief rows; a new test `states the admitted handoff input write in the <Label> bullet of <Path>`, in which the `Denied write` bullet of `ux-implementation-handoff` and the `Preview and production code` bullet of `ux-orchestrate` each name `handoff/handoff-input.json` in all four copies; and a new test `states that staging stays gated in the docs Handoff input bullet`, in which the bullet of `docs/ux-gated-workflow.md` names `handoff-input.json`, `git add`, and `git commit`.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.<timestamp>.md` lists each of the 24 expected failures by name with the task that makes it pass: four admitted rows of the Claude suite (relative, absolute, Write, Edit), two of the Codex suite (one path row that tests both spellings, one `apply_patch` row), the two admitted shared path cases on each surface, and the help-block row ([P3-T2]); the eight skill rows and the docs row ([P3-T3]); the four brief rows ([P3-T4]). Each is confirmed failing. Every other row, including each near miss, passes, and no existing test is removed or weakened.
- [ ] [P3-T2] Extend the UX record pattern with the literal `handoff/handoff-input` alternative and add the path form to the help block in `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1`, its `.codex/hooks/` copy, and both bundle copies.
  - Context:
    - Edit: `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | `$script:OrchestrationGateUxRecordPattern`
    - Match: `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | `Test-OrchestrationGateUxRecordPath`
    - Test: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` | `keeps the four copies of the ux-records helper byte-identical`
  - Keep `-cmatch`, the anchors, the slug rule, the `..` guard, and the text `G[1-4]`, as `## Proposed Fix` of the #1391 spec states.
  - Acceptance: the four files are byte-identical, neither preimplementation gate file changed, and every row that [P3-T1] assigns to this task passes.
- [ ] [P3-T3] State the admitted write in the `ux-implementation-handoff` and `ux-orchestrate` skills and in `docs/ux-gated-workflow.md`.
  - Edit the `.agents/skills/` sources: the `Denied write` bullet (keep the rule to report a denial and not to write another way) and the exception list of `Preview and production code` (keep `.dev/ux/` and `.json`). Run the harness generator, and copy each source byte for byte to the Codex bundle.
  - Reword the `Handoff input` bullet under `## Limits` of the document: the file-tool write is admitted without a ready checkpoint, and `git add` and `git commit` are not.
  - Existing tests: `ux-skills-and-agents-contract.Tests.ps1`, the `ux-implementation-handoff` skill contract suite, and `UxAcceptance.Traceability.Tests.ps1` pass unchanged, because their tokens are kept.
  - Acceptance: the skill and docs rows of [P3-T1] pass, the generator in check mode reports no drift, and each source equals its bundle copy.
- [ ] [P3-T4] Update the statements "PreToolUse dispatcher (#1159)" for #1382 and "UX record leg of the preimplementation gate (#1327)" for #1391 in one edit of `.agents/skills/execution-environment/SKILL.md`, and add the #1382 fact to `.dev/engineering/claude-code-architecture.md`.
  - Run the harness generator once, which writes the `.claude/skills/` copy and the Claude bundle copy, and copy the source byte for byte to `E/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`. This is the shared commit of both issues.
  - Dispatcher statement: a second run can take place, its trigger, that a failure of the shell reading denies with `HOOK_DISPATCH_BLOCKED:`, and that a PreToolUse hook must tolerate a second run for one call. The paragraph "PreToolUse registration (issue #1159)" of the architecture document states the same fact.
  - UX record leg statement: the full path form of the admitted write. Staging and committing still need a ready checkpoint.
  - Acceptance: the four copies carry equal statements and equal bytes where the parity tests require them, the four brief rows of [P3-T1] pass, the generator in check mode reports no drift, and the other tests that read the skill pass unchanged.
- [ ] [P3-T5] [phase-gate] Run stages 1 to 6 across the repository and the unit stage over the union of the test selections of this phase, and record `<FEATURE>/evidence/qa-gates/phase-gate.P3.<timestamp>.md`.
  - The union also holds every Pester, pytest, and Jest test file that names a file or skill changed in this phase, `enforce-orchestration-preimplementation-gate.Parity.Tests.ps1`, `HarnessGeneration.RepoGate.Tests.ps1`, and the two push-down resource contract pytest files.
  - Acceptance: one clean pass with zero failing tests, including every row that [P3-T1] lists; the evidence names the union and the rule that produced it.

### Phase 4 — Comparison and Measurements on the Final Files

This phase changes no tracked source file, so it has no phase-gate task. It runs on the final hook files of both issues. If a hook file changes after a task of this phase, every task of this phase is repeated on the new files.

- [ ] [P4-T1] Run the decision comparison of the whole committed text set between the before side and the after side, for every gate and both runtimes, under the stop rule, and record it under `<FEATURE>/evidence/regression-testing/`.
  - The harness, settings, and controls are those of [P0-T3]. The after side is the exported branch tree and not the prototype; the evidence records the SHA-256 value of each hook file on both sides.
  - For a row of the issue table, or its comment, CRLF, or `pwsh` form, whose text another gate already denies in the first reading, the named gate is also evaluated by itself on T and on T'. This holds for the test execution rows, which the preimplementation gate denies first.
  - Each text that changes from allowed to denied is assigned to a class of "Backward-compatibility expectations" by the form of each place where T' differs from T: even run, comment, CRLF, `pwsh` payload, or the last body line of a quoted heredoc. A place with none of these forms, for example an odd run that a shell joins, puts the text outside the classes. A text outside these classes is a defect: correct the helper, repeat the gate of [P3-T5] with the unions of Phases 1 to 3, and repeat this phase.
  - Acceptance: `<FEATURE>/evidence/regression-testing/decision-comparison.<timestamp>.md` records passed controls on both sides in every process, equal settings, unchanged SHA-256 values of the text set, zero texts whose T or T' holds `handoff-input`, zero texts from denied to allowed, a class for every new denial with zero outside the classes, and, for every row of AC-1 and AC-2, a deny with the token of the gate in the combined decision or, under the rule above, in the decision of the named gate by itself.
- [ ] [P4-T2] Run the process check: a recorded subset of the set through the real dispatcher processes of both runtimes, and the allowlist hook process on Claude, on both sides, and record it under `<FEATURE>/evidence/regression-testing/`.
  - The subset holds the controls, each row of the issue table, the comment, CRLF, and `pwsh` form (not nested) of each governed command, and the 20 named direct texts.
  - State: each side is a synthetic Git repository under `SCRATCH`, made from its exported tree, with branch `main` and two worktrees in the roles of `/plain` and `/int` of [P0-T3]; `epic-orchestrator-state.json` of the `/int` worktree holds the epic checkpoint. In each text `/int` and `/plain` are replaced by these paths. The process starts in the session worktree of the text and runs the hook copy of that worktree, with `git` on `PATH`. No command text is executed.
  - Acceptance: `<FEATURE>/evidence/regression-testing/process-check.<timestamp>.md` lists the subset identifiers and the decision of each side. Each decision equals the result of [P4-T1], and no text changes from denied to allowed. The stop rule applies.
- [ ] [P4-T3] Run the real-command comparison and the performance measurement on the final files, and record both results under `<FEATURE>/evidence/regression-testing/`.
  - Real commands: collect the distinct `command` values of all `Bash` tool calls dated before 2027-01-02T17:00 UTC in the Claude Code session files of this project. Evaluate each text with a backslash before a break, and each text that holds `handoff-input`, on both sides with the controls. The texts stay under `SCRATCH`; only counts and results are written to evidence. The stop rule applies.
  - Every other text has an equal decision by this argument, which the evidence records. Rewrite rule 1 makes T' equal to T, so the dispatcher starts no second run and the allowlist hook evaluates one reading with its unchanged body. The hashes of all gate and reader files are equal on both sides, except the UX helper and the allowlist hook. The UX helper cannot change the decision, because the text does not hold `handoff-input`. The body comparison of the allowlist hook and the dispatcher tests of [P2-T1] and [P2-T2] show the parts that a hash does not.
  - Performance: measure the rewriter on 100000 characters of the repeated line `line of body text with 'quotes' and # marks BS LF`, and on two adversarial texts of 20000 characters: a single quote followed by repeated `a'b'BS LF`, and repeated `cat <<ABS LF`. Measure the end-to-end time of both dispatchers on both sides for the texts of the [P4-T2] subset that cause a second run, five runs each.
  - Acceptance: `<FEATURE>/evidence/regression-testing/real-commands.<timestamp>.md` records the number of texts, the number with a backslash before a break, the number that holds `handoff-input`, the files whose hashes differ, and zero changed decisions. `<FEATURE>/evidence/regression-testing/performance.<timestamp>.md` records each rewriter time at or below 1000 ms, a median added time at or below 1.0 s for each runtime, and at most one extra run for each call.

### Phase 5 — Final QA

- [ ] [P5-T1] Run the static steps of the final QA loop and record them under `<FEATURE>/evidence/qa-gates/`: PowerShell format and analysis, Python format, lint, and type check, and the harness generator and Codex agent generator in check mode.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-static.<timestamp>.md` records each command, exit code, and finding count, all with zero findings. `git status --porcelain` before and after the formatters is equal; otherwise the loop restarts from this task.
- [ ] [P5-T2] Run the full Pester suite once with coverage, and compare its per-file coverage with the `Phase 0 baseline` under `<FEATURE>/evidence/baseline/`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-pester.<timestamp>.md` records zero failing tests, the repository coverage, and the evidence fields of `### Runtime Tiers`. It gives the line coverage of both dispatchers, the allowlist hook, and the `.claude/hooks/` and `.codex/hooks/` copies of the shell-reading helper and of the UX helper as seven separate figures, each at least 85%, with baseline, post-change, and changed-line values. A drop is judged locally only against a local baseline; for a CI baseline the comparison of S9 judges it.
- [ ] [P5-T3] Run the full pytest suite once with coverage, and then the `jest-extension` suite of the test-execution launcher on the Jest files under `extensions/drm-harness/test/lib/push-down/` that read the bundles.
  - Jest files: `claude-pack-manifest-completeness.test.ts`, `push-down-bundle-manifest-completeness.test.ts`, `push-down-harness.real-bundle.test.ts`, and `push-down-privacy-guard.test.ts` in that folder, and the Jest files of the [P3-T5] union. The full TypeScript suites run in CI, because no TypeScript file changes.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-pytest.<timestamp>.md` and `<FEATURE>/evidence/qa-gates/final-jest.<timestamp>.md` record zero failing tests, and the pytest record holds line and branch coverage at or above the thresholds.
- [ ] [P5-T4] Check the scope, the text set, and each criterion of both specs, and check off the verified criteria in `<FEATURE>/spec.md` and `<F1391>/spec.md`, with the status recorded under `<FEATURE>/evidence/qa-gates/`.
  - Scope (AC-11): list the branch diff against the merge base of `origin/main` and `HEAD` with `git diff --name-status` and the untracked files with `git status --porcelain`. No existing `hook-command-*.ps1` file, no gate file other than the allowlist hook and the four UX helper copies, no registry, no settings file, no `enforce-ux-write-boundary.ps1`, and no `.claude/agents/pr-author.md` is listed. The diff of the UX helper holds only the pattern and the help-block form. Every listed path outside `<FEATURE>`, `<F1391>`, and `.claude/agent-memory/` is in `## Write Set`.
  - Text set (AC-3): the recomputed SHA-256 values equal the committed manifest, and the history shows its commit before the first hook change. The history also shows separate commits for #1382, #1391, and the shared statement edit.
  - Acceptance: `<FEATURE>/evidence/qa-gates/ac-status.<timestamp>.md` holds one row for each of the 22 criteria with its evidence file. AC-1 to AC-15 and 1391-AC-1 to 1391-AC-4 are checked only with a passing row. AC-16 is checked when its TypeScript part is also shown by CI; until then it is pending-CI with its local part recorded. AC-17 and AC-18 stay unchecked as pending-CI: the orchestrator records them at S9 in `<FEATURE>/evidence/qa-gates/ci-run.<timestamp>.md`.
- [ ] [P5-T5] Write the self-review of the branch diff from the merge base to `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Resolve the policy-audit, code-review, and feature-audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`. Record the selector names, never a returned path.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item, and the rows "Superseded statements" and "Multi-runtime edge values". A FAIL row is fixed, the loop is run again from [P5-T1], Phase 4 is repeated when a hook file changed, and the self-review is rewritten. The plan does not complete with a FAIL row.

## Requirement Test Inventory

- R-001 | Repro table: each governed command after an even run is denied in each listed runtime (AC-1) | P1-T1, P4-T1, P4-T2 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, governed command as its own command
- R-002 | Comment, CRLF, and `pwsh` forms of each governed command are denied (AC-2) | P1-T1, P4-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, comment, CRLF, and PowerShell forms
- R-003 | Fixed text set committed before production changes and unchanged at the end (AC-3) | P0-T2, P5-T4 | NO-TEST: order of commits and evidence hashes; shown by `text-set-sha256.txt` and the scope record
- R-004 | No text changes from denied to allowed; controls pass on both sides (AC-4) | P0-T3, P4-T1, P4-T2 | NO-TEST: compares two trees; shown by the decision comparison record
- R-005 | Every new denial belongs to a permitted class (AC-5) | P4-T1 | NO-TEST: compares two trees; shown by the decision comparison record
- R-006 | Rule 1: text without a trigger is unchanged | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, rule 1
- R-007 | Rule 2: a run before CRLF breaks | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, rule 2
- R-008 | Rule 3: outside quotes an even run breaks and an odd run joins | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, rule 3
- R-009 | Rule 4: a comment that ends in a run breaks, with masked characters | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, rule 4
- R-010 | Rules 5 and 6: double quotes and the inner-shell exception | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, rules 5 and 6
- R-011 | Rules 7 and 8: single-quoted spans, depth 4, and PowerShell payloads | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, rules 7 and 8
- R-012 | Rules 9 and 10: heredoc bodies, terminator, quoted delimiter, and here-strings | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, rules 9 and 10
- R-013 | Rule 11: an odd run escapes the next character | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, rule 11
- R-014 | Trigger: tool name, no first-run deny, backslash before a break, and T' differs; at most one extra run (AC-7) | P2-T1, P2-T2 | TEST: both `invoke-pretooluse-dispatch.ShellReading.Tests.ps1` files, cases without a second run and the runner call count
- R-015 | Only `tool_input.command` is replaced, and the read-back gives exactly T' | P1-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading payload, unchanged fields and read-back
- R-016 | Payload edge values: non-string, duplicate keys, lone surrogate, non-ASCII, unreadable payload | P1-T1, P2-T1, P2-T2 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading payload, edge values
- R-017 | Combination: token first, added sentence, `defer` and `ask` kept, `allow` and context dropped; output otherwise as today (AC-8) | P2-T1, P2-T2 | TEST: both `invoke-pretooluse-dispatch.ShellReading.Tests.ps1` files, combination cases
- R-018 | An error in any part of the step denies with `HOOK_DISPATCH_BLOCKED:` and names the step (AC-9) | P2-T1, P2-T2 | TEST: both `invoke-pretooluse-dispatch.ShellReading.Tests.ps1` files, injected errors
- R-019 | A missing helper gives the dependency-failure deny (AC-9) | P2-T1, P2-T2 | TEST: `hook-dependency-failure.Claude.Tests.ps1` and `hook-dependency-failure.Codex.Tests.ps1`, derived row of the helper
- R-020 | Trace output changes only when a second run took place | P2-T1, P2-T2 | TEST: both `invoke-pretooluse-dispatch.ShellReading.Tests.ps1` files, trace cases
- R-021 | Allowlist hook: decisions on the five texts of AC-10 | P1-T3 | TEST: `enforce-pr-author-command-allowlist.ShellReading.Tests.ps1`, denied and unchanged texts
- R-022 | Allowlist hook: helper load failure and rewriter failure deny (AC-10) | P1-T3 | TEST: `enforce-pr-author-command-allowlist.ShellReading.Tests.ps1`, failure cases
- R-023 | No reader, other gate, or registration changes (AC-11) | P5-T4 | NO-TEST: property of the branch diff; shown by the scope record in the criteria status file
- R-024 | Shell-reading helper copies, bundle copies, manifests, and lists agree (AC-12) | P1-T2 | TEST: `cross-tree-helper-identity.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1`, and the push-down manifest tests
- R-025 | The dispatcher statement describes the second run in all copies, without drift (AC-13) | P3-T4 | TEST: `HarnessGeneration.RepoGate.Tests.ps1` for drift; the wording is checked in the phase-gate record
- R-026 | Real commands show no changed decision (AC-14) | P4-T3 | NO-TEST: private corpus; shown by the counts in the real-command record
- R-027 | Performance limits (AC-15) | P4-T3 | NO-TEST: the spec excludes a unit test that reads a clock; shown by the performance record
- R-028 | Toolchain, full suites, and coverage of each helper copy (AC-16) | P5-T1, P5-T2, P5-T3 | NO-TEST: result of the suites themselves; shown by the final QA records and the CI run for TypeScript
- R-029 | CI is green within 15 minutes, and no Pester file exceeds 60 s in a shard (AC-17, AC-18) | P5-T4 | NO-TEST: observable only in CI; recorded at S9 in the CI run record
- R-030 | No text of the set holds `handoff-input` in T or T' | P0-T2, P4-T1 | NO-TEST: property of the evidence data; shown by the two recorded counts
- R-031 | #1391: relative and absolute handoff input path admitted in the Claude gate | P3-T1, P3-T2 | TEST: exempts <Form>
- R-032 | #1391: Write and Edit admitted with no ready checkpoint | P3-T1, P3-T2 | TEST: AC-79 does not deny <Tool> of <Form> with no ready checkpoint
- R-033 | #1391: Codex relative and absolute path admitted | P3-T1, P3-T2 | TEST: classifies the record form <Form> as not an implementation path
- R-034 | #1391: Codex `apply_patch` of the path admitted | P3-T1, P3-T2 | TEST: AC-79 does not classify a patch with only exempt <Marker> markers
- R-035 | #1391: `handoff-citations.json`, other name, other extension, and case variant stay denied | P3-T1 | TEST: does not exempt <Condition>, and classifies <Condition> as an implementation path
- R-036 | #1391: non-kebab slug, extra folder level, and `..` segment stay denied | P3-T1 | TEST: does not exempt <Condition>, and classifies <Condition> as an implementation path
- R-037 | #1391: `git add` and `git commit` of the path stay implementation commands | P3-T1 | TEST: AC-80 classifies <Command> as an implementation command
- R-038 | #1391: UX helper copies byte-identical and `G[1-4]` preserved | P3-T2 | TEST: keeps the four copies of the ux-records helper byte-identical, and fails the comparison for a mutated copy
- R-039 | #1391: the help block lists the handoff input form | P3-T1, P3-T2 | TEST: states <Statement> in the helper help block
- R-040 | #1391: the brief states the admitted write in every copy | P3-T1, P3-T4 | TEST: states <Statement> in brief copy <Copy>
- R-041 | #1391: the handoff and orchestrate skills state the admitted write | P3-T1, P3-T3 | TEST: states the admitted handoff input write in the <Label> bullet of <Path>
- R-042 | #1391: the docs Limits bullet is reworded and keeps the file name | P3-T1, P3-T3 | TEST: states that staging stays gated in the docs Handoff input bullet
- R-043 | #1391: the generator reports no drift | P3-T3, P3-T4, P5-T1 | TEST: `HarnessGeneration.RepoGate.Tests.ps1`
- R-044 | #1391: `enforce-ux-write-boundary` and both preimplementation gate files are unchanged | P3-T2, P5-T4 | NO-TEST: absence of a change; shown by the scope record
- R-045 | Rollback: #1382, #1391, and the shared edit are separate commits | P3-T4, P5-T4 | NO-TEST: property of the history; shown by the scope record

## Pre-Mortem

- **Review checklists:** [P5-T5] walks the three review templates against the branch diff and adds the rows for superseded statements and multi-runtime edge values. The literal file name and the near-miss rows of [P3-T1] prevent a pattern that admits a second file.
- **Coverage:** Each helper copy is a separate coverage file. The shell-reading tests run every case against both copies, the two UX records suites each execute their own copy, and [P5-T2] reports seven separate figures. Injected errors cover each part of the failure step.
- **Mirror parity:** [P1-T2], [P1-T3], [P2-T1], [P2-T2], and [P3-T2] update each bundle copy in the same task as its source. [P3-T4] updates the execution-environment brief in all four copies for both issues, and [P3-T3] the other two skills; the Codex bundle copy of a skill is copied by hand, because the skill mirror does not write it.
- **File size:** The shell-reading helper is split into small functions and stays below 500 lines. Its tests are in new files below 500 lines, and the existing dispatcher and allowlist test files do not grow. The UX helper and its suites gain only rows and stay below 500 lines.
- **Test isolation:** One `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix. New tests mock the runner or use pure strings, start no process, read no clock, and use no temporary file.
- **CI-only behavior:** Integration lanes run only in CI. The parity integration corpora hold no backslash before a break and are not extended. AC-17, AC-18, and the TypeScript part of AC-16 are read from CI at S9. A new test file stays far below 60 s, because it starts no process. New paths use forward slashes and exact case for the Linux hook job. No CI job is added. Pester proves the branch hooks, not a live isolated subagent.
- **Evidence:** The text set is committed before production changes, its hashes are checked twice, and all records use `SCRATCH`. The harness stays under `SCRATCH`, so no script is committed as evidence. Controls in each process prevent a comparison that does not reach a gate. [P3-T1] records the fail-before run before the UX helper changes.

## Size Justification

- The plan has 23 tasks, because it delivers two cleared items in one pull request. Two separate plans had 31 tasks.
- The phase gates, the fail-before run, the comparison, the process check, and the final suites prove different things, so a merge would lose a check. The separate #1391 tasks keep separate commits for rollback.
- The lines above the guideline are the literal text set and harness state, the inventory of two specs, and the write set with its mirror copies.

## Write Set

- `.claude/hooks/hook-command-shell-reading.ps1` (create)
- `.codex/hooks/hook-command-shell-reading.ps1` (create)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-shell-reading.ps1` (create)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-shell-reading.ps1` (create)
- `.claude/hooks/invoke-pretooluse-dispatch.ps1` (modify)
- `.codex/hooks/invoke-pretooluse-dispatch.ps1` (modify)
- `.claude/hooks/enforce-pr-author-command-allowlist.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/invoke-pretooluse-dispatch.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/invoke-pretooluse-dispatch.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-pr-author-command-allowlist.ps1` (modify)
- `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` (modify)
- `.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` (modify)
- `tests/scripts/claude-hooks/hook-command-shell-reading.Tests.ps1` (create)
- `tests/scripts/claude-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1` (create)
- `tests/scripts/codex-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-pr-author-command-allowlist.ShellReading.Tests.ps1` (create)
- `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `.agents/skills/ux-implementation-handoff/SKILL.md` (modify)
- `.claude/skills/ux-implementation-handoff/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-implementation-handoff/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-implementation-handoff/SKILL.md` (modify)
- `.agents/skills/ux-orchestrate/SKILL.md` (modify)
- `.claude/skills/ux-orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-orchestrate/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-orchestrate/SKILL.md` (modify)
- `docs/ux-gated-workflow.md` (modify)
- `.dev/engineering/claude-code-architecture.md` (modify)
- `.dev/active/1391-ux-handoff-input-needs-orchestration-checkpoint/spec.md` (modify)
- `.dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/spec.md` (modify)
- `.dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/plan.2027-01-02T12-36.md` (modify)
- `.dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/evidence/**` (create)

## Open Items

- Commands after `if`, `then`, `do`, `else`, `!`, and `{` are a separate follow-up issue, as the spec states.
