# parallel-admission-script-loses-json-reader (Remediation Plan, Cycle 1)

- **Issue:** #1354
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T04-55
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** minor-audit
- **Requirements source:** `.dev/active/1354-parallel-admission-script-loses-json-reader/remediation-inputs.2027-01-01T04-55.md`, finding CI-1
- **Runtime tiers:** pester=CURRENT
- **FEATURE:** `.dev/active/1354-parallel-admission-script-loses-json-reader`
- **SCRATCH:** `<session scratchpad>/issue-1354/`
- **TARGET:** `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1`

## Design

- **Defect.** In the `RE-SAMPLE prints a sample for seed <Seed> and reads no label file` cases, `Should -Invoke` uses the filter `{ $Path }`. The recorded call binds only `-Root`, so `$Path` resolves from an outer scope. `tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1` sets `$script:Path`, and the cases fail when both files run in one shard process in that order.
- **Assertion fix.** Replace that assertion with two: `Read-ReviewFindingSource` invoked exactly once with no filter, and exactly once with the filter `$Root -ceq 'given'`. Together they state that the only read is the root read, so no label file is read.
- **Other filters in TARGET.** The mock filters `{ $Root }` (in `BeforeEach` and in `RE-EMPTY prints a report with zero counts when no file matches`) and `{ $Path }` (in `BeforeEach`) name a variable that is unbound for the other parameter set, so they have the same textual dependence. Replace them with `$PesterBoundParameters.ContainsKey('Root')` and `$PesterBoundParameters.ContainsKey('Path')`, which test the bound parameters of the call.
- **Filters left unchanged.** The filters that compare `$Root`, `$Path`, or `$WorkspaceRoot` with a specific expected value (`'given'`, `$expectedRoot`, `$repositoryRoot`, `'exclude.txt'`, `'labels.tsv'`, `'missing'`, `'unreadable'`, `'bad.tsv'`) do not pass on an arbitrary leaked value.
- **Not changed.** Production code, `config/poshqc-shard-weights.json`, and `hook-command-invocation.Issue824.Tests.ps1`.
- **Baseline.** The orchestration `Phase 0 baseline` is `FEATURE/evidence/baseline/pester-baseline.*.md`; the comparison point for this cycle is `FEATURE/evidence/qa-gates/final-pester.2027-01-01T04-22.md` (35876 passed, 0 failed, repository line coverage 97.15%). Phase 0 captures static baselines only.
- **Executor environment.** Every Pester run appends the worktree `.venv/bin` to `PATH`. Tool routes follow the `execution-environment` skill.
- **Reproduction selection (SELECTION).** `tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsInventory.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsInventorySnapshot.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1`, and TARGET, in that order, run through the launcher `pester` suite with `-TestPath`. The run takes more than 175 seconds, so the executor gives it a time limit that lets the runner finish and merge its results.

## Write Set

- `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1` (modify)

## Pre-Mortem

- Review checklists: [P2-T3] walks the three review templates against the merge-base diff; fail-before and pass-after evidence come from [P1-T1] and [P1-T3].
- Coverage: no production line changes; [P2-T2] compares repository line coverage with the recorded final result.
- Mirror parity: not applicable, because TARGET has no bundle or generated counterpart and no fact stated by the execution-environment brief changes.
- File size: TARGET stays below the 500-line guidance tier.
- Test isolation: the change removes a dependence on outer-scope variables and adds no state; the gates are single `Invoke-PoshQCParallelTest` runs through the launcher, re-run only after a fix.
- CI-only behavior: the failure depends on shard allocation, so [P1-T1] and [P1-T3] confirm from the shard manifests that the two files share a shard; the orchestrator confirms the pull request checks after the push.
- Evidence: all artifacts are under `FEATURE/evidence/`, carry the required fields, and record no absolute path or host name.

## Tasks

### Phase 0 — Static Baseline

- [x] [P0-T1] Run the PoshQC formatter on TARGET and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/remediation-baseline/poshqc-format.<timestamp>.md`
  - Acceptance: the artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, `Output Summary:`, and the TARGET content hash before and after the run with the resulting changed-file count.
- [x] [P0-T2] Run PSScriptAnalyzer with the repository settings on TARGET and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/remediation-baseline/poshqc-analyze.<timestamp>.md`
  - Acceptance: the artifact carries the four required fields and the finding count; type checking is recorded as not applicable to PowerShell; the summary names the two baseline artifacts listed under `## Design`.

### Phase 1 — Reproduction and Correction

- [x] [P1-T1] [expect-fail] Run SELECTION on the unchanged TARGET and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/regression-testing/fail-before.<timestamp>.md`
  - Read `shard-files.json` under `artifacts/pester/parallel/` and record the shard that holds both the Issue824 file and TARGET.
  - Acceptance: `ExpectedExitCode` equals the non-zero `EXIT_CODE`; the only failures are the two `RE-SAMPLE prints a sample for seed <Seed> and reads no label file` cases (seeds 0 and 5); the artifact shows both files in one shard. A run that ends before the runner reports its exit code, or that places the files in different shards, is not evidence and is reported to the caller.
- [x] [P1-T2] In `tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1`, apply the assertion fix and the three mock filter replacements stated under `## Design`
  - Run the task check (format, analyzer, and TARGET through the launcher `pester` suite with `-TestPath`) and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/other/task-check.P1-T2.<timestamp>.md`.
  - Acceptance: every test in TARGET passes with the same test count as before the change (19); TARGET contains no `-ParameterFilter { $Path }` and no `-ParameterFilter { $Root }`; the `RE-SAMPLE` test holds the unfiltered exactly-once assertion and the `$Root -ceq 'given'` exactly-once assertion; no other assertion is removed or changed.
- [x] [P1-T3] Run SELECTION on the corrected TARGET and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/regression-testing/pass-after.<timestamp>.md`
  - Acceptance: `EXIT_CODE: 0`, zero failing tests, and the shard manifests show the Issue824 file and TARGET in one shard.
- [x] [P1-T4] [phase-gate] Run the remediation gate inline (stages 1 to 6: format and analyzer across the repository, unit stage over TARGET, the union of the task selections) and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/phase-gate.P1.<timestamp>.md`
  - Acceptance: one clean pass; the formatter leaves `git status --porcelain` and the TARGET hash unchanged; no analyzer finding in TARGET beyond [P0-T2]; zero failing tests; type, architecture, and contract stages are recorded with their result or the reason they do not apply; `git status --porcelain --untracked-files=all` lists TARGET as modified and no other path outside `FEATURE/` and `.claude/agent-memory/`.

### Phase 2 — Final QA Loop

- [x] [P2-T1] Run format and analyzer on TARGET and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/final-static.<timestamp>.md`
  - Acceptance: the artifact records each step's command, exit code, and finding count; the TARGET hash is identical before and after formatting; no finding beyond [P0-T2]. A failure or rewrite restarts Phase 2 from this task.
- [x] [P2-T2] Run the full Pester suite once with coverage through the launcher `pester` suite and record `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/final-pester.<timestamp>.md`
  - Acceptance: exit code 0, 0 failed, 35876 passed, and repository line coverage not below 97.15%, each compared with `final-pester.2027-01-01T04-22.md`; a different passed count is reported with its cause and does not pass this task unexplained. The artifact records `Pass type:`, `Tier:` CURRENT, `Restart reason:`, `Trigger files:`, and `Duration seconds:`.
- [x] [P2-T3] Write the self-review to `.dev/active/1354-parallel-admission-script-loses-json-reader/evidence/qa-gates/self-review.<timestamp>.md`
  - Resolve the templates only through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the diff from the merge base of `origin/main` and `HEAD`, including uncommitted and untracked files.
  - Acceptance: one PASS, FAIL, or N/A row per checklist item plus the superseded-statements and multi-runtime edge-value rows, the selector names recorded, and no FAIL row; a FAIL is fixed, Phase 2 is re-run, and the self-review is rewritten.

## Requirement Test Inventory

- R-001 | Fail-before run with both files in one shard | P1-T1 | TEST: RE-SAMPLE prints a sample for seed <Seed> and reads no label file
- R-002 | The assertion is independent of outer-scope variables | P1-T2, P1-T3 | TEST: RE-SAMPLE prints a sample for seed <Seed> and reads no label file
- R-003 | The meaning "reads no label file" is not weakened | P1-T2 | TEST: RE-SAMPLE prints a sample for seed <Seed> and reads no label file
- R-004 | The other Path and Root filters in the file are checked and corrected where dependent | P1-T2 | TEST: RE-EMPTY prints a report with zero counts when no file matches
- R-005 | No change to production code, shard weights, or the Issue824 test file | P1-T4 | NO-TEST: a diff-scope property of this cycle, observed by the porcelain status check in the gate; the merge-base diff also holds the cycle-0 production change and cannot observe it
- R-006 | The full Pester suite keeps the recorded result | P2-T2 | NO-TEST: a suite-level outcome, observed by the final gate run
