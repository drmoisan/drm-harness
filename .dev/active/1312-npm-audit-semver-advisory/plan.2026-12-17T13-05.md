# 2026-12-17-npm-audit-semver-advisory (Plan)

- **Issue:** #1312
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-17T13-05
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** minor-audit

**Fail-closed evidence rule:** If any required baseline artifact, QA artifact, or coverage-comparison artifact is missing, the audit verdict must be BLOCKED or INCOMPLETE, never PASS.

**Evidence accounting rule:** Each evidence-producing task records its expected artifact path. Evidence-backed work is not marked complete without the artifact.

**Runtime tier rule:** Runtime tiers: pester=CURRENT. The Pester tasks follow the CURRENT cadence of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill.

**Definitions:** `FEATURE` is `.dev/active/1312-npm-audit-semver-advisory`. `SCRATCH` is `<session scratchpad>/issue-1312/`, and scratch file names start with `issue-1312-`. Tool routes, launchers, and the `cd`-free script form follow the `execution-environment` skill. A task that changes directory runs from a `sh` script under `SCRATCH`.

**Scope (four files only):** `package-lock.json`, `extensions/drm-harness/package-lock.json`, `config/npm-audit-exceptions.json`, `tests/scripts/ci/NpmAuditGate.Tests.ps1` (the `NAG-EXC-COMMITTED-FILE` test only). No production source file, no `package.json`, no override. Push, pull request, review, and merge are orchestrator-owned and are not tasks.

**Host deviation (recorded in each full-run artifact):** the host has `python3` and no `python` command, so `enforce-parallel-drift-gate-helpers.Tests.ps1` fails in a full Pester run unless a process-local `python` shim is on PATH. Each full Pester run uses a `SCRATCH` directory holding a `python` link to `python3`, prepended to PATH for that process only.

## Pre-Mortem

- Review checklists: the final self-review task walks the policy-audit, code-review, and feature-audit templates against the branch diff; the diff is limited to the four scoped files plus evidence.
- Coverage: no production file changes. The full Pester run at P0-T2 and at P2-T5 are compared per file and repo-wide, and the only changed test file is an assertion edit with no new branch.
- Mirror parity: not applicable. No mirrored, bundled, or generated file and no fact stated by the execution-environment brief changes, so there is no brief-update task.
- File size: the changed test file stays well below 500 lines; lockfiles and JSON are data, not code.
- Test isolation: the gates are one `Invoke-PoshQCParallelTest` run at the baseline and one at final QA through the launcher `pester` suite, each re-run only after a fix; no pytest or Jest suite is in scope. The edited test reads only the committed exception file it already read, and creates no temporary file.
- CI-only behavior: the gate failure is CI-visible. Per-manifest `npm ci` plus the gate script runs locally with npm 11, matching the CI Node 26.13.0/npm 11.20.0 toolchain; the host npm 9 is not used because it drops `license` fields.
- Evidence: every artifact is `<FEATURE>/evidence/<kind>/<name>.<timestamp>.md` with `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`; scratch paths are recorded as the token `SCRATCH`; the fail-before proof is the non-zero gate exits of P0-T3 and P0-T4.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture the PowerShell static baseline (format check without rewriting, and `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`) for `tests/scripts/ci/NpmAuditGate.Tests.ps1`; acceptance: `<FEATURE>/evidence/baseline/static-powershell.<timestamp>.md` records each step's command, exit code, and finding count
- [x] [P0-T2] Run the `Phase 0 baseline` of the Pester gate once, with the process-local `python` shim, through the launcher `pester` suite (one `Invoke-PoshQCParallelTest` run); acceptance: `<FEATURE>/evidence/baseline/pester-baseline.<timestamp>.md` records pass and fail counts, repo-wide line coverage read from `artifacts/pester/powershell-coverage.xml`, the coverage figure of `scripts/ci/NpmAuditGate.psm1` and `scripts/ci/Invoke-NpmAuditGate.ps1`, and the shim host deviation
- [x] [P0-T3] Fail-before proof for manifest `.`: from a `sh` script in `SCRATCH`, run `npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund` in the repository root, then `pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json` using the worktree-absolute paths; acceptance: `<FEATURE>/evidence/regression-testing/fail-before-root.<timestamp>.md` records a non-zero `EXIT_CODE` with `ExpectedExitCode` omitted, and the output names `semver` with GHSA-rfgr-cjwv-66j6
- [x] [P0-T4] Fail-before proof for manifest `extensions/drm-harness`, same method as P0-T3 with the manifest directory as the install location; acceptance: `<FEATURE>/evidence/regression-testing/fail-before-extension.<timestamp>.md` records a non-zero `EXIT_CODE` and the output names `semver` with GHSA-rfgr-cjwv-66j6

### Phase 1 — Lockfile Refresh, Exception Removal, and Test Update

- [x] [P1-T1] Refresh `semver` in `package-lock.json` by running `npx --yes npm@11 --prefix <worktree root> update semver --package-lock-only --ignore-scripts` from a `sh` script in `SCRATCH` holding the literal absolute paths (never the host npm 9); acceptance: every `semver` entry of `package-lock.json` resolves to 6.3.2 or later in major 6, or 7.8.6 or later in major 7 (3 entries), and the diff of the file against the merge base of `origin/main` and `HEAD` changes only those `semver` entries (no `license` field lost, no other package entry changed)
- [x] [P1-T2] Refresh `semver` in `extensions/drm-harness/package-lock.json` with the same command and `--prefix <worktree root>/extensions/drm-harness`; acceptance: all 6 `semver` entries (one is already 7.8.6) are at 6.3.2 or later in major 6, or 7.8.6 or later in major 7, and the diff of the file against the merge base of `origin/main` and `HEAD` changes only those entries
- [x] [P1-T3] Replace the content of `config/npm-audit-exceptions.json` with `{ "version": 1, "exceptions": [] }`, two-space indented, as four lines (`{`, two-space-indented `"version": 1,`, two-space-indented `"exceptions": []`, and `}`) with a trailing newline; reason: GHSA-fc5q-39xc-vjpf (picomatch) was withdrawn on 2026-11-18, and an expired entry fails the gate even when unused; acceptance: `ConvertFrom-NpmAuditException` reports Valid true with zero entries for the file (proven by P1-T4)
- [x] [P1-T4] Edit only the test `NAG-EXC-COMMITTED-FILE` in `tests/scripts/ci/NpmAuditGate.Tests.ps1`: retitle it so it ends "with no excepted advisory" (full title `NAG-EXC-COMMITTED-FILE accepts the committed config/npm-audit-exceptions.json with no excepted advisory`), keep the `Valid` `Should -BeTrue -Because $result.ErrorDetail` assertion, assert `@($result.Entries).Count | Should -Be 0`, and remove the four assertions on `Entries[0]` (Id, Package, Expires, ApprovedAt ordering); sibling tests that name GHSA-fc5q-39xc-vjpf use in-memory strings and are unchanged, as are `tests/scripts/ci/Invoke-NpmAuditGate.Tests.ps1` (in-memory strings and the path literal only) and `tests/scripts/workflows/NpmAuditGateWorkflow.Tests.ps1` (asserts only the workflow argument path); task check runs these three files through the launcher `pester` suite with `-TestPath`, expecting zero failures and the retitled test passing; evidence `<FEATURE>/evidence/other/task-check.P1-T4.<timestamp>.md`
- [ ] [P1-T5] [phase-gate] Run the phase gate (stages 1 to 6; unit stage over the union of the phase's task test selections, which is the three Pester files named in P1-T4) per `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill; acceptance: `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` records the union, the rule that produced it, and one clean pass

### Phase 2 — Final QA Loop

- [ ] [P2-T1] Final-QC static artifact for PowerShell: format check without rewriting, `Invoke-ScriptAnalyzer` with `scripts/powershell/PoshQC/settings/pssa.settings.psd1`, and the file-size repo gate; type check is not applicable to PowerShell; restart from the first step if any step fails or changes a file; acceptance: `<FEATURE>/evidence/qa-gates/final-qc-static-powershell.<timestamp>.md` records each command, exit code 0, and finding count 0, compared with the P0-T1 baseline
- [ ] [P2-T2] Verify manifest `.`: from a `sh` script in `SCRATCH`, run `npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund` in the repository root, then the gate script as in P0-T3; acceptance: `<FEATURE>/evidence/qa-gates/gate-root.<timestamp>.md` records `EXIT_CODE: 0` for both commands
- [ ] [P2-T3] Verify manifest `extensions/drm-harness` with the method of P2-T2; acceptance: `<FEATURE>/evidence/qa-gates/gate-extension.<timestamp>.md` records `EXIT_CODE: 0` for both commands
- [ ] [P2-T4] Verify manifest `packages/mcp-server` with the method of P2-T2 (its lockfile is unchanged); acceptance: `<FEATURE>/evidence/qa-gates/gate-mcp-server.<timestamp>.md` records `EXIT_CODE: 0` for both commands
- [ ] [P2-T5] Run the full Pester gate once, in coverage mode, with the process-local `python` shim, through the launcher `pester` suite; acceptance: `<FEATURE>/evidence/qa-gates/pester-final.<timestamp>.md` records zero failures, Pass type: full, Tier: CURRENT, Restart reason, Trigger files, Duration seconds, repo-wide line coverage, the per-file coverage of `scripts/ci/NpmAuditGate.psm1` and `scripts/ci/Invoke-NpmAuditGate.ps1`, and the shim host deviation
- [ ] [P2-T6] Compare the P2-T5 figures with the `Phase 0 baseline` artifact of P0-T2 (the greatest `pester-baseline.*.md`); acceptance: `<FEATURE>/evidence/qa-gates/coverage-delta.<timestamp>.md` records baseline, post-change, and per-file figures, with no new failing test, no per-file or repo-wide coverage drop, and the 85% line threshold met
- [ ] [P2-T7] Self-review: resolve the policy-audit, code-review, and feature-audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the merge base of `origin/main` and `HEAD`, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per checklist item and the selector names (no returned path); a FAIL row is fixed and the QA loop re-run before the file is rewritten; acceptance: no FAIL row, and a scope check lists only the four scoped files plus files under `<FEATURE>`
