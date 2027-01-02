# pester-files-exceed-60s-with-concurrent-workers (Spec)

- **Issue:** #1376
- **Work Mode:** full-bug
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 0.2

Design source: `research/2027-01-02T17-10-pester-file-division-research.md` ("the research"), accepted as the design. Timing source: `evidence/other/ci-pester-timing.2027-01-02T17-00.md` ("the timing evidence").

## Problem and measured cause

Some Pester files take more than 60 seconds in the CI unit shards, so `Invoke-TestCadence.ps1 diagnose` reports `DIAGNOSTIC_OUTLIER` and the `pester` suite stays at the `CURRENT` test cadence. The issue names four files. Sampling ten runs shows more files above or near the limit, including UX boundary files of up to 271.9 seconds that were not in the runs the issue cites.

Measured cause: the time of a file follows the number of executed PowerShell statements, multiplied by the coverage tracer (about 2 to 3.5 times) and by the load of four test workers on a 4-processor Windows runner. The issue's `Test-Json` hypothesis is false: one call with a composed schema takes 0.4 to 1.3 ms. The fix is to put less work in each file; the tracer and the worker count stay.

## Scope

Change test files, test helpers, and `config/poshqc-shard-weights.json` only. The source files are those with a sampled maximum of 55 seconds or more (paths below `tests/scripts/`):

- `claude-hooks/`: `ux-write-boundary-command.PlainForms`, `ux-write-boundary-command.ProbeTable`, `enforce-epic-merge-gate-direct-planner`, `hook-dependency-failure.Claude`, `enforce-epic-merge-gate.ReviewGuard`, `enforce-epic-merge-gate-direct`, `enforce-epic-merge-gate.MultipleMerge`
- `claude-lib/docs/`: `DocsLedgerCommands.UpdateLedger`, `DocsPythonTokens`, `DocsInventoryProperties`, `DocsValidation`, `DocsScannerContract`
- `claude-lib/blast-radius/`: `BlastRadius.HistoricalRuns`, `BlastRadiusScheduling`
- `codex-hooks/codex-pretooluse-transport`; `codex-scripts/Resolve-CodexRouting.Parity`

Each name above has the suffix `.Tests.ps1`. Comments or descriptions that name a moved case are updated as listed in research section 5.

## Design

### Rules of division

Files are divided by cases or by generated rows. New file names, helper names, case assignments, and projected times are in the tables of research section 3.

1. A source file keeps its name. Blocks move out, and the remaining text is not reordered.
2. A new file keeps the `Describe` and `Context` names of its source, so a moved case keeps its full name.
3. Shared setup moves to a helper that source and new files dot-source in `BeforeAll`. Hook dot-sources, baseline mocks, and hook literals stay in each suite.
4. Each new file repeats the source's `AfterAll` cleanup.
5. Generated rows are selected by a rule that covers every row, not by a hand-written id list.
6. Divided cases follow the "Divided cases" table of research section 4.

### Generated-row partitions

A new helper, `claude-hooks/ux-write-boundary-command.LoopPartition.Helpers.ps1`, holds the part table, the selector, and the row evaluation functions (research section 3.3). `ux-write-boundary-command.ProbeTable.Cases.ps1` does not change.

| Table | Total rows for each copy | Partition key | Rows for each part |
|---|---|---|---|
| Probe rows | 2448 | path: governed, other | 1224 |
| Plain form rows | 2592 | path: governed, other, store | 864 |
| Excluded form rows | 2721 | path: governed, other, store | 907 |

Each loop case covers one copy, set, and path. It asserts the total count of the full table, id uniqueness, the count of its part, and no differing row. A completeness case in each source file asserts that the parts join to the generated ids with no duplicate and that every listed part file exists and names its own parts.

The other row divisions use a modulo selector (direct-planner, direct) or complementary name filters (ReviewGuard), and a hook-name range for `hook-dependency-failure.Claude` (research sections 3.7, 3.8, 3.10, 3.14).

### Isolation probes

The epic-state isolation suite enumerates new suites without a list edit. Each new file that registers the baseline mocks has its own `It` that calls `Invoke-EpicStateInterceptionProbe`.

### Shard weights

`config/poshqc-shard-weights.json` receives the interim values of research section 3 for every source and new file; other values stay. These values are projections, not measured medians, which differs from the README rule; the plan records this. They are replaced with the values of the first full pull request run, and with medians at the next regular refresh.

## Constraints

- No production file changes.
- No limit or threshold changes, and no exclusion.
- No removed case and no weaker assertion.
- No move to the integration lane.
- No temporary file in a test.
- No file above 800 lines.
- No change to CI workflow files.
- Evidence is written under `<FEATURE>/evidence/<kind>/`.

## Out of scope

- The two smaller defects at the end of `issue.md` (the `compare -Format evidence` property error and the `PowerShell CI` bullet). They require changes to production scripts and mirrored skill text.
- The lexer, the hook command scanner, the schema walk, and the coverage tracer.

## Risks

| Risk | Mitigation |
|---|---|
| Projections are arithmetic; no part has been run. Times of most cases below 1 second are not listed individually. | Accept the time criteria only from a full pull request CI run. |
| A `.codex` PlainForms part takes about 51.6 seconds if that copy runs at the `.claude` rate. | Use the fallback in research section 3.1. |
| Smallest margins to the 40-second target: the token-limit files and the inventory build files. | Check them in the CI run; divide further if above 50 seconds. |
| `hook-dependency-failure` range shares are estimates. | Use discovery counts and move a range bound if needed. |
| A new hook suite fails an isolation rule or depends on state from another part. | Run the isolation suites and run each new file alone. |
| New hook suites add time to the isolation discovery suite (sampled maximum 46.4 seconds). | Include that file in the CI time check. |
| A parallel item changes a divided file or the weights file. | Rebase before the final inventory run and take the "before" list from the merge base. |

## Acceptance Criteria

CI-dependent criteria are checked on the pull request head before the merge. "The full CI run" means the newest full CI run on the pull request head that holds the change, where job `CI full run` has the conclusion success. A docs-only run does not qualify. A later commit that changes only records keeps the evidence of that run.

- [ ] AC-1 (CI-dependent): `Invoke-TestCadence.ps1 diagnose -Suite pester -RunId <id>` for the full CI run reports `LANES_OK` and `OUTLIERS_OK`.
- [ ] AC-2 (CI-dependent): in the full CI run, each divided or new test file takes at most 50 seconds. A file above 50 seconds is divided further before the merge. The design target is 40 seconds projected from the slowest sampled run; the difference allows for runner variation.
- [ ] AC-3: a stored before-and-after case inventory, made by the comparison rule of research section 4 with the "before" list taken from the merge base, shows that each case of the source files named in Scope exists after the change, each divided case maps to its stated new cases, every added case is a listed additional case, every result is `passed`, and there are zero unexplained differences.
- [ ] AC-4: each generated row of PlainForms and ProbeTable is evaluated exactly once for each runtime copy, a case asserts this, and the present total-count and uniqueness assertions remain.
- [ ] AC-5: no assertion is removed or weakened, and the generated random permutations of the inventory property are the same as before the change.
- [ ] AC-6: every divided and new test file passes, also when it is run alone, and the isolation suites and the leak scan pass.
- [ ] AC-7: the branch diff changes no production file, `config/test-cadence.json`, lane suffix, coverage setting, or workflow file.
- [ ] AC-8: `config/poshqc-shard-weights.json` has an entry for every divided and new test file.
- [ ] AC-9 (CI-dependent): the full CI run has all required checks green; its PoshQC shard jobs take no more than 15 minutes from the earliest start to the latest end; and the total CI run time without queue time is at most 15 minutes.
- [ ] AC-10 (CI-dependent): PowerShell line coverage in the full CI run shows no drop against the merge-base CI baseline.

## Test strategy

- Before any edit, record the inventory of the source files: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <files>`, taking file, full expanded case name, and result from the JUnit report. Repeat after the change with the source and new files.
- After each division, run the affected files and `test-name-uniqueness.Tests.ps1`. After each new hook suite, also run `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1`.
- Run each new file as the only `-TestPath`. For the `hook-dependency-failure` parts, confirm that mocks still apply to the bodies moved into helper functions.
- Prove each completeness case once with a temporary change that must fail, for example a part removed from the table or a path assigned to two parts; then revert it.
- Run the repository file-size check and the PowerShell formatting and analysis stages of the toolchain loop.
- Do not use local run times as evidence for the limit. Use `diagnose` on a full pull request run and record the run id under `evidence/`.
