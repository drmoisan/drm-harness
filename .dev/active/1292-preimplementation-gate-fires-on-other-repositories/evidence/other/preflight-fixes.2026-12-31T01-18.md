# Preflight Fixes, Round Two (Issue #1292)

Timestamp: 2026-12-31T01-18
Plan: .dev/active/1292-preimplementation-gate-fires-on-other-repositories/plan.2026-12-30T19-34.md
Earlier record: .dev/active/1292-preimplementation-gate-fires-on-other-repositories/evidence/other/preflight-fixes.2026-12-31T01-04.md

Each fix edits task text only. No task was added, removed, or reordered. [P1-T5] inherits both fixes through its requirement of the same command shapes and seams as [P1-T2].

1. [P1-T2] F9 | literal formatting (quoting) | `$script:CommandLineSegmentDelimiters` in `.claude/hooks/hook-command-scanner.ps1` (byte-identical in `.codex/hooks/`) includes `{` and `}`. An unquoted brace selector therefore splits into separate segments, and `Get-OrchestrationCommandTarget` adds the session root for the non-git segment, so the row fails condition 2 and never reaches the glob check of condition 3. The task text now single-quotes the selector (`ConvertTo-CommandLineToken` removes the quotes and keeps the token whole) and states that the common-dir seam returns a distinct value for that selector, so the glob or tilde check alone makes the row false. The asserted value, `$false`, is unchanged.
2. [P1-T2] F18 | citation precision | The row rationale said condition 3 fails on `Test-CommandLineTokenLiteral`. In `Get-OrchestrationGateCommandTargetOperand`, the `-C` value returned by `Get-OrchestrationGateCommandOperandPath` (from `GlobalOptions`, with no literal filter) is checked first and sets `Unresolved`. The rationale now names that path as well as the literal check. Command shape and assertions are unchanged.

## Traces confirmed without change

- F19: `Get-CommandLineInvocationOperand` in `hook-command-invocation.ps1` keeps non-literal operands in `Operands`, and `Get-OrchestrationGateCommandOperandPath` returns absolute `Operands` with no literal filter, so `/synthetic-repos/other/$F` reaches `Unresolved`. A relative `$F` fails the absolute pattern in both the `Operands` and walked filters and is ignored. Conditions 1 and 2 pass because `Get-OrchestrationCommandTarget` collects only `-C` selectors as git targets.
- F20 to F22: conditions 1 to 3 pass (literal absolute selector and operands); condition 4 fails on containment against the session root (F20) or the registered root (F21, F22).
- F23: `ConvertFrom-HookTargetWorktreePorcelain` (Claude module and Codex `hook-target-worktree.ps1`) sets `Prunable` on a `prunable <reason>` line and still emits the record, so a predicate that includes prunable roots denies, and a predicate that filters them reaches condition 5 and breaks the zero common-dir-call assertion.
- The targets, operands, invocation, and scanner helpers are byte-identical between `.claude/hooks/` and `.codex/hooks/`, and the two `Get-OrchestrationGateCommandOperandPath` function bodies are identical, so the Codex rows of [P1-T5] behave the same.
