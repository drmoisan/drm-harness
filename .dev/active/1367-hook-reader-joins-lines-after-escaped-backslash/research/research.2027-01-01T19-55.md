# Research: hook reader joins lines after an escaped backslash (issue #1367)

Timestamp: 2027-01-01T19-55

Method: reading and searching only; no command or test was run. Statements marked "measured" come from `evidence/other/gate-measurement.2027-01-01T19-46.md`. All others are static findings. `BS` is one backslash, `LF` a line feed.

## Verdict

The proposed design is correct and is recommended unchanged. Only the four byte-identical copies of `hook-command-payload.ps1` need a production change, in one function. One hard constraint was found that the plan must carry: `tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` fails when either Codex copy exceeds 500 lines, and the file has 484 today.

## Current State Analysis

- Fault: `ConvertTo-CommandLineNormalizedText` runs `[regex]::Replace($CommandText, '\\\r?\n', ' ')`. It does not count the backslashes before the break, so `echo a BS BS LF <command>` becomes one record headed by `echo`.
- Chain: `ConvertTo-CommandLineNormalizedText` -> `Read-CommandLineSegment` -> `Read-CommandLineInvocationSegment` / `Add-CommandLinePosixRecord` -> `Get-CommandLineInvocation` / `Test-CommandLineInvocation`.
- The scanner `Read-CommandLineSegment` already consumes a backslash with the next character, so it is parity-correct. Only the step before it is wrong.
- Measured: eight gates admit a governed command on the second line. The proposed reader denies all of them and loosens no correct denial.

## Design Judgement

| Rule | Judgement | Reason |
|---|---|---|
| 1. Parity | Agree | Same escape rule as the scanner, `Split-CommandLinePosixWord`, and `Split-OrchestrationCommandLine`. An even run leaves the break, which the scanner reads as a separator. |
| 2. Single-quoted span unchanged | Agree | PowerShell payloads go to `Add-CommandLinePowerShellRecord` with no second normalization, so the top-level pass must not alter them. Posix payloads are normalized again by `Add-CommandLinePosixRecord` and `Get-OrchestrationGateWrappedPatternIndex`. |
| 3. Fallback to rule 1 | Agree | With a heredoc, a comment, or an unclosed quote, quote tracking can lose its place. Rule 1 alone joins every odd run exactly as today. `<<` also matches here-strings and shifts, which only selects the fallback more often. |
| 4. CRLF as today | Agree | dash and bash end the command at CRLF (measured). Changing that is a separate behavior change. |

Nesting was checked by reading:

- Double-quoted payload holding `BS BS LF`: kept at the top level; `Split-CommandLinePosixWord` reduces it to `BS LF`; the second pass joins it, as the inner shell does.
- Single-quoted payload holding `BS LF`: kept at the top level, joined on expansion.
- Visible effect of rule 2: `RawText`, `Tokens`, and `PresenceText` of the outer record hold `BS LF` where they held a space. Presence tests match whole words, so no decision change was found.
- ANSI-C quoting (`$'\''`) desynchronizes quote tracking in both the reader and the scanner. This limit exists today and is not widened.

## Candidate Approaches

**A. Parity only.** Smallest change and fixes the eight-gate fault. It leaves `pwsh -Command 'Set-Location C:BS LF poetry install'` admitted (measured).

**B. Parity, single-quote preservation, and fallback (recommended).** Fixes both measured classes inside one function.

### Rejected alternatives

- A: leaves a measured wrong admit.
- Moving continuation handling into the scanner: larger change; it alters raw-text readers and the `RawText` contract.

### Implementation note (not executed)

The loop in `ConvertTo-CommandLineNormalizedText` already consumes `\` plus the next character outside single quotes. Handling "next is LF or CRLF" in that branch (emit one space) therefore gives rules 1 and 2 without a separate run counter. Rule 3 then needs a parity-only replacement before the loop, for example `(?<!\\)((?:\\\\)*)\\\r?\n` -> `$1` plus a space, when the fallback applies. The unclosed-quote condition is known only after scanning, so it needs a pre-check or a second pass. The `{}` placeholder test looks at neighbouring whitespace and backslashes and must keep its result for `{} BS LF`.

## Behavior Semantics

| Input | Result |
|---|---|
| Odd run before LF or CRLF, outside single quotes | Last backslash and break become one space; other backslashes stay |
| Even run before LF or CRLF | Text unchanged; break separates commands |
| Any run inside a closed single-quoted span, no fallback | Text unchanged |
| `<<`, word-start `#`, or unclosed quote anywhere | Parity applies everywhere, including inside single quotes |
| No backslash before a break | Same output as today |
| Second application to the output | No further change (measured by fuzz) |

## Consumers

All consumers below receive the fix through the shared reader and need no edit.

| Consumer | Trees | Fault reaches decision |
|---|---|---|
| `enforce-pr-author-skill-helpers.ps1` and `.cleanup`, `.docs-only`, `.epic-base-branch`, `.release` siblings | Claude | Yes (gate measured) |
| `enforce-orchestration-preimplementation-gate.ps1` with `-commands`, `-operands`, `-classify`, `-epic-scope`, `-targets` | both | Yes (measured on Claude) |
| `enforce-epic-merge-gate.ps1` through `-command` | both | Yes (measured on Claude) |
| `enforce-epic-worktree-removal-gate.ps1` | both | Yes (measured on Claude) |
| `enforce-parallel-worktree-removal-gate.ps1` | Claude | Yes (measured) |
| `worktree-poetry-venv-policy.ps1` | both | Yes (measured on Claude) |
| `test-execution-command-form.ps1` | both | Yes (measured on Claude) |
| `enforce-promotion-mcp-only.ps1` | both | Yes (measured on Claude) |
| `enforce-epic-merge-gate-direct.ps1` | both | Yes, static |
| `enforce-epic-merge-gate-review.ps1` | both | Yes for binding, static |
| `enforce-docs-complete-gate-target.ps1` | Claude | Reached, no wrong admit |
| `enforce-pr-author-command-allowlist.ps1` | Claude | Reached, no wrong admit (measured) |
| `validate-bash.ps1` | both | No; it segments raw text first (measured on Claude) |
| `enforce-parallel-abandon-gate.ps1` | Claude | No |
| `hook-docs-only-diff.ps1` | both | No |
| `bash-command-shape-guidance.ps1` | Claude | No |

Codex gates were not measured. They load the byte-identical reader, so the same result is expected.

Details for the gates read statically:

- **enforce-epic-merge-gate-direct**: `Get-EpicMergeGateDirectGitWord` finds no `git` command in `echo a BS BS LF git merge ...`, so `Get-EpicMergeGateDirectMergeDecision` reports that it does not apply. This is a wrong admit that the reader fix closes.
- **enforce-epic-merge-gate-review**: the trigger `Test-EpicMergeGateReviewMergeText` does not need a `gh` word and still fires. `Get-EpicMergeGateReviewBoundPrNumber` binds `gh pr merge --merge --body x BS BS LF 42` to PR 42, although the shell merges the current branch's PR. After the fix there are two records and no binding, so the gate denies.
- **enforce-docs-complete-gate-target**: a leftover backslash makes the command non-plain, and `Test-DocsCompleteGateMergeCandidate` still finds the merge in raw text, so it denies before and after.
- **enforce-parallel-abandon-gate**: `Get-ParallelAbandonNormalizedCommand` collapses whitespace itself and calls only the scanner.
- **hook-docs-only-diff**: `Get-DocsOnlyMergeShapeViolation` requires exactly one raw scanner segment, so a second line already fails the exemption.
- **bash-command-shape-guidance**: runs after a deny and only builds text.

## Other Backslash-Break Patterns

No other occurrence must change.

| Location | Effect on an even run | Change |
|---|---|---|
| `Read-DocsCompleteGatePlainCommand` (two patterns) | Classified as not plain; fails closed | No |
| `Test-DocsCompleteGateMergeCandidate` (joined form) | The raw form is also tested; fails closed | No |
| `ConvertTo-EpicMergeGateReviewScanText` (both trees) | May join words, but the trigger does not need `gh`; fails closed | No |
| `Test-OrchestrationGateCommandModelled` (both trees) | Not modelled, so the hit stands; fails closed | No |

Other languages: no equivalent rule exists. `scripts/dev_tools/plan_gate_commands.py` and `extensions/drm-harness/src/lib/validate/plan-gate-commands.ts` split plan command spans and have no continuation rule. `.claude/lib/docs/DocsTypeScriptTokens.psm1` handles TypeScript source escapes only.

## Existing Tests on Joined Lines

All of these remain valid; none encodes the fault.

- `hook-command-payload.Tests.ps1` `PY-17`; `hook-command-invocation.Issue824.Tests.ps1` `IV-19`: one backslash.
- `enforce-promotion-mcp-only.Issue824.Tests.ps1` `PM-12`, `PM-13`, `PM-23`: one backslash, the last in a double-quoted payload.
- `EpicMergeGateReview.Cases.Helpers.ps1` `line-continuation-review-pending`: one backslash, used by both trees.
- `enforce-docs-complete-gate-target.Tests.ps1` and `enforce-docs-complete-gate-compound.Tests.ps1` continuation rows: one backslash; the comment rows use the fallback.
- `enforce-orchestration-preimplementation-gate.Classification.Cases.ps1` `ED-92`: two backslashes inside `sh -c '...'`, expects a hit. The hit stands.
- `enforce-orchestration-preimplementation-gate.TaskTrial.Tests.ps1` row `commit -m x BS BS LF git add`: expects denial, which stands.
- `enforce-orchestration-preimplementation-gate-helpers.ChainEscape.Tests.ps1`: tests its own splitter.

## Requirements Mapping

| Requirement | Change |
|---|---|
| Even run keeps the break; odd run joins | `ConvertTo-CommandLineNormalizedText` |
| Single-quoted payload text is preserved | same function |
| Ambiguous text fails closed | same function |
| Both runtimes and both bundles agree | identical edit in the four paths below |
| Help matches behavior | `.DESCRIPTION` of the same function |

Files to change:

- `.claude/hooks/hook-command-payload.ps1`
- `.codex/hooks/hook-command-payload.ps1`
- `extensions/drm-harness/resources/claude-customizations/.claude/hooks/hook-command-payload.ps1`
- `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/hook-command-payload.ps1`

These are four production PowerShell files, so the work belongs on the orchestrated large path; the batch-budget hook denies the fourth file elsewhere.

**Documents.** Only the function help states the old rule ("Replaces each backslash + optional CR + LF with one space"). No rule, skill, or document under `.claude`, `.codex`, `.agents`, `.github`, `docs`, or `config` was found to state it. The `execution-environment` sentence about a backslash before a newline describes `Test-OrchestrationGateCommandModelled` and stays correct.

**Manifests and registries.** No change. The file is already in both `pack-manifests/core.json` files, no hook is added, and the settings and dispatcher registries do not name it. A new test file needs no entry in `config/poshqc-shard-weights.json`.

## Testing Implications

Add two new sibling files; both follow the `$script:Runtimes` pattern of `hook-command-consumers.Issue824.Tests.ps1`, which runs the Claude and Codex copies.

1. `tests/scripts/claude-hooks/hook-command-payload.LineContinuation.Tests.ps1`: reader level. Cases: one to four backslashes with LF and CRLF; double-quoted; single-quoted Posix and PowerShell payloads; each fallback trigger; quoted-delimiter heredoc ending in two backslashes; `{}` beside a continuation; idempotence.
2. `tests/scripts/claude-hooks/hook-command-consumers.Issue1367.Tests.ps1`: gate level, one `Describe` per hook. Each gate gets the faulty text (now governed), a single-backslash control, and an ungoverned control.

`hook-command-payload.Tests.ps1` (310 lines) could hold the reader cases, but a sibling keeps the matrix separate. Do not extend `enforce-docs-complete-gate.Tests.ps1` (757 lines).

| Gate | Function to call | Seams to mock |
|---|---|---|
| Preimplementation | `Test-ImplementationCommand` | `Get-EpicScopeCheckpointText` (`-ModuleName EpicScopeResolution` on Claude, unscoped on Codex), `Register-EpicStateBaselineMock` |
| Merge, command scope | `Test-EpicMergeGateCommandInScope` | none |
| Merge, direct | `Get-EpicMergeGateDirectGitWord` | none |
| Merge, review binding | `Get-EpicMergeGateReviewBoundPrNumber` | none identified |
| Epic removal | `Invoke-EpicWorktreeRemovalGateDecision`, `Invoke-CodexWorktreeRemovalDecision` | run-target and checkpoint readers, `Get-WorktreeRunMainCheckoutRoot` |
| Parallel removal | `Invoke-ParallelWorktreeRemovalGateDecision` | `Resolve-ParallelWorktreeGateRunTarget`, checkpoint readers, `Get-WorktreeRunMainCheckoutRoot` |
| Promotion | `Get-PromotionBypassReason` | none |
| Poetry | `Get-WorktreePoetryMutatingInvocation` | none |
| Test execution | `Get-TestExecutionCommandRecord` | none |
| PR author | `Invoke-PrAuthorSkillDecision` | `Get-PrAuthorCheckpointContent` |

For the promotion gate use `gh -R o/r issue create`, and for preimplementation `git -C /tmp/x commit`; the plain spellings were already denied and would not fail before the fix (measured). Build CRLF in the string, not in a fixture file.

## Follow-Ups

None is made worse by the fix.

| Item | Status |
|---|---|
| Comment ending in one backslash hides the next command | Confirmed: an odd run joins, while the shell ends the comment |
| One backslash before a quoted-delimiter heredoc terminator | Confirmed: an odd run joins, while the shell does not |
| Odd run before CRLF | Confirmed: joined here, ends the command in dash and bash |
| Word split by a continuation (`comBS LF mit`) | Confirmed: joined with a space, while the shell joins with nothing |
| PowerShell payload under the fallback | Confirmed: rule 1 still joins an odd run that PowerShell reads literally |

Additional items found by reading, not measured:

- `enforce-parallel-abandon-gate.ps1`: in `--disposition BS LF abandon`, a stray backslash token separates the two words, so the command appears to be allowed without the marker. Also, collapsed line breaks let a `--confirm-abandon` on another line count for the same segment. No test covers either.
- `validate-bash.ps1`: raw-text literal matching appears not to match a blocked phrase split by a continuation, such as `rm BS LF -rf`. The `git` forms are covered by the structural check.
- ANSI-C quoting desynchronizes quote tracking in the reader and scanner.

## Pre-Mortem

- Review checklists: a reviewer could report the fallback as a remaining gap or ask for the listed follow-ups; the spec must state them as out of scope with the reasons above.
- Coverage: the fallback branches could be left uncovered; the reader suite needs one case for each trigger (`<<`, word-start `#`, unclosed quote) in both runtimes.
- Mirror parity: a missed copy fails `cross-tree-helper-identity.Tests.ps1`, `legacy-codex-hook-contracts.Tests.ps1`, or the two bundle contract tests; copy the finished file to the other three paths after formatting and compare hashes.
- File size: the Codex contract suite fails above 500 lines and 484 are used, so the net addition must be at most 16 lines including help; compact the function rather than add a helper file, which would need manifest entries.
- Test isolation: gate tests could read live checkpoints or the main checkout; mock the seams listed, register mocks after dot-sourcing in each `Describe`, and use no temporary files.
- CI-only behavior: a CRLF fixture could be rewritten at checkout and Windows line endings could alter here-strings; compose every break as an escape sequence in the string.
- Evidence: a gate case using a spelling that was already denied would pass before the fix and prove nothing; record a failing run of the new cases against the old reader under `evidence/regression-testing/`.
