# parallel-admission-script-loses-json-reader (Plan)

- **Issue:** #1354
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31T22-36
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** minor-audit
- **Requirements source:** `.dev/active/1354-parallel-admission-script-loses-json-reader/issue.md`, section `## Acceptance Criteria` (AC1 to AC7 in listed order)
- **Runtime tiers:** pester=CURRENT
- **FEATURE:** `.dev/active/1354-parallel-admission-script-loses-json-reader`
- **SCRATCH:** `<session scratchpad>/issue-1354/`

## Design

- **Defect.** `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` imports `ParallelAdmissionJson.psm1` and later `ParallelSchedulingInput.psm1`, which re-imports the JSON module with `-Force`. That reload removes `ConvertFrom-ParallelAdmissionJson` and `ConvertTo-ParallelAdmissionJson` from the global session state, so a `pwsh -File` start cannot read or write JSON.
- **Fix.** Move the `ParallelAdmissionJson.psm1` import after the `ParallelSchedulingInput.psm1` import, with a comment of two or three lines in the style of the existing comment about the gate and the scheduling module.
- **Why the existing tests passed.** `Invoke-PoshQCTest` starts Pester from inside the PoshQC module (the comment on the `InvokePester` seam in `scripts/powershell/PoshQC/PoshQC.Testing.psm1`), so a dot-source in a test imports into that module's session state. The nested reload does not remove the functions from a third module's session state.
- **Existing tests, disposition (all unchanged).** In `tests/scripts/claude-lib/parallel-admission/`, the `Invoke-ParallelAdmission.*.Tests.ps1` files and `ParallelSchedulingInput.Tests.ps1` assert subcommand and module behavior, not import order. `ParallelAdmission.Manifest.Tests.ps1` pins the bundle copy, which the fix updates. `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1` asserts help tokens that do not change.
- **Not changed.** `config/poshqc-shard-weights.json`, because an unlisted test file is assigned to a shard automatically.
- **Executor environment.** Pester runs append the worktree `.venv/bin` to `PATH`, because the host provides only `python3`. Tool routes follow the `execution-environment` skill.

## Write Set

- `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` (modify)
- `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1` (create)
- `.dev/active/1354-parallel-admission-script-loses-json-reader/issue.md` (modify)

## Pre-Mortem

- Review checklists: [P2-T4] walks the three review templates against the merge-base diff; the evidence for AC5, AC6, and AC7 is produced by named tasks ([P1-T2], [P1-T5], [P1-T6]).
- Coverage: the production change is an import reorder; [P2-T2] compares the script's per-file and the repository line coverage with the [P0-T3] baseline. Code run in the new runspace is not counted by Pester coverage, so the existing dot-sourcing tests remain the coverage source.
- Mirror parity: [P1-T3] changes the repository script and its bundle copy together; `ParallelAdmission.Manifest.Tests.ps1` and `test_push_down_claude_resource_contracts.py` check parity. The plan changes no fact stated by the execution-environment brief, so no brief task is needed.
- File size: the script is above the 700-line advisory tier and below the 800-line hard limit; the comment is limited to two or three lines. The new test file is below 500 lines.
- Test isolation: the new test uses an in-process runspace disposed in `finally`, in-memory JSON, and a fixed clock; no child process and no temporary file. The full gates are single `Invoke-PoshQCParallelTest` runs through the launcher, re-run only after a fix.
- CI-only behavior: the new suite runs in the Windows `poshqc` shard jobs; it builds paths with `Join-Path` and excludes native command names, so the result does not depend on `PATH`.
- Evidence: all artifacts are under `FEATURE/evidence/`, carry the four required fields, and record no absolute path or host name; the main checkout is written as the token `MAIN`.

## Tasks

### Phase 0 — Baseline Capture

- [x] [P0-T1] Record the PowerShell format baseline in `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/baseline/poshqc-format.<timestamp>.md`
  - Acceptance: the artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:` with the count of files the formatter changed, taken from `git status --porcelain` before and after the run.
- [x] [P0-T2] Record the PSScriptAnalyzer baseline in `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/baseline/poshqc-analyze.<timestamp>.md`
  - Acceptance: the artifact carries the four required fields and the finding count from a direct analyzer run with the repository settings; type checking is recorded as not applicable to PowerShell.
- [x] [P0-T3] Run the full Pester suite once with coverage through the launcher `pester` suite and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/baseline/pester-baseline.<timestamp>.md`
  - The CI baseline fell back (`evidence/baseline/ci-baseline.pester.*.md`: `local-fallback`, `CI_BASELINE_UNAVAILABLE`, `BASELINE_NO_GREEN_RUN`); the artifact records these codes.
  - Acceptance: the artifact carries the four required fields, pass and fail counts, repository line coverage, the line coverage of `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`, and `Duration seconds:`.

### Phase 1 — Regression Test and Fix

- [x] [P1-T1] [expect-fail] Create `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1` with two tests that run in a fresh runspace from `[powershell]::Create()`, disposed in `finally` (precedent: `tests/scripts/claude-hooks/hook-dependency-failure.SpecialCases.Tests.ps1`)
  - Test 1: dot-source the script, redefine `Read-ParallelAdmissionJsonText` (in-memory checkpoint of an open run) and `Get-ParallelAdmissionUtcNow` (fixed time), call `Invoke-ParallelAdmissionCli` for `guard-run` with `ManifestMode` `open`, and expect `ExitCode` 0 and `result` `open`.
  - Test 2: parse the script AST, collect the Verb-Noun command names it invokes (native commands such as `git` excluded), expect the list to be non-empty, and expect every name to resolve in the runspace after the dot-source; the failure message lists the unresolved names.
  - The file's `.DESCRIPTION` states the blind spot: why dot-sourcing in a Pester session does not reproduce a script start.
  - Acceptance: the file exists with both tests, uses no child process and no temporary file, and leaves no module or function in the caller's session state.
- [x] [P1-T2] [expect-fail] Run `tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1` on the unfixed script through the launcher `pester` suite with `-TestPath` and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/regression-testing/fail-before.<timestamp>.md`
  - The artifact also records why the existing tests passed, backed by a two-way measurement from a helper under `SCRATCH`. After a dot-source hosted in a module, `ConvertFrom-ParallelAdmissionJson` resolves; after the same dot-source in the global session state, it does not.
  - Acceptance: `ExpectedExitCode` matches the non-zero `EXIT_CODE`, both tests fail because of the missing JSON functions, and both measurement results are recorded.
- [x] [P1-T3] Move the `ParallelAdmissionJson.psm1` import after the `ParallelSchedulingInput.psm1` import, with the reason comment, in `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` and copy the file to `extensions/drm-harness/resources/claude-customizations/.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1`
  - Record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/other/bundle-and-counterparts.<timestamp>.md`.
  - Acceptance: both files have equal hashes, neither exceeds 800 lines, and the record states that no generated source and no Codex or `.agents` counterpart of the script exists (`.codex/lib` and `.agents/lib` are absent).
- [x] [P1-T4] Run the non-integration test files of `tests/scripts/claude-lib/parallel-admission/` through the launcher `pester` suite with `-TestPath` and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/regression-testing/pass-after.<timestamp>.md`
  - `Invoke-ParallelAdmission.Integration.Tests.ps1` is excluded as an integration lane; the non-blocking deviation is recorded under `FEATURE/evidence/other/`.
  - Acceptance: exit code 0, zero failing tests, and both tests of the new file pass.
- [x] [P1-T5] Check the other importers and entry scripts under `.claude/lib/` and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/other/entry-script-check.<timestamp>.md`
  - Search for importers of `ParallelAdmissionJson.psm1` and `ParallelSchedulingInput.psm1`. Dot-source each other entry script that has an `InvocationName` guard, plus `Invoke-AgentMemoryCommitCheck.ps1`, in a fresh runspace from a helper under `SCRATCH`, and resolve its named commands.
  - Record the limits: `Invoke-RegenerationPath.ps1` imports its modules only in its main body; `Invoke-AgentMemoryCommitCheck.ps1` and `Invoke-CiGateParser.ps1` cannot be dot-sourced without mandatory arguments; `.claude/lib/epic-wave/Invoke-EpicWave.ps1` and `Invoke-EpicCrossReadiness.ps1` have no guard and end in `exit`, so the importer search alone covers them.
  - Acceptance: the record gives a result or a stated limit for every checked script, and states whether any other script imports either module or loses a command. A loss or an additional importer is reported to the caller as a blocker.
- [x] [P1-T6] Start `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` three times with `pwsh -File` and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/other/manual-runs.<timestamp>.md`
  - Acceptance corrected after the first run: requiring exit 0 from Run 2 was stricter than AC7, and the 1291 branch's preparation receipt records the stage `preparation`, which the script does not accept (a data fault of that branch, outside this issue).
  - Run 1: `guard-run -ManifestMode open` with `-CheckpointPath` naming `artifacts/orchestration/parallel-orchestrator-state.json` of the main checkout (`MAIN`), read only.
  - Run 2: `assess -Branch origin/bug/owner-directive-ledger-no-recovery-for-malformed-line-1291 -FeatureFolder .dev/active/1291-owner-directive-ledger-no-recovery-for-malformed-line`.
  - Run 3: `assess -Branch origin/bug/preimplementation-gate-fires-on-other-repositories-1292 -FeatureFolder .dev/active/1292-preimplementation-gate-fires-on-other-repositories`.
  - Record each run in its own command block, with absolute paths replaced by `MAIN`; the true result of Run 2, including exit 1 and its cause, stays on record.
  - Acceptance: Run 1 exits 0 with `result` `open`; no run prints `is not recognized`; Run 2 may end in the receipt-stage data rejection; Run 3 exits 0 with one JSON object, and any staleness verdict is acceptable; the checkpoint hash is unchanged. The task does not change the receipt or the script's accepted stages. The `git fetch` that `assess` performs updates remote-tracking refs only.
- [x] [P1-T7] [phase-gate] Run the Phase 1 gate inline (stages 1 to 6, not concurrently) and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Unit union: the non-integration files of `tests/scripts/claude-lib/parallel-admission/`, `tests/scripts/claude-runtime/parallel-scheduling-rule-wording.Tests.ps1`, and `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` (reads the bundle).
  - Acceptance: one clean pass with zero analyzer findings introduced and zero failing tests; the artifact records the union and the rule that produced it.

### Phase 2 — Final QA Loop

- [x] [P2-T1] Run format and analyzer over the repository and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/final-static.<timestamp>.md`
  - Acceptance: the artifact records each step's command, exit code, and finding count; `git status --porcelain` is identical before and after formatting; no finding beyond the [P0-T2] baseline. A failure or rewrite restarts Phase 2 from this task.
- [x] [P2-T2] Run the full Pester suite once with coverage through the launcher `pester` suite and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/final-pester.<timestamp>.md`
  - Acceptance: zero failing tests; repository line coverage and the line coverage of `.claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1` meet the 85 percent threshold and do not drop below the [P0-T3] values; the artifact records baseline, post-change, and changed-code coverage, `Pass type:`, `Tier:` CURRENT, `Restart reason:`, `Trigger files:`, and `Duration seconds:`.
- [x] [P2-T3] Check off AC1 to AC7 in `.dev/active/1354-parallel-admission-script-loses-json-reader/issue.md`
  - Acceptance: each checked item is supported by the evidence of its task (AC1 and AC2: [P1-T3]; AC3: [P1-T2], [P1-T4]; AC4: [P1-T1], [P1-T4]; AC5: [P1-T1], [P1-T2]; AC6: [P1-T5]; AC7: [P1-T6]); an unsupported item stays unchecked and is reported.
- [x] [P2-T4] Write the self-review to `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the diff from the merge base of `origin/main` and `HEAD`, including untracked files.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item, the selector names recorded, and no FAIL row; a FAIL is fixed, Phase 2 is re-run, and the self-review is rewritten.
