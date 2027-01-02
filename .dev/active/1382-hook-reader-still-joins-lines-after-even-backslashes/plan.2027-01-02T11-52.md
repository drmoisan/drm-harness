# 2027-01-02-hook-reader-still-joins-lines-after-even-backslashes (Plan)

- **Issue:** #1382
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T11-52
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-bug
- **Runtime tiers:** pester=CURRENT pytest=CURRENT

## Terms and Rules

- `<FEATURE>` is `.dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes`. `spec.md` in it is the only source of acceptance criteria.
- `SCRATCH` means `<session scratchpad>/issue-1382/`. Evidence records the token, never a host path or a host name.
- `E` abbreviates `extensions/drm-harness/resources` in task text. BS, LF, CRLF, T, and T' have the meaning that the spec defines.
- "Before side" is the tree of the merge base of `origin/main` and `HEAD`. "After side" is the final tree of this branch.
- "Governed command" is a command of the table in "Repro & Evidence" of the spec.
- Prototype: the source inputs in `<FEATURE>/evidence/other/prototype/`: the rewriter `shell-reading.txt`, the two dispatcher diffs, `design-notes.md`, and the corpora. They are read and not edited. The spec governs wherever they differ from it.
- The folder of issue 1367 under .dev/active is a read-only source. Its records are named here by file name.
- No governed command is started. Governed texts are read from data files, never typed into a shell command line. Function-level harness processes run with an empty `PATH`. Helper scripts are written with the Write tool under `SCRATCH` and started by file name.
- Measurement and comparison processes run under `nice`, with at most two heavy processes at once.
- Tool routes, launchers, and command-text restrictions are in the `execution-environment` skill. No reader file, gate file other than the allowlist hook, or hook registration is edited. After each code task the executor runs the task check.
- **Stop rule.** One text that changes from denied to allowed stops the work: leave the task unchecked, record the text in the evidence of that task, and return `BLOCKED`. Do not change the text set, a control, or a gate to continue.

## Code Structure

The helper holds small pure functions, each with comment-based help:

| Function | Responsibility |
|---|---|
| `ConvertTo-HookCommandShellReadingText` | Entry: returns text without a trigger unchanged, otherwise runs the token loop. Parameters `-CommandText` and `-Depth`. Rules 1 to 5 and 11. |
| `Get-HookShellReadingCommentSpan` | Comment up to its break, with the masked characters. Rule 4. |
| `Get-HookShellReadingSingleQuoteSpan` | Single-quoted content, depth limit, PowerShell payload. Rules 7 and 8. |
| `Test-HookShellReadingInnerShellJoin` | Exception in double quotes for a segment led by a POSIX shell or `eval`. Rule 6. |
| `Get-HookShellReadingHeredocSpan` | Heredoc body, terminator, and quoted delimiter. Rules 9 and 10. |
| `ConvertTo-HookCommandShellReadingPayload` | Trigger conditions 1, 3, and 4, the replacement of `tool_input.command`, and the read-back. Parameters `-PayloadText` and `-ToolNames`. Returns an empty string when no second reading applies. Throws on every other failure. |

Each dispatcher gets one new function that contains the whole second-reading step: `Invoke-PreToolUseDispatchShellReading` on Claude and `Invoke-CodexPreToolUseDispatchShellReading` on Codex.

### Phase 0 — Baselines and Fixed Text Set

- [ ] [P0-T1] Record the static baseline of the unchanged tree under `<FEATURE>/evidence/baseline/`: PowerShell format check and analyzer, Python format, lint, and type check, and the harness generator and Codex agent generator in check mode.
  - Acceptance: `<FEATURE>/evidence/baseline/static.<timestamp>.md` holds `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:` with the finding count for each step, and `git status --porcelain` shows no source change by these steps.
- [ ] [P0-T2] Record the `Phase 0 baseline` of the pester and pytest suites with the `baseline` command of `Invoke-TestCadence.ps1`, under `<FEATURE>/evidence/baseline/`.
  - Acceptance: `<FEATURE>/evidence/baseline/ci-baseline.pester.<timestamp>.md` and `<FEATURE>/evidence/baseline/ci-baseline.pytest.<timestamp>.md` hold, for their suite, the run, pass and fail counts, repository coverage, coverage of the two dispatchers and the allowlist hook (pester), and elapsed seconds. For a suite that reports `local-fallback`, one local full run is recorded in the same folder with the reason code. Jest has no baseline, because no TypeScript file changes.
- [ ] [P0-T3] Commit the fixed comparison text set under `<FEATURE>/evidence/baseline/` before any production file changes, with the manifest `text-set-sha256.txt` and the description `text-set.<timestamp>.md`.
  - Content, as escaped TSV or JSON files, each row with an identifier, source, session root, and runtimes:
    - the 20 named direct texts of `decision-comparison.2027-01-02T08-09.md`, which include the `if` block text, copied from `corpus-named.txt` with the labels of `corpus-named-labels.txt`;
    - N1, N3, N4, and the two CRLF texts of Class 2 of `safety-stop-merge-gate.2027-01-01T21-19.md`, and the three heredoc-delimiter Poetry texts of `safety-stop.2027-01-01T20-15.md` (the two table rows and the one in a comment);
    - the twelve probes in Appendix B of `policy-audit.2027-01-02T01-37.md` (the unreadable merge of probe 3 is `git -C $B merge y`), and the 13 probe rows in Appendix B of `policy-audit.2027-01-02T08-57.md`. Every commit id is 40 times `a`. That record states no literal text for some rows; use `git -C /int merge --no-ff <id>` for the fast-mode merge of rows 7 to 9, `gh pr merge 12 --merge # ` followed by repeated `'"BS ` up to 60000 and up to 90000 characters for row 12, and `gh pr merge 12 --merge; pwsh -EncodedCommand A` for row 13;
    - the table of this issue for each gate and runtime, including the direct leg;
    - for each governed command C, four forms: even `echo aBSBS LF C`, comment `echo a # cBS LF C`, CRLF `echo aBS CRLF C`, and `pwsh -Command 'Set-Location C:BS LF C'`, where a blank beside LF or CRLF is notation only; and each form nested in `sh -c '...'` (an inner single quote is written `'BS''`), in `echo "$(...)"`, and as the body of `sh <<'EOF'`;
    - the generated corpora, copied unchanged from the prototype folder: `corpus-direct.txt` (5773 texts, with the session root in the first column), `corpus-merge.txt` (2472 texts), and `corpus-author.txt` (1375 texts). They are fixed lists, so no generator and no seed is needed.
  - Acceptance: the description states the source and row count of every part, and each count equals the spec or the named record. The manifest lists one SHA-256 value for each data file. The commit that adds them precedes every commit that changes a hook file. The files hold no private path, no absolute path of a real machine, and no raw carriage return.
- [ ] [P0-T4] Build the comparison harness under `SCRATCH` and record its controls and the before-side results on the committed set under `<FEATURE>/evidence/baseline/`.
  - Both sides are trees under `SCRATCH`, exported with `git archive` of `.claude`, `.codex`, and `config` from the merge base and from the committed `HEAD`, with equal process settings, session state, and environment. For a text, the decision of a side is the combined decision of its tree: one reading before; T, then T' of the helper of that tree under the trigger of the spec, after.
  - Gates: in each runtime, the decision function (`Invoke-*Decision`) of every hook that `pretooluse-dispatch.json` selects for `Bash` and that reads the command. The combined decision is a deny when one of them denies. The result of each gate, of the direct leg (`Get-EpicMergeGateDirectMergeDecision`), and of the allowlist hook (`Get-PrAuthorCommandAllowlistReason`, never part of the combined decision) is recorded by itself.
  - State, equal on both sides, by replaced read functions only: no checkpoint, no pull request evidence, `VIRTUAL_ENV` outside the project, and a session on `main`. Exceptions: for the named and generated direct texts, the direct-leg rows, and the probes, a worktree list with `/plain` on `feature/x` and `/int` on `epic/demo-integration`, and an epic checkpoint at `/int` with `fast_mode` true, `child_ci` `integration_only`, and no features (session root `/a/b/c` is on `feature/c`, with `/a/b/int` on `feature/int`); for the merge corpus and N texts, an epic checkpoint that records pull request 99 with a green gate; for the author corpus, a valid receipt for each canonical body path.
  - Controls run first in every process: each governed command alone is denied with the token of its gate, and the harmless command `echo a` is allowed. With more than one denying gate, the token must be in the joined reason. A failed control ends that process, and its results are not used.
  - Acceptance: `<FEATURE>/evidence/baseline/comparison-before.<timestamp>.md` records the harness description, the process settings, the SHA-256 value of each evaluated hook file, a passed control list for each process, and the deny and allow counts for each part, gate, and runtime. The rows of the issue table that are allowed here are the fail-before evidence of this issue.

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

### Phase 2 — Dispatchers and Documentation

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
- [ ] [P2-T3] Update the statement "PreToolUse dispatcher (#1159)" in the four copies of `execution-environment/SKILL.md`, and add the same fact to the paragraph "PreToolUse registration (issue #1159)" of `.dev/engineering/claude-code-architecture.md`.
  - Edit the source `.agents/skills/execution-environment/SKILL.md`, run the harness generator, which writes the `.claude/skills/` copy and the Claude bundle copy, and copy the source byte for byte to `E/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md`.
  - The statement says that a second run can take place, its trigger, that a failure of the shell reading denies with `HOOK_DISPATCH_BLOCKED:`, and that a PreToolUse hook must tolerate a second run for one call.
  - Acceptance: the four copies carry one equal statement and equal bytes where the parity tests require them, the generator in check mode reports no drift, and the tests that read the skill pass unchanged.
- [ ] [P2-T4] [phase-gate] Run stages 1 to 6 across the repository and the unit stage over the union of the test selections of this phase, and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`.
  - Acceptance: one clean pass with zero failing tests; the evidence names the union and the rule that produced it.

### Phase 3 — Comparison and Measurements on the Final Files

This phase changes no tracked source file, so it has no phase-gate task. If a hook file changes after a task of this phase, every task of this phase is repeated on the new files.

- [ ] [P3-T1] Run the decision comparison of the whole committed text set between the before side and the after side, for every gate and both runtimes, under the stop rule, and record it under `<FEATURE>/evidence/regression-testing/`.
  - The harness, settings, and controls are those of [P0-T4]. The after side is the exported branch tree and not the prototype; the evidence records the SHA-256 value of each hook file on both sides.
  - For a row of the issue table, or its comment, CRLF, or `pwsh` form, whose text another gate already denies in the first reading, the named gate is also evaluated by itself on T and on T'. This holds for the test execution rows, which the preimplementation gate denies first.
  - Each text that changes from allowed to denied is assigned to a class of "Backward-compatibility expectations" by the form of each place where T' differs from T: even run, comment, CRLF, `pwsh` payload, or the last body line of a quoted heredoc. A place with none of these forms, for example an odd run that a shell joins, puts the text outside the classes. A text outside these classes is a defect: correct the helper, repeat the phase gate of [P2-T4], and repeat this phase.
  - Acceptance: `<FEATURE>/evidence/regression-testing/decision-comparison.<timestamp>.md` records passed controls on both sides in every process, equal settings, unchanged SHA-256 values of the text set, zero texts from denied to allowed, a class for every new denial with zero outside the classes, and, for every row of AC-1 and AC-2, a deny with the token of the gate in the combined decision or, under the rule above, in the decision of the named gate by itself.
- [ ] [P3-T2] Run the process check: a recorded subset of the set through the real dispatcher processes of both runtimes, and the allowlist hook process on Claude, on both sides, and record it under `<FEATURE>/evidence/regression-testing/`.
  - The subset holds the controls, each row of the issue table, the comment, CRLF, and `pwsh` form (not nested) of each governed command, and the 20 named direct texts.
  - State: each side is a synthetic Git repository under `SCRATCH`, made from its exported tree, with branch `main` and two worktrees in the roles of `/plain` and `/int` of [P0-T4]; `epic-orchestrator-state.json` of the `/int` worktree holds the epic checkpoint. In each text `/int` and `/plain` are replaced by these paths. The process starts in the session worktree of the text and runs the hook copy of that worktree, with `git` on `PATH`. No command text is executed.
  - Acceptance: `<FEATURE>/evidence/regression-testing/process-check.<timestamp>.md` lists the subset identifiers and the decision of each side. Each decision equals the result of [P3-T1], and no text changes from denied to allowed. The stop rule applies.
- [ ] [P3-T3] Run the real-command comparison and the performance measurement on the final files, and record both results under `<FEATURE>/evidence/regression-testing/`.
  - Real commands: collect the distinct `command` values of all `Bash` tool calls dated before 2027-01-02T17:00 UTC in the Claude Code session files of this project. Evaluate each text with a backslash before a break on both sides with the controls. For every other text, T' equal to T and equal hashes of the gate and reader files show an equal decision. The texts stay under `SCRATCH`; only counts and results are written to evidence. The stop rule applies.
  - Performance: measure the rewriter on 100000 characters of the repeated line `line of body text with 'quotes' and # marks BS LF`, and on two adversarial texts of 20000 characters: a single quote followed by repeated `a'b'BS LF`, and repeated `cat <<ABS LF`. Measure the end-to-end time of both dispatchers on both sides for the texts of the [P3-T2] subset that cause a second run, five runs each.
  - Acceptance: `<FEATURE>/evidence/regression-testing/real-commands.<timestamp>.md` records the number of texts, the number with a backslash before a break, and zero changed decisions. `<FEATURE>/evidence/regression-testing/performance.<timestamp>.md` records each rewriter time at or below 1000 ms, a median added time at or below 1.0 s for each runtime, and at most one extra run for each call.

### Phase 4 — Final QA

- [ ] [P4-T1] Run the static steps of the final QA loop and record them under `<FEATURE>/evidence/qa-gates/`: PowerShell format and analysis, Python format, lint, and type check, and the harness generator and Codex agent generator in check mode.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-static.<timestamp>.md` records each command, exit code, and finding count, all with zero findings. `git status --porcelain` before and after the formatters is equal; otherwise the loop restarts from this task.
- [ ] [P4-T2] Run the full Pester suite once with coverage, and compare its per-file coverage with the `Phase 0 baseline` under `<FEATURE>/evidence/baseline/`.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-pester.<timestamp>.md` records zero failing tests, the repository coverage, and the evidence fields of `### Runtime Tiers`. It gives the line coverage of both dispatchers, the allowlist hook, `.claude/hooks/hook-command-shell-reading.ps1`, and `.codex/hooks/hook-command-shell-reading.ps1` as five separate figures, each at least 85%, with baseline, post-change, and changed-line values. A drop is judged locally only against a local baseline; for a CI baseline the comparison of S9 judges it.
- [ ] [P4-T3] Run the full pytest suite once with coverage, and then the `jest-extension` suite of the test-execution launcher on the Jest files under `extensions/drm-harness/test/lib/push-down/` that read the bundles.
  - Jest files: `claude-pack-manifest-completeness.test.ts`, `push-down-bundle-manifest-completeness.test.ts`, `push-down-harness.real-bundle.test.ts`, and `push-down-privacy-guard.test.ts` under `extensions/drm-harness/test/lib/push-down/`. The full TypeScript suites run in CI, because no TypeScript file changes.
  - Acceptance: `<FEATURE>/evidence/qa-gates/final-pytest.<timestamp>.md` and `<FEATURE>/evidence/qa-gates/final-jest.<timestamp>.md` record zero failing tests, and the pytest record holds line and branch coverage at or above the thresholds.
- [ ] [P4-T4] Check the scope, the text set, and each acceptance criterion, and check off the verified criteria in `<FEATURE>/spec.md`, with the status recorded under `<FEATURE>/evidence/qa-gates/`.
  - Scope (AC-11): list the branch diff against the merge base of `origin/main` and `HEAD` with `git diff --name-status` and the untracked files with `git status --porcelain`. No existing `hook-command-*.ps1` file, no gate file other than the allowlist hook, no registry, no settings file, and no `.claude/agents/pr-author.md` is listed, and every listed path outside `<FEATURE>` and `.claude/agent-memory/` is in `## Write Set`.
  - Text set (AC-3): the recomputed SHA-256 values equal the committed manifest, and the history shows its commit before the first hook change.
  - Acceptance: `<FEATURE>/evidence/qa-gates/ac-status.<timestamp>.md` holds one row per criterion with its evidence file. AC-1 to AC-15 are checked only with a passing row. AC-16 is checked when its TypeScript part is also shown by CI; until then it is pending-CI with its local part recorded. AC-17 and AC-18 stay unchecked as pending-CI: the orchestrator records them at S9 in `<FEATURE>/evidence/qa-gates/ci-run.<timestamp>.md`.
- [ ] [P4-T5] Write the self-review of the branch diff from the merge base to `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Resolve the policy-audit, code-review, and feature-audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`. Record the selector names, never a returned path.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item, and the rows "Superseded statements" and "Multi-runtime edge values". A FAIL row is fixed, the loop is run again from [P4-T1], Phase 3 is repeated when a hook file changed, and the self-review is rewritten. The plan does not complete with a FAIL row.

## Requirement Test Inventory

- R-001 | Repro table: each governed command after an even run is denied in each listed runtime (AC-1) | P1-T1, P3-T1, P3-T2 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, governed command as its own command
- R-002 | Comment, CRLF, and `pwsh` forms of each governed command are denied (AC-2) | P1-T1, P3-T1 | TEST: `hook-command-shell-reading.Tests.ps1`, shell-reading text, comment, CRLF, and PowerShell forms
- R-003 | Fixed text set committed before production changes and unchanged at the end (AC-3) | P0-T3, P4-T4 | NO-TEST: order of commits and evidence hashes; shown by `text-set-sha256.txt` and the scope record
- R-004 | No text changes from denied to allowed; controls pass on both sides (AC-4) | P0-T4, P3-T1, P3-T2 | NO-TEST: compares two trees; shown by the decision comparison record
- R-005 | Every new denial belongs to a permitted class (AC-5) | P3-T1 | NO-TEST: compares two trees; shown by the decision comparison record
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
- R-023 | No reader, other gate, or registration changes (AC-11) | P4-T4 | NO-TEST: property of the branch diff; shown by the scope record in the criteria status file
- R-024 | Helper copies, bundle copies, manifests, and lists agree (AC-12) | P1-T2 | TEST: `cross-tree-helper-identity.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1`, and the push-down manifest tests
- R-025 | The dispatcher statement describes the second run in all copies, without drift (AC-13) | P2-T3 | TEST: `HarnessGeneration.RepoGate.Tests.ps1` for drift; the wording is checked in the phase-gate record
- R-026 | Real commands show no changed decision (AC-14) | P3-T3 | NO-TEST: private corpus; shown by the counts in the real-command record
- R-027 | Performance limits (AC-15) | P3-T3 | NO-TEST: the spec excludes a unit test that reads a clock; shown by the performance record
- R-028 | Toolchain, full suites, and coverage of each helper copy (AC-16) | P4-T1, P4-T2, P4-T3 | NO-TEST: result of the suites themselves; shown by the final QA records and the CI run for TypeScript
- R-029 | CI is green within 15 minutes, and no Pester file exceeds 60 s in a shard (AC-17, AC-18) | P4-T4 | NO-TEST: observable only in CI; recorded at S9 in the CI run record

## Pre-Mortem

- **Review checklists:** [P4-T5] walks the three review templates against the branch diff and adds the rows for superseded statements and multi-runtime edge values.
- **Coverage:** Each helper copy is a separate coverage file. The helper tests run every case against both copies, and [P4-T2] reports five separate figures. Injected errors cover each part of the failure step.
- **Mirror parity:** [P1-T2], [P1-T3], [P2-T1], and [P2-T2] update each bundle copy in the same task as its source. [P2-T3] updates the execution-environment brief in all four copies; the Codex bundle copy is copied by hand, because the skill mirror does not write it.
- **File size:** The helper is split into small functions and stays below 500 lines. All new tests are in new files below 500 lines, and the existing dispatcher and allowlist test files do not grow.
- **Test isolation:** One `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest through its normal parallel workers, each re-run only after a fix. New tests mock the runner, start no process, read no clock, and use no temporary file.
- **CI-only behavior:** Integration lanes run only in CI. The parity integration corpora hold no backslash before a break and are not extended. AC-17, AC-18, and the TypeScript part of AC-16 are read from CI at S9. A new test file stays far below 60 s, because it starts no process.
- **Evidence:** The text set is committed before production changes, its hashes are checked twice, and all records use `SCRATCH`. The harness stays under `SCRATCH`, so no script is committed as evidence. Controls in each process prevent a comparison that does not reach a gate.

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
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` (modify)
- `tests/scripts/claude-hooks/hook-command-shell-reading.Tests.ps1` (create)
- `tests/scripts/claude-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1` (create)
- `tests/scripts/codex-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-pr-author-command-allowlist.ShellReading.Tests.ps1` (create)
- `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` (modify)
- `.agents/skills/execution-environment/SKILL.md` (modify)
- `.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` (modify)
- `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` (modify)
- `.dev/engineering/claude-code-architecture.md` (modify)
- `.dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/spec.md` (modify)
- `.dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/plan.2027-01-02T11-52.md` (modify)
- `.dev/active/1382-hook-reader-still-joins-lines-after-even-backslashes/evidence/**` (create)

## Open Items

- Commands after `if`, `then`, `do`, `else`, `!`, and `{` are a separate follow-up issue, as the spec states.
