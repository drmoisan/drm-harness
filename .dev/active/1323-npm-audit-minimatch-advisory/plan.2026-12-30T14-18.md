# 2026-12-30-npm-audit-minimatch-advisory (Plan)

- **Issue:** #1323
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2026-12-30T14-18
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** minor-audit

**Fail-closed evidence rule:** If any required baseline artifact, QA artifact, or coverage-comparison artifact is missing, the audit verdict must be BLOCKED or INCOMPLETE, never PASS.

**Evidence accounting rule:** Each evidence-producing task records its expected artifact path. Evidence-backed work is not marked complete without the artifact.

**Runtime tier rule:** Runtime tiers: jest=CURRENT jest-extension=CURRENT. The Jest tasks follow the CURRENT cadence of `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill.

**Definitions:** `FEATURE` is `.dev/active/1323-npm-audit-minimatch-advisory`. `SCRATCH` is `<session scratchpad>/issue-1323/`, and scratch file names start with `issue-1323-`. Tool routes, launchers, and the `cd`-free script form follow the `execution-environment` skill. A task that changes directory, or that runs `npx`, runs from a `sh` script under `SCRATCH` holding literal absolute paths of the worktree `/home/danmoisan/src/drm-harness-wt-minimatch`. Every npm call is `npx --yes npm@11 ...`; the host npm 9 is never used because it drops `license` fields from a lockfile.

**Scope (four files only):** `package.json` and `extensions/drm-harness/package.json` (the `overrides.minimatch` value only, `^11.0.3` to `^11.0.25`), and `package-lock.json` and `extensions/drm-harness/package-lock.json` (only `minimatch` entries; neither lockfile records an `overrides` mirror under `packages[""]`, so none is edited). No test file and no `config/npm-audit-exceptions.json` change. `packages/mcp-server` holds no minimatch entry and is gated as a no-regression check only. Advisory GHSA-p9q2-3w37-w9wr (moderate) covers minimatch `>= 11.0.0, < 11.0.25`; both lockfiles lock 11.0.10 today. Push, pull request, review, and merge are orchestrator-owned and are not tasks.

**Test selection finding:** a search of `tests/` and `extensions/drm-harness/test/` for `minimatch` returns no file, so no existing test asserts the changed value. `tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py` names the root `package.json` and asserts only its npm script tokens, which the change leaves unchanged (disposition: unaffected).

## Pre-Mortem

- Review checklists: the final self-review task walks the policy-audit, code-review, and feature-audit templates against the branch diff; the diff is limited to the four scoped files plus files under the feature folder.
- Coverage: no production source file changes. The Jest runs at P0-T2, P0-T3, P2-T5, and P2-T6 are compared by pass and fail counts and by repo-wide coverage figures, and P2-T7 records that no figure drops.
- Mirror parity: not applicable. No mirrored, bundled, or generated file and no fact stated by the execution-environment brief changes, so there is no brief-update task.
- File size: no code file changes; `package.json` and the lockfiles are data and do not grow beyond the two override values and the minimatch lockfile entries.
- Test isolation: the gates are one `jest` run and one `jest-extension` run at the baseline and at final QA through the launcher, each re-run only after a fix; no Pester, pytest, or temporary-file test is added or run as a gate.
- CI-only behavior: the failure is the CI job `NPM Audit Gate / npm audit (<manifest>)`. Each manifest is reproduced locally with npm 11 (`npm ci` then the gate script), matching the CI Node 26.13.0/npm 11.20.0 toolchain; a refresh that moves unrelated packages is narrowed at P1-T2 and P1-T3 before the diff check.
- Evidence: every artifact is `<FEATURE>/evidence/<kind>/<name>.<timestamp>.md` with `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`; scratch paths are recorded as the token `SCRATCH`; the fail-before proof is the non-zero gate exits of P0-T4 and P0-T5.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Capture the TypeScript static baseline with npm 11 `--prefix` runs of the package scripts `format:check`, `lint`, and `typecheck` of `package.json`, and `lint` and `typecheck` of `extensions/drm-harness/package.json` (the extension defines no `format:check`), after `npm ci --ignore-scripts --no-audit --no-fund` in each manifest directory; acceptance: `<FEATURE>/evidence/baseline/static-typescript.<timestamp>.md` records each step's command, exit code, and finding count
- [x] [P0-T2] Run the `Phase 0 baseline` of the root Jest gate once in coverage mode through the launcher `jest` suite (`sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest` from the worktree, with the coverage argument after the suite name); acceptance: `<FEATURE>/evidence/baseline/jest-baseline.<timestamp>.md` records pass and fail counts and the repo-wide coverage headline
- [x] [P0-T3] Run the `Phase 0 baseline` of the extension Jest gate once in coverage mode through the launcher `jest-extension` suite; acceptance: `<FEATURE>/evidence/baseline/jest-extension-baseline.<timestamp>.md` records pass and fail counts and the repo-wide coverage headline
- [x] [P0-T4] Fail-before proof for manifest `.`: from a `sh` script in `SCRATCH`, run `npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund` in the repository root, then `pwsh -NoProfile -File scripts/ci/Invoke-NpmAuditGate.ps1 -AuditLevel moderate -ExceptionsPath config/npm-audit-exceptions.json` with worktree-absolute paths; acceptance: `<FEATURE>/evidence/regression-testing/fail-before-root.<timestamp>.md` records a non-zero `EXIT_CODE` with `ExpectedExitCode` omitted, and the output names `minimatch` with GHSA-p9q2-3w37-w9wr
- [x] [P0-T5] Fail-before proof for manifest `extensions/drm-harness`, same method as P0-T4 with the manifest directory as the install location; acceptance: `<FEATURE>/evidence/regression-testing/fail-before-extension.<timestamp>.md` records a non-zero `EXIT_CODE` and the output names `minimatch` with GHSA-p9q2-3w37-w9wr

### Phase 1 — Override Raise and Lockfile Refresh

- [x] [P1-T1] Edit `package.json` and `extensions/drm-harness/package.json`: change only the `overrides` entry `minimatch` from `^11.0.3` to `^11.0.25`; acceptance: the value `"minimatch": "^11.0.25"` appears once in each file, no other line of either file changes (diff against the merge base of `origin/main` and `HEAD` shows one changed line per file), and `node` parses both files as JSON
- [x] [P1-T2] Refresh `minimatch` in `package-lock.json` by running `npx --yes npm@11 --prefix /home/danmoisan/src/drm-harness-wt-minimatch update minimatch --package-lock-only --ignore-scripts` from a `sh` script in `SCRATCH`; acceptance: the single `node_modules/minimatch` entry is at 11.0.25 or later, and the diff of the file against the merge base of `origin/main` and `HEAD` changes only minimatch-related lines (that entry's `version`, `resolved`, `integrity`, and any dependency fields npm requires for the new version), with no `license` field lost and no other package version changed. Narrowing when the refresh moves other packages: restore the file from the merge base with `git checkout <merge-base> -- package-lock.json`, then edit only the `node_modules/minimatch` entry to the values that `npx --yes npm@11 view minimatch@<version> dist.integrity dist.tarball dependencies --json` reports for the version the override resolves to, and record the deviation under `<FEATURE>/evidence/other/`; a dependency of the new minimatch that npm requires to change is recorded there as well
- [x] [P1-T3] Refresh `minimatch` in `extensions/drm-harness/package-lock.json` with the same command and narrowing rule, using `--prefix /home/danmoisan/src/drm-harness-wt-minimatch/extensions/drm-harness`; acceptance: same as P1-T2 for that file's single `node_modules/minimatch` entry
- [x] [P1-T4] [phase-gate] Run the phase gate (stages 1 to 6; unit stage over the union of the phase's task test selections, which is `tests/scripts/dev_tools/test_typescript_toolchain_instruction_contracts.py` for pytest and no selected tests for Pester and Jest, since no Jest file reads the changed paths) per `## Test Cadence (Mandatory)` in the `atomic-plan-contract` skill; acceptance: `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` records the union, the rule that produced it, and one clean pass

### Phase 2 — Final QA Loop

- [x] [P2-T1] Final-QC static artifact for TypeScript: the steps of P0-T1 in the same form; the type-check step is `typecheck`; restart from the first step if any step fails or changes a file; acceptance: `<FEATURE>/evidence/qa-gates/final-qc-static-typescript.<timestamp>.md` records each command, exit code 0, and finding count 0, compared with the P0-T1 baseline
- [x] [P2-T2] Verify manifest `.`: from a `sh` script in `SCRATCH`, run `npx --yes npm@11 ci --ignore-scripts --no-audit --no-fund` in the repository root, then the gate script as in P0-T4; acceptance: `<FEATURE>/evidence/qa-gates/gate-root.<timestamp>.md` records `EXIT_CODE: 0` for both commands
- [x] [P2-T3] Verify manifest `extensions/drm-harness` with the method of P2-T2; acceptance: `<FEATURE>/evidence/qa-gates/gate-extension.<timestamp>.md` records `EXIT_CODE: 0` for both commands
- [x] [P2-T4] Verify manifest `packages/mcp-server` with the method of P2-T2 (no file of it changes; no-regression check); acceptance: `<FEATURE>/evidence/qa-gates/gate-mcp-server.<timestamp>.md` records `EXIT_CODE: 0` for both commands
- [x] [P2-T5] Run the root Jest gate once in coverage mode through the launcher `jest` suite, to show the tooling that reaches minimatch still works; acceptance: `<FEATURE>/evidence/qa-gates/jest-final.<timestamp>.md` records zero failures, Pass type: full, Tier: CURRENT, Restart reason, Trigger files, Duration seconds, and the repo-wide coverage headline
- [x] [P2-T6] Run the extension Jest gate once in coverage mode through the launcher `jest-extension` suite; acceptance: `<FEATURE>/evidence/qa-gates/jest-extension-final.<timestamp>.md` records zero failures and the same fields as P2-T5
- [x] [P2-T7] Compare the P2-T5 and P2-T6 figures with the `Phase 0 baseline` artifacts of P0-T2 and P0-T3 (the greatest `jest-baseline.*.md` and `jest-extension-baseline.*.md`); acceptance: `<FEATURE>/evidence/qa-gates/coverage-delta.<timestamp>.md` records baseline and post-change figures with no new failing test and no repo-wide coverage drop
- [x] [P2-T8] Self-review: resolve the policy-audit, code-review, and feature-audit templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the branch diff from the merge base of `origin/main` and `HEAD`, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row per checklist item and the selector names (no returned path); a FAIL row is fixed and the QA loop re-run before the file is rewritten; acceptance: no FAIL row, and a scope check lists only the four scoped files plus files under `<FEATURE>` (diff names against the merge base paired with `git status --porcelain`), with `config/npm-audit-exceptions.json` absent from the list

**Re-run note (2026-12-30):** after an orchestrator review finding, brace-expansion was aligned to 5.1.6 in both lockfiles and P2-T1 through P2-T8 were re-run with new timestamped artifacts under evidence/qa-gates/ and evidence/other/; the earlier artifacts remain.
