# Generation and scope check (issue #1327, [P7-T8])

Timestamp: 2027-01-01T18-02
Command: `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check`; `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check`; `git diff --name-status ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9 HEAD` and the path-limited forms of the same diff
EXIT_CODE: 0
Output Summary: No generation drift. 163 files differ from the scope base: 73 under `<FEATURE>` and 90 outside it. Of the 90, 58 are named by full path in `## Proposed File Inventory` of the spec, 24 are the bundle copies of files it names, 4 are the helper and gate files it names by file name and folder, and 4 are split parts of suites it names (see `Split parts` below; they are not named by path). The existing gate suite diff holds only the one test of P6-T11. The two Codex epic files and the three `ux-workflow` locations have an empty diff.

## Generation

| Check | Command | Exit code | Result |
| --- | --- | --- | --- |
| Harness generator | `pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check` | 0 | `harness-generation: no drift` |
| Codex generator | `poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check` | 0 | no drift |

Both ran in the third pass of the final QA loop on commit 85b6a6360; the later commits changed only files under `<FEATURE>`.

## Scope base

`git merge-base origin/epic/ux-gated-workflow-integration HEAD` is ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9.

## Changed files outside `<FEATURE>`

### Named by full path in the inventory (58)

- `.agents/skills/execution-environment/SKILL.md` (M)
- `.agents/skills/ux-approve/SKILL.md` (A)
- `.agents/skills/ux-approve/references/standard.md` (A)
- `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` (A)
- `.claude/hooks/enforce-ux-write-boundary.ps1` (A)
- `.claude/hooks/pretooluse-dispatch.json` (M)
- `.claude/hooks/record-ux-approval.ps1` (A)
- `.claude/hooks/ux-write-boundary-command.ps1` (A)
- `.claude/hooks/ux-write-boundary-policy.ps1` (A)
- `.claude/lib/ux-approval/UxApprovalReceipt.psm1` (A)
- `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` (A)
- `.claude/settings.json` (M)
- `.claude/skills/execution-environment/SKILL.md` (M)
- `.claude/skills/ux-approve/SKILL.md` (A)
- `.codex/config.toml` (M)
- `.codex/hooks/enforce-ux-write-boundary.ps1` (A)
- `.codex/hooks/pretooluse-dispatch.json` (M)
- `.codex/hooks/record-ux-approval.ps1` (A)
- `.codex/hooks/ux-write-boundary-command.ps1` (A)
- `.codex/hooks/ux-write-boundary-policy.ps1` (A)
- `config/harness-parity-matrix.json` (M)
- `extensions/drm-harness/resources/claude-customizations/.claude/skills/ux-approve/SKILL.md` (A)
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (M)
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` (M)
- `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/shared.json` (M)
- `extensions/drm-harness/resources/lib/ux-approval/UxApprovalReceipt.psm1` (A)
- `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` (M)
- `extensions/drm-harness/test/lib/push-down/codex-agents-customizations.test.ts` (M)
- `quality-tiers.yml` (M)
- `scripts/dev_tools/push_down_codex_and_agents_customizations.py` (M)
- `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Claude.ps1` (M)
- `tests/scripts/claude-hooks/PreToolUseDispatch.ParityCorpus.Codex.ps1` (M)
- `tests/scripts/claude-hooks/cleanup-merged-worktrees-workflow.EndToEnd.Tests.ps1` (M)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Parity.Tests.ps1` (A)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` (A)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Parity.Cases.ps1` (M)
- `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1` (M)
- `tests/scripts/claude-hooks/enforce-ux-approve-typed-invocation.Tests.ps1` (A)
- `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` (A)
- `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` (M)
- `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` (A)
- `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` (A)
- `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` (A)
- `tests/scripts/claude-hooks/ux-write-boundary-path-match.Tests.ps1` (A)
- `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1` (A)
- `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` (A)
- `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.ByHash.Tests.ps1` (A)
- `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Lookup.Tests.ps1` (A)
- `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Seam.Tests.ps1` (A)
- `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Tests.ps1` (A)
- `tests/scripts/claude-runtime/docs-authoring-roles.Registration.Tests.ps1` (M)
- `tests/scripts/claude-runtime/ux-approve-skill-contract.Tests.ps1` (A)
- `tests/scripts/codex-hooks/cross-tree-helper-identity.Tests.ps1` (M)
- `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-ux-records.Tests.ps1` (A)
- `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` (A)
- `tests/scripts/codex-hooks/hook-dependency-failure.Codex.Tests.ps1` (M)
- `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` (A)
- `tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py` (M)

### Bundle copies of files the inventory names (24)

| File | Status | Inventory item |
| --- | --- | --- |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | A | bundle copy of `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | M | bundle copy of `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-approve-typed-invocation.ps1` | A | bundle copy of `.claude/hooks/enforce-ux-approve-typed-invocation.ps1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-ux-write-boundary.ps1` | A | bundle copy of `.claude/hooks/enforce-ux-write-boundary.ps1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/pretooluse-dispatch.json` | M | bundle copy of `.claude/hooks/pretooluse-dispatch.json` |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/record-ux-approval.ps1` | A | bundle copy of `.claude/hooks/record-ux-approval.ps1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-command.ps1` | A | bundle copy of `.claude/hooks/ux-write-boundary-command.ps1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/hooks/ux-write-boundary-policy.ps1` | A | bundle copy of `.claude/hooks/ux-write-boundary-policy.ps1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-approval/UxApprovalReceipt.psm1` | A | bundle copy of `.claude/lib/ux-approval/UxApprovalReceipt.psm1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` | A | bundle copy of `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` |
| `extensions/drm-harness/resources/claude-customizations/.claude/settings.json` | M | bundle copy of `.claude/settings.json` |
| `extensions/drm-harness/resources/claude-customizations/.claude/skills/execution-environment/SKILL.md` | M | bundle copy of `.claude/skills/execution-environment/SKILL.md` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/execution-environment/SKILL.md` | M | bundle copy of `.agents/skills/execution-environment/SKILL.md` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-approve/SKILL.md` | A | bundle copy of `.agents/skills/ux-approve/SKILL.md` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/ux-approve/references/standard.md` | A | bundle copy of `.agents/skills/ux-approve/references/standard.md` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/config.toml` | M | bundle copy of `.codex/config.toml` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | A | bundle copy of `.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | M | bundle copy of `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/enforce-ux-write-boundary.ps1` | A | bundle copy of `.codex/hooks/enforce-ux-write-boundary.ps1` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/pretooluse-dispatch.json` | M | bundle copy of `.codex/hooks/pretooluse-dispatch.json` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/record-ux-approval.ps1` | A | bundle copy of `.codex/hooks/record-ux-approval.ps1` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-command.ps1` | A | bundle copy of `.codex/hooks/ux-write-boundary-command.ps1` |
| `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/ux-write-boundary-policy.ps1` | A | bundle copy of `.codex/hooks/ux-write-boundary-policy.ps1` |
| `extensions/drm-harness/resources/lib/ux-approval/UxApprovalReceiptLookup.psm1` | A | bundle copy of `.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1` |

### Named by file name and folder (4)

| File | Status | Inventory row |
| --- | --- | --- |
| `.claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | A | named by file name: / `enforce-orchestration-preimplementation-gate-ux-records.ps1` in `.claude/hooks/` and `.codex/hooks/` / 70 e |
| `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` | M | named by file name: / `enforce-orchestration-preimplementation-gate.ps1` in `.claude/hooks/` and `.codex/hooks/` (existing, edited |
| `.codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1` | A | named by file name: / `enforce-orchestration-preimplementation-gate-ux-records.ps1` in `.claude/hooks/` and `.codex/hooks/` / 70 e |
| `.codex/hooks/enforce-orchestration-preimplementation-gate.ps1` | M | named by file name: / `enforce-orchestration-preimplementation-gate.ps1` in `.claude/hooks/` and `.codex/hooks/` (existing, edited |

### Split parts (4)

| File | Status | Relation to the inventory |
| --- | --- | --- |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | A | split part of `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` (named in the inventory) |
| `tests/scripts/claude-hooks/record-ux-approval.StateAndWorktree.Tests.ps1` | A | split part of `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` (named in the inventory) |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Targets.Tests.ps1` | A | split part of `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` (named in the inventory) |
| `tests/scripts/codex-hooks/record-ux-approval.StateAndWorktree.Tests.ps1` | A | split part of `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` (named in the inventory) |

These four files are not named by path in the inventory. Each was created in the final QA loop when a suite that the inventory names was found at or above 500 logical lines; AC-57 of the spec and the file-size statement of the plan provide for that split. Each holds only `Describe` blocks moved unchanged from its parent suite, the parent's `BeforeAll` fixtures, and one AC-35 row added for coverage. The record is `evidence/other/final-qa-restart.*.md`. This evidence counts them as inside the inventory item of their parent suite on that reading of AC-57 and of the plan; the reading is stated here so that a reviewer can decide it. No other changed file is outside the inventory.

## Existing gate suite

`git diff -U0 <scope base> HEAD -- tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate.Tests.ps1`: 1 file changed, 2 insertions, 2 deletions, in one hunk at line 338. The test `denies a .json write under .dev/ux/ with no ready checkpoint` became `denies a non-record .json write under .dev/ux/ with no ready checkpoint`, and its fixture path became `.dev/ux/fixture-checkout/fixture-notes.json`. Both deny assertions are unchanged. No other test of the suite changed.

## Empty diffs

| Path | Changed files |
| --- | --- |
| `.codex/hooks/authorize-root-epic-invocation.ps1` | 0 |
| `.codex/hooks/codex-authority-store.ps1` | 0 |
| `.claude/lib/ux-workflow/` | 0 |
| `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-workflow/` | 0 |
| `extensions/drm-harness/resources/lib/ux-workflow/` | 0 |

## Configuration and settings keys

No configuration key and no settings key was added outside the registrations the inventory names (`.claude/settings.json`, `.codex/config.toml`, the two dispatch registries, and `config/harness-parity-matrix.json`).

## Promotion record

The spec and inventory row R-147 expect `.dev/potential/promoted/2026-12-30-ux-approval-capture-and-write-boundaries.md` in the branch diff. It is not in the diff: its last commit (c4c8edf54) is an ancestor of the scope base, so the integration branch already holds it, and `git diff <scope base> HEAD -- .dev/potential` is empty. No task created, edited, or removed it, which is the condition the row states.
