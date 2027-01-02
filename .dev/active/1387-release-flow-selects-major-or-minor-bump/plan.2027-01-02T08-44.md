# release-flow-selects-major-or-minor-bump - Plan

- **Issue:** #1387
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T08-44
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-feature
- **Base branch:** main

## Required References

- Requirements: `spec.md` and `user-story.md` in this folder (the same seven acceptance criteria, cited below as AC-1 to AC-7 in document order).
- Background: `research/2027-01-02-release-bump-level-research.md` in this folder.
- Policies: `.claude/rules/general-code-change.md`, `.claude/rules/general-unit-test.md`, `.claude/rules/powershell.md`, `.claude/rules/tonality.md`.
- Tool routes, launchers, and evidence rules: the `execution-environment`, `test-execution-policy`, and `evidence-and-timestamp-conventions` skills.
- Runtime tiers: pester=CURRENT, pytest=CURRENT.

`<FEATURE>` is `.dev/active/1387-release-flow-selects-major-or-minor-bump`. `SCRATCH` is `<session scratchpad>/issue-1387/`.

## Safety Rules

- No release, version bump of the real manifests, tag push, or publish runs at any point. The executor never runs `Invoke-FullRelease.ps1`, `Invoke-FullReleaseFlow.ps1`, or `Invoke-ReleaseTagPush.ps1` with the token `yes`.
- A test that calls a script file uses `-ConfirmToken no`. Only the guarded functions are called with `yes`, and only with every seam mocked.
- Tests start no process and create no temporary file.
- `scripts/dev-tools/Invoke-ReleaseTagPush.ps1` and `scripts/dev-tools/Invoke-MarketplacePublish.ps1` are not edited.

## Implementation Plan (Atomic Tasks)

### Phase 0 — Baseline

- [x] [P0-T1] Record the PowerShell static baseline in `<FEATURE>/evidence/baseline/powershell-static.<timestamp>.md`.
  - Run the format check and the analyzer over the repository PowerShell scan set, plus the leak scan. Python has no changed file, so it has no static baseline.
  - Acceptance: the artifact records each command, its exit code, and its finding count; the format step also records the `git status --porcelain` output before and after, which is equal when no file was rewritten.
- [x] [P0-T2] Record the `Phase 0 baseline` of `pester` and `pytest` from the CI merge-base evidence in `<FEATURE>/evidence/baseline/ci-baseline.<timestamp>.md`.
  - Source: `.claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1` with the command `baseline` for both suites and the evidence format.
  - For a suite that reports `local-fallback`, run that suite once locally through the launcher and record the reason code; otherwise no local suite run occurs in this phase.
  - Acceptance: the artifact records, for each suite, the run, the pass and fail counts, the repository coverage, the duration, and, for `pester`, the line coverage of `scripts/dev-tools/Invoke-FullRelease.ps1` and `scripts/dev-tools/Invoke-FullReleaseFlow.ps1`.

### Phase 1 — Implementation and Documentation

- [x] [P1-T1] [expect-fail] Add the script level tests in `tests/scripts/dev-tools/Invoke-FullRelease.BumpLevel.Tests.ps1` and `tests/scripts/dev-tools/Invoke-FullReleaseFlow.BumpLevel.Tests.ps1`, and change the child 0 assertion in `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1`.
  - Context:
    - Edit: `tests/scripts/dev-tools/Invoke-FullRelease.BumpLevel.Tests.ps1` | `passes the <Level> level to npm version for both packages`
    - Edit: `tests/scripts/dev-tools/Invoke-FullReleaseFlow.BumpLevel.Tests.ps1` | `passes the <Level> level unchanged to Invoke-FullRelease.ps1`
    - Edit: `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1` | `opens the release PR, waits for checks, merges, pulls main, and invokes tag push`
    - Match: `scripts/dev-tools/Invoke-FullRelease.ps1` | `Invoke-FullReleaseGuarded`
    - Match: `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` | `Invoke-FullReleaseFlowGuarded`
    - Test: `tests/scripts/dev-tools/Invoke-FullRelease.BumpLevel.Tests.ps1` | `pins and reports 3.0.0 when major is applied to 2.0.6`
  - Add the tests that rows R-001 to R-013 and PF-001 name for these files. The suites dot-source the script with `-ConfirmToken 'no'` and mock the git, gh, npm, and child-script seams, as the existing suites do.
  - Refusal tests assert a binding error whose error id begins with `ParameterArgumentValidationError`. A plain throw assertion is not sufficient, because an unknown parameter also throws before the change. The values are `Major`, `MAJOR`, `premajor`, and the empty string; each row carries a distinct label key, because names that differ only by letter case collide.
  - Entry-point tests mock the guarded function, call the script file with `-ConfirmToken no` and a level, and assert the level the mock received. With the token `no`, a mock that is not reached returns 2 and fails the test without a release action.
  - The 2.0.6 to 3.0.0 test uses the real `Get-NpmVersion` and `Set-CodexMcpVersionPin` over mocked `Test-Path`, `Get-Content`, and `Set-Content`. The mocked manifest version is 2.0.6 until the npm mock receives `major`, and 3.0.0 after it.
  - In "opens the release PR, waits for checks, merges, pulls main, and invokes tag push", child 0 becomes exactly `-ConfirmToken`, `yes`, `-BumpLevel`, `patch`; child 1 stays `-ConfirmToken`, `yes`.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.scripts.<timestamp>.md` records a run of the three files in which every new or changed level, refusal, pass-through, and help test fails, and lists each by name. The omitted-level test of `Invoke-FullRelease.ps1` passes before and after the change, and the artifact states this.
- [x] [P1-T2] [expect-fail] Add the task and documentation tests in `tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1`.
  - Context:
    - Edit: `tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1` | `ReleaseBumpLevel input offers patch minor and major with patch as default`
    - Match: `tests/scripts/workflows/VsCodeQualityTasks.Tests.ps1` | `.vscode/tasks.json quality task invariants`
    - Test: `tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1` | `<Document> states both recovery cases`
  - Add the tests that rows R-014 to R-021 and PF-002 name for this file. Full-line comments are removed from `.vscode/tasks.json` before it is parsed, as `VsCodeQualityTasks.Tests.ps1` does. Documentation assertions run over whitespace-collapsed text of the `### Full release flow` section of each document, except the R-021 and PF-002 tests, which read the whole `PUBLISHING.md`. The R-021 test matches whole option tokens with exact case, because the retained text contains `re-publish`.
  - Acceptance: `<FEATURE>/evidence/regression-testing/fail-before.contract.<timestamp>.md` records a run of the file and lists the failing tests by name; only the test that the other release tasks take no level may pass before the change.
- [ ] [P1-T3] Add `-BumpLevel` to `scripts/dev-tools/Invoke-FullRelease.ps1`.
  - Context:
    - Edit: `scripts/dev-tools/Invoke-FullRelease.ps1` | `Invoke-FullReleaseGuarded`
    - Edit: `scripts/dev-tools/Invoke-FullRelease.ps1` | `BumpLevel`
    - Match: `scripts/dev-tools/Invoke-FullRelease.ps1` | `Invoke-NpmExe`
    - Test: `tests/scripts/dev-tools/Invoke-FullRelease.BumpLevel.Tests.ps1` | `passes the <Level> level to npm version for both packages`
    - Test: `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1` | `bumps both manifests and opens a PR against main`
  - Declare the parameter in the script `param` block and in `Invoke-FullReleaseGuarded` exactly as `## API / CLI Surface` of the spec states. Pass it from the entry point, and use it in both `Invoke-NpmExe` version calls.
  - Update the comment-based help and the patch-bump comments: the level, its default, an example with `major`, and the recovery rule.
  - Existing tests: every test in `tests/scripts/dev-tools/Invoke-FullRelease.Tests.ps1` stays unchanged, because the default is `patch` and no existing test asserts the level.
  - Acceptance: both `Invoke-FullRelease` suites pass with zero failures.
- [ ] [P1-T4] Add `-BumpLevel` to `scripts/dev-tools/Invoke-FullReleaseFlow.ps1`.
  - Context:
    - Edit: `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` | `Invoke-FullReleaseFlowGuarded`
    - Edit: `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` | `BumpLevel`
    - Match: `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` | `Invoke-ChildPowerShellScript`
    - Test: `tests/scripts/dev-tools/Invoke-FullReleaseFlow.BumpLevel.Tests.ps1` | `passes the <Level> level unchanged to Invoke-FullRelease.ps1`
    - Test: `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1` | `opens the release PR, waits for checks, merges, pulls main, and invokes tag push`
  - Declare the parameter in the script `param` block and in `Invoke-FullReleaseFlowGuarded` as the spec states, pass it from the entry point, and append `-BumpLevel` with the level to the arguments of the `Invoke-FullRelease.ps1` child only.
  - Update the help: the level, its default, an example with `major`, and the recovery rule. The file contains neither `--required` nor "required check".
  - Existing tests: `Invoke-FullReleaseFlow.Tests.ps1` changes only as P1-T1 states. The `AdditionalFailurePaths`, `CheckHelpers`, `ChecksWait`, and `MergeWait` suites stay unchanged, because they do not assert the child arguments. `test_release_flow_waits_on_every_check_without_required_wording` in `tests/scripts/dev_tools/test_ci_gate_all_checks_contracts.py` stays unchanged and must pass.
  - Acceptance: all six `Invoke-FullReleaseFlow` Pester suites and that pytest test pass.
- [ ] [P1-T5] Add the level to the two full-release tasks in `.vscode/tasks.json`.
  - Add the `pickString` input `ReleaseBumpLevel` with the options `patch`, `minor`, and `major` and the default `patch`. "Release: Open Full Version-Bump PR" and "Release: Automate Full Release Flow" pass it as `-BumpLevel`, and their details describe the selected level instead of a fixed patch bump.
  - Existing tests: `VsCodeQualityTasks.Tests.ps1` asserts quality tasks only, and `policy-toolchain-naming.Tests.ps1` and `copilot-layer-retirement.Tests.ps1` in `tests/scripts/claude-runtime/` scan for unrelated names; all stay unchanged.
  - Acceptance: the task tests of `ReleaseBumpLevel.Contract.Tests.ps1` and the three suites above pass.
- [ ] [P1-T6] Document the level and the recovery rule in `README.md` and `extensions/drm-harness/PUBLISHING.md`.
  - In `README.md`, under `## CI and release workflows`, add a `### Full release flow` section with the level, its default, an example with `major`, and the recovery rule.
  - In `PUBLISHING.md`, replace `### Mode 3: Publish to Marketplace` with a `### Full release flow` section for the routine flow that has the same content. Remove the `-Publish`, `-VersionBump`, and `-Tag` options, their example, and the notes that depend on them, and correct the introduction and the mode count. Keep the fact that Marketplace versions are immutable.
  - Recovery rule in both files: after the release PR has merged, recover with `Invoke-ReleaseTagPush.ps1` and never repeat the flow; if the run stopped before the merge, close the open release PR first.
  - Exception sentence in both files: when `Invoke-ReleaseTagPush.ps1` reports `VERSION_CONSUMED_ELSEWHERE`, a new bump is needed, normally at `patch`.
  - Existing tests: `test_readme_claude_row_lists_config_payload` in `tests/scripts/dev_tools/test_push_down_claude_config_carriage.py` reads another README table, and the product-rename gate scans both files for former names only; both stay unchanged.
  - Acceptance: every test of `ReleaseBumpLevel.Contract.Tests.ps1` passes.
- [ ] [P1-T7] Run `scripts/dev-tools/Invoke-FullRelease.ps1` and `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` with a refused level and record each process exit code.
  - Run each script once through `pwsh -File` with `-ConfirmToken no -BumpLevel Major`. This is the only time this plan starts either script as a separate process.
  - Evidence: `<FEATURE>/evidence/other/binding-exit-code.full-release.<timestamp>.md` and `<FEATURE>/evidence/other/binding-exit-code.full-release-flow.<timestamp>.md`, each with `ExpectedExitCode: 1`.
  - Acceptance: in each artifact the exit code is non-zero and is not 2, the recorded error names `BumpLevel` and the accepted values, and the `git status --porcelain` output and the current branch are equal before and after the run.
- [ ] [P1-T8] [phase-gate] Run the phase gate and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`.
  - Run stages 1 to 6 for PowerShell across the repository, and the unit stage over the union of the phase's test selections. The gate runs inline, because the next phase is final.
  - The union includes the suites named in P1-T1 to P1-T6, `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`, `tests/scripts/product-rename/ProductRename.RepoGate.Tests.ps1`, and the two pytest modules named in P1-T4 and P1-T6.
  - Acceptance: one clean pass with zero failures and no remaining expected failure; the artifact lists the union and the rule that produced it.

### Phase 2 — Final QA and Self-Review

- [ ] [P2-T1] Run the final PowerShell static checks and record `<FEATURE>/evidence/qa-gates/powershell-static.<timestamp>.md`.
  - Acceptance: format, analyzer, and leak scan each exit 0 with zero findings, and the `git status --porcelain` output is equal before and after the format step. A rewrite or a finding restarts Phase 2 from this task.
- [ ] [P2-T2] Run the full `pester` suite once through the launcher, with coverage, and record `<FEATURE>/evidence/qa-gates/pester.<timestamp>.md`.
  - Acceptance: zero failures; repository line coverage is at least 85%; line coverage of `Invoke-FullRelease.ps1` and of `Invoke-FullReleaseFlow.ps1` is at least 85% each; the changed lines are covered. The artifact states baseline, post-change, and changed-line coverage and the CURRENT-tier evidence fields.
  - With a local `pester` baseline, neither file nor the repository shows a drop. With a CI baseline, the drop comparison is CI against CI at S9, and the artifact states this.
- [ ] [P2-T3] Run the full `pytest` suite once through the launcher and record `<FEATURE>/evidence/qa-gates/pytest.<timestamp>.md`.
  - The run is in scope because contract tests read the edited files. No Python file changes, so no Python static step or per-file coverage threshold applies; the artifact states this with the changed-file list.
  - Acceptance: zero failures.
- [ ] [P2-T4] Write the self-review `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`.
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the branch diff from the merge base of `origin/main` and `HEAD`.
  - Include the `Superseded statements` row (search for the former patch-only wording and for `-VersionBump`), the `Multi-runtime edge values` row, and one row per acceptance criterion with its test or evidence.
  - Confirm that the research step table has a verdict for each of the seven later steps that AC-5 names, and that both package manifests, both lockfiles, and both Codex configurations are absent from the diff.
  - Acceptance: no FAIL row. A FAIL row is fixed and Phase 2 is run again before this file is rewritten.

## Requirement Test Inventory

Suite names: FR is `Invoke-FullRelease.BumpLevel.Tests.ps1`, FLOW is `Invoke-FullReleaseFlow.BumpLevel.Tests.ps1`, and DOC is `ReleaseBumpLevel.Contract.Tests.ps1`.

- R-001 | AC-1: `minor` and `major` reach npm version for both packages with the exact argument list | P1-T1, P1-T3 | TEST: FR "passes the <Level> level to npm version for both packages"
- R-002 | AC-1: an omitted level passes `patch` for both packages | P1-T1, P1-T3 | TEST: FR "passes patch to npm version for both packages when BumpLevel is omitted"
- R-003 | The release script entry point passes its level, and `patch` when omitted, to the guarded function | P1-T1, P1-T3 | TEST: FR "entry point passes the <LevelLabel> level to Invoke-FullReleaseGuarded"
- R-004 | AC-2: the guarded release function refuses each listed invalid value with zero git, gh, and npm calls | P1-T1, P1-T3 | TEST: FR "Invoke-FullReleaseGuarded refuses a <ValueLabel> level before any seam call"
- R-005 | AC-2: the release script file refuses each listed invalid value with zero seam calls | P1-T1, P1-T3 | TEST: FR "script file refuses a <ValueLabel> level before any seam call"
- R-006 | AC-5: 2.0.6 to 3.0.0 gives the pin 3.0.0 in both Codex configurations, and the unchanged commit, title, and body formats with 3.0.0 | P1-T1, P1-T3 | TEST: FR "pins and reports 3.0.0 when major is applied to 2.0.6"
- R-007 | AC-6 and AC-7: the release script help states the level, its default, and both recovery cases | P1-T1, P1-T3 | TEST: FR "comment-based help states the level and the recovery rule"
- R-008 | AC-3: each explicit level reaches the release child unchanged | P1-T1, P1-T4 | TEST: FLOW "passes the <Level> level unchanged to Invoke-FullRelease.ps1"
- R-009 | AC-3: an omitted level passes `patch` to the release child | P1-T1, P1-T4 | TEST: `Invoke-FullReleaseFlow.Tests.ps1` "opens the release PR, waits for checks, merges, pulls main, and invokes tag push"
- R-010 | The tag push child receives no level for any level | P1-T1, P1-T4 | TEST: FLOW "passes no level to Invoke-ReleaseTagPush.ps1 for <Level>"
- R-011 | The flow entry point passes its level, and `patch` when omitted, to the guarded function | P1-T1, P1-T4 | TEST: FLOW "entry point passes the <LevelLabel> level to Invoke-FullReleaseFlowGuarded"
- R-012 | AC-2: the guarded flow function and the flow script file refuse each listed invalid value with zero git, gh, and child-script calls | P1-T1, P1-T4 | TEST: FLOW "<Target> refuses a <ValueLabel> level before any seam call"
- R-013 | AC-6 and AC-7: the flow script help states the level, its default, and both recovery cases | P1-T1, P1-T4 | TEST: FLOW "comment-based help states the level and the recovery rule"
- R-014 | AC-6: the input `ReleaseBumpLevel` is a `pickString` with exactly `patch`, `minor`, and `major` and the default `patch` | P1-T2, P1-T5 | TEST: DOC "ReleaseBumpLevel input offers patch minor and major with patch as default"
- R-015 | AC-6: both full-release tasks pass the input directly after `-BumpLevel` | P1-T2, P1-T5 | TEST: DOC "<Label> passes the ReleaseBumpLevel input"
- R-016 | AC-6: both task details describe the level and no fixed patch bump | P1-T2, P1-T5 | TEST: DOC "<Label> detail describes the selected level"
- R-017 | The tag-push task and the extension-only task take no level | P1-T2, P1-T5 | TEST: DOC "<Label> takes no bump level"
- R-018 | AC-6: both documents state the level values, the default, and an example with `major` | P1-T2, P1-T6 | TEST: DOC "<Document> describes the bump level"
- R-019 | AC-7: both documents state the after-merge recovery and the before-merge recovery | P1-T2, P1-T6 | TEST: DOC "<Document> states both recovery cases"
- R-020 | Both documents state the `VERSION_CONSUMED_ELSEWHERE` exception with `patch` as the normal level | P1-T2, P1-T6 | TEST: DOC "<Document> states the consumed version exception"
- R-021 | `PUBLISHING.md` names no removed `-Publish`, `-VersionBump`, or `-Tag` option | P1-T2, P1-T6 | TEST: DOC "PUBLISHING.md names no removed publish option"
- PF-001 | The release branch name keeps the form `release/full-` plus the timestamp for `minor` and `major` and does not show the level | P1-T1, P1-T3 | TEST: FR "keeps the release branch name format for <Level>"
- PF-002 | `PUBLISHING.md` keeps no manual tag push step that depended on the removed options, and still states that Marketplace versions are immutable | P1-T2, P1-T6 | TEST: DOC "PUBLISHING.md drops the manual tag steps and keeps the immutable version note"
- R-022 | AC-4: confirmation token, clean-tree, branch, check-wait, and merge rules are unchanged | P1-T3, P1-T4 | TEST: the unchanged cases of the existing `Invoke-FullRelease` and `Invoke-FullReleaseFlow` suites, which pass in P1-T8 and P2-T2
- R-023 | The flow script contains neither `--required` nor "required check" | P1-T4 | TEST: `test_release_flow_waits_on_every_check_without_required_wording`
- R-024 | A binding error through `pwsh -File` exits non-zero and not 2 | P1-T7 | NO-TEST: unit tests start no process; the two `binding-exit-code` artifacts record the exit codes
- R-025 | AC-5: the research step table has a verdict for every later step | P2-T4 | NO-TEST: the requirement is the content of a research record; the self-review row confirms each of the seven steps

## Pre-Mortem

- Review checklists: a reviewer could report the unchanged `Invoke-MarketplacePublish.ps1` as a gap; the spec places it out of scope with the reason. The self-review checks superseded patch-only wording.
- Coverage: refusal tests do not execute the changed lines, so R-001, R-003, R-008, and R-011 execute both npm calls, the child call, and both entry points. P2-T2 reads per-file coverage from the single gate run.
- Mirror parity: the scripts, the tasks file, and both documents have no bundle copy. No fact in the execution-environment brief changes, so no brief-update task is needed.
- File size: new cases go to three new test files, and both scripts stay below the guidance tier of the file-size policy.
- Test isolation: every seam is mocked, script files are called only with the token `no`, and no test starts a process or writes a file. The gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run, each re-run only after a fix; no Jest source is in scope.
- CI-only behavior: the new suites run with coverage on `windows-latest` in the shards of `poshqc / PowerShell QC`, so path assertions accept both separators and file names use exact case. A file without a shard weight uses the median weight.
- Evidence: an unknown-parameter error also throws before the change, so refusal tests assert the validation error id. Evidence names use the write time, and no artifact contains a host path or a real release.

## Write Set

- `scripts/dev-tools/Invoke-FullRelease.ps1` (modify)
- `scripts/dev-tools/Invoke-FullReleaseFlow.ps1` (modify)
- `.vscode/tasks.json` (modify)
- `README.md` (modify)
- `extensions/drm-harness/PUBLISHING.md` (modify)
- `tests/scripts/dev-tools/Invoke-FullRelease.BumpLevel.Tests.ps1` (create)
- `tests/scripts/dev-tools/Invoke-FullReleaseFlow.BumpLevel.Tests.ps1` (create)
- `tests/scripts/dev-tools/Invoke-FullReleaseFlow.Tests.ps1` (modify)
- `tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1` (create)

## Test Plan

- Unit: the FR, FLOW, and DOC suites and the existing release suites, all with mocked seams.
- Contract: the two pytest modules and the repository-gate suites named in P1-T8.
- Integration: none is added. Integration and golden lanes run in CI only.
- Manual: the two refused-level runs of P1-T7 with the token `no`.
- Coverage evidence: baseline `evidence/baseline/ci-baseline.<timestamp>.md`; post-change figures and comparison in `evidence/qa-gates/pester.<timestamp>.md`.

## Open Questions / Notes

- Before the first real use, the orchestrator confirms that the tags and npm versions for 3.0.0 and 3.1.0 do not exist. This does not block the item.
