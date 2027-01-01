# 2026-12-31-fast-merge-gate-denies-epic-planner-fan-in (Spec)

- **Issue:** #1331
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T03-07
- **Status:** Draft
- **Version:** 0.1

## Context
The fast-mode direct-merge gate `enforce-epic-merge-gate-direct.ps1` (issue #1246) denies the epic planner's fan-in merges of prepared child branches into the epic integration branch. During planning no `epic-orchestrator-state.json` exists, so the gate returns `EPIC_FAST_MERGE_NOT_VERIFIED` at stage T and the `/epic-plan` fan-in step cannot complete. Stage T does not read `fast_mode`, so the fan-in of an epic without fast mode is denied in the same way.

Environment:
- OS/version: Debian 13 (Linux 6.12)
- Python version: not applicable
- Command/flags used: `/epic-plan` with fast mode, followed by the planner fan-in `git merge` in the integration worktree
- Data source or fixture: epic `ux-gated-workflow` (#1325), integration branch `epic/ux-gated-workflow-integration`

Impact / Severity:
- [ ] Blocker
- [x] High
- [ ] Medium
- [ ] Low

Evidence basis: `research/research.2027-01-01T08-12.md` in this feature folder (static reading).

## Repro & Evidence
Steps to Reproduce:
1. Run `/epic-plan` for a fast-mode epic so that preparation-mode children commit plans on their own branches.
2. Let the epic planner reach its fan-in step, which merges each prepared child branch into the integration worktree.
3. Observe the PreToolUse denial on the `git merge` command.

Expected:
The planner fan-in merge of planning records (feature folder, plan, research, preflight receipt) into the integration branch is admitted during planning, under a verifiable planner condition such as a valid `epic-planner-state.json` naming the integration branch and the child branch being merged.

Actual:
The gate denies the merge with `EPIC_FAST_MERGE_NOT_VERIFIED` (stage T: the integration worktree matches the integration branch pattern, but no epic checkpoint resolves). The planner halts and the owner must run the merges manually.

Logs / Screenshots:
- [ ] Attached minimal logs or screenshot
- Snippet: `EPIC_FAST_MERGE_NOT_VERIFIED` stage T (target): integration worktree matches the integration branch pattern but no epic checkpoint resolves.

## Scope & Non-Goals
- In scope:
  - A planner fan-in route in the direct-merge leg, wired into the Claude and Codex merge gates and their bundle copies.
  - The fan-in procedure of the `epic-plan` skill and the fast-mode bullet of the `execution-environment` skill, in both dialects and their bundle copies.
  - Process-reduction ledger entry 0017, the pack manifests, and tests.
- Out of scope / non-goals:
  - `git merge --abort`, `git merge --continue`, and main-sync merges in an integration worktree with no epic checkpoint. Stage T denies them today and continues to do so. Record this as a follow-up issue: a planner whose admitted fan-in merge conflicts cannot abort it with `git merge --abort`.
  - Every execution-time merge rule.
- Explicitly excluded systems, integrations, or datasets (not changed, DEC-2): epic-planner agent files, checkpoint validators, `.claude/settings.json`, the orchestrator-state rule, and `config/harness-parity-matrix.json`.

## Root Cause Analysis
The gate was written for execution-time child merges by `epic-orchestrator` and does not model the planner fan-in. In `Get-EpicMergeGateDirectStageDetail`, a merge or pull whose target branch matches the integration branch pattern is denied at stage T when `Get-EpicMergeGateDirectEpicCheckpoint` returns `$null`. That `$null` covers no match, more than one match, and unparseable text. Forging an execution checkpoint to pass the gate would circumvent the control, so the planner correctly halts.

A second defect affects the fix: both `epic-plan` dialects merge first and update the planner checkpoint's `features[]` entry afterwards. A gate that reads that entry needs it recorded before the merge.

## Proposed Fix

### Design summary (what changes where):
Add the helper `enforce-epic-merge-gate-direct-planner.ps1`. The direct leg calls it at exactly one point: the null-`$epic` block, for a merge or pull whose target branch matches the integration pattern. The helper returns either the unchanged stage T detail, a new `stage K<n>` detail, or no detail (admit). The gates supply a planner checkpoint reader.

### Boundaries and invariants to preserve:
- DEC-3: every command that is not a planner fan-in keeps its present decision and text. No existing decision-table row, literal, or call count changes.
- A merge whose target is `main`, or any branch that does not match the integration pattern, never reaches the helper. The planner route adds no path to `main`; the existing decision stands.
- An epic checkpoint that resolves for the branch always decides; the planner route is not consulted.
- DEC-5: the route does not read `fast_mode`.

### Dependencies or blocked work:
None. Destination repositories receive the fix with the next extension release.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:

| File | Change |
|---|---|
| `enforce-epic-merge-gate-direct-planner.ps1` in `.claude/hooks/`, `.codex/hooks/`, and both bundle hook folders | New; byte-identical in all four copies |
| `enforce-epic-merge-gate-direct.ps1`, same four folders | Optional parameter, one helper call, header text; stays byte-identical |
| `.claude/hooks/enforce-epic-merge-gate.ps1` and bundle copy | Guarded dot-source, planner reader |
| `.codex/hooks/enforce-epic-merge-gate.ps1` and bundle copy | Guarded dot-source, optional parameter, planner reader |
| Both `pack-manifests/core.json` | List the helper |
| `.agents/skills/epic-plan/SKILL.md` and `scripts/harness-generation/sources/skills/epic-plan.substitutions.json` | Fan-in procedure |
| `.agents/skills/execution-environment/SKILL.md` | Fast-mode bullet |
| Generated `.claude/skills/` copies and bundle copies of both skills | Output of `Invoke-HarnessGeneration.ps1`; no hand edit |
| `.dev/engineering/process-reductions/0017-epic-fast-mode.md` | Ledger upkeep |

Bundle folders are below `extensions/drm-harness/resources/claude-customizations/` and `extensions/drm-harness/resources/codex-and-agents-customizations/`. The change is complete only when all four hook copies ship it.

#### Functions/classes/CLI commands impacted:
- `Get-EpicMergeGateDirectMergeDecision` and `Get-EpicMergeGateDirectStageDetail`: new optional `[AllowNull()][scriptblock] $ReadPlannerCheckpointText`.
- `Invoke-CodexEpicMergeDecision`: the same optional parameter, passed through. It is not part of the condition that enables the direct leg.
- Both gates dot-source the helper on one guarded line directly after the existing direct-leg line, so a load failure follows the existing dependency-failure denial.

#### Data flow and validation changes:

**Ordered stages.** The first failure decides. Each denial carries the existing prefix `EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: `. `T` means the exact stage T detail used today: `stage T (target): the target worktree is on <branch>, which matches the integration branch pattern, but no epic checkpoint resolves for it.`

| Order | Check | Detail on failure |
|---|---|---|
| 1 | A planner reader was supplied | T |
| 2 | At least one merge or pull of the command is not a stage A allowlisted source (`Test-EpicMergeGateDirectAllowlisted`) | T |
| 3 | Exactly one live worktree has the target root and its branch is the target branch, both by code unit; and for every live worktree, the epic-orchestrator text is absent, or parses as a JSON object whose `integration_branch` is a plain-text branch value and does not end with the target branch as a near match | T |
| 4 | Every planner text present beneath a live worktree parses as a JSON object whose `integration_branch` is missing, null, blank, or a plain-text branch value | `stage K1 (planner checkpoint): an epic planner checkpoint is not a readable JSON object.` |
| 5 | At least one planner checkpoint records a string `integration_branch` equal to the target branch | T |
| 6 | Exactly one does, and the `integration_branch` of no other planner checkpoint ends with the target branch as a near match (DEC-4: identical copies also deny) | `stage K1 (planner checkpoint): more than one epic planner checkpoint names <branch>.` |
| 7 | `next_step` is plain text and does not start with `EPIC_EXECUTION_READY` or `NON_EPIC_RECOMMENDED`, when case and the separators between the words are ignored | `stage K2 (planning state): next_step <value> does not permit a planning fan-in merge.` |
| 8 | The command has the canonical shape and operand (below) | `stage K3 (shape): a planning fan-in merge is one command of the form git -C <absolute path> merge --no-ff [--no-edit] [-m <message> \| -F <file>] <head_sha>.` |
| 9 | `symbolic-ref -q HEAD` in the target root names the target branch | `stage K4 (checked-out branch): <branch> is not the branch checked out in the target worktree, or this could not be verified.` |
| 10 | No merge is in progress | `stage K4 (merge state): a merge is in progress or could not be excluded.` |
| 11 | The operand is the pushed head of exactly one `planner_worktrees[]` entry with `purpose` `preparation` and `preparation_status` `prepared`; every entry is an object with a readable `branch`, and no second entry has a near match of the matched branch, whatever its purpose and status | `stage K5 (pushed head): <operand> is not the pushed head of exactly one prepared planner_worktrees branch.` |
| 12 | That entry's `feature_folder` is valid (below), and exactly one `features[]` entry has the same `feature_folder`, `preparation_status` `prepared`, and `preflight_status` `PREFLIGHT: ALL CLEAR`; the further rules for the list are below | `stage K6 (feature): the features[] entry of <branch> is not prepared with PREFLIGHT: ALL CLEAR.` |
| 13 | That `features[]` entry records `head_sha` as a string equal to the operand (DEC-1) | `stage K6 (feature): the features[] entry of <branch> does not record head_sha <operand>.` |
| 14 | HEAD and the operand have exactly one merge base: the output, without trimming, is one full lowercase object id | `stage K7 (merge base): the merge base is missing or not unique.` |
| 15 | The net change lies inside the permitted paths (below) | `stage K8 (changed paths): <path or reason> is outside the planning fan-in scope.` |

In the table `\|` is a Markdown escape; the literal is `|`. In K2, `<value>` is the recorded string, or `(missing or not a string)`. Order 2 keeps the stage T text for abort, continue, and main sync, as DEC-3 requires.

**Comparison rules.** Property names, strings, and paths are compared by code unit, through `Get-EpicMergeGateDirectPlannerProperty` and `Test-EpicMergeGateDirectPlannerText`. A name with an invisible character is an unknown key, and the exact key decides. An exact record that meets the condition is therefore also admitted when an unknown key stands before it. The leg selects the target worktree with an operator that compares by culture and after it has normalized backslashes, so order 3 checks the target root and branch again. Two live worktrees with the same normalized root are ambiguous and give the stage T text. A required string that is absent or another type fails its check. `planner_worktrees` and `features` must be arrays; any other value holds no entry. Recorded branch names are compared with git output and with each other, and they never become git arguments.

**Ambiguous state.** Three terms apply to recorded text:
- *Plain text* is a string that is not blank, equals its own trimmed form, and holds only the characters U+0020 to U+007E. It is required for `integration_branch` and `next_step`.
- A *branch value* (`integration_branch`, and `branch` in `planner_worktrees`) also must not hold a space or one of the characters `~^:?*[`, which git refuses in a branch name.
- A *readable* name is a string that is not blank, equals its own trimmed form, and does not hold U+FFFD. It is required for recorded branches and folders, which can hold characters outside ASCII.
- A *near match* is equal to the expected name when case and invisible characters are ignored (`StringComparison.InvariantCultureIgnoreCase`), after `ConvertTo-EpicMergeGateDirectPath` has normalized backslashes, repeated and trailing slashes, and dot segments. It only counts further entries, so it can only add a denial.

The comparison of the end of an `integration_branch` covers forms such as `refs/heads/<branch>` and `origin/<branch>`. In `planner_worktrees`, the near match also covers the branch after `refs/heads/`, `refs/remotes/origin/`, or `origin/`. An entry for another branch has no effect, because a child can be abandoned and prepared again.

**JSON rule.** The helper parses both the epic and the planner texts without array enumeration (`ConvertFrom-Json -NoEnumerate`), because the leg's existing parser unrolls a single-element array into its element. Before that, `Test-EpicMergeGateDirectPlannerUniqueName` parses the text with `System.Text.Json` and its default options. A property name that repeats in one object, compared by code unit after its escapes are decoded, makes the text unreadable, because `ConvertFrom-Json` keeps the last value without an error. Comments, trailing commas, and text that cannot be decoded also make it unreadable. An unreadable text gives stage T for an epic checkpoint and K1 for a planner checkpoint. An array root, a scalar, `null`, and blank text are not objects. Only a `$null` reader result means absent. A reader returns an empty string when something exists at the checkpoint path but has no content, for example a zero-length file or a directory; an epic text of that kind fails order 3 and a planner text of that kind fails order 4.

**Operand and shape (order 8).** The command has exactly one merge-like invocation, it is `merge`, and `Get-EpicMergeGateDirectShapeOperand` returns an operand accepted by `Test-EpicMergeGateChildCiObjectId` (a full lowercase object id). Branch names, short ids, several operands, chains, environment prefixes, `pull`, and every other option fail. The raw text must also match one anchored grammar, so that POSIX shells and PowerShell give git the same words:
- Exactly one `-C` with an absolute value: it starts with one `/` that no second `/` follows, or with a drive letter, a colon, and `/`. A `..` segment fails.
- Bare word: it starts with an ASCII letter, a digit, `_`, `.`, or `/`; later characters may also be `:`, `@`, `%`, `+`, `=`, or `-`. A comma fails.
- Quoted word, single or double: at least one character; no control character, no character from U+2018 to U+201E, no U+FFFD, no backslash, and no double quote inside; and the word is not `--%`. A double-quoted word also holds no `$`, backtick, or `!`.

PowerShell treats typographic quotes as quotes and drops `--%`, also when it is quoted. U+FFFD stands for bytes that could not be decoded, so a path with it does not identify a directory. The remaining differences between the shells for accepted characters, with the reason why each is safe, are listed in D2 of `remediation-plan.2027-01-01T15-25.md`.

**Checked-out branch (order 9).** The leg takes the target branch from git's worktree list. In three states `git -C` uses another worktree than the listed one: a locked worktree whose `.git` file is missing, a worktree whose folder name holds a backslash while another folder exists at the slash form, and a worktree folder replaced by a link. Order 9 therefore reads the branch in the folder in which git merges. The exit code must be 0 and the output, without its line end, must equal `refs/heads/<branch>` by code unit. A detached HEAD gives exit code 1. An additional line or trailing text fails. The later git calls run in the same root.

**Feature folder (order 12).** The value is one active prefix from `Get-DevelopmentDocsKnownRootPrefix -Area active`, for either documentation root, followed by exactly one plain segment that matches `\A[A-Za-z0-9][A-Za-z0-9._-]*\z`. The bare active folder, a nested folder, a trailing slash, a backslash, and a dot segment fail.

**Feature list (order 12).** Each of these cases gives the K6 preparation text:
- an element of `features` is not an object, or its `feature_folder` is neither missing, null, blank, nor a readable name;
- more than one entry has a last folder segment that is a near match of the last segment of the matched folder, or the one entry does not record the exact folder;
- the `branch_name` of that entry is present, not null, and not equal to the matched `branch`;
- the `branch_name` of another entry is present and neither null nor a string, or it is the matched branch or a near match of it.

`branch_name` is optional. `path`, `worktree_path`, and `planning_commit` are not part of the condition.

**Permitted paths (order 15).** A path is permitted when it lies strictly below one of these prefixes and has no empty, `.`, or `..` segment:
- the entry's own feature folder;
- either `potential/` prefix from `Get-DevelopmentDocsKnownRootPrefix -Area potential`;
- `.claude/agent-memory/`.

**Mode checks (order 15).** An entry with mode `120000` (symlink) or `160000` (submodule) on either side fails. Only the statuses `A`, `M`, `D`, and `T` are accepted. Renames are off, so the deletion half of a rename from a production path is listed and denied. The `<path or reason>` text is `an unreadable change list` (git failure or a record that does not parse), `an empty change list`, `<path> (symlink or submodule)`, or `<path>`. The whole list is parsed first; then the first failing entry in git order is named.

**Git calls.** All calls go through `Invoke-DocsOnlyGitExe`, and all but the listing run in the target root:

| Stage | Arguments | Passing result |
|---|---|---|
| Existing | `worktree list --porcelain` | As today |
| K4 | `symbolic-ref -q HEAD` | Exit code 0 and exactly `refs/heads/<branch>` |
| K4 | `rev-parse -q --verify MERGE_HEAD` | Exit code exactly 1 |
| K5 | `for-each-ref --points-at=<operand> --format=%(refname) refs/remotes/origin/` | Exit code 0 |
| K7 | `merge-base --all HEAD <operand>` | Exit code 0 and exactly one object id, without trimming |
| K8 | `diff-tree -r --raw -z --no-renames --ignore-submodules=none <base> <operand>` | Exit code 0 |

The maximum for an admitted merge is six: the existing listing, two calls for K4, and one call for each of K5, K7, and K8. Orders 1 to 8 add no git call. The leg still makes no `gh` call and never fetches. The `MERGE_HEAD` check requires exit code 1 rather than excluding only -1, because the seam reports a timeout as 124.

#### Error handling and logging updates:
The route fails closed. A git seam failure, a non-zero exit, and a timeout deny at their stage. A thrown error, including a reader throw, reaches the leg's existing catch and denies with `verification failed with an error: <message>`. The helper sets `$ErrorActionPreference = 'Stop'` in its own function scope before it calls a reader, so a file that exists but cannot be read raises an error instead of reading as absent. No logging is added.

#### Rollback/feature-flag considerations (if applicable):
No flag. Omitting the reader restores today's behaviour. Reverting ledger entry 0017 also removes this route, because the edits stay inside its recorded regions.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
- **Seams.** The helper performs no file read and holds no `artifacts/` literal and no quoted script name, as in the direct leg. Checkpoint texts arrive through `-ReadEpicCheckpointText` and `-ReadPlannerCheckpointText`; git arrives through `Invoke-DocsOnlyGitExe`.
- **Claude readers.** The epic and planner readers use `Get-EpicOrchestratorCheckpointContent -Path`. The planner path is the worktree root, a forward slash, and `artifacts/orchestration/epic-planner-state.json`; `Join-Path` is not used, because it changes the separator on Windows and fails for a drive that the host does not have. Each reader returns an empty string when the content is `$null` and something exists at the path. `Get-WorktreeRunCheckpointPath` does not change.
- **Codex readers.** `$readEpic` and `$readPlanner` in the entry-point tail have the same form, compose their path in the same way, and follow the same rule for a path without content.
- **Checkpoint contract.** `features[].head_sha` is the full lowercase object id of the pushed, preflight-cleared preparation commit, recorded before the merge. The validators already tolerate the key.

**`epic-plan` skill.** `## Fan-In to the Integration Branch` (Claude) and `## Fan-In` (Codex) keep their headings and state, for each completed child, in this order:
1. Push the child branch and run `git fetch origin`, so that `refs/remotes/origin/<child branch>` is the preflight-cleared commit.
2. Before the merge, record in the planner checkpoint the `planner_worktrees` entry (`branch`, `purpose: "preparation"`, `preparation_status: "prepared"`, `feature_folder`) and the matching `features[]` fields: the same `feature_folder` with no trailing slash, `preparation_status: "prepared"`, `preflight_status: "PREFLIGHT: ALL CLEAR"`, `plan_path`, and `head_sha` as defined above. The Codex dialect also keeps its other recorded fields.
3. Run exactly `git -C <absolute integration worktree> merge --no-ff --no-edit <full head sha>` as the only command of its own call. State that the merge gate denies a branch name, a short id, a chained command, or a second child in the same command.
4. Backfill the epic manifest, then follow the existing worktree-removal step.

Both dialects also state that a commit pushed to the child branch after clearance requires a new preflight clearance and a new `head_sha` before the merge, and that a gate denial is recorded and halts fan-in. An execution checkpoint is never written to pass the gate. The conflict, additive index pass (#1273), agent-memory, and `fanned_in` text keep their meaning. `## Preparation Worktree Records` states that its entry is recorded before the merge.

**`execution-environment` brief.** In the `Fast mode (#1246)` bullet, the sentence that says the leg allows a merge "only when the epic checkpoint records" the fast-mode facts stays, and this sentence follows it: "One exception applies during planning (#1331): when no epic checkpoint names the integration branch, `enforce-epic-merge-gate-direct-planner.ps1` admits a fan-in merge of a pushed, preflight-cleared preparation commit whose `head_sha` is recorded in `epic-planner-state.json` and whose changes stay inside the child's feature folder, the potential folders, and `.claude/agent-memory/`."

**Ledger 0017.** Update the `Current` fences that quote changed text (the dot-source, parameter, leg-call, and reader blocks of both gates, both `core.json` blocks, and the first fast-mode block of the Claude `execution-environment` skill). Add the helper and its tests to `## Files Changed` and the revert steps. The `Prior` fences do not change. The edit ships in the same commit as the recorded regions, with `reduction: 0017` in the commit subject.

#### Required configuration keys and defaults:
None.

#### Backward-compatibility expectations:
A caller that omits the new parameter receives today's text and git calls. A destination with the new hooks and the old skill text continues to receive denials, with more specific text.

#### Performance constraints (latency/throughput/memory):
Each git call keeps the seam's existing bound of about three seconds.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access): preparation children start from `origin/<integration branch>`, as the skill already requires. A child started from a newer `main` carries changes outside the permitted paths and is denied at K8.
- Constraints (budget, performance, compatibility): PowerShell 7; the helper and the direct leg stay below 700 lines; enforcement hooks do not invoke Python.
- External dependencies (services, libraries, releases): none.

## Data / API / Config Impact
- User-facing or API changes: new `stage K1` to `stage K8` denial texts and one new admitted merge form.
- Data or migration considerations: an epic already in planning must add `features[].head_sha` before its next fan-in merge.
- Logging/telemetry updates (if any): none.
- Compatibility notes (CLI flags, config schemas, versioning): no schema, validator, or settings change.

## Test Strategy
Seeded from issue:

- [ ] Unit coverage areas: admit a planner fan-in merge when `epic-planner-state.json` names the integration branch and the merged branch is a recorded child branch; keep the denial for every other merge with no epic checkpoint.
- [ ] Integration scenario to retest: fast-mode `/epic-plan` completes fan-in without owner-run merges.
- [ ] Manual verification notes: confirm execution-time merges still require the epic-orchestrator checkpoint.

- Regression tests to add or update:
  - **Helper suites:** `enforce-epic-merge-gate-direct-planner.Tests.ps1` under `tests/scripts/claude-hooks/` and `tests/scripts/codex-hooks/`, sharing one fixture. Rows assert the exact denial text and the git arguments used.
  - **Gate suites:** rows through `Invoke-EpicMergeGateDecision` and `Invoke-CodexEpicMergeDecision`.
  - **Parity suite:** extend `enforce-epic-merge-gate-direct.Parity.Tests.ps1`, or add a sibling, for the helper.
  - **Wording contract:** a Pester test that reads the `epic-plan` and `execution-environment` skill texts.
- Unit tests (pytest) for the fixed behavior and boundaries: not applicable; the change is PowerShell, tested with Pester.
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values): see the acceptance criteria.
- Error handling and logging verification: reader throws, non-terminating reader errors, and git failures at each stage.
- Coverage impact and targets for changed lines/modules: as stated in AC-27.
- Toolchain commands to run (format → lint → type-check → test): PoshQC format, analyze, and test through MCP, plus `Invoke-HarnessGeneration.ps1 -Check`. Tests inject every reader, mock `Invoke-DocsOnlyGitExe`, and create no temporary files.
- Manual validation steps (if required): none. A live fan-in is not required for acceptance.

## Acceptance Criteria

Unless a criterion names another kind of test, it is verified by rows of the helper suites in both runtimes. "Denied at" means the exact text of `## Proposed Fix`.

- [ ] AC-1 Incident layout: with the planner checkpoint in the main checkout and the integration branch in a sibling worktree, the canonical fan-in merge of a prepared child is admitted. The regression row fails before the change and passes after it, and both results are recorded under `evidence/`.
- [x] AC-2 An admitted merge is covered for each permitted path class (feature folder, potential folder, agent memory), for both documentation roots, and for an epic whose planner state does not record `fast_mode`.
- [ ] AC-3 Denied with the unchanged stage T text: no planner checkpoint; no planner checkpoint that names the target branch; a `-C` path at another integration worktree that no planner checkpoint names.
- [x] AC-4 Denied at K1: planner text that is blank, malformed, a scalar, or an array root, including a single-element array that holds a valid object.
- [x] AC-5 Denied at K1: two planner checkpoints that name the same branch, including identical copies.
- [ ] AC-6 Denied at K2: `next_step` equal to `EPIC_EXECUTION_READY` or `NON_EPIC_RECOMMENDED`, missing, or not a string.
- [x] AC-7 Denied at K3: a multi-head merge that names one unlisted ref, a `pull` of a child branch, a branch-name or short-id operand, a chained command, an environment prefix, a missing `--no-ff`, and any option outside the canonical form.
- [x] AC-8 Denied at K4: a merge in progress, a failed seam, and a timed-out `MERGE_HEAD` check.
- [x] AC-9 Denied at K5: an unlisted child branch, an operand that is not a pushed head, an entry with another `purpose` or `preparation_status`, two matching entries, and a failed `for-each-ref` call.
- [x] AC-10 Denied at K6 with the preparation text: no matching `features[]` entry or more than one, a child that is not `prepared`, a `preflight_status` other than `PREFLIGHT: ALL CLEAR`, and a bare, nested, trailing-slash, backslash, or dot-segment feature folder.
- [ ] AC-11 Denied at K6 with the `head_sha` text: a `head_sha` that is missing, not a string, or different from the operand.
- [x] AC-12 Denied at K7: no merge base, more than one merge base, and a failed `merge-base` call.
- [x] AC-13 Denied at K8: a path outside the permitted prefixes, another child's feature folder, a rename from a production path, a symlink or submodule mode on either side, an empty diff, an unparseable record, and a failed `diff-tree` call.
- [x] AC-14 A thrown error from either reader, and a non-terminating read error from either reader, denies with the existing verification-error text.
- [ ] AC-15 An epic-orchestrator checkpoint that is malformed in any live worktree keeps the stage T denial, and one or more that name the branch keep the decision made today, when a valid planner checkpoint is also present.
- [x] AC-16 With a valid planner checkpoint present, `merge --abort`, `merge --continue`, and a main-sync merge in the integration worktree keep the stage T text.
- [x] AC-17 A merge whose target is `main` or another branch outside the integration pattern keeps its present decision, and the planner reader is not called.
- [x] AC-18 The git calls of an admitted merge match the Git calls table and do not exceed its stated maximum, and a denial at orders 1 to 8 makes no git call beyond the worktree listing.
- [x] AC-19 The existing direct-leg suites of both runtimes and their decision table pass without modification.
- [ ] AC-20 Gate-level Pester rows for the Claude gate and for the Codex gate prove one admitted fan-in merge and one K-stage denial, which shows that each gate passes the planner reader.
- [x] AC-21 Parity tests prove that the helper and the direct leg are byte-identical in every hook folder, that the helper is listed in both pack manifests and dot-sourced through the dependency guard by both gates, and that it meets the seam and size rules; the existing bundle parity and pack-completeness tests pass.
- [x] AC-22 A wording contract test proves that both `epic-plan` dialects record the `planner_worktrees` entry and the `features[]` fields, including `head_sha`, before the merge, and give the exact canonical command; the existing skill contract tests pass.
- [x] AC-23 The wording contract test finds the planner exception sentence in the `execution-environment` brief of both dialects, and `Invoke-HarnessGeneration.ps1 -Check` reports no drift.
- [x] AC-24 Ledger entry 0017 matches the changed regions and lists the helper and its tests, verified by the process-reduction ledger and chain suites.
- [x] AC-25 The branch diff contains no change to `.claude/settings.json`, the validators, the epic-planner agent files, the orchestrator-state rule, or the parity matrix, verified by a diff check in the final QA evidence.
- [x] AC-26 The helper header states the residual risks listed in `## Risks & Mitigations`, verified by the parity suite's header check and code review.
- [ ] AC-27 Line coverage is at least 85% for the helper, the direct leg, and both merge gates, with no regression against the baseline or on changed lines, and the full format, analyze, and test pass completes, verified by the final QA coverage evidence.

## Risks & Mitigations
- Technical or operational risks (residual, disclosed in the helper header):
  - This is a policy-level control, not a security control: the planner writes its own record, and any writer in the session can author one.
  - The leg does not fetch, so a remote-tracking ref can be stale. `head_sha` still pins the merged commit.
  - HEAD, the refs, or the checkpoint can change between the hook and the merge.
  - K8 examines the net change. A commit that adds a file and a later commit that removes it are not listed, although the merged tree is unaffected.
  - `branch.<name>.mergeOptions` and directory-rename settings can alter the real merge.
- Mitigations and rollbacks:
  - The skill requires a fetch and recording before the merge. The route itself requires an absolute `-C` path.
  - A damaged planner checkpoint in an unrelated live worktree blocks fan-in at K1; repairing that file restores it.
  - Rollback follows ledger entry 0017.

## Rollout & Follow-up
- Release/rollout steps: merge to `main`; destinations receive the hooks and skills together with the next extension release.
- Post-fix monitoring or clean-up tasks: file the follow-up issue for abort, continue, and main sync during planning. Include whether the preimplementation gate lets a planner commit a resolved fan-in merge, which the research did not verify.
- Links: issue #1331 (https://github.com/drmoisan/drm-harness/issues/1331), #1246 (fast mode), #1161 (planner worktree records), `issue.md`, and the research record.
