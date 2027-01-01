# 2026-12-10-preimplementation-gate-fires-on-other-repositories (Spec)

- **Issue:** #1292
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T07-50
- **Status:** Approved-for-planning
- **Version:** 0.3

## Context
The PreToolUse Bash pre-implementation gate blocks implementation git commands whenever the session root has no ready orchestration checkpoint, even when the command targets a different repository (`git -C <other repository> add`). It also blocks `git commit-tree`, which changes neither the index nor the worktree.

Environment:
- OS/version: any (Linux and Windows hook surfaces)
- Python version: not applicable
- Command/flags used: `git -C <path to a separate private repository> add -- .gitignore manifest.json`; `git commit-tree` in the session repository
- Data source or fixture: a session rooted in the tool repository with no ready orchestration checkpoint
- Base tree: the feature branch after merging `origin/main`, re-verified by the orchestrator on 2027-01-01. Both defects reproduce on the merged tree on the Claude and Codex gates, and the preimplementation gate files have not changed since the research, which was performed at commit `e263b616525934a2f9b958e7e3bde4051e751574`.

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

Rationale: the gate denies legitimate work in unrelated repositories and denies an index-neutral plumbing command, forcing the owner to run the commands by hand. No data loss occurs.

Research record: `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/research/research.2026-12-31T00-35.md`.

## Repro & Evidence
Steps to Reproduce:
1. Start a session in the tool repository with no ready orchestration checkpoint.
2. Run `git -C <path to another repository> add -- <file>`.
3. Run `git commit-tree` in the session repository.

Expected:
- The gate applies only to commands whose resolved repository is the session repository or one of its worktrees.
- Plumbing commands that do not touch the worktree or the index, such as `commit-tree`, are not treated as implementation.

Actual:
- Both commands are blocked with `PREIMPLEMENTATION_GATE_BLOCKED`.
- In an epic-scope session, case 1 is denied through the epic-scope `target-mixed` path instead.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: `PREIMPLEMENTATION_GATE_BLOCKED` for a `git -C` command aimed at another repository.

## Scope & Non-Goals
- In scope:
  - A foreign-repository exit in the Claude gate (`.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`) and the Codex gate (`.codex/hooks/enforce-orchestration-preimplementation-gate.ps1`), and their bundle copies.
  - The stage-1 staging pattern boundary in both gates and their bundle copies, so that `git commit-tree` and `git commit-graph` are not classified as implementation.
  - A new byte-identical sibling script holding the foreign-repository predicate and its process seam, listed in both `core.json` pack manifests.
  - The `execution-environment` brief in all of its copies, the baseline test helper, and new and updated Pester tests.
- Out of scope / non-goals:
  - Residual policy-level gap: `git commit-tree` followed by `git update-ref` can create a branch commit without the gate. `update-ref`, `update-index`, and `read-tree` are already ungated plumbing; this fix does not gate them and adds no new route around the index gate. The gate is a policy-level control, not a security control.
  - `--git-dir`, `--work-tree`, `-c core.worktree`, and `GIT_DIR`/`GIT_WORK_TREE`/`GIT_COMMON_DIR`/`GIT_INDEX_FILE` forms stay denied under the existing relocation rule.
  - `cd <other> && git add ...` stays denied under the existing directory-change rule.
  - A Write or Edit of an implementation-extension file in another repository stays denied; only the temp-root scratch path of #1026 is allowed.
  - No change to the fallback semantics of `Resolve-HookTargetWorktree`.
- Explicitly excluded systems, integrations, or datasets:
  - `.claude/hooks/validate-bash.ps1` (it performs no target-repository resolution and is not changed).
  - The batch-budget hooks, file-size gates, `Resolve-AgentTargetWorktree`, and review coverage hooks that share `Resolve-HookTargetWorktree`.

## Root Cause Analysis
Case 1 (`git -C <unrelated repository> add -- <file>`):
- `Test-ImplementationCommand` classifies the command as staging; the structural walk in `hook-command-invocation.ps1` absorbs the `-C <value>` option before matching `add`.
- `Get-OrchestrationGateCommandTargetOperand` returns the `-C` path, and `Resolve-HookTargetWorktree` (in `.claude/lib/worktree-resolution/HookTargetWorktree.psm1`, and its Codex twin `.codex/hooks/hook-target-worktree.ps1`) finds no enclosing registered worktree for that absolute path, so it falls back to the session root (`Source = 'SessionRoot'`).
- The gate then reads the session-root checkpoint, finds it absent or not ready, and denies with `PREIMPLEMENTATION_GATE_BLOCKED`. In an epic-scope session, `Get-OrchestrationEpicScopeDecision` denies first with `target-mixed`, because the unrelated target is neither epic scope nor a registered worktree.

Case 2 (`git commit-tree ...`):
- Stage-1 pattern index 0 is `'(^|\s)git\s+(add|commit)\b'`. The `\b` boundary matches between `t` and `-`, so `git commit-tree` matches.
- The structural check does not match (`commit-tree` is a different token), stage 2 (`Test-OrchestrationGateInvocationConfirmed`) confirms the regex hit because `commit-tree` is not a `git` mention-host subcommand, and the bookkeeping exemption does not apply, so the command is classified as implementation and denied.
- `git commit-graph` matches by the same boundary defect. `git -C <path> commit-tree` is not classified today, because the regex requires `git` and `commit` to be adjacent.

## Proposed Fix

### Design summary (what changes where):
1. Foreign-repository exit. A new sibling `enforce-orchestration-preimplementation-gate-foreign.ps1` defines a pure-first predicate `Test-OrchestrationGateForeignRepositoryCommand` and a process seam `Get-OrchestrationGateRepositoryCommonDir`. Each gate calls the predicate for the command leg directly after the `if (-not $requiresReadyCheckpoint)` check and before `Get-OrchestrationEpicScopeDecision`, and returns the existing allow decision when the predicate is true. Because the exit precedes the epic-scope decision, it applies to single-feature and epic-scope sessions alike.
2. Staging pattern boundary. Stage-1 pattern index 0 in both gates changes from `'(^|\s)git\s+(add|commit)\b'` to `'(^|\s)git\s+(add|commit)(?![\w-])'`. This stops `commit-tree` and `commit-graph` from matching and keeps `commit`, `commit;`, `commit"`, `commit&&`, and end-of-line matches. The structural check, stage 2, the bookkeeping exemption, and the other stage-1 patterns are unchanged.

### Boundaries and invariants to preserve:
- The predicate returns `$true` only when every condition below holds, evaluated in this order so that no process starts for an ordinary command:
  1. `Get-OrchestrationCommandTarget -Command -SessionRoot` returns `Resolved`. This rejects `cd`, wrapper-led git, relocation variables and options, unmodelled git options, and relative, backslash, dot-segment, and missing selectors.
  2. Every target differs from the session root. A non-git segment or a git segment without `-C` contributes the session root, so a chained command such as `git -C <other> add x && pytest` is not foreign.
  3. `Get-OrchestrationGateCommandTargetOperand` is not `Unresolved`, and every selector token is literal (`Test-CommandLineTokenLiteral`) and contains no glob or tilde character (`*`, `?`, `[`, `]`, `{`, `}`, `~`). A variable selector such as `$W` still reaches the existing `TARGET_WORKTREE_NOT_DERIVABLE` deny. As the last textual check, the predicate returns `$false` when `Test-OrchestrationCommandTextUnresolvable -CommandText $Command` (in `enforce-orchestration-preimplementation-gate-helpers.ps1`, loaded by both gates) is true, or when the command holds a carriage return that is not followed by a line feed. This rejects an unquoted here-document body holding a substitution, a redirection, a backslash before a closing quote, a typographic quote, and a lone carriage return, each of which one shell can read as an operation in the session repository.
  4. Every candidate path (each target and each absolute operand path) is neither equal to, under, nor an ancestor of the session root or any registered root returned by `Get-OrchestrationGateWorktreeList` (prunable roots included). A listing that throws or names no worktree makes the predicate return `$false`.
  5. `Get-OrchestrationGateRepositoryCommonDir` returns a non-null value for every target and for the session root, and no target value equals the session value (OrdinalIgnoreCase after forward-slash normalization). Any failed read makes the predicate return `$false`.
- Fail closed: whenever the predicate returns `$false`, the gate decision is exactly the decision the unchanged gate returns today.
- Every Write and Edit decision and every non-git command decision is unchanged.
- `git add` and `git commit` remain classified as implementation in every form classified today.

### Dependencies or blocked work:
- None. The change uses existing helpers: `Get-OrchestrationCommandTarget` and `Get-OrchestrationGitSelectorTarget` (`-targets.ps1`), `Get-OrchestrationGateCommandTargetOperand` (`-operands.ps1`), `Get-OrchestrationGateWorktreeList` (`-epic-scope.ps1`), `Test-OrchestrationCommandTextUnresolvable` (`-helpers.ps1`), `ConvertTo-HookTargetWorktreeNormalizedPath`, and `Test-CommandLineTokenLiteral`.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
| File | Change | Limit |
|---|---|---|
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` and `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | pattern index 0; one exit line | 800-line hard limit |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | pattern index 0; one exit line only | pinned at or under 500 lines |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` and its Claude bundle copy | one guarded dot-source of the new sibling | 800-line hard limit |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1` and its Codex bundle copy | one guarded dot-source of the new sibling | pinned at or under 500 lines |
| New `enforce-orchestration-preimplementation-gate-foreign.ps1` in `.claude/hooks/`, `.codex/hooks/`, and both bundle hook folders | predicate and seam | at or under 500 lines |
| `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` and `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` | list the new sibling | not applicable |
| `.claude/skills/execution-environment/SKILL.md`, `.agents/skills/execution-environment/SKILL.md`, and both bundle copies | brief update (see Data / API / Config Impact) | Markdown |
| `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1` | mock the new seam in `Register-EpicStateBaselineMock` | not applicable |

The 500-line pins are asserted by `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1` ("keeps <File> at or under 500 lines"). The Codex gate therefore gains only the exit line, the dot-source goes into the Codex `-epic-scope.ps1`, and all predicate logic goes into the new sibling.

The dot-source is guarded (`try { . ... } catch { Add-HookDependencyFailure ... }`), as `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1` requires, and is placed beside the existing dot-sources so the fan-in order rows (the `hook-epic-regeneration.ps1` try statement precedes the first function) keep passing.

#### Functions/classes/CLI commands impacted:
- New: `Test-OrchestrationGateForeignRepositoryCommand -Command <string> [-SessionRoot <string> = (Get-Location).Path]` returning `[bool]`.
- New: `Get-OrchestrationGateRepositoryCommonDir -Path <string>` running `git -C <Path> rev-parse --path-format=absolute --git-common-dir`; returns the normalized output, or `$null` on a non-zero exit or an exception. The body is kept to one wrapped git call.
- Changed: `Invoke-OrchestrationPreimplementationGateDecision` (exit line) and `Test-ImplementationCommand` (pattern index 0) in both gates.

#### Data flow and validation changes:
- The command leg gains one allow exit before the epic-scope decision. The common-dir step runs only after the textual checks pass, so ordinary gated commands start no extra process.
- The orchestrator verified that `git -C <symlinked path to the repository> rev-parse --path-format=absolute --git-common-dir` prints the symlink-resolved common directory on Linux, so condition 5 catches a symlinked spelling of the session repository that the textual containment check cannot see.

#### Error handling and logging updates:
- A seam exception or non-zero exit maps to `$null`, and the predicate returns `$false`. A listing exception maps to `$false`. No new deny text is introduced; existing deny texts (`PREIMPLEMENTATION_GATE_BLOCKED`, `TARGET_WORKTREE_NOT_DERIVABLE`, epic-scope `target-mixed`) are unchanged.
- A dot-source failure of the new sibling is reported through `Add-HookDependencyFailure`.

#### Rollback/feature-flag considerations (if applicable):
- No flag. Rollback is a revert of the exit line, the pattern literal, the sibling, and the manifest entries.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
| Input (no ready session checkpoint) | Today | After |
|---|---|---|
| `git -C /other/repo add -- f` (other repository, not registered) | deny | allow |
| `git -C /other/repo add -- f && git -C /other/repo commit -m m` | deny | allow |
| `git -C /other/repo add -- f && pytest` | deny | deny |
| `git -C /other/repo add -- f > s.ps1` | deny | unchanged |
| `git -C /other/repo commit -F - <<EOF` with a here-document body that holds `$(git add x)` | deny | unchanged |
| `git -C $W add f` | deny `TARGET_WORKTREE_NOT_DERIVABLE` | unchanged |
| `git -C <registered worktree> add f` | that worktree's checkpoint decides | unchanged |
| `git -C <directory under session root> add f` | deny | unchanged |
| `git -C <ancestor of session root> add f` | deny | unchanged |
| `git -C /other add f`, listing fails or is empty | deny | unchanged |
| `git -C /other add f`, common-dir read fails or equals the session value | deny | unchanged |
| `GIT_DIR=/x git -C /other add f`, `git --git-dir=/x add f` | deny | unchanged |
| `git commit-tree <tree> -p HEAD -m m` | deny | allow |
| `git commit -m m`, `git commit;`, `git add f` | deny | unchanged |

#### Required configuration keys and defaults:
- None.

#### Backward-compatibility expectations:
- Every decision outside the two "allow" rows above is unchanged. Existing deny rows that use `-C C:/repo/wt` keep denying because the baseline helper mocks the new seam to `$null`.

#### Performance constraints (latency/throughput/memory):
- No extra process for a command that fails conditions 1 to 4. A command that passes them starts one `git rev-parse` per target plus one for the session root.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access):
  - The tree is the feature branch after merging `origin/main`, re-verified by the orchestrator on 2027-01-01, with no change to the preimplementation gate files since the research.
  - `git rev-parse --path-format=absolute --git-common-dir` prints a symlink-resolved path (verified on Linux by the orchestrator). Windows behavior for 8.3 spellings is not verified; a mismatch there fails closed (deny).
  - `git -C <dir> add` against a non-repository directory fails with `fatal: not a git repository`; the seam then returns `$null` and the decision is unchanged.
- Constraints (budget, performance, compatibility):
  - The pinned 500-line limits on the Codex gate and the Codex `-epic-scope.ps1`.
  - Byte identity between each hook and its bundle copy, and across every copy of the new sibling and of the brief.
  - No edit to the brief falls inside a region recorded by the process-reductions ledger (`.dev/engineering/process-reductions/patches/`), including hunk context lines; verified by `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`.
  - No temporary files in tests; synthetic `/synthetic-*` POSIX paths for the Linux hook-suite job.
- External dependencies (services, libraries, releases):
  - Git on the PATH of the hook process (already required).
  - Whether the hook entries of the Codex `core.json` are hand-maintained or regenerated by `scripts/dev_tools/generate_codex_agent_variants.py` is not verified; the planner confirms by running the generator with `--check` after the edit.

## Data / API / Config Impact
- User-facing or API changes:
  - Two commands that were denied are now allowed (see the table above).
- Data or migration considerations:
  - None.
- Logging/telemetry updates (if any):
  - None.
- Compatibility notes (CLI flags, config schemas, versioning):
  - `## Hook Execution Context` of the `execution-environment` brief changes in all copies (`.claude/skills/execution-environment/SKILL.md`, `.agents/skills/execution-environment/SKILL.md`, and both bundle copies):
    - Both #1292 statements are appended to the existing bullet "Preimplementation gate classification and bookkeeping leg (#1160)", which lies outside every recorded ledger region:
      - the foreign-repository exit for git commands, stating that the existing session-root resolution is unchanged and that the exit is evaluated before it;
      - the staging pattern no longer matching a hyphen-continued subcommand.
    - The bullet that begins "The batch-budget hooks evaluate the checkpoint" (which contains "relative operands and absolute paths in no registered worktree keep the session root") is not edited. It is a context line of a hunk of `.dev/engineering/process-reductions/patches/0014-targeted-test-cadence.patch` in all four copies, and editing it breaks `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1`.
    - `## Contract Tests That Pin Mirrored Files` lists the new parity suite directly after the `enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1` entry, also outside every recorded ledger region.
    - The source is `.agents/skills/execution-environment/SKILL.md`. The harness generator (`scripts/harness-generation/Invoke-HarnessGeneration.ps1`) writes the `.claude` copy. It does not write the Codex bundle copy under `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills`, which is copied explicitly.
    - Text is appended; the tokens read by `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1` and `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1` are not removed.

## Test Strategy
Seeded from issue (refined by research):

- [ ] Resolve the target repository from `-C` and exit early when it is outside the session repository and its worktrees (`--git-dir` forms stay denied; `validate-bash` performs no such resolution).
- [ ] Classify `git commit-tree` and `git commit-graph` separately from implementation commands.
- [ ] Add hook tests for both cases.

- Regression tests to add or update:
  - New parity suite for the new sibling: SHA256 identity of every copy, at or under 500 lines, and the `core.json` listing in both bundles.
  - Predicate rows for Claude and Codex (allow case and each fail-closed case).
  - Gate rows for both cases on both surfaces, including an epic-scope session row.
  - `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1`: whenever `Get-OrchestrationGateRepositoryCommonDir` is loaded, mock the seam to `$null`. This lands in the same task as the predicate. `Register-EpicStateBaselineMock` also mocks `Get-OrchestrationGateWorktreeList` to an empty string when that function is loaded and no call of the helper since it was dot-sourced has requested `Get-CheckpointContent`, so that the `.EpicScope`, `.EpicFanIn`, and `.MergedFollowUp` suites start no git process, and suites that request that seam in one call and other seams in a later call keep their session-root listing.
- Unit tests (Pester) for the fixed behavior and boundaries:
  - `Mock Get-OrchestrationGateRepositoryCommonDir -ParameterFilter { $Path -eq ... }` returning distinct values (`/synthetic-repos/other/.git`), an equal value (`<session>/.git`), or `$null`.
  - `Mock Get-OrchestrationGateWorktreeList` with in-memory porcelain text built from `ConvertTo-HookTargetWorktreeNormalizedPath -Path (Get-Location).Path`.
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values):
  - Session repository via absolute path, registered worktree, ancestor of the session root, directory under the session root, variable selector, relative selector, glob or tilde selector, chained non-git segment, relocation variable or option, listing failure, empty listing, common-dir failure, same common dir through a different spelling.
  - Two absolute `-C` selectors in one git command, where one names the session root or a registered worktree: keeps today's deny (follows from conditions 2 and 4; no new rule).
  - A `git add` or `git commit` whose command text holds a command substitution: not foreign (condition 1, 2, or 3). The quoted `-m "$(...)"` form is rejected by condition 1.
  - Command text that another shell reads differently, or that is redirected: an unquoted here-document body holding a substitution, a redirection, a backslash before a closing quote, a typographic quote, and a lone carriage return. Each form is not foreign (condition 3) and keeps today's deny.
  - A foreign commit message that holds a character rejected by condition 3 keeps today's deny unless the message is single-quoted or passed with `-F <file>`. Single quotes do not help for a backslash, a typographic quote, or a lone carriage return, which are rejected inside any quotes; such a message needs `-F <file>`.
- Error handling and logging verification:
  - Seam exception and non-zero exit map to `$null` and leave the decision unchanged.
- Coverage impact and targets for changed lines/modules:
  - The new sibling reaches at least 85% line coverage in `artifacts/pester/powershell-coverage.xml`; changed lines do not lose coverage.
- Toolchain commands to run (format → lint → type-check → test):
  - PowerShell loop: `Invoke-Formatter`, PSScriptAnalyzer, Pester (cadence below), `ProcessReductionChain.Ledger.Tests.ps1`, push-down contract tests (`test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, both `*_pack_manifest_completeness.py`, `test_push_down_pack_manifest_dependency_closure.py`), and the Codex variant generator `--check`.
  - Pester cadence: the test selection runs per task. The Phase 0 baseline is the CI merge-base evidence from `Invoke-TestCadence.ps1 baseline` when usable, with a local full run only as fallback (issue #1334). Final QA keeps the local full run at CURRENT.
- Manual validation steps (if required):
  - None. Fail-before evidence: the new gate rows fail on the unchanged tree for both cases; the selection run is recorded under `evidence/regression-testing/`.

## Acceptance Criteria
- [ ] Foreign-repository allow: with no ready session checkpoint, `git -C /synthetic-repos/other add -- f` (target outside the session root and every registered worktree, with a mocked common dir distinct from the session's) is allowed by the Claude gate and the Codex gate, verified by named Pester gate rows on each surface; a chained `git -C /synthetic-repos/other add -- f && git -C /synthetic-repos/other commit -m m` is also allowed.
- [ ] Foreign-repository allow in an epic-scope session: the same foreign command is allowed when the session root is in epic scope, verified by a named Pester gate row on each surface.
- [ ] Fail closed, session repository via absolute path: `git -C <session root> add f` keeps today's deny decision on both surfaces, verified by a named Pester predicate row and gate row.
- [ ] Fail closed, registered worktree: `git -C <registered worktree root> add f` returns `$false` from `Test-OrchestrationGateForeignRepositoryCommand` and the worktree's checkpoint still decides, verified by a named Pester row on each surface.
- [ ] Fail closed, ancestor of the session root: `git -C <parent of session root> add f` returns `$false` and keeps today's deny, verified by a named Pester row on each surface.
- [ ] Fail closed, variable selector: `git -C $W add f` returns `$false` and still denies with `TARGET_WORKTREE_NOT_DERIVABLE`, verified by a named Pester row on each surface.
- [ ] Fail closed, relative selector: `git -C ../other add f` returns `$false` and keeps today's deny, verified by a named Pester row on each surface.
- [ ] Fail closed, chained non-git segment: `git -C /synthetic-repos/other add -- f && pytest` returns `$false` and keeps today's deny, verified by a named Pester row on each surface.
- [ ] Fail closed, listing failure: when `Get-OrchestrationGateWorktreeList` throws or returns no worktree, the predicate returns `$false` and the decision is unchanged, verified by named Pester rows on each surface.
- [ ] Fail closed, common-dir failure: when `Get-OrchestrationGateRepositoryCommonDir` returns `$null` for a target or for the session root, the predicate returns `$false` and the decision is unchanged, verified by named Pester rows on each surface.
- [ ] Fail closed, same common dir through a different spelling: when the mocked common dir of a textually foreign target equals the session's common dir (after forward-slash normalization, OrdinalIgnoreCase), the predicate returns `$false` and keeps today's deny, verified by a named Pester row on each surface.
- [ ] `git commit-tree <tree> -p HEAD -m m` and `git commit-graph write` are not classified by `Test-ImplementationCommand` on either surface, while `git commit -m m`, `git commit;`, and `git add f` are still classified, verified by named Pester classifier rows on each surface.
- [ ] The new sibling `enforce-orchestration-preimplementation-gate-foreign.ps1` is byte-identical (SHA256) across `.claude/hooks/`, `.codex/hooks/`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/`, and is listed in both bundle `pack-manifests/core.json` files, verified by the new parity Pester suite and the push-down pack-manifest completeness contract tests.
- [ ] Each changed gate and `-epic-scope.ps1` file is byte-identical to its bundle copy, and the new sibling is dot-sourced in the guarded shape, verified by `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Tests.ps1`, the byte-identity rows of `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1`, and `tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`.
- [ ] The existing deny rows that use `-C C:/repo/wt` (context "issue #671 worktree selector deny cases" in `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.CommandExemption.Tests.ps1`, and `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-command-exemption.Selectors.Tests.ps1`) keep denying, because `Register-EpicStateBaselineMock` in `tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1` mocks `Get-OrchestrationGateRepositoryCommonDir` to `$null`; verified by those suites passing unchanged.
- [ ] The `## Hook Execution Context` section of the `execution-environment` brief states the #1292 foreign-repository exit and the hyphen-continued subcommand boundary of the staging pattern, and `## Contract Tests That Pin Mirrored Files` lists the new parity suite, byte-identical in `.claude/skills/execution-environment/SKILL.md`, `.agents/skills/execution-environment/SKILL.md`, and both bundle copies; verified by the brief parity contract tests and by `enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1` and `enforce-orchestration-preimplementation-gate-classify.Parity.Tests.ps1` passing, and by `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` passing.
- [ ] The Codex gate and the Codex `-epic-scope.ps1` (both surface and bundle copies) stay at or under 500 lines, and the new sibling stays at or under 500 lines, verified by the line-bound rows of `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-scope.Tests.ps1` and the new parity suite.

## Risks & Mitigations
- Technical or operational risks:
  - A reviewer may read the allow-side exit as weakening the gate.
  - Unmocked, the new seam would start git in every suite that uses the baseline listing, and the `-C C:/repo/wt` deny rows would flip to allow.
  - Suites that dot-source the gate without the `Get-CheckpointContent` baseline (`.EpicFanIn`, `.EpicScope`, `.MergedFollowUp`, `.Parity`, `.AttributionTrailer`, `-release`, `hook-release-allowance-context`, and `tests/scripts/claude-runtime/owner-directive-pass-down.Registration.Tests.ps1`) may contain a `git -C <absolute path outside its listing>` command; this is not verified.
  - The Codex gate has one line of headroom against its pin.
  - The process-bound body of the seam lowers coverage of the new sibling.
  - A brief edit inside a recorded process-reductions ledger region breaks the patch chain.
- Mitigations and rollbacks:
  - The plan states fail-closed conditions 1 to 5, the out-of-scope forms, and the `commit-tree` residual, and adds a deny row for each rejected form.
  - The baseline helper mocks the seam to `$null` in the same task that adds the predicate; predicate rows mock it per row.
  - Preflight reads each listed suite for such a command and mocks the seam where needed.
  - The Codex gate gains exactly one line; all logic lives in the new sibling.
  - The seam body is one wrapped git call; the remaining logic is covered by mocked rows.
  - Brief text is placed only in the #1160 bullet and directly after the classify parity entry, outside every ledger region; `ProcessReductionChain.Ledger.Tests.ps1` verifies the result.
  - Rollback is a revert of the change set.

## Rollout & Follow-up
- Release/rollout steps:
  - Merge to `main`; the bundle copies reach destination repositories through the next push-down.
- Post-fix monitoring or clean-up tasks:
  - A separate decision on whether `update-ref`, `update-index`, and `read-tree` should be gated, if the owner wants the plumbing route closed.
  - Confirm the common-dir comparison on Windows with an 8.3 or junction spelling of the session root.
- Links: issue https://github.com/drmoisan/drm-copilot/issues/1292; research `.dev/active/1292-preimplementation-gate-fires-on-other-repositories/research/research.2026-12-31T00-35.md`
