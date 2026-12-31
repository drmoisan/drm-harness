# cpu-based-local-test-admission - Plan

- **Issue:** #1339
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Ready for preflight
- **Version:** 1.1 (revised once after preflight)
- **Work Mode:** full-feature
- **Requirements:** `spec.md` (AC-1 to AC-16), `user-story.md`; design input: `research/2026-12-31T18-30-cpu-admission-research.md`. Where the research differs from `spec.md`, `spec.md` governs.
- **Runtime tiers:** pester=CURRENT, pytest=CURRENT, jest-extension=CURRENT

## Conventions

- `<FEATURE>` is `.dev/active/1339-cpu-based-local-test-admission`.
- `SCRATCH` is `<session scratchpad>/issue-1339/`. Artifacts record the token `SCRATCH`, never a host path. Scratch file names start with `issue-1339-`, except the existing sample file `SCRATCH/samples.jsonl`.
- Tool routes, launcher forms, and command-text limits: `execution-environment` and `test-execution-policy` skills.
- Changed languages: PowerShell, JSON, Markdown. No Python or TypeScript file changes. Pytest and jest-extension are in scope because their contract tests read the changed skills and bundle copies.
- Test cases are named `<ID>: <scenario>`. The IDs in `## Spec Rule Test Inventory` are binding.
- All new tests use injected seams: no temporary file, process, real wait, or real lock directory.
- The implementation order keeps the launcher usable: P1-T1 to P1-T3 only add to the helpers it loads, P1-T4 also changes the directory it uses, and P1-T5 replaces the launcher and all its copies before the next launcher run. Until P2-T4 no suite declares a cost, so new launchers still run one at a time.

### Starting suites during this run (directive OD-1)

- Every launcher command is prefixed with `env XDG_STATE_HOME=<worktree>/artifacts/test-state`, where `<worktree>` is the absolute worktree path, so worktrees do not wait for each other. Evidence records the token `<worktree>`, never the path. Two suites in this worktree still take turns.
- From P1-T4 on, the prefix no longer changes the lock directory of this worktree: its runs use the shared per-user directory. If OD-1 expires (2027-01-01T18:34:46Z) before P1-T4 is complete, later commands omit the prefix.
- The prefix is the only permitted change to locking. `machineLock` settings are not changed to shorten a wait.
- Exit 75 is a queue timeout: re-run the same command within 60 seconds and record it as such.
- Memory check, added by the orchestrator on 2026-12-31 at the coordinator's direction, because this machine is close to running out of memory: immediately before every launcher suite, run `sh <session scratchpad>/watch/wait-for-memory.sh` (`<session scratchpad>` is the parent directory of `SCRATCH`). Exit 0: start the suite. Exit 75: there is no room yet; run the check again. It is not a test failure, and no suite or check is dropped. A run already in progress is left to finish.
- Other suites overlap with this run. A failure on timing or a timeout is re-run alone for that file before it is treated as a defect. A failure caused by the variable is re-run for that file without the prefix. Each such re-run is recorded in the artifact of its task, with the first result.

### File groups

| Group | Files |
|---|---|
| Helper copies | `.claude/hooks/<helper>` is edited; byte-identical copies go to `.codex/hooks/`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks/`, and `extensions/drm-harness/resources/codex-and-agents-customizations/.codex/hooks/` |
| Skill copies | `.agents/skills/<name>/` is edited; `scripts/harness-generation/Invoke-HarnessGeneration.ps1` writes `.claude/skills/<name>/` and its bundle copy; `extensions/drm-harness/resources/codex-and-agents-customizations/.agents/skills/<name>/` is copied by hand |

### Test selections

| Name | Files |
|---|---|
| SEL-PS | In `tests/scripts/claude-hooks/`: every `test-execution-*.Tests.ps1` (new files included), `enforce-test-execution-policy.Tests.ps1`, `mcp-tool-name-matchers.Tests.ps1`, `hook-dependency-failure.Claude.Tests.ps1`, `validate-feature-review-coverage.RunScope.Tests.ps1`. In `tests/scripts/codex-hooks/`: `cross-tree-helper-identity.Tests.ps1`, `enforce-test-execution-policy.Tests.ps1`, `hook-dependency-failure.Codex.Tests.ps1`. All `*.Tests.ps1` in `tests/scripts/claude-skills/test-execution-policy/`. `tests/scripts/powershell/PoshQC/PoshQC.McpTemplateLock.Tests.ps1`. `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` |
| SEL-WORDING, runtime | In `tests/scripts/claude-runtime/`, each with the suffix `.Tests.ps1`: `test-execution-admission-wording` (new), `parallel-gate-wording`, `test-cadence-wording`, `runtime-tier-wording`, `runtime-tier-ledger`, `child-worktree-resume-recovery-skill-contract`, `agent-memory-skill-contract`, `child-ci-opt-out-skill-contract`, `copilot-layer-retirement`, `docs-authoring-roles.WorkflowText`, `documentation-workflow.CommitStage`, `documentation-workflow.EpicRouting`, `fast-mode-skill-contract`, `NestingDepthContract`, `planning-contract-wording`, `push-down-privacy-wording`, `records-only-route-skill-contract`, `regeneration-path-skill-contract` |
| SEL-WORDING, other | In `tests/scripts/claude-hooks/`, same suffix: `cleanup-merged-worktrees.SkillText`, `enforce-orchestration-preimplementation-gate-classify.Parity`, `enforce-orchestration-preimplementation-gate-operands.Parity`, `hook-release-allowance-context.Parity`, `release-merge.Parity`, `release-pull-request.Parity`. Also `tests/scripts/powershell/PoshQC/PoshQC.VendoredCoverage.RepoGate.Tests.ps1` and `tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1` |
| SEL-PY (four files) | In `tests/scripts/dev_tools/`: `test_execution_environment_brief_contracts.py`, `test_push_down_claude_resource_contracts.py`, `test_push_down_codex_and_agents_resource_contracts.py`, `atomic_executor/test_qc_runner_expectations.py` |
| SEL-PY-BRIEF | In `tests/scripts/dev_tools/`: `test_bash_command_shape_surfaces.py`, `test_discovery_documentation_contracts.py` |
| SEL-JEST (four files) | In `extensions/drm-harness/test/lib/push-down/`: `push-down-harness.real-bundle.test.ts`, `push-down-bundle-manifest-completeness.test.ts`, `claude-pack-manifest-completeness.test.ts`, `push-down-shared-layer.test.ts` |
| SEL-JEST-BRIEF | In `extensions/drm-harness/test/`: `lib/push-down/push-down-ci-contract.test.ts`, `packaging/push-down-integration-brief.test.ts`, `packaging/additive-index-wiring.test.ts` |

SEL-WORDING is both of its rows. Each pytest and Jest selection is a separate command. SEL-PY and SEL-JEST are always passed as exactly their four files, with no other operand, so each run is also a sample for the `selection` cost.

## Design Decisions

Function and seam names below are binding, because tests cite them.

- **Decision helper** (`test-execution-lock-decision.ps1`), all pure:
  - `Get-TestExecutionCpuPercent` (runner, caller's words, `cpuPercent` table or `$null`, logical CPU count);
  - `Get-TestExecutionOutputKey` and `Get-TestExecutionTicketHash`, each taking the platform as a parameter;
  - `Get-TestExecutionTicketState`, which returns `Expired`, `Overdue`, and `Reserved` flags;
  - `Get-TestExecutionAdmissionDecision`, which returns `Admit` or `Wait` with a reason of `OutputKey`, `UnreadableRecord`, `Reservation`, `Budget`, or none.
- **Pester selection cost:** `selection` is the cost of one test file. With fewer distinct files than workers, the cost is `min(full, selection * files)`; otherwise it is `full`.
- **Lock helper** (`test-execution-lock.ps1`):
  - `Get-TestExecutionCurrentLockDirectory` no longer passes `XDG_STATE_HOME` to `Get-TestExecutionLockDirectory`, whose parameters and results do not change.
  - `Get-TestExecutionStateFileSeam` returns the default I/O table: `OpenStream`, `ListFile`, `ReadText`, `WriteText`, `DeleteFile`. Each default performs one operation. Opening the gate creates the lock directory, because a missing directory raises an `IOException` and would otherwise read as Busy.
  - `Invoke-TestExecutionAdmissionAttempt` returns `Free` with a lease, or `Busy` with the wait reason.
  - `Complete-TestExecutionAdmission` releases a lease.
  - `Read-TestExecutionHolderText` gains one optional seam, `ListRunRecord`.
- **Launcher:** the parameters `OpenLockStream`, `WriteHolderText`, and `RemoveHolderFile` are replaced by one optional `StateFileSeam` table and `GetProcessorCount`. `ReadHolderText`, `GetProcessStartUtc`, `Clock`, and `Sleep` stay.
- **Time boundaries:** overdue at exactly 5 minutes; reservation active at exactly 60 seconds and inactive after it; ticket expired at exactly 30 minutes.
- **Vanished record:** release does not take the gate, so a record can disappear between listing and probing. It counts as an unreadable live record for that attempt; the next attempt no longer lists it.
- **Path form:** `ListFile` returns full paths of files directly in the directory.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baselines

- [x] [P0-T1] Record the PowerShell static baseline in `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md`
  - Content: format, analyzer, and `Invoke-PoshQCLeakScan` results, and the result of `Invoke-HarnessGeneration.ps1 -Check`, each with its exit code and finding count.
  - Acceptance: the artifact holds the four results. The format step reports whether it changed any file, and any rewrite is reverted.
- [x] [P0-T2] Record one full launcher `pester` run in `<FEATURE>/evidence/baseline/pester.<timestamp>.md`
  - Before the run: confirm in the process list that exactly one `SCRATCH/issue-1339-sampler.py` runs. If none runs, start it in the background, appending to `SCRATCH/samples.jsonl`, with a duration that covers P2-T3 (at least 86400 seconds).
  - Acceptance: the sampler state; pass and fail counts; repo-wide line coverage; and the line coverage of the three helpers and the hook under `.claude/hooks/` and `.codex/hooks/` and of `.claude/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1`. The artifact states whether the sample file has rows of this run.
- [x] [P0-T3] Record one full launcher `pytest` run in coverage mode in `<FEATURE>/evidence/baseline/pytest.<timestamp>.md`
  - Acceptance: pass and fail counts, and repo-wide line and branch coverage read from the terminal and JSON reports. The sampler was confirmed running as in P0-T2, and the artifact states whether the sample file has rows of this run.
- [x] [P0-T4] Record one full launcher `jest-extension` run in coverage mode in `<FEATURE>/evidence/baseline/jest-extension.<timestamp>.md`
  - Acceptance: pass and fail counts, and overall line and branch coverage. The sampler was confirmed running as in P0-T2, and the artifact states whether the sample file has rows of this run.

### Phase 1 — Admission Logic and Launcher

After P1-T6 is committed and pushed, and before P2-T1, merge `origin/main` as described at the start of Phase 3 (added by the orchestrator on 2026-12-31; main then holds #1338, #1341, and #1342). The P2-T1 task-check file records the merge commit and the exit codes of `npm ci`.

- [x] [P1-T1] Add the cost, output-key, and ticket-hash functions to `.claude/hooks/test-execution-lock-decision.ps1` and its three helper copies
  - Behavior: spec `### Output key`, `### Cost of a run`, and the identity rule of `### Ordering`. The hash input keeps argument boundaries, so `a b` and `a`, `b` differ, and uses the normalized root.
  - Tests: new `tests/scripts/claude-hooks/test-execution-admission-cost.Tests.ps1`, run against both helper copies; inventory groups COST, KEY, and HASH.
  - Existing tests: `test-execution-lock-decision.Tests.ps1` is unchanged, because no existing function changes.
  - Acceptance: every named case passes; task check over SEL-PS and SEL-PY.
- [x] [P1-T2] Add the timing constants, ticket-state function, and admission decision to `.claude/hooks/test-execution-lock-decision.ps1` and its three helper copies
  - Behavior: spec `### Decision order` rules 2 to 6 and `### Ordering`, with the time boundaries above.
  - Tests: new `tests/scripts/claude-hooks/test-execution-admission-decision.Tests.ps1`, run against both helper copies; inventory groups DEC, TIME, and RSV.
  - Acceptance: every named case passes; the decision helper is below 500 lines; task check over SEL-PS and SEL-PY.
- [x] [P1-T3] Add defaults and validation of the new configuration keys to `.claude/hooks/test-execution-policy.ps1` and its three helper copies
  - Behavior: spec `### Configuration`. The default budget is 80 and no default suite declares a cost. Errors name the full field, for example `suites.pester.cpuPercent.full`, or `suites.pester.cpuPercent` when it is not an object.
  - Tests: extend `tests/scripts/claude-hooks/test-execution-policy.Tests.ps1`; inventory group CFG. Its existing cases stay unchanged except the defaults case, which gains the budget and the absence of `cpuPercent`.
  - Acceptance: every named case passes; the policy helper is below 500 lines; task check over SEL-PS and SEL-PY.
- [x] [P1-T4] Add the shared state directory, state-file seams, admission attempt, release, and holder-text fallback to `.claude/hooks/test-execution-lock.ps1` and its three helper copies
  - Behavior: spec `### Files in the lock directory`, `### Admission attempt`, `### Failure cases`, and **Holder description**. The functions listed under `## API / CLI Surface` keep their parameters and exclusive defaults.
  - Tests: new `tests/scripts/claude-hooks/TestExecutionLockTable.Helpers.ps1`, an in-memory file table that enforces share modes, raises `IOException` on conflict, and drops the handles of a simulated process on a kill. New `tests/scripts/claude-hooks/test-execution-admission.Tests.ps1`; inventory groups DIR, ADM, FAIL, REL, COMPAT, and HOLD. The second launcher of a race runs from inside a seam of the first. A case that sets `XDG_STATE_HOME` restores the previous value in `finally`.
  - Existing tests: `test-execution-lock.Tests.ps1` is unchanged: its directory cases call `Get-TestExecutionLockDirectory`, and its `current lock directory` case asserts only the folder suffix and a rooted path. `PoshQC.McpTemplateLock.Tests.ps1` is unchanged. The directories of both files' holder cases do not exist, so the fallback lists nothing.
  - Acceptance: every named case passes; the lock helper is below 500 lines; task check over SEL-PS and SEL-PY.
- [x] [P1-T5] Replace launcher steps 5 to 7 in `.agents/skills/test-execution-policy/scripts/Invoke-TestSuite.ps1` and refresh its three copies
  - Behavior: spec `### Launcher sequence`. Cost and hash use the caller's words, not the lane-exclusion words. The launcher keeps its first attempt time. When the last wait reason is `Reservation`, the holder text is empty. A lease is released in `finally`. Steps 0 to 4 and `Get-TestSuiteRunScope` do not change, except that step 3 keeps its message until P2-T1.
  - Order: edit the source, run the generator, copy the `.agents` bundle file, confirm that all four copies are identical, then start the first launcher run.
  - New tests: `tests/scripts/claude-skills/test-execution-policy/Invoke-TestSuite.Admission.Tests.ps1`; inventory group LAUNCH.
  - Updated tests in `Invoke-TestSuite.Tests.ps1`: the fixture uses the lock table, and the cases on the seven-field record, throw release, stale record, `policyVersion`, default seams, and disabled lock assert the run record and new event order. In Describe `Invoke-TestSuite.ps1 script-file entry (issue #1158, D18)`, the separate `TestSuiteLauncherSeams` table passes `StateFileSeam` in place of `OpenLockStream`, which is no longer a parameter; its assertions are kept. All other cases keep their assertions.
  - Updated test in `Invoke-TestSuite.RunScope.Tests.ps1`: fixture only. Every existing `RSCOPE-LAUNCH-*` assertion stays.
  - Acceptance: every named case passes; the launcher is below 500 lines; task check over SEL-PS, SEL-PY, and SEL-JEST.
- [x] [P1-T6] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Stages 1 to 6: PowerShell format, analyzer, leak scan, and generator `-Check`. Unit stage: SEL-PS, SEL-PY, and SEL-JEST.
  - Acceptance: one clean pass, with `PoshQC.McpTemplateLock.Tests.ps1` unmodified against the merge base of `origin/main` and `HEAD`.

### Phase 2 — Text, Lock Probe, and Measured Configuration

- [x] [P2-T1] Replace every superseded statement about the lock, starting from `.agents/skills/test-execution-policy/SKILL.md`, with the P2-T1 file list below
  - Skill text, each with its skill copies: in `test-execution-policy/SKILL.md` the introduction, the configuration table, `Disable switches`, `## Machine Test-Suite Lock` with its `XDG_STATE_HOME` statement, and the `## Hook` sentence on the second launcher, which now says that a launcher command is allowed while the lock is busy and is admitted or waits by its cost; in `.agents/skills/execution-environment/SKILL.md` the gate bullet of `## Test Runtime`.
  - Script text: `Get-TestExecutionQueueTimeoutMessage` in the decision helper and the helpers' comment-based help, with helper copies. The worker-token message in the launcher, with its copies. The same message in `.claude/hooks/enforce-test-execution-policy.ps1` and, as a separate edit, `.codex/hooks/enforce-test-execution-policy.ps1`, each with its own bundle copy.
  - Behavior: the timeout line equals the text in spec `### Exit codes and messages`. Worker-token messages keep their prefix and token. The words `machine test-suite lock` and the meaning of exit 75 stay. `references/standard.md` is not edited.
  - Tests: new `tests/scripts/claude-runtime/test-execution-admission-wording.Tests.ps1`; inventory group TEXT. Updated: the case that formats the queue-timeout line in `test-execution-lock-decision.Tests.ps1`. Added to both `enforce-test-execution-policy.Tests.ps1` files: HOOK cases. Their existing cases, and the Python tests that use a sample timeout line, are unchanged because they assert only the prefix. The other SEL-WORDING, SEL-PY-BRIEF, and SEL-JEST-BRIEF files are unchanged, because they pin text that this task does not edit.
  - Acceptance: every named case passes; task check over SEL-PS, SEL-WORDING, SEL-PY, SEL-PY-BRIEF, SEL-JEST, and SEL-JEST-BRIEF.
- [x] [P2-T2] Run the Linux lock probe from `SCRATCH` and record `<FEATURE>/evidence/other/linux-lock-probe.<timestamp>.md`
  - Script: extend `SCRATCH/issue-1339-locktest.ps1`. It passes a new directory under `SCRATCH` explicitly to each function and never uses the machine lock directory; `XDG_STATE_HOME` no longer redirects it. No repository file changes.
  - Checks: shared with shared; shared then exclusive; exclusive then shared; exclusive after a killed shared holder; a run record held with `FileShare.Read` is readable by another process and refuses an exclusive open. With the real default seams: the first attempt creates the missing directory and is `Free`; an attempt in a second process sees the first record; after a kill of the first process, the next attempt deletes its record.
  - Acceptance: the artifact shows each check with its observed result, and all agree with AC-14.
- [x] [P2-T3] Derive the cost and budget values from `SCRATCH/samples.jsonl` and record `<FEATURE>/evidence/other/cost-measurements.<timestamp>.md`
  - Eligible runs, including runs in other worktrees. `full`: launcher runs whose words contain no operand and no filter option, for each suite in the samples. pytest and jest-extension `selection`: every SEL-PY and SEL-JEST run of this feature so far. pester `selection`: every run whose words are `-TestPath` and exactly one `*.Tests.ps1` file.
  - Method: `SCRATCH/issue-1339-cost.py` gives the highest eligible one-minute mean, PSS, and non-suite load. It skips a window in which the machine was at least 95 percent busy while another launcher suite ran. Apply steps 2 to 7 of the spec's Cost Measurement Method, and take the highest eligible value per suite and scope. A memory percent needs a run with PSS samples.
  - Budget: 100 minus the mean non-suite load, rounded to the nearest multiple of 5 (step 7). The built-in default of 80 is for repositories without a measurement and does not cap this value.
  - Missing data: no full suite is run for this task. If a `selection` has no eligible value, confirm the sampler as in P0-T2 and run it once more: SEL-PY, SEL-JEST, or, for pester, only `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1`. A value that is still missing is not declared.
  - Acceptance: for each suite and scope the artifact shows the selected run, its 5-second CPU samples, highest PSS, count of skipped windows, both percents, and the derived value or `not declared`; it also shows logical CPUs, physical memory, mean non-suite load, and the derived budget. It states whether a one-file pester selection fits beside a full pester run within that budget; "does not fit" is recorded and reported, and is not a failure. It contains no absolute path.
- [x] [P2-T4] Add the derived budget and costs to `config/test-execution-policy.json`
  - Behavior: exactly the values of the newest `cost-measurements.*.md`; a suite or scope marked `not declared` has no key. Commands, runners, and lanes do not change.
  - Tests: extend `tests/scripts/claude-hooks/test-execution-policy.RepoConfig.Tests.ps1` with the REPO cases. Its existing cases and the launcher cases that load the repository configuration are unchanged.
  - Acceptance: every named case passes; task check over SEL-PS. The task-check file lists each configured value beside its evidence value.
- [x] [P2-T5] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`
  - Stages as in P1-T6. Unit stage: SEL-PS, SEL-WORDING, SEL-PY, SEL-PY-BRIEF, SEL-JEST, and SEL-JEST-BRIEF.
  - Acceptance: one clean pass.

### Phase 3 — Final QA

Cost correction before P3-T1 (added by the orchestrator on 2026-12-31 after reading the P2-T3 artifact): step 2 of the spec's Cost Measurement Method was wrong to discard a contended window that is higher than the uncontended ones, and it is corrected in `spec.md`. Recompute every value from the same `SCRATCH/samples-p2t3.jsonl` with the corrected step, write a new `cost-measurements.<timestamp>.md` that names the artifact it replaces and the changed values (`pytest` full is expected to change from 55 to 75), update `config/test-execution-policy.json` and the REPO cases to match, and run the P2-T4 task check again over the changed files. The budget and the budget rule do not change.

Before P3-T1 starts (added by the orchestrator on 2026-12-31, because #1340 merged to main as `85444dfe4`): with no suite of this worktree running and every earlier task committed, fetch and merge `origin/main` into the branch without rebasing, then run `npm ci` in the root and in `extensions/drm-harness`, because the lockfiles changed. The P3-T1 artifact records the merge commit and both exit codes. A conflict is resolved only when both sides can be kept; otherwise it is reported.

A failure or rewrite in any task of this phase restarts it from P3-T1. Each test artifact records the evidence fields of `### Runtime Tiers`.

- [x] [P3-T1] Record the final PowerShell static checks in `<FEATURE>/evidence/qa-gates/static-powershell.<timestamp>.md`
  - Acceptance: format changes no file, zero analyzer findings, a passing leak scan, and no drift from `Invoke-HarnessGeneration.ps1 -Check`. The artifact also lists the hashes of the helper, hook, launcher, and skill copies, which match within each group.
- [x] [P3-T2] Run the full launcher `pester` suite and record results and coverage comparison in `<FEATURE>/evidence/qa-gates/pester.<timestamp>.md`
  - Acceptance: no failing test. For each changed PowerShell file measured by `config/poshqc-coverage.json`, the artifact shows baseline, post-change, and changed-line coverage: at least 85 percent, no drop against P0-T2, and no uncovered line that was covered before. Repo-wide coverage does not drop.
- [ ] [P3-T3] Run the full launcher `pytest` suite in coverage mode and record `<FEATURE>/evidence/qa-gates/pytest.<timestamp>.md`
  - Acceptance: no failing test, and line and branch coverage not below P0-T3. New-code coverage is not applicable, because no Python file changed.
- [ ] [P3-T4] Run the full launcher `jest-extension` suite in coverage mode and record `<FEATURE>/evidence/qa-gates/jest-extension.<timestamp>.md`
  - Acceptance: no failing test, and line and branch coverage not below P0-T4. New-code coverage is not applicable, because no TypeScript file changed.
- [ ] [P3-T5] Complete the self-review and record `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and check them against the branch diff from the merge base of `origin/main` and `HEAD`.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item and per acceptance criterion, and no FAIL row. Criteria that pass are checked off in `spec.md` and `user-story.md`. The artifact states that Windows sharing behavior was not probed.

## Spec Rule Test Inventory

| Spec rule | Named test cases | Task |
|---|---|---|
| Pester cost, selection | COST-PESTER-ONE-FILE (`selection`); COST-PESTER-FILES-BELOW-WORKERS (`selection * files`); COST-PESTER-CAPPED-AT-FULL; COST-PESTER-REPEATED-KEY; COST-PESTER-DUPLICATE-FILE (counted once); COST-PESTER-CASE (parameter and suffix); COST-PESTER-OTHER-KEY-VALUES (values of other keys neither count as files nor force `full`) | P1-T1 |
| Pester cost, full | COST-PESTER-FILES-EQUAL-WORKERS and COST-PESTER-FILES-ABOVE-WORKERS (`full` even when `selection * files` is lower); COST-PESTER-FOLDER; COST-PESTER-MIXED; COST-PESTER-WILDCARD (`*`, `?`, `[`); COST-PESTER-NO-TESTPATH; COST-PESTER-EMPTY-TESTPATH | P1-T1 |
| Pytest cost | COST-PYTEST-FOUR-FILES; COST-PYTEST-NODES-SAME-FILE (five nodes, one file); full for COST-PYTEST-FIVE-FILES, COST-PYTEST-NO-OPERAND, COST-PYTEST-FOLDER, COST-PYTEST-OPTION-VALUE-WORD, COST-PYTEST-DESELECT, COST-PYTEST-IGNORE, COST-PYTEST-IGNORE-GLOB (the last three in word and `=` form) | P1-T1 |
| Jest cost | COST-JEST-FOUR-FILES (`.test.` and `.spec.`); full for COST-JEST-FIVE-FILES, COST-JEST-NO-OPERAND, COST-JEST-OTHER-OPERAND, and COST-JEST-FILTER with one row per listed option, including `--testPathPatterns` and `=` forms | P1-T1 |
| Other runners and missing values | COST-OTHER-RUNNER-FULL; COST-UNDECLARED-100 (full run, selection, and `selection` without `full`); COST-UNDECLARED-PESTER-ONE-FILE (no `full`, with and without `selection`: 100); COST-SELECTION-DEFAULTS-TO-FULL | P1-T1 |
| Worker formula | COST-WORKERS-MATCH-POSHQC, for 1 to 32 logical CPUs | P1-T1 |
| Output key | KEY-TRAILING-SEPARATOR; KEY-RELATIVE-SEGMENTS; KEY-CASE-WINDOWS (equal); KEY-CASE-OTHER (different); KEY-RUNNER; KEY-SAME-RUNNER-TWO-SUITES (equal) | P1-T1 |
| Ticket hash | HASH-STABLE; HASH-ROOT; HASH-ROOT-NORMALIZED (two spellings of one root, same hash); HASH-SUITE; HASH-WORDS; HASH-WORD-BOUNDARY | P1-T1 |
| Rule 2 | DEC-SAME-KEY-WAITS; DEC-UNREADABLE-WAITS; DEC-SAME-KEY-BEFORE-BUDGET | P1-T2 |
| Rules 4 to 6 | DEC-EMPTY-ADMITS-OVER-BUDGET; DEC-BELOW-BUDGET; DEC-EQUAL-BUDGET; DEC-ONE-ABOVE-BUDGET; DEC-SUM-OF-SEVERAL | P1-T2 |
| Effective budget | DEC-MIN-BUDGET-NEW; DEC-MIN-BUDGET-RUNNING; DEC-BUDGET-ZERO-NEW-WAITS; DEC-BUDGET-ZERO-NEW-ALONE; DEC-BUDGET-ZERO-RUNNING-STAYS-ALONE | P1-T2 |
| Whole decision | DEC-EXHAUSTIVE: all combinations of 4 costs, 3 budgets, 0 to 2 running suites, same or different key, and no ticket or one overdue ticket, compared with an independent reference in the test; it prints the first failing combination | P1-T2 |
| Ticket times | TIME-OVERDUE (just below, at 5 minutes); TIME-RESERVED (at, just above 60 seconds); TIME-EXPIRED (just below, at 30 minutes); TIME-FUTURE-FIRST-SEEN; TIME-FUTURE-LAST-SEEN | P1-T2 |
| Reservation | RSV-NOT-OVERDUE-FREE; RSV-INACTIVE-FREE; RSV-SAME-KEY-WAITS; RSV-FITS-ADMITS; RSV-EQUAL-ADMITS; RSV-DELAYS-WAITS; RSV-LATER-RUNNING-COUNTED; RSV-SAME-TIME-RUNNING-NOT-COUNTED (an equal `firstSeenUtc` is not later); RSV-EARLIER-RUNNING-NOT-COUNTED; RSV-TICKET-BUDGET-IN-MINIMUM; RSV-EMPTY-MACHINE-WAITS; RSV-TICKET-OVER-BUDGET-BLOCKS-ALL | P1-T2 |
| Ticket order | RSV-EARLIER-RUN-UNRESTRICTED; RSV-TIE-BY-HASH; RSV-EVERY-TICKET-CHECKED; RSV-OWN-TICKET-IGNORED | P1-T2 |
| New keys, valid | CFG-DEFAULTS; CFG-BUDGET-ENDPOINTS (0, 100); CFG-FULL-ENDPOINTS and CFG-SELECTION-ENDPOINTS (1, 100); CFG-MERGE-BUILTIN-SUITE | P1-T3 |
| New keys, invalid | CFG-BUDGET-INVALID (-1, 101, 1.5, string); CFG-FULL-INVALID and CFG-SELECTION-INVALID (0, 101, 1.5, string); CFG-CPUPERCENT-NOT-OBJECT | P1-T3 |
| State directory | DIR-IGNORES-XDG-STATE-HOME: `Get-TestExecutionCurrentLockDirectory` returns the same per-user default directory with the variable unset and set | P1-T4 |
| Attempt steps 1 and 2 | ADM-GATE-BUSY-WRITES-NOTHING; ADM-SHARED-BUSY-WRITES-TICKET; ADM-WRAPPED-IOEXCEPTION-BUSY | P1-T4 |
| Attempt steps 3 to 6 | ADM-DEAD-RECORD-DELETED; ADM-LIVE-RECORD-KEPT; ADM-EXPIRED-TICKET-DELETED; ADM-ADMIT-EFFECTS (record held, own ticket and old holder file deleted, shared lock kept, gate released); ADM-WAIT-EFFECTS (ticket written, shared lock and gate released) | P1-T4 |
| Record contents | ADM-RUN-FIELDS; ADM-TICKET-FIELDS; ADM-TICKET-KEEPS-FIRST-SEEN; ADM-RUN-KEEPS-TICKET-FIRST-SEEN (a run admitted after waiting records its ticket's `firstSeenUtc`); ADM-TICKET-UPDATES-LAST-SEEN; ADM-NO-TICKET-USES-FIRST-ATTEMPT; ADM-EXPIRED-OWN-TICKET-USES-FIRST-ATTEMPT | P1-T4 |
| Atomic admission | ADM-RACE-ONE-ADMITTED: a second launcher attempts inside the first one's gate and again after it; the two never overlap over budget | P1-T4 |
| Seams and search scope | ADM-SEAM-COMPLETE (the table replaces every default); ADM-UNSEAMED-CALL-FAILS; ADM-LIST-TOP-LEVEL-FULL-PATH and ADM-READ-DEFAULT, both over committed files; ADM-LIST-MISSING-DIRECTORY | P1-T4 |
| Failure cases | FAIL-KILL-RUNNING; FAIL-KILL-IN-GATE-PARTIAL-RECORD; FAIL-LIVE-UNREADABLE; FAIL-LIVE-INVALID (one row per required field: `outputKey`, `cpuPercent`, `budgetPercent`, `firstSeenUtc`); FAIL-RECORD-VANISHED; FAIL-TICKET-UNREADABLE-DELETED; FAIL-UNAUTHORIZED-PROBE-ALIVE; FAIL-OTHER-ERROR-RETHROWN (all handles released) | P1-T4 |
| Release | REL-ORDER (close record, delete it, close shared lock); REL-DELETE-FAILS-IGNORED; REL-NO-GATE | P1-T4 |
| Compatibility | COMPAT-OLD-THEN-NEW and COMPAT-NEW-THEN-OLD (both in the default directory); COMPAT-XDG-VALUES-SHARE-STATE (two new runs with different `XDG_STATE_HOME` values: the second sees the first one's record); COMPAT-HOOK-PROBE (Busy with a run, Free with only a ticket); COMPAT-DEFAULT-EXCLUSIVE; COMPAT-SIGNATURES (all 13 kept functions and `Get-TestExecutionLockDirectory`) | P1-T4 |
| Holder text | HOLD-FILE-FIRST; HOLD-RUN-RECORD-FALLBACK; HOLD-SKIPS-UNREADABLE; HOLD-MISSING-DIRECTORY | P1-T4 |
| Concurrent runs | LAUNCH-SELECTION-BESIDE-FULL-OTHER-WORKTREE; LAUNCH-SELECTION-BESIDE-FULL-OTHER-RUNNER; LAUNCH-SAME-KEY-WAITS; LAUNCH-OVER-BUDGET-WAITS-THEN-RUNS; LAUNCH-UNDECLARED-RUNS-ALONE; LAUNCH-BUDGET-ZERO | P1-T5 |
| Launcher order | LAUNCH-EVENT-ORDER (admit, run suite, write run scope, release); LAUNCH-THROW-RELEASES (no run-scope record); LAUNCH-SCOPE-FAILURE-RELEASES (exit code kept) | P1-T5 |
| Place in the queue | LAUNCH-RETRY-KEEPS-PLACE: after an exit 75 and an overdue wait, a retry within 60 seconds runs before a later run that would delay it; LAUNCH-HARMLESS-RUN-PASSES | P1-T5 |
| Launcher inputs | LAUNCH-COST-FROM-CALLER-WORDS; LAUNCH-INVALID-KEY (exit 2, field named, no state call); LAUNCH-DISABLED-NO-STATE; LAUNCH-RESERVATION-UNIDENTIFIED, with and without a running suite | P1-T5 |
| Unchanged behavior | Existing `RSCOPE-LAUNCH-*`, suite-command, worker-token, lane, and exit-code cases, with unchanged assertions | P1-T5 |
| Messages | TEXT-TIMEOUT-LINE (exact text); TEXT-WORKER-TOKEN-LAUNCHER, TEXT-WORKER-TOKEN-CLAUDE-HOOK, and TEXT-WORKER-TOKEN-CODEX-HOOK (prefix and token kept) | P2-T1 |
| Superseded text | TEXT-NO-SINGLE-SUITE-CLAIM: none of `at most one suite runs`, `one suite at a time per machine`, `one suite per machine`, `serializes suites`, `the second launcher waits and exits 75` in any changed file or copy | P2-T1 |
| New text | TEXT-CONFIG-KEYS (three keys with range and default, and the per-file meaning of the pester `selection`); TEXT-LOCK-SECTION (four state files, output key, reservation times); TEXT-LOCK-DIRECTORY (names `$HOME/.local/state` and states that `XDG_STATE_HOME` is not read); each in every skill copy | P2-T1 |
| Hook | HOOK-MCP-NAMES-RUN-RECORD: a busy probe with run-record text denies both MCP Pester tools and names the suite; existing busy, free, and launcher-allowed cases unchanged | P2-T1 |
| Repository configuration | REPO-BUDGET and REPO-COSTS (the derived values); REPO-UNMEASURED-UNDECLARED; REPO-MULTIPLE-OF-FIVE; REPO-DECISION-MATCHES-SUM (reads the configured costs and budget; on 8 logical CPUs, for a full pester run plus a one-file pester selection from another worktree and for two full pester runs, the decision is `Admit` exactly when the sum is at most the budget) | P2-T4 |

## Pre-Mortem

- Review checklists: a reviewer could find a cost without evidence or a rule without a test. P2-T4 lists each value beside its evidence, and the inventory maps each rule to a named case.
- Coverage: the default I/O seams are hard to reach without real files. They sit in one table with one operation each, the read and list defaults run over committed files, and P3-T2 compares each changed file with P0-T2.
- Mirror parity: helpers have four copies, hooks two pairs, and skills four copies. Each task updates its copies; `cross-tree-helper-identity.Tests.ps1`, SEL-PY, and the generator's `-Check` verify them. P2-T1 updates the execution-environment brief in all four copies.
- File size: `test-execution-policy.ps1` and `Invoke-TestSuite.Tests.ps1` are near or above the 500-line guidance. Cost logic goes to the decision helper and new launcher cases to a new test file. No production file is added.
- Test isolation: a missed seam could open the real lock directory and disturb other runs. ADM-SEAM-COMPLETE and ADM-UNSEAMED-CALL-FAILS guard this. Overlapping suites can cause timing failures; the conventions state the re-run rule. Gates use one `Invoke-PoshQCParallelTest` run, one `pytest -n auto` run, and Jest's normal workers, each re-run only after a fix or under that rule.
- CI-only behavior: `poshqc / PowerShell QC` runs the suites on `windows-latest`, and `poshqc / PowerShell hook suites (Linux)` runs the hook suites on a case-sensitive file system. Path and case tests take the platform as a parameter and use `Join-Path` or forward slashes. Windows file sharing is not probed and is stated as a limitation.
- Evidence: samples live only in `SCRATCH`, so P2-T3 copies the samples of each selected run into the artifact. A stopped sampler, contention, or a short run can leave no eligible value; P0-T2 and P2-T3 check the sampler, and P2-T3 states the repeat and the fallback.

## Test Plan

- Unit: the inventory above. Integration and golden lanes run in CI only.
- Manual: the Linux lock probe of P2-T2.
- Coverage evidence: P0-T2 to P0-T4 (baseline), and P3-T2 to P3-T4 (post-change and comparison).

## Open Questions / Notes

- No process-reduction ledger entry is needed: no evidence, plan task, gate, or review step is reduced. The sentences that P2-T1 replaces occur in no stored patch or block of the ledger; `ProcessReductionChain.Ledger.Tests.ps1` checks the chain.
- Issue #1334 edits the same two skill files and is not a dependency. The orchestrator handles the later sync with `main`.
- P3 runs are also sampled, but the configured values are not derived again from them.
