# Research: PREIMPLEMENTATION_GATE blocks git add/commit/commit-tree in unrelated repositories (Issue #1292)

- Issue: #1292 (work mode full-bug)
- Branch: bug/preimplementation-gate-fires-on-other-repositories-1292
- Scope read: `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` and its siblings, `.codex/hooks/` twins, `.claude/lib/worktree-resolution/HookTargetWorktree.psm1`, `.claude/hooks/validate-bash.ps1`, `.claude/hooks/hook-command-invocation.ps1`, the gate test suites under `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`, and the `execution-environment` brief.
- Tool limits: this agent cannot run git, gh, or PowerShell. Facts that need a run are marked UNVERIFIED.

## A. Is the defect already fixed on the current tree?

No. Neither case is fixed on the current tree (which equals origin/main per the delegation prompt; UNVERIFIED by this agent).

Evidence of absence:

- A repository-wide search of `*.ps1`/`*.psm1` for `1292`, `commit-tree`, `OutsideSession`, and `OutOfRepository` returns no match (SearchScope: worktree root; SearchPatterns: those four literals; SearchResult: none).
- A search of `tests/` for `git (commit|add)-[a-z]` returns no match, so no test pins either the current or the expected `commit-tree` behavior.
- Case 1 is decided by the session-root fallback described in section B.1; case 2 by the unchanged stage-1 staging regex described in section B.2.

## B. Decision paths

### B.1 Case 1: `git -C <unrelated repo> add -- <file>` with no ready session checkpoint

1. `Invoke-OrchestrationPreimplementationGateDecision` (Claude gate) reads `command` and calls `Test-ImplementationCommand`.
2. `Test-ImplementationCommand`: `$isStaging` is true because `Test-CommandLineInvocation -CommandWord 'git' -SubcommandPath @('add')` matches structurally; `Get-CommandLineStructuralWalk` in `hook-command-invocation.ps1` absorbs the `-C <value>` global option before comparing the subcommand token. Index 0 is `$structural`, so stage 2 is skipped. `Test-ExemptOrchestrationStagingCommand` (`-helpers.ps1`) does not exempt an arbitrary pathspec, so the function returns `$true`.
3. `Get-OrchestrationEpicScopeDecision` (`-epic-scope.ps1`): `Get-OrchestrationCommandTarget` (`-targets.ps1`) returns `Targets = @('<unrelated repo>')`. `Resolve-OrchestrationEpicTargetVerdict` returns `none` when neither the session root nor the target is epic scope, so the gate continues. When the session root is in epic scope, the unrelated target is not epic scope and the verdict is `deny` with `target-mixed` (and `Get-OrchestrationEpicBoundChildAdmission` does not admit it, because the target is not a registered worktree). The defect therefore also occurs in epic sessions, through a different deny text.
4. Single-feature branch: `Read-OrchestrationGateCheckpoint -Mode 'single-feature' -Command` calls `Resolve-OrchestrationGateTarget`, which calls `Get-OrchestrationGateCommandTargetOperand` (`-operands.ps1`). That returns `Paths = @('<unrelated repo>')` (the `-C` value, from `Get-OrchestrationGateCommandOperandPath` and from the git branch of `Get-OrchestrationGateHostOperand`).
5. `Resolve-HookTargetWorktree -CommandOperandPath` (`HookTargetWorktree.psm1`), nested helper `Resolve-HookTargetPathSource`: the path is absolute, `Get-HookTargetWorktreeEnclosingRoot` finds no enclosing registered root, so `$root` stays `$session`, `$fellBack = $true`, and the result is `WorktreeRoot = <session root>`, `Source = 'SessionRoot'`. This is the fallback point named in the brief ("absolute paths in no registered worktree keep the session root").
6. `Resolve-OrchestrationGateTarget` returns `Status = 'SessionRoot'`; `Read-OrchestrationGateCheckpoint` reads `<session root>/artifacts/orchestration/orchestrator-state.json` through `Get-CheckpointContent`; it is absent, `Test-OrchestrationReady` is false, every allow leg (cleanup, bookkeeping, records, docs, parallel records, release receipt, release allowance) declines, and the final `PREIMPLEMENTATION_GATE_BLOCKED` deny is returned.

The Codex twin follows the same path: `Test-ImplementationCommand` in `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1`, `Get-OrchestrationEpicScopeDecision` in `.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1`, then its `Resolve-OrchestrationGateTarget` and `Read-OrchestrationGateCheckpoint`, which call `Resolve-HookTargetWorktree` from `.codex/hooks/hook-target-worktree.ps1` (byte-identical function text, per the module header).

### B.2 Case 2: `git commit-tree ...` in the session repository

1. Stage-1 pattern index 0 is `'(^|\s)git\s+(add|commit)\b'`. `\b` matches between `t` and `-`, so the regex matches the ScanText `git commit-tree ...`.
2. `$isStaging` is false: `Get-CommandLineStructuralWalk` compares the subcommand token with `-ne` against `commit`, and `commit-tree` is a different token. Index 0 is therefore a regex-only hit.
3. Stage 2, `Test-OrchestrationGateInvocationConfirmed -PatternIndex 0` (`-commands.ps1`, governed word `git`): the record carries `git`, and `Test-OrchestrationGateMentionHostRecord` returns false because `commit-tree` is not in the `git` entry of `Get-OrchestrationGateMentionHostTable` (`grep`, `log`, `show`, `diff`, `blame`, `ls-files`, `status`). Rule 3 confirms the hit. A `$(git write-tree)` substitution would also confirm it through the D17 "not modelled" rule.
4. `Test-ExemptOrchestrationStagingCommand` does not exempt it, so `Test-ImplementationCommand` returns true and the single-feature path denies as in B.1.

Observation: `git -C <path> commit-tree` is not classified today, because the regex needs `git` and `commit` adjacent and the structural check does not match `commit-tree`. Only the bare `git commit-tree` form is affected. No other object-only plumbing (`hash-object`, `mktree`, `mktag`, `write-tree`) matches any stage-1 pattern; `commit-graph` matches by the same `\b` defect.

## C. validate-bash and reusable helpers

- `.claude/hooks/validate-bash.ps1` does not resolve a target repository. `Get-CdChainedReadCommandMatch` only detects a `cd` segment followed by a read command (`$script:CdChainedReadCommandPattern`, `$script:CdChainedReadCommandWords`); `Get-BlockedBashPattern` and `Get-BlockedStructuralGitMatch` match destructive patterns. The issue's statement that validate-bash "already does" target resolution is not supported by the code. It offers no reusable helper.
- Reusable helpers that exist in the gate surface:
  - `Get-OrchestrationCommandTarget` and `Get-OrchestrationGitSelectorTarget` (`-targets.ps1`, pure, byte-identical in four copies): per-segment targets; a non-git segment or a git segment without `-C` contributes the session root; `cd`, wrapper-led git, `GIT_DIR`/`GIT_WORK_TREE`/`GIT_COMMON_DIR`/`GIT_INDEX_FILE`, `--git-dir`, `--work-tree`, `-c core.worktree`, unmodelled git options, relative, backslash, and dot-segment selectors make the result unresolved.
  - `Get-OrchestrationGateCommandTargetOperand` (`-operands.ps1`): sets `Unresolved` for a non-literal selector or operand (`TARGET_WORKTREE_NOT_DERIVABLE` path).
  - `Get-OrchestrationGateWorktreeList` (both `-epic-scope.ps1` files): the listing seam; `ConvertFrom-HookTargetWorktreePorcelain` and `Get-HookTargetWorktreeEnclosingRoot` (`HookTargetWorktree.psm1` / `hook-target-worktree.ps1`).
  - Precedent for an "outside every registered worktree and the session root" allow: `Test-OrchestrationCleanupScratchWrite` (`-cleanup.ps1`) with `Test-CleanupScratchPath` (`hook-cleanup-context.ps1`), the #1026 scratch rule.

## D. Design

### Candidate approaches

1. Change `Resolve-HookTargetWorktree` so an absolute path in no registered worktree returns a distinct "outside" result. Rejected: the resolver is shared by the batch-budget hooks, the file-size gates, `Resolve-AgentTargetWorktree`, and the review coverage hooks, whose documented behavior relies on the session-root fallback; it also runs after the epic-scope decision, so epic sessions would still deny.
2. Add a foreign-repository exit to both gates, evaluated for the command leg directly after `if (-not $requiresReadyCheckpoint)` and before `Get-OrchestrationEpicScopeDecision`, in a new byte-identical sibling. Selected.

### Recommended design, case 1: foreign-repository exit

New sibling `enforce-orchestration-preimplementation-gate-foreign.ps1` (four byte-identical copies) defining:

- `Get-OrchestrationGateRepositoryCommonDir -Path <abs>` (process seam): runs `git -C <Path> rev-parse --path-format=absolute --git-common-dir`, returns the normalized output or `$null` on a non-zero exit or an exception.
- `Test-OrchestrationGateForeignRepositoryCommand -Command <text> [-SessionRoot (Get-Location).Path]`, returning `$true` only when every condition holds, evaluated in this order (pure checks first, so no process starts for an ordinary command):
  1. `Get-OrchestrationCommandTarget -Command -SessionRoot` is `Resolved`. This rejects `cd`, wrappers around git, relocation variables and options, unmodelled git options, relative, backslash, dot-segment, and missing selectors.
  2. Every target differs from the session root. Because a non-git segment and a git segment without `-C` contribute the session root, a chained `git -C <other> add x && pytest` or `git -C <other> add x; git add y` is not foreign.
  3. `Get-OrchestrationGateCommandTargetOperand` is not `Unresolved`, and every selector token is literal (`Test-CommandLineTokenLiteral`) and holds no glob or tilde character (`*`, `?`, `[`, `]`, `{`, `}`, `~`). A `$W` selector therefore still reaches the existing `TARGET_WORKTREE_NOT_DERIVABLE` deny.
  4. Each candidate (every target and every absolute operand path) is neither equal to, under, nor an ancestor of the session root or any registered root from `Get-OrchestrationGateWorktreeList` (prunable roots included). A listing that throws or names no worktree returns `$false` (fail closed; the later resolver then denies as today).
  5. `Get-OrchestrationGateRepositoryCommonDir` returns a non-null value for every target and for the session root, and no target value equals the session value (OrdinalIgnoreCase after forward-slash normalization). A failure returns `$false`. This confirms "different repository" and covers a symlinked or 8.3 spelling of the session repository that the textual check cannot see.
- Gate wiring, one line per gate: `if ($command -and (Test-OrchestrationGateForeignRepositoryCommand -Command $command)) { return Get-OrchestrationPreimplementationGateAllowDecision } # Foreign-repository exit (issue #1292).`
- Dot-source, guarded (`try { . ... } catch { Add-HookDependencyFailure ... }`), from each surface's `-epic-scope.ps1`, not from the gate, because of the Codex line budget (section E).

Fail-closed properties retained: unresolvable selectors deny with `TARGET_WORKTREE_NOT_DERIVABLE` as today; listing failure and common-dir failure keep today's decision; every Write/Edit and every non-git command is unchanged.

Rationale for the common-dir step: a textual containment check alone would allow an alias spelling of the session repository (fail open). The step runs only for a command whose every target is already textually outside every registered root, so ordinary gated commands start no extra process. Precedent for a process seam on an allow-side leg: `Get-OrchestrationGateStagedIndex`.

UNVERIFIED for the orchestrator: (a) that `git rev-parse --path-format=absolute --git-common-dir` prints a canonical (symlink-resolved) path on Linux and Windows with Git 2.56, so an alias of the session root yields an equal value; confirm with one run from a symlinked path. (b) The real-world behavior of `git -C <dir> add` when `<dir>` is not a repository (expected `fatal: not a git repository`; the predicate returns `$false` then, so the decision is unchanged).

Out of scope (state as non-goals): `--git-dir`/`--work-tree`/`GIT_DIR` forms stay denied (relocation rule); `cd <other> && git add` stays denied (directory-change rule); a Write or Edit of an implementation-extension file in another repository stays denied (only a temp-root scratch path is allowed, #1026).

### Recommended design, case 2: staging pattern boundary

- Change stage-1 pattern index 0 in both gates from `'(^|\s)git\s+(add|commit)\b'` to `'(^|\s)git\s+(add|commit)(?![\w-])'`. This stops `commit-tree` and `commit-graph` from matching and keeps `commit`, `commit;`, `commit"`, `commit&&`, and end-of-line matches. The structural check, stage 2, the bookkeeping exemption, and the other four patterns are unchanged.
- Rejected alternative: adding `commit-tree` to the `git` mention-host subcommands of `Get-OrchestrationGateMentionHostTable`. It misstates the table's meaning (non-executing mention hosts) and leaves the common `$(git write-tree)` form classified through the D17 "not modelled" rule.
- Accepted residual (document as policy-level, not security): `commit-tree` plus `update-ref` can create a branch commit without the gate. `update-ref`, `update-index`, and `read-tree` are already ungated, so the change adds no new route around the index gate.
- No test pins the pattern literal (search of `tests/` for the literal returned no match; the #545 frozen-literal evidence is historical and not a test).

## Behavior Semantics

| Input (no ready session checkpoint) | Today | After |
|---|---|---|
| `git -C /other/repo add -- f` (other repo, not registered) | deny | allow |
| `git -C /other/repo add -- f && git -C /other/repo commit -m m` | deny | allow |
| `git -C /other/repo add -- f && pytest` | deny | deny |
| `git -C $W add f` | deny `TARGET_WORKTREE_NOT_DERIVABLE` | unchanged |
| `git -C <registered worktree> add f` | that worktree's checkpoint decides | unchanged |
| `git -C <dir under session root> add f` | deny | unchanged |
| `git -C <ancestor of session root> add f` | deny | unchanged |
| `git -C /other add f`, listing fails or empty | deny `TARGET_WORKTREE_NOT_DERIVABLE` | unchanged |
| `git -C /other add f`, common-dir read fails or equals session | deny | unchanged |
| `GIT_DIR=/x git -C /other add f`, `git --git-dir=/x add f` | deny | unchanged |
| `git commit-tree <tree> -p HEAD -m m` | deny | allow |
| `git commit -m m`, `git commit;` | deny | unchanged |

## Requirements Mapping

State model: no new state. The predicate is stateless and reads only the command text, `Get-Location`, the listing seam, and the common-dir seam.

## E. File Inventory

Production files (all PowerShell; four copies of each shared file):

| File | Change | Logical lines today | Bound |
|---|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` and `extensions/drm-harness/resources/claude-customizations/.claude/hooks/` copy | pattern index 0; one exit line | 503 | 800 hard; no pinned bound found |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/` copy | pattern index 0; one exit line | 499 | pinned `<= 500` by `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1` ("keeps <File> at or under 500 lines") |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` and Claude bundle copy | one guarded dot-source line | 448 | none pinned found |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` and Codex bundle copy | one guarded dot-source line | 497 | pinned `<= 500` (same test) |
| New `enforce-orchestration-preimplementation-gate-foreign.ps1` in `.claude/hooks/`, `.codex/hooks/`, and both bundles | new | 0 | keep under 500 |
| `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` | list the new file | n/a | n/a |

Line counts were read with the Grep tool counting every line (`^`). The Codex gate (499) has one line of headroom, so the dot-source line must go into the Codex `-epic-scope.ps1` (497, three lines of headroom), and the gate gains only the exit line. The bundle copies of the gates are byte-identical (`tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Tests.ps1` and the Codex epic-scope test's byte-identity rows). No entry for these files exists in `config/file-size-baseline.json`.

UNVERIFIED: whether the hook entries of the Codex `core.json` are hand-maintained or regenerated. `scripts/dev_tools/generate_codex_agent_variants.py` maps `core.json` to agent families (`CORE_FAMILIES`); the planner confirms by running the generator with `--check` after the edit.

Brief update required (four byte-identical copies: `.claude/skills/execution-environment/SKILL.md`, `.agents/skills/execution-environment/SKILL.md`, and both bundle copies). Two facts in `## Hook Execution Context` change:

- The preimplementation-gate item states "relative operands and absolute paths in no registered worktree keep the session root"; add the #1292 foreign-repository exit for git commands.
- The "Preimplementation gate classification and bookkeeping leg (#1160)" item states that `Test-ImplementationCommand` "keeps its five stage-1 patterns"; add that the staging pattern no longer matches a hyphen-continued subcommand (#1292).
- Add the new parity test to `## Contract Tests That Pin Mirrored Files`.
- Section-scoped token tests that read this section and must keep passing: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1` (tokens `enforce-orchestration-preimplementation-gate-operands.ps1`, `TARGET_WORKTREE_NOT_DERIVABLE`, `--directory`, `--chdir`, `-WorkingDirectory`, `run-test-suite.sh`) and `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1`. Append text; do not remove those tokens.

Test helper change: `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1`, in `Register-EpicStateBaselineMock`, beside the existing `Get-OrchestrationGateWorktreeList` block: when the seam list contains `Get-CheckpointContent` and `Get-OrchestrationGateRepositoryCommonDir` is loaded, mock it to `$null`. This keeps every suite that uses the baseline at today's decision (the foreign exit fails closed) and prevents a git process in those suites.

Existing tests and their disposition:

- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CommandExemption.Tests.ps1`, context "issue #671 worktree selector deny cases", rows L2, L3b, L6, L7, "selector with a non-exempt pathspec operand", "selector with the tree-wide all flag", "selector with an absolute pathspec operand", and "selector with an output redirection" use `-C C:/repo/wt`, which lies outside the baseline listing (session root only). Without the common-dir mock they would flip to allow. Disposition: unchanged, provided the helper change above lands in the same task as the predicate. Same for `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-command-exemption.Selectors.Tests.ps1`.
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.TargetWorktree.Tests.ps1` (T4, T6, T7, T10) and `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-target-worktree.Tests.ps1` (C9, C12): unchanged. T4 targets a registered worktree (the predicate adds one listing call; T4 does not count listing calls); T6 has an `echo` segment (session-root target, no listing call); T10 and C12 use an empty listing (predicate false, no checkpoint read).
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Tests.ps1` and its Codex twin with `enforce-orchestration-preimplementation-gate-operands.Cases.ps1`: rows assert exact `ListingCalls`. Every gate row is non-git, relative, or `$W`, so the predicate stops at condition 1 or 2 before any listing call. Unchanged.
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Cleanup.Tests.ps1` (listing count rows at the manifest Write and "starts no listing process when every prefilter fails"): Write or `git commit -m wip` without `-C`; unchanged. Cleanup consolidation `git -C <consolidation root>` rows target a registered root; the predicate returns false after one extra listing call; no row there counts listing calls for that command (planner confirms by reading the full file).
- Suites that dot-source the gate without registering the `Get-CheckpointContent` baseline (so the common-dir mock is not applied): `enforce-orchestration-preimplementation-gate.EpicFanIn.Tests.ps1`, `.EpicScope.Tests.ps1`, `.MergedFollowUp.Tests.ps1`, `.Parity.Tests.ps1`, `.AttributionTrailer.Tests.ps1`, `enforce-orchestration-preimplementation-gate-release.Tests.ps1`, `hook-release-allowance-context.Tests.ps1` (Claude), and `tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1`. Preflight reads each for a `git -C <absolute path outside its listing>` command; any hit needs the seam mocked in that suite. UNVERIFIED by this agent.
- `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1` line-bound rows: pass if the Codex gate stays at 500 and the Codex `-epic-scope.ps1` at 498.
- Classifier suites (`enforce-orchestration-preimplementation-gate-classifier.Tests.ps1`, `.Classification.Tests.ps1`, `.TriggerScoping.Tests.ps1`, Codex `-classification.Tests.ps1`, `-trigger-scoping.Tests.ps1`): no row uses `commit-` (search returned none). Unchanged.
- `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`: requires the guarded dot-source shape for the new sibling.
- Codex fan-in order rows (`enforce-orchestration-preimplementation-gate.EpicFanIn.Tests.ps1`, Codex `-epic-fan-in.Tests.ps1`) assert that the `hook-epic-regeneration.ps1` try statement precedes the first function; a new try statement placed beside the other dot-sources keeps that.
- Python contract tests: `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, both `*_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`.

New tests (no temporary files): a parity suite for the four copies of the new sibling (SHA256 identity, `<= 500` lines, `core.json` listing); predicate rows for Claude and Codex; gate rows for both cases on both surfaces, including an epic-scope session row.

## F. Test Seams

- Session root: `(Get-Location).Path`; tests compute it with `ConvertTo-HookTargetWorktreeNormalizedPath -Path (Get-Location).Path` and build the porcelain listing from it.
- Listing: `Mock Get-OrchestrationGateWorktreeList { $listing }` with in-memory porcelain text (`Set-TargetFixture` in the TargetWorktree suite, `Set-OperandFixture` in the operands suite); the baseline helper mocks it with a session-root-only listing.
- Checkpoints: `Mock Get-CheckpointContent` with `-ParameterFilter { $Path -eq ... }`; epic-scope reads through `Register-EpicStateBaselineMock` and module-scoped mocks of `Get-EpicScopeCheckpointText` and `Get-WorktreeRunCheckpointText`.
- New: `Mock Get-OrchestrationGateRepositoryCommonDir` with `-ParameterFilter { $Path -eq ... }` returning distinct or equal synthetic paths (`/synthetic-repos/other/.git`, `<session>/.git`), or `$null` for failure.
- Paths use `/synthetic-*` roots and forward slashes, so the Linux hook-suite job sees no drive letters or backslashes.

## Numeric Derivation Evidence

No numeric count, enumeration, or population is proposed for a `spec.md` acceptance criterion. The line counts and copy counts above are inventory facts for planning, not acceptance-criterion assertions.

## Pre-Mortem

- Review checklists: a reviewer may flag the allow-side exit as weakening a gate. Mitigation: the plan states the fail-closed conditions 1 to 5, the out-of-scope forms, and the `commit-tree` residual as a policy-level control, and adds deny rows for each rejected form.
- Coverage: the new sibling must reach 85% line coverage in `artifacts/pester/powershell-coverage.xml`; the default body of `Get-OrchestrationGateRepositoryCommonDir` is process-bound. Mitigation: keep that body to one wrapped git call and cover the failure branch by mocking the inner call through a wrapper, or accept its few uncovered lines while the file stays above 85%.
- Mirror parity: the new sibling, both gates, both `-epic-scope.ps1` files, both `core.json` manifests, and four brief copies change together. Mitigation: one task copies each edited file to its bundle and runs the push-down contract tests, the new parity suite, and the generator `--check`; the brief-update task is named in this bullet.
- File size: the Codex gate is at 499 lines against a pinned 500 and the Codex `-epic-scope.ps1` at 497. Mitigation: the gate gains exactly one line, the dot-source goes into `-epic-scope.ps1`, and all logic goes into the new sibling under 500 lines.
- Test isolation: unmocked, the new seam would start git in every suite that uses the baseline listing, and the CommandExemption deny rows would flip to allow. Mitigation: the baseline helper mocks the seam to `$null` in the same task that adds the predicate; predicate rows mock it per row; no temporary files.
- CI-only behavior: the Linux hook-suite job runs `tests/scripts/claude-hooks` and `tests/scripts/codex-hooks` on a case-sensitive file system. Mitigation: synthetic POSIX paths, `Join-Path`, exact file-name case, no drive letters except in pure-string rows already used by the CommandExemption suites.
- Evidence: fail-before proof needs the new gate rows to fail on the unchanged tree for both cases. Mitigation: record the selection run under `evidence/regression-testing/` with `Timestamp`, `Command`, `EXIT_CODE`, and the failing row names, through the launcher `pester` suite with `-TestPath`.

## Rejected Alternatives (summary)

- Changing `Resolve-HookTargetWorktree` fallback semantics: shared by other hooks and runs after the epic-scope decision.
- Textual containment only, without the common-dir check: allows alias spellings of the session repository.
- Adding `commit-tree` to the git mention-host table: wrong table semantics and misses the `$(git write-tree)` form.
