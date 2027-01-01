# Research: epic planner fan-in and the direct merge leg (#1331)

Method: static reading only. No command, test, or validator was run. Items not confirmed are marked "unverified".

## Findings

1. **Insertion point.** In `Get-EpicMergeGateDirectStageDetail` (`enforce-epic-merge-gate-direct.ps1`), the block for a null `$epic` denies at stage T when the command is a merge or pull and the target branch matches the integration pattern. Everything else in that block returns "does not apply". This is the only place a planner condition is needed.
2. **The null is ambiguous.** `Get-EpicMergeGateDirectEpicCheckpoint` returns null for no match, for more than one match, and when texts do not parse. A planner route must re-read the epic checkpoints and keep the denial unless none is unparseable and none names the branch.
3. **Callers.** Only the two `enforce-epic-merge-gate.ps1` gates (and their bundle copies) and the two direct-leg suites call `Get-EpicMergeGateDirectMergeDecision`. The Claude gate builds its readers inline; `Get-EpicOrchestratorCheckpointContent -Path` reads any path, so it can read the planner file and no new read seam is needed. The Codex gate receives optional reader parameters from its entry-point tail.
4. **Documented binding already exists.** `planner_worktrees[]` (#1161) records `branch`, `purpose`, `preparation_status`, and `feature_folder`. The Python and TypeScript validators validate it. Both epic-plan copies append the entry when the preparation child completes, before the merge. `features[]` carries `preparation_status` and `preflight_status`. The two join on `feature_folder`.
5. **Validators.** Neither `features[].branch_name` nor `features[].head_sha` is a required planner key. `branch_name` is compared with the launch record by the Codex launch-evidence checks; `head_sha` is not constrained. Unknown feature keys are tolerated. No validator change is needed for either design.
6. **Ordering defect in the skill.** `## Fan-In to the Integration Branch` (Claude) and `## Fan-In` (Codex) merge first and update `features[]` afterwards. A gate that reads `features[]` needs the update before the merge.
7. **Folder check.** `Test-EpicMergeGateReviewFeatureFolder` accepts the bare `active` folder. It is not sufficient here.
8. **Existing tests.** The stage T rows (including D17) call the leg without a planner reader. An optional parameter whose omission keeps the current text and git calls leaves every existing row, literal, and count unchanged.
9. **Other gates.** `Test-ImplementationCommand` of the preimplementation gate matches `git add` and `git commit`, not `git merge`. `validate-bash.ps1` has no merge rule. The settings file already allows `git *`. No permission change is needed. The Codex `enforce-epic-planning-only.ps1` allowlist has no `git merge`, but it applies only when the orchestrator checkpoint has `route_id: preparation`, which is the child and not the planner.

## Recommended design

Add a helper, `enforce-epic-merge-gate-direct-planner.ps1`, byte-identical in the four hook folders. It follows the leg's seam rules: no file read, no `artifacts/` literal, no quoted script name. Add an optional `-ReadPlannerCheckpointText` scriptblock to `Get-EpicMergeGateDirectMergeDecision` and `Get-EpicMergeGateDirectStageDetail`. The leg calls the helper only in the null-`$epic` block, for a merge-like command on a matching branch.

**Identification choice: use `planner_worktrees[]`, not `features[].branch_name` and `head_sha`.** It is documented, validated in both runtimes, and already written before the merge, so no schema, validator, or agent file changes. The commit is bound by the pushed remote-tracking ref, as in stage P. The cost is that the record does not pin the preflight-cleared commit: a later push to the same child branch is admitted if its diff stays within the permitted folders. That is acceptable for a documents-only merge.

### Ordered stages

Every denial starts with the existing `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: ` prefix. "T, unchanged" means the exact stage T text used today.

| Order | Check | Denial detail on failure |
|---|---|---|
| 1 | A planner reader was supplied | T, unchanged |
| 2 | In every live worktree the epic-orchestrator text is absent, or parses as an object that does not name this branch | T, unchanged |
| 3 | Every planner text present beneath a live worktree parses as a JSON object (an array root is rejected) | `stage K1 (planner checkpoint): an epic planner checkpoint is not a readable JSON object.` |
| 4 | At least one planner checkpoint has a string `integration_branch` ordinally equal to the target's checked-out branch | T, unchanged |
| 5 | Exactly one does | `stage K1 (planner checkpoint): more than one epic planner checkpoint names <branch>.` |
| 6 | `next_step` is a string and is neither `EPIC_EXECUTION_READY` nor `NON_EPIC_RECOMMENDED` | `stage K2 (planning state): next_step <value> does not permit a planning fan-in merge.` |
| 7 | The command has one merge-like invocation, `Get-EpicMergeGateDirectShapeOperand` accepts it, and the operand passes `Test-EpicMergeGateChildCiObjectId` | `stage K3 (shape): a planning fan-in merge is one command of the form git [-C <path>] merge --no-ff [--no-edit] [-m <message> \| -F <file>] <head_sha>.` |
| 8 | `git rev-parse -q --verify MERGE_HEAD` runs and reports no merge in progress; a seam failure (exit code -1) denies | `stage K4 (merge state): a merge is in progress or could not be excluded.` |
| 9 | `git for-each-ref --points-at=<operand> --format=%(refname) refs/remotes/origin/` succeeds, and exactly one `planner_worktrees[]` entry has a `branch` in that list, `purpose` `preparation`, and `preparation_status` `prepared` | `stage K5 (pushed head): <operand> is not the pushed head of exactly one prepared planner_worktrees branch.` |
| 10 | Exactly one `features[]` entry has the same `feature_folder`, `preparation_status` `prepared`, and `preflight_status` `PREFLIGHT: ALL CLEAR`; the folder is exactly one plain segment below an active prefix | `stage K6 (feature): the features[] entry of <branch> is not prepared with PREFLIGHT: ALL CLEAR.` |
| 11 | `git merge-base --all HEAD <operand>` returns exactly one object id | `stage K7 (merge base): the merge base is missing or not unique.` |
| 12 | `git diff-tree -r --raw -z --no-renames --ignore-submodules=none <base> <operand>` succeeds, is non-empty, and parses fully; no entry has mode 120000 or 160000 on either side; every path is permitted | `stage K8 (changed paths): <path or reason> is outside the planning fan-in scope.` |

Permitted paths, compared ordinally and strictly below the prefix: the entry's own feature folder; the `potential/` prefixes of both documentation roots, from `Get-DevelopmentDocsKnownRootPrefix`; and `.claude/agent-memory/`. Reject empty, `.`, and `..` segments. A thrown error keeps the existing catch, which denies.

Use ordinal property lookup (`Get-EpicMergeGateChildCiOrdinalProperty`) and require string values, so array values and case-variant keys do not match. The recorded branch is only compared with git output and never becomes a git argument, which removes the character-validation question for branches.

`EPIC_EXECUTION_READY` should deny: it is set only after fan-in, and later merges belong to the epic checkpoint.

### Wiring and skill text

- Claude gate: pass a planner reader built from `Get-EpicOrchestratorCheckpointContent -Path (Join-Path $Root '<planner checkpoint path>')`. `Get-WorktreeRunCheckpointPath` does not change.
- Codex gate: add an optional `ReadPlannerCheckpointText`, pass it through, and define `$readPlanner` in the tail.
- Both gates: one guarded dot-source line directly after the existing direct-leg line. The Claude gate then exceeds the 500-line guidance by one line, which no gate blocks.
- Epic-plan fan-in, both dialects, new order: push the child branch and fetch; record the `planner_worktrees` entry and the prepared `features[]` fields; then run `git -C <absolute integration worktree> merge --no-ff --no-edit <full head sha>` as the only command; then backfill the manifest. Setting `fanned_in` after merge and push is unchanged.

## Soundness review

| Case | Result |
|---|---|
| Chained commands, environment prefixes, `--squash`, `-s ours`, `-X`, several operands, short ids, branch names | Denied at K3 |
| `git pull origin <child>` | No operand, denied at K3 |
| `feature_folder` of `.dev/active/`, nested, or containing `..` | Denied at K6 |
| Rename from a production path | Renames are off, so the deletion is listed and denied |
| Quoted or unusual path bytes | `-z` output is unquoted; unparseable output denies |
| Symlink or submodule | Denied by mode at K8 |
| Criss-cross history | More than one base denies, because the real merge would use a virtual base |
| Base differs from the real merge | Both use the target's HEAD and the operand; a change after the hook runs remains possible |
| `-C` at another worktree | The target branch is read from the worktree listing, and the git calls run there |
| Session root in another repository | The listing does not contain the target, so the prior decision is kept |
| Operand already merged | Empty diff, denied |

Residual limits to state in the helper header:

- This is a policy-level control: the planner writes its own record.
- A previous `cd` is not visible when `-C` is omitted; the skill must therefore use an absolute `-C`.
- The leg does not fetch, so the tracking ref can be stale.
- The diff is the net change. Intermediate commits that add and revert a file are not examined, though the merged tree is unaffected.
- `branch.<name>.mergeOptions` and directory-rename settings can alter the real merge.
- A child started from a `main` newer than the integration branch carries `main`'s changes and is denied at K8. Children must start from `origin/<integration branch>`, as the skill already states.

## Rejected alternatives

- **`features[].branch_name` and `head_sha`.** Pins the cleared commit, but makes two undocumented fields load-bearing and requires edits to the epic-planner agent source, its generated outputs, and both skills.
- **Write an epic-orchestrator checkpoint during planning.** Would authorize planning through an execution record and would not satisfy the fast-mode stages.
- **Exempt merges by path scope alone.** Gives no link to a planner, a prepared child, or preflight.
- **Allow branch-name operands.** The ref could move between the check and the merge.
- **`git merge-tree --write-tree` for the exact result.** Writes objects and adds a git version requirement.
- **Change stage T for all merges, or move stage A before it.** Changes existing rows and widens scope.

## File inventory

| File | Ownership | Change |
|---|---|---|
| `.claude/hooks/enforce-epic-merge-gate-direct-planner.ps1` | Hand-written source | New |
| `.codex/hooks/` copy and the two bundle copies | Byte-identical copies | New |
| `.claude/hooks/enforce-epic-merge-gate-direct.ps1` and its three copies | Source and byte-identical copies | Optional parameter and one call |
| `.claude/hooks/enforce-epic-merge-gate.ps1` and bundle copy | Source and copy | Dot-source, reader |
| `.codex/hooks/enforce-epic-merge-gate.ps1` and bundle copy | Source and copy | Dot-source, parameter, reader |
| Both `pack-manifests/core.json` | Hand-written | List the helper |
| `.agents/skills/epic-plan/SKILL.md` | Source | `## Fan-In` |
| `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` | Source | Matching `find` text and the Claude `replace` text |
| `.claude/skills/epic-plan/SKILL.md` and both bundle copies | Generated by `Invoke-HarnessGeneration.ps1` | Run the generator |
| `.agents/skills/execution-environment/SKILL.md` | Source | `Fast mode (#1246)` hook bullet says "only when the epic checkpoint records"; add the planner exception |
| `.claude/skills/execution-environment/SKILL.md` and both bundle copies | Generated | Run the generator |
| `.dev/engineering/process-reductions/0017-epic-fast-mode.md` | Hand-written | See below |

Bundle folders are under `extensions/drm-harness/resources/claude-customizations/` and `.../codex-and-agents-customizations/`.

Not needed: validators, epic-planner agent files, `.claude/settings.json`, the parity matrix (it lists hook registrations, not helpers), and `WorktreeRunResolution.psm1`. The `orchestrator-state` rule can also stay as it is: its fast-mode section is limited to epics whose checkpoint records `fast_mode`, so it remains accurate.

### Process-reduction entry 0017

The README requires an edit inside a recorded region to update that entry's block in the same commit, with `reduction: 0017` in the commit subject. These `Current` fences quote text that changes:

- `.claude/hooks/enforce-epic-merge-gate.ps1`: the dot-source block and the leg-call block.
- `.codex/hooks/enforce-epic-merge-gate.ps1`: the dot-source, parameter, leg-call, and tail-reader blocks.
- Both `core.json` blocks that list the direct leg.
- `.claude/skills/execution-environment/SKILL.md`: the first fast-mode block.

Update `Current` only; the `Prior` fences contain no direct leg. Keeping the new lines inside these regions means that reverting 0017 also removes them. Add the new helper and its tests to `## Files Changed` and to the revert steps. The epic-plan blocks of 0017 quote `## Decomposition and Wave Design` text and are not affected by a fan-in edit. No other entry was found to quote the fan-in steps.

## Test inventory

| Test | Action |
|---|---|
| `enforce-epic-merge-gate-direct.Tests.ps1` (Claude and Codex) and `decision-table.json` | No change; proves that omission keeps today's result |
| New `enforce-epic-merge-gate-direct-planner.Tests.ps1` under `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`, with a shared fixture | One admit row per permitted path class; one deny row per stage and per soundness case; assert exact denial text |
| `enforce-epic-merge-gate-direct.Parity.Tests.ps1` | Extend, or add a sibling, for the new helper: byte identity, pack listing, guarded dot-source, size, seam rules |
| `cross-tree-helper-identity.Tests.ps1` | Not required; the existing direct leg is not listed there either |
| Gate-level rows, both runtimes | One admitted merge and one denial through `Invoke-EpicMergeGateDecision` and `Invoke-CodexEpicMergeDecision`, to prove the reader is wired |
| Epic-plan wording contract | Assert in both dialects that recording precedes the merge, and the canonical command |
| `planner-worktree-removal-contract`, `agent-memory-skill-contract`, `fast-mode-skill-contract`, `child-ci-opt-out-skill-contract` | Must still pass; the first two read the fan-in headings, so keep the headings and the index and memory text |
| `ProcessReductionChain.Ledger.Tests.ps1` and the `ProcessReductionLedger` suites | Must still pass after the 0017 update |

Required regression row: the incident layout, with the planner checkpoint at the main checkout and the integration branch in a sibling worktree. It fails before the fix and passes after it.

## Behaviour outside this scope

- `git merge --abort`, `git merge --continue`, and main-sync merges in an integration worktree with no epic checkpoint are denied at stage T today, because stage A runs later. After an admitted fan-in merge that conflicts, the planner therefore cannot abort with `git merge --abort`. The Codex skill tells it to abort. This matters more once fan-in merges are admitted. Record it as a follow-up issue; do not widen this fix.
- Committing a resolved fan-in merge goes through the preimplementation gate's staging rules. Whether a planner can complete that commit was not verified.

## Risks

- The planner omits or delays the `planner_worktrees` entry, and every fan-in is denied. Mitigation: skill order and specific K5 and K6 text.
- A damaged planner checkpoint in an unrelated live worktree blocks fan-in at K1. This is deliberate and recoverable by repairing that file.
- Destinations that receive the hooks without the updated skill keep denials, with clearer text.
- Each git call is bounded at about three seconds; a timeout denies.

## Automation Feasibility

Fully automatable. The change consists of repository text, PowerShell, and Pester tests with injected readers and a mocked `Invoke-DocsOnlyGitExe`. It needs no credentials, external service, permission change, or human step. A live fan-in merge is not required for acceptance, because the gate-level rows cover the wiring. Destination repositories receive the fix only with the next extension release.

## Numeric claims

No numeric acceptance criterion is proposed. State criteria by stage and behaviour, not by row or file counts.

## Pre-Mortem

- Review checklists: a reviewer could report that the planner can authorize its own merge. State the policy-level limit in the helper header, and have the plan map each stage to a deny test.
- Coverage: untested denial branches in the new helper could fall below the line threshold. Cover every stage in both runtime suites.
- Mirror parity: one of the hook, bundle, or generated skill copies could be missed. Run the generator and its `-Check`, copy hooks byte for byte, and extend the parity test.
- File size: adding logic to the direct leg could break its 700-line parity bound. Keep the logic in the new helper and only the call in the leg.
- Test isolation: reading the real planner checkpoint would make results depend on the machine. Inject every reader and mock the git seam; create no temporary files.
- CI-only behavior: the ledger chain, pack-completeness, and push-down tests may first fail in CI. Select them in the local task checks after editing 0017 and `core.json`.
- Evidence: a pass without a prior failure would not prove the fix. Record the incident row failing before the change and passing after it under the feature folder's `evidence/` tree.
