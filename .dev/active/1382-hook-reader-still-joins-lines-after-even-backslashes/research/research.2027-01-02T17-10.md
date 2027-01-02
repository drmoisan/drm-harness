# Research: hook reader joins lines after an even backslash run (#1382)

Timestamp: 2027-01-02T17-10
Method: static reading of the worktree and of the scratch prototype. No command or test was run. "Measured" marks orchestrator data; "not executed" marks a conclusion from reading or library knowledge that a test must confirm.

Notation: T is the command text; T' is its shell reading; BS is one backslash; `SCRATCH` is the issue scratch directory. `C/` is `.claude/hooks/`, `X/` is `.codex/hooks/`.

## Summary of findings against the design

No lost denial was found. A deny on T ends the evaluation before the second run, so each denial of today is kept. Five points need work before implementation:

1. The prototype does not deny when the rewriter fails. It calls `ConvertTo-HookCommandShellReadingPayload` without try/catch and without `$ErrorActionPreference = 'Stop'`. A .NET exception then ends one statement, the function continues and can return `''`, and the dispatcher keeps the allow (not executed).
2. The rewriter parses with `JsonNode`; the gates parse with `ConvertFrom-Json`. The parsers can differ on key case, duplicate keys, comments and lone surrogates.
3. The prototype does not add the sentence that names the shell reading.
4. The design notes give 60 s as the Claude default hook timeout. The current hooks documentation (code.claude.com/docs/en/hooks) gives 600 s for command hooks. A timed-out PreToolUse hook does not block the call.
5. The allowlist hook loads its helpers without a guard, so a missing helper there is not covered by the dispatcher's dependency denial.

## 1. Measurements

The orchestrator measured these values in scratch on main 5dcb9339e, with equal process settings on both sides and each control denied alone on both sides. This research did not reproduce them.

| Set | Runtime | allow to deny | deny kept | deny lost |
|---|---|---|---|---|
| 8 gates x 14 separators | Claude 112 rows, Codex 84 rows | every even, four, comment, CRLF, `sh -c`, pwsh and substitution form that was admitted | odd runs (1, 3) unchanged | 0 |
| Direct leg corpus, 5773 texts | both, identical | 355 | 3024 | 0 |
| Merge corpus, 2472 | not stated per runtime | 44 | 1803 | 0 |
| Author corpus, 1375 | Claude | 132 | 690 | 0 |
| 20 named direct texts of #1367 | not stated per runtime | 3 | 15 | 0 (2 stay allowed) |
| Real commands, 25362 distinct, 12 with a backslash before a line break | not stated per runtime | 0 | no decision changes | 0 |
| End to end, 31 texts x 2 runtimes x 2 sides, plus 12 real texts x 2 x 2 | both | not stated | not stated | 0 |

- 6 of the 15 kept named denials are allowed when T' stands alone. T' must therefore be added to T and never replace it.
- Time: one dispatcher run is about 1.2 s. The second adds 0.24 s median and 0.48 s maximum for short texts, and about 1.0 s for the largest real text on Codex. The largest measured total is under 6 s.
- Rewriter alone: 92000 characters in 67 ms; an adversarial text of 21001 characters in 101 ms.
- `echo a` and an odd continuation start no second run.

Earlier attempt: #1367 changed the reader itself and stopped twice, because texts with a governed command lost their only denial (`evidence/other/safety-stop-direct.2027-01-02T03-12.md`, lines 35-43; `safety-stop-payload-condition.2027-01-02T07-05.md`, lines 32-41). Its narrowed gate rules then lost none (`decision-comparison.2027-01-02T08-09.md`, line 5).

## 2. Consumer inventory

Root cause: `ConvertTo-CommandLineNormalizedText` (`hook-command-payload.ps1:71-114`, regex at 86, both trees) replaces `\\\r?\n` with a blank, without regard to run parity, quotes, comments or CRLF.

Disposition D = "through the dispatcher; file unchanged; a second complete decision on T'". Every row below is D unless stated. Line numbers are the reader calls. The value column was derived from function names and call sites; the function bodies were not all read.

| File | Claude lines | Codex lines | Functions that return a value rather than a verdict |
|---|---|---|---|
| hook-command-payload.ps1 | 71-114, 404, 452 | same | normalized text, segments, invocation segments |
| hook-command-scanner.ps1 | 207 | 207 | segments |
| hook-command-invocation.ps1 | 350, 354 | same | `Get-CommandLineInvocation`, `Get-CommandLineStructuralWalk`, `Get-CommandLineGlobalOption`, operands |
| validate-bash.ps1 | 192, 284 | 159 | matched pattern |
| bash-command-shape-guidance.ps1 | 81 | none | rewrite guidance text |
| enforce-promotion-mcp-only.ps1 | 105 | 102 | bypass reason |
| enforce-orchestration-preimplementation-gate.ps1 | 169 | 181 | none found |
| ...-gate-classify.ps1 | 131, 219, 223 | same | pattern index, wrapper payload text |
| ...-gate-commands.ps1 | 194, 406 | same | none found |
| ...-gate-operands.ps1 | 278 | 278 | `Get-OrchestrationGateCommandTargetOperand` |
| ...-gate-targets.ps1 | 242 | 242 | `Get-OrchestrationCommandTarget` (worktree target) |
| ...-gate-foreign.ps1 | 131 | 131 | common directory |
| ...-gate-child-recovery.ps1 | 192 | none | shape failure, receipt |
| enforce-epic-merge-gate-direct.ps1 | 372 | 372 | target root, merge operand, main push |
| enforce-epic-merge-gate-review.ps1 | 452, 556, 560 | same | `Get-EpicMergeGateReviewBoundPrNumber`, candidate number |
| hook-docs-only-diff.ps1 | 373, 486 | same | pull request target |
| enforce-docs-complete-gate-target.ps1 | 50, 130, 131, 208 | none | `Get-DocsCompleteGateMergeTarget` |
| enforce-parallel-abandon-gate.ps1 | 184, 219 | none | none found |
| test-execution-command-form.ps1 | 264 | 264 | runner, suite, script operand |
| ux-write-boundary-command.ps1 | 94, 105, 196 | same | `Get-UxWriteBoundaryCommandTarget` (paths) |
| worktree-poetry-venv-policy.ps1 | 258 | 258 | target directory |
| enforce-pr-author-command-allowlist.ps1 | 189-190 | none | deny reason or `$null`; **outside the dispatcher, must change** |

Indirect consumers, reached through the invocation, flag or operand helpers, all D:

- Both trees: `enforce-epic-merge-gate.ps1` (`Get-EpicMergeGateCommandPrNumber`), `-command.ps1` (`Get-EpicMergeGateSelectorPrNumber`), `-release.ps1`, `enforce-epic-worktree-removal-gate.ps1`, `gate-epic-scope.ps1`, `hook-release-allowance-context.ps1`, `enforce-test-execution-policy.ps1`, `enforce-worktree-poetry-venv.ps1`, `enforce-ux-write-boundary.ps1`, `ux-write-boundary-command-scan.ps1`.
- Claude only: `enforce-epic-merge-gate-green-ci.ps1`, `enforce-parallel-worktree-removal-gate.ps1`, `enforce-docs-complete-gate.ps1`, `enforce-pr-author-skill.ps1` with its siblings (`Get-PrAuthorBodyFileValue`).
- `C/enforce-model-routing-receipt-docs.ps1:43` loads `hook-docs-only-diff.ps1` but runs for the Agent tool only: no second run.

Two-reading rule: each run is one complete decision, and no value of one run enters the other. This holds without a file change because the runner starts every hook again from its payload.

Callers outside the dispatcher:

- `.claude/agents/pr-author.md:23` registers the allowlist hook. It is the only reader consumer in agent frontmatter; the other frontmatter hooks are SubagentStop validators.
- `.github/hooks`, `.claude/lib`, `.claude/skills` scripts, `scripts` and `.github` scripts: no match for the three functions.

Coverage by tool name: in `X/pretooluse-dispatch.json`, validate-bash, promotion, preimplementation, merge, worktree removal and poetry venv are in the `^Bash$` group (15-45), and test execution is Bash only (56). For `shell_command` only the group at line 63 runs (discovery, epic and UX hooks). The second run on `shell_command` therefore adds only those hooks. This gap exists today and is outside this issue.

## 3. Failure paths

| Case | Claude `C/invoke-pretooluse-dispatch.ps1` | Codex `X/invoke-pretooluse-dispatch.ps1` |
|---|---|---|
| Guard file missing | flag at 34; stderr text and exit 2 at 151 | 32; 138 |
| Other helper missing | recorded at 35-37; deny JSON and exit 0 at 152-153, also 92-93 | 139-140, also 82-83 |
| Registry unreadable or invalid | read error caught at 134; deny from `Read-HookDispatchRegistry` at 95-96 | 85-86 |
| No tool name or invalid payload JSON | deny at 98-101 | 88-91 |
| Exception inside one hook | caught by the runner; that hook gives no decision | same |
| Exception in `Invoke-*DispatchDecision` | no try/catch at 136; exit 1 without JSON | no try/catch at 123; same |
| A hook denies | joined at 105; JSON and exit 0 | 95 |

- The exception row follows from reading (not executed). The hooks documentation calls exit 1 without JSON a non-blocking error, so the tool call proceeds. This is existing behavior; the new code must not add a route to it.
- Guard reason text (`hook-dependency-guard.ps1:76`): `<prefix> the dependency '<name>' failed to load (<message>); the gate fails closed.`
- Block reason text (`HookDispatch.psm1:170-186`; Codex `hook-dispatch.ps1:152-162`): `HOOK_DISPATCH_BLOCKED: <Detail>; the dispatcher fails closed.`

Combination (`HookDispatch.psm1:138-168`; `hook-dispatch.ps1:125-150`): the strongest decision wins (deny, defer, ask, allow). The non-empty reasons of that decision are joined by LF in input order. `additionalContext` of every result passed in is joined, whatever its decision.

Extra sentence: create a copy of each retained second-run deny, set its reason to `"<old reason> <sentence>"`, and pass the copies to the unchanged join. The gate token stays first. If the old reason is empty, use a `HOOK_DISPATCH_BLOCKED:` reason, because the join skips empty reasons. Copying keeps the objects in `ResultSink`, and so the trace, equal to what the hook returned.

## 4. Registration obligations for `hook-command-shell-reading.ps1`

`E/` is `extensions/drm-harness/resources/`.

| Path and line | Check | Needed change |
|---|---|---|
| `E/claude-customizations/pack-manifests/core.json:116-123` | lists the hook-command files | add the `.claude/hooks/` path |
| `E/codex-and-agents-customizations/pack-manifests/core.json:122-123, 137-140` | same | add the `.codex/hooks/` path |
| `E/claude-customizations/.claude/hooks/`, `E/codex-and-agents-customizations/.codex/hooks/` | byte-identical bundle copies | add the helper; update both dispatchers and the allowlist hook |
| `scripts/dev_tools/generate_codex_agent_variants.py:200-223` | rewrites the Codex manifest; appends missing agent paths and keeps all others | none; keep 2-space JSON and a final LF |
| `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1:20-36` | explicit list of identical helpers | add the name; omission does not fail |
| `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1:31` | `$SharedModuleNames`: 500-line cap (110), bundle identity (115-121), no `$env:CLAUDE_` (142-147), manifest entry (149-154) | add the name; omission does not fail |
| `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` | discovers loads from the registrations | none if the load is one guarded statement |
| `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1:111`, `codex-hooks/hook-dependency-failure.Codex.Tests.ps1:98` | rows derived from the load edges | none; the new edge becomes a row |
| `tests/scripts/claude-runtime/HookImportFailureExemptions.Helpers.ps1:168-177` | reports an unlisted `$script:*ImportFailure` handler | none if that variable form is not used, also in the allowlist hook |
| `tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1:210-225` | hard size limit for `.codex/hooks` | none |
| `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1:254` | no Python start in hooks | none |
| `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1:107-128` | equal stdin readers in both dispatchers | none; do not edit the readers |
| `config/harness-parity-matrix.json:790, 954, 7136`; `tests/scripts/claude-runtime/claude-architecture-doc.Tests.ps1` and the architecture document | registrations only; no list of hook-command helpers found | none |
| `config/poshqc-coverage.json:4-7`; `config/poshqc-shard-weights.json:265, 857, 1196` | covers both hook folders; test file weights | none, each helper copy counts on its own; weights optional for new test files |
| `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py:89`, `test_push_down_codex_and_agents_resource_contracts.py:216` | bundle parity | none; fail until bundles are updated |
| `test_push_down_claude_pack_manifest_completeness.py:134`, `test_push_down_codex_and_agents_pack_manifest_completeness.py:159`, `test_codex_core_manifest_closure.py:354-385` (same folder) | manifest completeness | none; fail until manifests are updated |
| `test_push_down_pack_manifest_dependency_closure.py:340-355` (same folder) | every `$PSScriptRoot` load is recognized and listed | none; keep the `Join-Path $PSScriptRoot '<leaf>'` form |
| `extensions/drm-harness/test/lib/push-down/claude-pack-manifest-completeness.test.ts:120-123, 272`, `push-down-bundle-manifest-completeness.test.ts:97-184`, `codex-bundle-publish.integration.test.ts:92-110` | completeness and a lower bound | none |
| File-size rule | 800 hard; 500 in the legacy contract | none; the prototype has about 124 lines |

## 5. Existing tests and placement

| File (under `tests/scripts/`) | Lines | Seams |
|---|---|---|
| `claude-hooks/invoke-pretooluse-dispatch.Tests.ps1` | 246 | `ReadPayload`, `ReadRegistry`, `WriteTrace`, `ResultSink`, `Mock Invoke-HookDispatchRunner` |
| `codex-hooks/invoke-pretooluse-dispatch.Tests.ps1` | 237 | same, with the Codex runner |
| `claude-lib/hook-dispatch/HookDispatch.Tests.ps1`, `HookDispatchRunner.Tests.ps1`, `HookDispatchRunner.Integration.Tests.ps1` | 244, 166, 30 | pure functions; runner |
| `codex-hooks/hook-dispatch.Tests.ps1`, `hook-dispatch.Integration.Tests.ps1` | 217, 25 | same |
| `claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`, `.Parity.Integration.Tests.ps1` | 129, 212 | registrations; real processes (CI integration lane) |
| `claude-hooks/enforce-pr-author-command-allowlist.Tests.ps1` | 236 | `Get-PrAuthorCommandAllowlistReason`, `Invoke-PrAuthorCommandAllowlistDecision`, entry point; AL-01 to AL-67 |
| `claude-hooks/hook-command-payload.Tests.ps1`, `hook-command-scanner.Tests.ps1` | 310, 387 | pure functions; not changed |

- Existing dispatcher tests use `git status`, so their exactly-one-run assertions stay valid.
- The process parity test expects one trace record per selected hook (`PreToolUseDispatch.Parity.Integration.Tests.ps1:157`). A search of both corpora found no command with a backslash before a line break. Do not add such an envelope there without changing that assertion.
- AL-01 pins the decision function's only parameter as `CommandText`. Do not add a parameter.

New files, each well below the limit: `claude-hooks/hook-command-shell-reading.Tests.ps1` (run against both copies, so that both are covered), `claude-hooks/invoke-pretooluse-dispatch.ShellReading.Tests.ps1`, the same name under `codex-hooks/`, and `claude-hooks/enforce-pr-author-command-allowlist.ShellReading.Tests.ps1`.

## 6. Dispatcher statement in the execution-environment skill

Line 95 in all four copies of `execution-environment/SKILL.md`: `.agents/skills/`, `.claude/skills/`, `E/claude-customizations/.claude/skills/`, `E/codex-and-agents-customizations/.agents/skills/`.

> - PreToolUse dispatcher (#1159): each runtime has one PreToolUse registration, `.claude/hooks/invoke-pretooluse-dispatch.ps1` in `.claude/settings.json` and `.codex/hooks/invoke-pretooluse-dispatch.ps1` in `.codex/config.toml`. The hooks it runs are listed in the registry beside it, `.claude/hooks/pretooluse-dispatch.json` and `.codex/hooks/pretooluse-dispatch.json`, in the settings shape and registry order; every hook whose group matcher admits the tool name runs, and the results combine into one decision (deny before defer, ask and allow). The registry field `isolation` is `in-process` (hooks run in the dispatcher process) as shipped and `per-process` (one `pwsh -NoProfile -File` process per hook) when absent. A missing or invalid registry denies with `HOOK_DISPATCH_BLOCKED:`. A new PreToolUse hook is registered in its runtime's registry, never beside the dispatcher registration.

It must change: the hooks can now run twice, and a rewriter failure is a new denial. Proposed addition after the registry sentence: "When no hook denies a shell command and the shell reads a line break after a backslash run differently from the hook reader, the dispatcher runs the hooks a second time on the shell reading and denies when that run denies; a failure to compute the shell reading denies with `HOOK_DISPATCH_BLOCKED:`. A PreToolUse hook must therefore tolerate a second run for one call."

Edit the `.agents/skills` source, run `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, and update both bundle copies.

## 7. Risks

- **State.** Batch budgets are registered for file-edit tools only (`C/pretooluse-dispatch.json:73, 81`; `X/pretooluse-dispatch.json:110-132`), so they do not run twice. The discovery gate writes grants for controlled discovery tools; its sentinel shell command is denied in run 1. The UX approval recorder is not in the PreToolUse registry.
- **Lock.** `enforce-test-execution-policy.ps1:235` probes the lock through `test-execution-lock.ps1:152-176`, which opens the lock file exclusively for a moment. A second probe lengthens that interval.
- **External calls.** `gh` and `git` reads in the merge, docs-complete and docs-only legs can occur twice. If run 2 exceeds the timeout, the call proceeds as today and only the added denial is missing.
- **Same script twice in one process.** This is new for Bash. The runner restores stdin, stdout, stderr and location; end-to-end measurement showed no lost denial.
- **`ask`, `defer`, context.** No hook in either tree emits `ask` or `defer` today. Context comes only from `enforce-ux-write-boundary.ps1` (Claude 412, Codex 423), without a decision. If a hook later asks in both runs, reason and context would appear twice. Drop a second-run `ask` or `defer` whose hook, decision and reason equal a first-run result, and clear the context of retained second-run results.
- **Windows.** CRLF always breaks. A path that ends in a backslash before a line break causes a second run and can add a denial, but does not remove one.
- **Codex fields.** Hooks read `tool_input.command` as a string for both `Bash` and `shell_command` (`X/enforce-epic-merge-gate.ps1:191`, `X/enforce-epic-child-worktree-binding.ps1:76, 120-123`). No hook reads `cmd`. An array command is cast to a blank-joined string by the hooks, while the rewriter returns `''`: no second run, as today. State this as a limit.
- **apply_patch.** It also uses `tool_input.command` but is not in the second-run tool list: unchanged. Patch text in a Bash heredoc is rewritten for the decision only; the executed text does not change.
- **JSON round trip (not executed).** `JsonNode` is expected to keep untouched dates and large numbers as raw text and to escape non-ASCII characters without changing their value. Duplicate keys and lone surrogates can throw. With finding 1, a failed read can also produce a second payload with an empty command.

Mitigation for the parsers: read the command first with `ConvertFrom-Json`, as the gates do; return "no second run" when it holds no backslash before a line break; only then parse with `JsonNode`. An error after that point denies. Without this order, a payload that `JsonNode` rejects but that holds no such run would be newly denied.

## Recommended approach

Keep the decided design and add these corrections:

1. In the helper, set `$ErrorActionPreference = 'Stop'` inside both functions and use the parser order above. Replace the value under the key that the gates read.
2. In both dispatchers, wrap the rewriter call and the second run in try/catch. On error, return the block decision with a detail that names the shell reading.
3. Copy retained results, add the sentence, clear context and drop duplicates, then call the unchanged join.
4. In the allowlist hook, evaluate T, then T', inside `Get-PrAuthorCommandAllowlistReason`. Load the helper in a guarded statement; a load or rewriter failure returns a `PR_AUTHOR_COMMAND_NOT_ALLOWED: ` reason.
5. Mark second-run records in the trace only when a second run took place, so existing trace output is unchanged.

Rejected alternatives: changing the reader (two safety stops in #1367); using T' alone (it allows 6 named texts that are denied today); calling both readings in each gate (many files, and values could cross readings).

## Behavior semantics

- Order: run 1 on T; stop on deny. Run 2 only for `Bash` (Codex also `shell_command`) and only when T' differs from T.
- Result: deny when either run denies. With no retained second-run result, output is byte-identical to today.
- Failure: a missing helper gives the dependency denial; a rewriter or second-run dispatcher error gives `HOOK_DISPATCH_BLOCKED:`. One hook that throws gives no decision, as today.
- Known limits, unchanged from today: commands formed only by concatenated quoted parts; `-EncodedCommand`; a heredoc delimiter with an attached even run; comments inside `"$(...)"`; ANSI-C quotes; commands after `if`, `then`, `do`, `else`, `!`, `{`; a plain break after a comment with an apostrophe; array commands.

## Requirements mapping

| Requirement | Files |
|---|---|
| Shell reading and second payload | new `hook-command-shell-reading.ps1` in both hook trees |
| Second run, sentence, fail-closed | both `invoke-pretooluse-dispatch.ps1` |
| Consumer outside the dispatcher | `C/enforce-pr-author-command-allowlist.ps1` |
| Distribution, documentation, test lists | both bundles and `core.json` files; four skill copies; the two lists in section 4 |

No numeric acceptance criterion is proposed, so no numeric derivation is recorded.

## Testing implications

- Rewriter: run lengths 0 to 4, with LF and CRLF, for each of unquoted, double-quoted, single-quoted, comment, heredoc, `sh -c` and pwsh text; the depth limit; idle on text without a run.
- Payload: non-string and absent command, key case, duplicate keys, lone surrogate with and without a run, date, large number, non-ASCII text, and unchanged `cwd` and `session_id`.
- Dispatcher, with the runner mocked: no second run after a deny, for another tool, or when T' equals T; second-run deny with the token first and the sentence; empty reason; rewriter error; second-run error; `ask` in both runs; context; trace.
- Allowlist: T allowed and T' denied; both allowed; helper failure; AL-01 to AL-67 unchanged.
- Regression: the named texts of #1367 that T' alone allows must stay denied through the dispatcher.

## Pre-Mortem

- Review checklists: a reviewer could find the fail-closed claim untested. The plan needs a test for each error path in both dispatchers and the allowlist hook, and the change touches more than 3 production PowerShell files, so it belongs on the orchestrated route.
- Coverage: the two helper copies are measured separately, and a test that loads only one leaves the other uncovered. Run the unit cases against both copies and check line coverage for each.
- Mirror parity: a missed bundle copy, manifest entry or skill copy fails the Python, Pester and Jest parity checks. Update them in the same task as the source and run the harness generator in check mode.
- File size: no file approaches 800 lines, but `legacy-codex-hook-contracts.Tests.ps1` has 517 and its shared-module cap is 500. Add only the list entry there and put new tests in new files.
- Test isolation: dot-sourced dispatchers share script state, and a real runner would start hooks. Mock the runner, use the payload seams, start no process and write no temporary file in the unit tests.
- CI-only behavior: the process parity suite runs only in the CI integration lane and fails on doubled trace records if a corpus text triggers run 2. Leave the corpora unchanged and verify CRLF cases with explicit strings, so that Linux and Windows agree.
- Evidence: the measurements came from the prototype, which lacks the corrections above. Repeat the comparisons on the final files, record them under the feature's `evidence/` folder, and use `SCRATCH` in place of absolute paths.
