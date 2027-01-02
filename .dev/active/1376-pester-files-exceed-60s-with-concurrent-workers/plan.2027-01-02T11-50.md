# pester-files-exceed-60s-with-concurrent-workers (Plan)

- **Issue:** #1376
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02T11-50
- **Status:** Ready for preflight
- **Work Mode:** full-bug
- **Runtime tiers:** pester=CURRENT

**Goal:** divide 16 Pester files so that no file exceeds 60 s on the Windows CI runner, with the same cases, generated rows, and assertions. Inputs: `spec.md` (AC-1 to AC-10) and the accepted design in `research/2027-01-02T17-10-pester-file-division-research.md` ("the research" below).

## Terms and Execution Rules

- `<FEATURE>` is `.dev/active/1376-pester-files-exceed-60s-with-concurrent-workers`. `SCRATCH` resolves to `<session scratchpad>/issue-1376/`. Evidence records the token `SCRATCH`, not a host path.
- "Merge base" is the merge base of `origin/main` and `HEAD`, resolved when a command runs. The base can be a later `main`; no condition depends on a commit identifier or a product version.
- Test command: `nice sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <files>`; without `-TestPath` it runs the full suite. Exit 75 is a queue timeout: run it again and record it as such.
- The machine is shared: run one test command at a time. Every multi-step or redirecting shell sequence, and every `pwsh` call, runs from a script file below `SCRATCH`, as the `execution-environment` skill states.
- Each test run replaces `artifacts/pester/pester-junit.xml`. Copy the report to `SCRATCH` before the next run when a later step reads it.
- Evidence files have `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`. Each code task that divides files adds `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` to its stated selection. Each code task records its test selection in `<FEATURE>/evidence/other/task-check.P<N>-T<M>.<timestamp>.md`. Evidence and the check-off in `spec.md` are below the feature folder, which the contract exempts from the Write Set.
- Out of scope: the two smaller defects at the end of `issue.md` (`compare -Format evidence` and the `PowerShell CI` bullet), production files, time limits, `config/test-cadence.json`, lane suffixes, coverage settings, and workflow files.

**Rules for every division**

- The source keeps its file name and the text order of its remaining cases. A new file keeps the `Describe` and `Context` names and the case names of the source, except for the divided cases listed in [P3-T3].
- Shared functions, tables, and fixture texts move to the named helper without a change of behavior. The helper is dot-sourced in `BeforeAll`, and also in `BeforeDiscovery` where rows are needed. Hook dot-sources, baseline mock statements, and hook literals stay in each suite. Each new file repeats the module imports and the `AfterAll` cleanup that it needs.
- Generated rows are selected by a rule, never by a list of ids. No file reads a module, variable, or observation of another test file. Tests create no temporary files.
- Each new file and helper has a header comment that states its purpose and its source file. Each file stays at 500 lines or less where possible and never above 800.

## Phases

### Phase 0 — Base and Baselines

- [x] [P0-T1] Record the base and the static baselines in `<FEATURE>/evidence/baseline/static-baseline.<timestamp>.md`. Acceptance: the file records the merge base and states that `tests/` and `config/` have no difference from it (`git diff --name-only` against the merge base, paired with `git status --porcelain`); it records the results of the PoshQC format check, the PoshQC analyzer, `Invoke-PoshQCLeakScan`, and the logical line counts of the 16 sources. Any existing finding is listed by file and rule.
- [x] [P0-T2] Record the `Phase 0 baseline` of the Pester suite with `Invoke-TestCadence.ps1 baseline -Suite pester -Format evidence` in `<FEATURE>/evidence/baseline/ci-baseline.pester.<timestamp>.md`. Acceptance: the file names the merge-base CI run, its test counts, and its line coverage. Only when the command returns `local-fallback`, run the full suite once locally with coverage and record the reason code in the same file.
- [ ] [P0-T3] Record the "before" case inventory of the 16 source files before any edit in `<FEATURE>/evidence/regression-testing/case-inventory-before.<timestamp>.md`. Run the test command once with the 16 files, then extract one record for each JUnit `testcase`: the repository-relative file (from the enclosing `testsuite`), the full expanded case name, and the result. Acceptance: all 16 files occur, every result is `passed`, the record count equals the `tests` total of the report, repeated names are kept, and the file holds the full record list and the count for each file.

### Phase 1 — UX Boundary, Docs, and Blast-Radius Files

- [ ] [P1-T1] Divide `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` into the source and seven new files, and `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` into the source and four new files (research 3.1 to 3.3).
  - Context:
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `has no differing row among the plain rows`
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` | `has no differing row in the generated probe table`
    - Edit: `tests/scripts/claude-hooks/ux-write-boundary-command.LoopPartition.Helpers.ps1` | `the part table, the part selector, and the row evaluation functions`
    - Match: `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Cases.ps1` | `Get-UxBoundaryProbeFormRow`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` | `completeness case of the form parts`
    - Test: `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` | `completeness case of the probe parts`
  - New PlainForms files: `ClaudePlain` (`.claude` plain, paths governed and other), `ClaudeExcludedGoverned`, `ClaudeExcludedOther`, `ClaudeExcludedStore` (`.claude` excluded, one path each), `CodexGoverned`, `CodexOther`, `CodexStore` (`.codex` excluded and plain, one path each). The source keeps `.claude` plain/store and all other cases.
  - New ProbeTable files: `ClaudeGoverned`, `ClaudeOther`, `CodexGoverned`, `CodexOther`. The source keeps no generated loop and all other cases. `ux-write-boundary-command.ProbeTable.Cases.ps1` is not changed.
  - The helper `ux-write-boundary-command.LoopPartition.Helpers.ps1` holds one part table (`File`, `Table`, `Copy`, `Set`, `Path`, `Count`), a selector (the `Set` matches and the `Id` ends with `.<Path>`), and the two row evaluation functions of the sources. A file selects its parts by its own file name; a name that the table lacks throws.
  - Acceptance: each loop case asserts the total of the full table (2448 probe, 2592 plain, 2721 excluded), the uniqueness of all ids, the count of its part (1224, 864, 907), and an empty list of differing ids. The completeness case of each source asserts, for each copy, that the joined ids of all parts, sorted, equal the sorted generated ids without a duplicate, that every `File` exists, and that the text of each file loads its parts through the helper.
  - Selection: both sources, the 11 new files, and both `enforce-ux-write-boundary.Targets.Tests.ps1` suites, which load the unchanged cases file, and `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`.
- [ ] [P1-T2] Divide `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1`, `tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1`, and `tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1` (research 3.4, 3.12, 3.16).
  - Context:
    - Edit: `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` | `update-ledger set-disposition and remove-entry`
    - Edit: `tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1` | `Invoke-DocsValidation matrix and docs-complete layers`
    - Edit: `tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1` | `bounds`
    - Test: `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.WriteCommit.Tests.ps1` | `writes only through Invoke-DocsArtifactWrite with Write`
    - Test: `tests/scripts/claude-lib/docs/DocsValidation.MatrixAndComplete.Tests.ps1` | `matrix mode reports DOCS_STALE_PAGE as a warning`
    - Test: `tests/scripts/claude-lib/docs/DocsScannerContract.OversizeInput.Tests.ps1` | `bounds`
  - UpdateLedger: the source keeps the first five cases of its first `Describe`. `RemoveEntry` gets the other six, from `exits 0 when only pre-existing errors for other elements exist and carries no error finding`. `PinsAndDimensions` gets the first five cases of the second `Describe`. `WriteCommit` gets its last five, from `writes only through Invoke-DocsArtifactWrite with Write`. Each file repeats the `BeforeAll` of its `Describe`. Helper: `DocsLedgerCommands.UpdateLedger.Helpers.ps1`.
  - DocsValidation: `MatrixAndComplete` gets the complete second `Describe`. Helper: `DocsValidation.Helpers.ps1`.
  - DocsScannerContract: `OversizeInput` gets the oversize case for the three `typescript-*` rows and the `extension-import` oversize case; the source keeps the three `dotnet-*` rows and all other cases. Helper: `DocsScannerContract.Helpers.ps1`.
  - Acceptance: the 3 sources and 5 new files pass, and the number of passed cases equals the number of these 3 sources in the "before" inventory. Selection: these 8 files.
- [ ] [P1-T3] Divide `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` and `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` (research 3.5 and 3.6).
  - Context:
    - Edit: `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` | `reports PYTHON_TOKEN_LIMIT above 262,144 tokens and accepts exactly 262,144 (built in test code, below 1,048,576 bytes)`
    - Edit: `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` | `Inventory snapshot properties over both corpora`
    - Edit: `tests/scripts/claude-lib/docs/DocsInventoryProperties.Helpers.ps1` | `the build, clock, and permuted context functions of the source`
    - Test: `tests/scripts/claude-lib/docs/DocsPythonTokens.LimitExceeded.Tests.ps1` | `reports PYTHON_TOKEN_LIMIT above 262,144 tokens (built in test code, below 1,048,576 bytes)`
    - Test: `tests/scripts/claude-lib/docs/DocsInventoryProperties.PermutationSecond.Tests.ps1` | `iteration 1 equals the baseline build`
  - `DocsPythonTokens.LimitAccepted` holds `accepts exactly 262,144 tokens (built in test code, below 1,048,576 bytes)`: 0 diagnostics and 262144 `NAME` tokens, counted with a `foreach` statement. `DocsPythonTokens.LimitExceeded` asserts a text length below 1048576, exactly one diagnostic, and its `Code`, `Severity`, and `Blocking` values as now. The source description names both files. No helper is needed.
  - DocsInventoryProperties: `RepeatedBuild` asserts that a second build equals the baseline build and that the element count is above 100. `PermutationFirst` asserts the same equality for permuted iteration 0. `PermutationSecond` asserts it for iteration 1. `InputVariants` gets the marker, byte-bound, and unclassifiable-input cases and makes no baseline build. The source keeps the id, digest, culture, and census cases.
  - Both permutation files use seed 102260. `PermutationSecond` first creates the context of iteration 0, calls its `ListFile` with `src` and then `config`, asserts that the pair of discarded listings is not in the order of the in-memory context, and then creates the context of iteration 1 with the same generator.
  - The census comment of the source names `DocsPythonTokens.LimitExceeded.Tests.ps1` for `PYTHON_TOKEN_LIMIT`.
  - Acceptance: the 2 sources and 6 new files pass, and every assertion of the two divided cases occurs in one of their new cases. Selection: these 8 files.
- [ ] [P1-T4] Divide `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` and `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1` (research 3.11 and 3.17).
  - Context:
    - Edit: `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` | `Blast-radius historical runs`
    - Edit: `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1` | `Invoke-SafetySchedule`
    - Test: `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.ToleranceZero.Tests.ps1` | `matches detection at tolerance 0`
    - Test: `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.HistoricalIdentity.Tests.ps1` | `reproduces the AFTER output of`
  - `ToleranceZero` gets the tolerance 0 case for its three runs. Helper `BlastRadius.HistoricalRuns.Helpers.ps1`: `Read-HistoricalRun`, `Get-PinnedEdge`, and `Get-ZeroToleranceMember`.
  - `HistoricalIdentity` gets the historical identity case for three runs in two modes. Helper `BlastRadiusScheduling.Helpers.ps1`: `Format-TestEdge`, `Format-TestTolerated`, `Invoke-SafetySchedule`, and `Get-CostClassCount`. Both files import the facade before the scheduling module, as the source does now.
  - Acceptance: the 2 sources and 2 new files pass, and the number of passed cases equals the number of these 2 sources in the "before" inventory. Selection: these 4 files.
- [ ] [P1-T5] [phase-gate] Run the phase gate (stages 1 to 6 across the repository, unit stage over the union of the selections of [P1-T1] to [P1-T4]) as `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill states. Record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md` with a clean pass of every stage.

### Phase 2 — Hook Suites, Codex Suites, and Weights

- [ ] [P2-T1] Divide the four merge-gate suites `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1`, `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1`, and `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` (research 3.7, 3.10, 3.14, 3.15).
  - Context:
    - Edit: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` | `uses the git calls of the spec table for every row`
    - Edit: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` | `<AlternativeId> decides as its entry records (AC-4, AC-6 to AC-9)`
    - Edit: `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1` | `Get-ReviewGuardRow`
    - Edit: `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` | `Invoke-MultipleMergeGate`
    - Edit: `tests/scripts/claude-hooks/RowPartition.Helpers.ps1` | `Select-TestRowPartition`
    - Test: `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.RowsPart2.Tests.ps1` | `makes no git call beyond the listing for orders 1 to 8`
  - `RowPartition.Helpers.ps1` holds `Select-TestRowPartition -Row -Part -PartCount` (row index modulo `PartCount`) for both direct suites. A part outside 1 to `PartCount` throws.
  - direct-planner: 3 parts of the 303 rows (101 each): the source, `RowsPart2`, and `RowsPart3`. Each part also runs both aggregate cases on its own rows. The source keeps the two fixture cases. `EpicMergeGateDirectPlanner.Cases.Helpers.ps1` is not changed.
  - direct: 2 parts of the 236 rows (118 each): the source and `RowsPart2`. The source keeps all other cases. Helper `EpicMergeGateDirect.Cases.Helpers.ps1`: the functions, reader fakes, and git mocks.
  - Both direct sources get one completeness case: all parts together hold every entry id exactly once.
  - ReviewGuard: `ReviewGuardDeny` gets the `RG-GATE-TOKEN-LEADS-EVERY-DENY` cases and the rows that match `-clike 'nokey-*'`; the source selects `-cnotlike 'nokey-*'` from the same function. Helper `EpicMergeGateReviewGuard.Helpers.ps1`: `Invoke-ReviewGuardRow` and `Get-ReviewGuardRow`.
  - MultipleMerge: the source keeps the `MultipleRows` denials. `enforce-epic-merge-gate.SingleMerge` gets the `SafetyStopRows`, `SingleRows`, MM-09, and parallel checkpoint cases. Helper `EpicMergeGateMultipleMerge.Helpers.ps1`: `Invoke-MultipleMergeGate` and the shared command texts.
  - Acceptance: the 4 sources and 5 new files pass. Each of the 9 files has its own gate dot-source, baseline mocks, and one `baseline mock interception probe` case. Selection: these 9 files and `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`.
- [ ] [P2-T2] Divide `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1`, `tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1`, and `tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1` (research 3.8, 3.9, 3.13).
  - Context:
    - Edit: `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` | `B4: has a reason-prefix entry for every discovered Claude hook and no other`
    - Edit: `tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1` | `Invoke-CodexHookProcess`
    - Edit: `tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1` | `matches the Python CLI for deployment case <id> through pwsh -File`
    - Test: `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Validators.Tests.ps1` | `B4: has a reason-prefix entry for every discovered Claude hook and no other`
    - Test: `tests/scripts/codex-hooks/codex-pretooluse-transport.SafePayload.Tests.ps1` | `allows a safe <ToolName> payload on every group handler`
    - Test: `tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Deployment.Tests.ps1` | `matches the corpus in process for deployment case <id>`
  - hook-dependency-failure: ranges by the ordinal order of the hook leaf name. The source has the names below `enforce-orchestration`; `LaterGates` has the names from `enforce-orchestration` to below `validate-`; `Validators` has the names from `validate-`. If one range has more than 43% of the cases, move a bound and record the new bound in the task check. Each file keeps all baseline mock statements, placed after the last helper dot-source because the isolation guard uses that line as its anchor, the `ReasonPrefix` entries of its own range, one probe, and one B4 case for its range. Helper `HookDependencyFailure.Claude.Helpers.ps1`: the range selector, `Invoke-HookProcess`, `Initialize-HookDependencyState`, and the B1, B2, and B3 bodies as functions, without `[scriptblock]::Create`.
  - codex-pretooluse-transport: `SafePayload` gets the safe payload case (three rows). `PayloadShape` gets the unmapped patch, missing `session_id`, missing source, and `tool_input` fault cases. The source keeps the deny envelope, the preimplementation gate, and the completion-consistency context. The new files start hooks only as child processes, so they have no gate dot-source and no mock. Helper `CodexPreToolUseTransport.Helpers.ps1`: `ConvertTo-CodexPreToolPayload` and `Invoke-CodexHookProcess`.
  - Resolve-CodexRouting.Parity: `Deployment` gets the three deployment blocks. The source keeps the topology cases, the fallback case, and the complete frozen-row case. Helper `CodexRoutingParity.Helpers.ps1`: the five functions of the source.
  - Acceptance: the 3 sources and 5 new files pass, each of the 3 hook-dependency-failure files also as the only `-TestPath`. Selection: these 8 files and `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`.
- [ ] [P2-T3] Set the interim weights of the 16 sources and the 34 new files in `config/poshqc-shard-weights.json` and test them with `tests/scripts/powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1`.
  - Context:
    - Edit: `config/poshqc-shard-weights.json` | `weights entries of the 50 files`
    - Test: `tests/scripts/powershell/PoshQC/PoshQC.ShardWeights.Tests.ps1` | `SW07-DEFAULT-READER-RETURNS-TEXT-OR-NULL`
  - Values in ms, source first, then new files. PlainForms: 18900; `ClaudePlain` 18600; `ClaudeExcludedGoverned`, `ClaudeExcludedOther`, `ClaudeExcludedStore` 19800 each; `CodexGoverned`, `CodexOther`, `CodexStore` 20100 each. ProbeTable: 17400; `ClaudeGoverned`, `ClaudeOther` 35000 each; `CodexGoverned`, `CodexOther` 31100 each.
  - UpdateLedger: 19700; `RemoveEntry` 18900; `PinsAndDimensions` 17600; `WriteCommit` 21200. DocsPythonTokens: 11200; `LimitAccepted`, `LimitExceeded` 26600 each. DocsInventoryProperties: 18700; `RepeatedBuild`, `PermutationFirst`, `PermutationSecond` 25300 each; `InputVariants` 12100. DocsValidation: 17100; `MatrixAndComplete` 24100. DocsScannerContract: 23800; `OversizeInput` 20600.
  - BlastRadius.HistoricalRuns: 22300; `ToleranceZero` 21100. BlastRadiusScheduling: 19000; `HistoricalIdentity` 19600.
  - direct-planner: 25500; `RowsPart2`, `RowsPart3` 25500 each. direct: 26200; `RowsPart2` 22800. ReviewGuard: 26500; `ReviewGuardDeny` 26800. MultipleMerge: 30000; `SingleMerge` 19300.
  - hook-dependency-failure: 20800; `LaterGates` 22900; `Validators` 20800. codex-pretooluse-transport: 10800; `SafePayload` 21200; `PayloadShape` 22700. Resolve-CodexRouting.Parity: 31000; `Deployment` 23900.
  - These values are projections, not measured medians, so they differ from the rule in `scripts/powershell/PoshQC/README.md`. They are replaced as `## Hand-Off After the Pull Request Opens` states.
  - Acceptance: all 50 paths have the stated value, every key names an existing file, the keys stay sorted, and the values of all other files equal the merge-base values. Selection: the named weights suite.
- [ ] [P2-T4] [phase-gate] Run the phase gate (stages 1 to 6 across the repository, unit stage over the union of the selections of [P2-T1] to [P2-T3]) as `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill states. Record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md` with a clean pass of every stage.

### Phase 3 — Proofs and Final QA

- [ ] [P3-T1] Prove that each completeness case fails for an incomplete division, and record the runs in `<FEATURE>/evidence/regression-testing/completeness-negative-proof.<timestamp>.md`. Copy each file to `SCRATCH` before its temporary change and restore it from that copy after its run.
  - Temporary changes: (a) for the form table and (b) for the probe table, remove one part, then, as a second run, assign one path to two parts; (c) for direct-planner and (d) for direct, make the completeness case read one part twice in place of another part.
  - Acceptance: in each run the completeness case of the affected source fails for the intended reason. After the last restore, each changed file is byte-identical to its copy, and both UX sources and both direct sources pass.
- [ ] [P3-T2] Run each of the 34 new test files as the only `-TestPath`, one after the other, and then one run with the 16 sources, all nine `enforce-gate-suites.EpicStateIsolation*.Tests.ps1` suites, and `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`. Record `<FEATURE>/evidence/regression-testing/single-file-runs.<timestamp>.md` with one row for each run: files, exit code, passed, failed, and file time. Acceptance: every run exits 0, each new file has at least one passed case, and no case fails or is skipped.
- [ ] [P3-T3] Record the "after" inventory and compare it with the "before" inventory. Run the test command once with the 16 sources and the 34 new files, and extract the records as in [P0-T3] to `<FEATURE>/evidence/regression-testing/case-inventory-after.<timestamp>.md`. Write the output of the comparison script to `<FEATURE>/evidence/regression-testing/case-inventory-comparison.<timestamp>.md`.
  - Divided cases, count before and count after: PlainForms plain loop 2 and 6; PlainForms excluded loop 2 and 6; ProbeTable loop 2 and 4; DocsPythonTokens limit 1 and 2; DocsInventoryProperties permuted and repeated builds 1 and 3; direct-planner git-call aggregate 1 and 3; direct-planner listing aggregate 1 and 3; hook-dependency-failure B4 1 and 3.
  - Additional cases, only after: seven `baseline mock interception probe` cases, one in each new file of direct-planner, direct, ReviewGuard, MultipleMerge, and hook-dependency-failure; the completeness cases of the sources PlainForms, ProbeTable (one for each copy if the case is in the `Describe` over the copies), direct-planner, and direct.
  - Method (a script file below `SCRATCH` does these steps): (1) load both record lists; (2) fail if a result is not `passed`; (3) match the divided cases by file and full name, and fail if a count differs from the list; (4) match the additional cases by file and full name, and fail if one is missing or also exists before; (5) remove both groups; (6) group the remaining names with case-sensitive comparison and compare the counts for each name, without the file column; (7) print each difference and the totals; (8) exit 0 only with zero differences.
  - Acceptance: exit code 0 and zero unexplained differences. The comparison file holds the script text, the two groups with their matches, and the totals.
- [ ] [P3-T4] Prove that the division keeps the generated permutations, and record `<FEATURE>/evidence/regression-testing/permutation-proof.<timestamp>.md`. A script below `SCRATCH` records the ordered ids of the `src` and `config` listings of iteration 0 and iteration 1 twice: first with the functions and loop order of `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` at the merge base (read with `git show`), then with `DocsInventoryProperties.Helpers.ps1` and the replay of `PermutationSecond`. Acceptance: all four listings are equal in both records, in order, and iteration 0 differs from iteration 1.
- [ ] [P3-T5] Run the final static QA and record `<FEATURE>/evidence/qa-gates/final-static-qa.<timestamp>.md`: PoshQC format check, PoshQC analyzer, `Invoke-PoshQCLeakScan`, and the file-size check `tests/scripts/ci/FileSizePolicy.RepoGate.Tests.ps1`; then compare the changed paths with the Write Set (`git diff --name-only` against the merge base, paired with `git status --porcelain`). Acceptance: no format change, no analyzer finding, and no leak finding beyond the [P0-T1] baseline; the file-size check passes; outside the feature folder the changed paths are exactly the 65 paths of the Write Set; no production file, `config/test-cadence.json`, coverage setting, or workflow file changes, and no test file name changes its lane suffix.
- [ ] [P3-T6] Run the full Pester suite once with coverage at the CURRENT cadence, and record `<FEATURE>/evidence/qa-gates/final-qa.pester.<timestamp>.md` with the added fields `Pass type:`, `Tier:`, `Restart reason:`, `Trigger files:`, and `Duration seconds:`. Acceptance: zero failed tests and line coverage of 85% or more. Record the [P0-T2] coverage beside the local value; the comparison of CI with CI is part of the hand-off, and the no-drop rule applies locally only when [P0-T2] is `local-fallback`. If a step of the final QA loop fails or changes a file, correct it and repeat [P3-T2] to [P3-T6] for the changed files, with a full Pester run on the final tree.
- [ ] [P3-T7] Check off AC-3 to AC-8 in `<FEATURE>/spec.md`, each only with its evidence file, and leave AC-1, AC-2, AC-9, and AC-10 open. Record the criterion, evidence file, and result in `<FEATURE>/evidence/qa-gates/acceptance-check.<timestamp>.md`. Acceptance: six criteria are checked with evidence, and four open criteria name the hand-off section of this plan.
- [ ] [P3-T8] Do the self-review as the last task. Resolve the review templates with `resolve_policy_audit_template_asset` and the selectors `template`, `code-review-template`, and `feature-audit-template`; apply each item to the branch diff from the merge base; write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md` with one PASS, FAIL, or N/A row for each item, including the rows `Superseded statements` and `Multi-runtime edge values`. Acceptance: no FAIL row remains. Correct a FAIL, repeat the final QA loop, and write the self-review again. Record selector names only, not absolute paths.

## Hand-Off After the Pull Request Opens

AC-1, AC-2, AC-9, and AC-10 need a CI run on the pull request head. The orchestrator owns them; no task of this plan depends on them. Evidence goes to `<FEATURE>/evidence/qa-gates/`.

1. After the newest full CI run on the pull request head completes, run this command from a script file in the scratch directory: `pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <id>`. AC-1 needs `LANES_OK` and `OUTLIERS_OK`.
2. From the JUnit artifacts of the same run, list the time of each of the 50 divided and new files and of `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`. AC-2 needs 50 s or less for each of the 50 files. A file above 50 s opens a remediation cycle that divides it further before the merge.
3. Replace the interim weights of the 50 files with the values of the first full pull request run, and commit them. The next regular refresh replaces them with medians. The run that follows is the newest full run for items 1, 2, and 4.
4. AC-9 needs green required checks, 15 min or less from the first start to the last end of the PoshQC shards, and a total CI time of 15 min or less without queue time. AC-10 needs `Invoke-TestCadence.ps1 compare` between [P0-T2] and the head run without a drop of line coverage.

Conditional follow-up for the `.codex` plain rows (research 3.1): if a `CodexGoverned`, `CodexOther`, or `CodexStore` file of PlainForms exceeds 50 s, the remediation cycle moves the three `.codex` plain blocks to one further file, or to two files if they run at the `.claude` rate. That cycle adds its paths to its own plan. They are not part of this Write Set.

## Requirement Test Inventory

- R-001 | AC-1: no Pester file is a duration outlier on the newest full pull request run | P1-T1, P1-T2, P1-T3, P1-T4, P2-T1, P2-T2 | NO-TEST: the time occurs only on the CI runner; the diagnose result of the hand-off is the evidence
- R-002 | AC-2: each divided or new file takes 50 s or less in CI | P1-T1, P1-T2, P1-T3, P1-T4, P2-T1, P2-T2 | NO-TEST: the time occurs only on the CI runner; the file times of the hand-off are the evidence
- R-003 | AC-3: every case of the merge base still exists, with zero unexplained differences | P0-T3, P3-T3 | NO-TEST: a one-time comparison of two revisions; case-inventory-comparison is the evidence
- R-004 | AC-4: each generated UX boundary row is evaluated exactly once for each copy | P1-T1, P3-T1 | TEST: completeness cases of ux-write-boundary-command.PlainForms.Tests.ps1 and ux-write-boundary-command.ProbeTable.Tests.ps1
- R-005 | AC-4: each merge-gate fixture row is in exactly one part | P2-T1, P3-T1 | TEST: completeness cases of enforce-epic-merge-gate-direct-planner.Tests.ps1 and enforce-epic-merge-gate-direct.Tests.ps1
- R-006 | AC-5: the same permuted listings are built and compared with the baseline build | P1-T3, P3-T4 | TEST: DocsInventoryProperties.PermutationFirst.Tests.ps1 and DocsInventoryProperties.PermutationSecond.Tests.ps1
- R-007 | AC-5: the token limit accepts 262,144 tokens and rejects one more | P1-T3 | TEST: DocsPythonTokens.LimitAccepted.Tests.ps1 and DocsPythonTokens.LimitExceeded.Tests.ps1
- R-008 | AC-5: every discovered Claude hook has one reason-prefix entry in exactly one range | P2-T2 | TEST: B4 case in each of the three hook-dependency-failure.Claude files
- R-009 | AC-6: each new file passes alone, and the isolation suites and the leak scan pass | P3-T2, P3-T5 | TEST: enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1 and the 34 new files, each run alone
- R-010 | AC-7: no production, cadence, lane, coverage, or workflow setting changes | P3-T5 | NO-TEST: a property of the diff; the scope comparison in final-static-qa is the evidence
- R-011 | AC-8: each divided and new file has a weight entry | P2-T3 | TEST: PoshQC.ShardWeights.Tests.ps1, with the 50-path check in the task-check evidence
- R-012 | AC-9: the required checks are green, and shard and total CI times are 15 min or less | P2-T3 | NO-TEST: available only from the pull request run; the CI times of the hand-off are the evidence
- R-013 | AC-10: PowerShell line coverage does not drop against the merge-base CI baseline | P0-T2, P3-T6 | NO-TEST: a comparison of two CI runs; the compare result of the hand-off is the evidence

## Pre-Mortem

- Review checklists: a reviewer could not trace a moved case to its source. Mitigation: each new file names its source, and the inventory comparison lists every divided and additional case.
- Coverage: no production file changes, but a lost case could lower coverage. Mitigation: the inventory comparison, the 85% check in [P3-T6], and the CI comparison of the hand-off.
- Mirror parity: a search of the bundle and Codex surfaces found no copy of the divided test files, and the Codex twin suites are separate files that do not change. No fact of the execution-environment brief changes.
- File size: a helper or source could exceed a size tier. Mitigation: code moves out of the sources, and [P3-T5] runs the file-size check.
- Test isolation: a new file could depend on state from another file or miss a baseline mock. Mitigation: [P3-T2] runs each new file alone and runs the isolation suites, and [P3-T6] is one `Invoke-PoshQCParallelTest` run over all workers. pytest and Jest are not in scope.
- CI-only behavior: the limit applies to Windows shards with coverage, where the times are several times the local times. Local runs cannot prove it. Mitigation: a 40 s target, the hand-off checks, and the conditional follow-up.
- Evidence: a later test run replaces the JUnit report, and a later `main` could change the case list. Mitigation: each report is copied before the next run, and the "before" inventory is taken again if the branch receives a new merge base that changes one of the 16 sources.

## Write Set

- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudePlain.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedGoverned.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedOther.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.ClaudeExcludedStore.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexGoverned.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexOther.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.PlainForms.CodexStore.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.ClaudeGoverned.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.ClaudeOther.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.CodexGoverned.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.ProbeTable.CodexOther.Tests.ps1` (create)
- `tests/scripts/claude-hooks/ux-write-boundary-command.LoopPartition.Helpers.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.RemoveEntry.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.PinsAndDimensions.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.WriteCommit.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsLedgerCommands.UpdateLedger.Helpers.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsValidation.MatrixAndComplete.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsValidation.Helpers.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsScannerContract.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsScannerContract.OversizeInput.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsScannerContract.Helpers.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsPythonTokens.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsPythonTokens.LimitAccepted.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsPythonTokens.LimitExceeded.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsInventoryProperties.Tests.ps1` (modify)
- `tests/scripts/claude-lib/docs/DocsInventoryProperties.RepeatedBuild.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsInventoryProperties.PermutationFirst.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsInventoryProperties.PermutationSecond.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsInventoryProperties.InputVariants.Tests.ps1` (create)
- `tests/scripts/claude-lib/docs/DocsInventoryProperties.Helpers.ps1` (create)
- `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Tests.ps1` (modify)
- `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.ToleranceZero.Tests.ps1` (create)
- `tests/scripts/claude-lib/blast-radius/BlastRadius.HistoricalRuns.Helpers.ps1` (create)
- `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Tests.ps1` (modify)
- `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.HistoricalIdentity.Tests.ps1` (create)
- `tests/scripts/claude-lib/blast-radius/BlastRadiusScheduling.Helpers.ps1` (create)
- `tests/scripts/claude-hooks/RowPartition.Helpers.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.RowsPart2.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct-planner.RowsPart3.Tests.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate-direct.RowsPart2.Tests.ps1` (create)
- `tests/scripts/claude-hooks/EpicMergeGateDirect.Cases.Helpers.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuard.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.ReviewGuardDeny.Tests.ps1` (create)
- `tests/scripts/claude-hooks/EpicMergeGateReviewGuard.Helpers.ps1` (create)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.MultipleMerge.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-epic-merge-gate.SingleMerge.Tests.ps1` (create)
- `tests/scripts/claude-hooks/EpicMergeGateMultipleMerge.Helpers.ps1` (create)
- `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Tests.ps1` (modify)
- `tests/scripts/claude-hooks/hook-dependency-failure.Claude.LaterGates.Tests.ps1` (create)
- `tests/scripts/claude-hooks/hook-dependency-failure.Claude.Validators.Tests.ps1` (create)
- `tests/scripts/claude-hooks/HookDependencyFailure.Claude.Helpers.ps1` (create)
- `tests/scripts/codex-hooks/codex-pretooluse-transport.Tests.ps1` (modify)
- `tests/scripts/codex-hooks/codex-pretooluse-transport.SafePayload.Tests.ps1` (create)
- `tests/scripts/codex-hooks/codex-pretooluse-transport.PayloadShape.Tests.ps1` (create)
- `tests/scripts/codex-hooks/CodexPreToolUseTransport.Helpers.ps1` (create)
- `tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Tests.ps1` (modify)
- `tests/scripts/codex-scripts/Resolve-CodexRouting.Parity.Deployment.Tests.ps1` (create)
- `tests/scripts/codex-scripts/CodexRoutingParity.Helpers.ps1` (create)
- `config/poshqc-shard-weights.json` (modify)
