# pester-slow-files-and-lane-tags (Remediation Plan, Cycle 1)

- **Issue:** #1307
- **Owner:** drmoisan. **Last Updated:** 2027-01-02T00-14. **Status:** Revised once after preflight (the single permitted revision)
- **Work Mode:** full-bug (`spec.md` version 0.5; its 24 checkboxes under `## Acceptance Criteria` are AC-1 to AC-24 in document order)
- **Branch:** `bug/pester-slow-files-and-lane-tags-1307`; pull request #1372 is open
- **Remediation source:** `remediation-inputs.2027-01-02T00-14.md`, findings CR-1 and CR-2, both in design mode
- **Runtime tiers: pester=CURRENT pytest=CURRENT**

## Inputs, Conventions, and Scope

- `FEATURE` is `.dev/active/1307-pester-slow-files-and-lane-tags`. The requirements are CR-1, CR-2, and rules R1, R8, R13, and R17 of `spec.md`.
- SCRATCH resolves to `<session scratchpad>/issue-1307/`. Evidence records only the token SCRATCH and no absolute path. The preflight probe scripts are in the folder `pf2` of SCRATCH. They may be reused as scratch tools, and they are not committed.
- Measured facts of CI run 53218578094:
  - `enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1` takes 330.2 s. Its 959 cases take 93.1 s (AC-4 67.9 s, AC-5 13.8 s, AC-6 11.3 s). About 237 s is outside the cases, in the Describe `BeforeAll`. Both parts must be reduced to get below 60 s.
  - `BlastRadius.HistoricalRuns.Tests.ps1` takes 61.2 s. The `speed_first` case takes 27.1 s, and the next case takes 12.6 s.
- Measured facts of the preflight probe, local, under an emulation of Pester's coverage tracer:
  - Guard helpers: `BeforeAll` 57.5 s, AC-4 13.3 s, AC-6 1.8 s, AC-5 3.3 s, about 76 s in total. CI time follows the number of traced PowerShell statements. The prototype of DD-1 and the first parts of DD-2 and DD-3 projects to 62 to 65 s in CI. Its remaining costs, which overlap, are reference records 2.66 s, loaded-source closure 2.27 s, parsing 2.25 s, closure successors 1.84 s, block context 1.3 s, and load and pair findings 0.59 s.
  - `speed_first` case: 9.0 s now, 9.82 s with list memos only, 1.31 s with list memos and an early return in `Test-SpeedFirstModuleReadOnly`. That function takes 9.1 s of a profiled 11.0 s in 120 calls, because it resolves modules for each path, shared module, and side.
- **Faster must not mean weaker.** No `Should` line, row, scan set, skip, exclusion, tag, lane, or file split changes. Findings, report lines, census lines, verdicts, edges, error messages, and their order stay identical, which a byte comparison of before and after snapshots proves.
- Not edited: `config/test-cadence.json`, the 60 s limit, shard count and weights, workflow files, `CLAUDE.md`, `AGENTS.md`, permission settings, `.claude/hooks/`, `Install-PoshQCTools`, `PoshQC.psm1`, `PoshQC.Parallel.psm1`, `PoshQC.ParallelSchedule.psm1`, `PoshQC.ParallelCoverage.psm1`, and `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1`. Findings CR-3 to CR-6 are outside this cycle, but the change must not enlarge CR-5.
- Tests run only through `.claude/skills/test-execution-policy/scripts/run-test-suite.sh`. On this host `python` exists only inside Poetry, so the full Pester run is started as `env -u VIRTUAL_ENV poetry -C <abs> run sh <abs>/.claude/skills/test-execution-policy/scripts/run-test-suite.sh pester`. Exit 75 is a queue timeout, recorded as such and run again.
- Command forms: absolute paths, no leading `cd`, no shell variable in a git operand, and each git commit as its own call.
- Cadence, task-check evidence, and gate evidence follow `## Test Cadence (Mandatory)` of the `atomic-plan-contract` skill. Artifacts of this cycle carry the prefix `remediation-` where the earlier plan used the same base name. Each artifact carries `Timestamp:`, `Command:`, `EXIT_CODE:`, and `Output Summary:`.
- Local timings are ratios only, made when no other launcher run is active. Scoped launcher runs (`-TestPath`) without coverage give the R13 figures. SCRATCH scripts that call the helper functions under the tracer emulation, and start no suite, give the DD-6 figures. The CI figure decides.

## Design Decisions

- DD-1 (CR-1), one native walk per syntax tree and list. New `EpicStateIsolation.SyntaxIndex.Helpers.ps1` holds one index per syntax-tree node instance with these lists: commands, assignments, hashtables, member invocations, function definitions, strings (constant and expandable), and variables. Each list has exactly the content and order of the `FindAll` call that it replaces. The variants with and without nested script blocks are separate entries.
  - Collection runs no script per node. Type lists use `FindAll` with a native .NET delegate (`IsInstanceOfType` of the node type; for the mixed string list, `Contains` of a set filled natively). The preflight probe confirmed this form: 23,058 comparisons over 456 suites, both nesting settings, and no difference in node or order. The type is passed to `CreateDelegate` as an `[object]` target, because a `[type]` cast selects another overload.
  - A subset list, such as `Join-Path` commands or strings that are not barewords, uses a predicate compiled once from a `System.Linq.Expressions` lambda. A name test uses the invariant-culture case-insensitive comparison that `-eq` uses. The second preflight confirmed this form for a command-name test and for the bareword test: 1,824 comparisons, both nesting settings, and no difference. Its fallback is a script filter over the native type list, never a second walk with a script predicate.
  - [P1-T2] repeats the equality check for every form used, and the unit tests pin it.
  - Value lists are read by member enumeration in one statement. An empty node list gives an empty value list, not one null entry.
  - The index is held in a `ConditionalWeakTable`, whose key is the tree instance. A different tree with the same text or path never shares an entry, and the entry is released with its tree, so CR-5 does not grow.
- DD-2 (CR-1), the `BeforeAll` part: references are found from candidates, not from loads. This step addresses the reference records (2.66 s) and the loop over all commands.
  - The binding table of a tree is built on first use: variable key to bound expressions, assignments first and hashtable pairs second, each in tree order, with the case-insensitive comparison that `-eq` uses. `Get-EpicStateIsolationVariableBinding` and `Get-EpicStateIsolationBoundConstant` read it. The hooks-root verdict and the root of a key are computed once per tree.
  - Load expressions come from native subset lists: dot and ampersand commands, `Import-Module` and the process-start cmdlet, assignments to a member, and member invocations on a member. The present order stays: commands in tree order, then assignments, then invocations.
  - The candidates of a tree are the strings that match the hook-literal or expandable-leaf pattern, and the `Join-Path` commands. A tree without a candidate yields no record and builds neither the load list nor the binding table.
  - Each candidate is resolved once. The candidate itself and its parent chain, up to the nearest script-block expression or function definition (a class method counts as one), name the load and bound expressions that hold it. An expression without a candidate costs no walk. The variables of a load are examined only when some key has a bound expression with a record.
  - `Get-EpicStateIsolationHookReference` emits as today: loads in order; per load its own records, strings before `Join-Path` commands, then the records of each variable in variable and binding order; duplicates removed by form, name, and root.
- DD-3 (CR-1), the case part. One result per suite is shared by the AC-4, AC-5, and AC-6 rows.
  - Block context (1.3 s): `Get-EpicStateIsolationDirectCommand` reads the command list of the block without nested script blocks, which already leaves out function bodies and script-block expressions. Parent chains are walked only when a native list shows a conditional ancestor type (if, switch, loop, try, trap) in the block, and only for commands inside one. Command depth is computed once, and only for `BeforeAll` commands.
  - Pair findings (0.59 s): the block context also holds the `Mock` commands by target name, the `Import-Module` commands, and the mock binding of each command. Pair findings are kept per block and requirement (seam, module name, module file; compared ordinally, because the finding text repeats the letter case of the requirement), so an AC-6 row reads what the AC-4 row of the suite computed. `Get-EpicStateIsolationFinding` still emits them block by block, with the load finding of a block first and the requirements in the given order.
  - The variable-load result and the hook-literal list are kept per suite text, so the AC-5 rows read the `BeforeAll` computation. Suite text is read through `Get-EpicStateMemoSourceText`, and library directories are enumerated once per repository root.
  - `Get-EpicStateVariableHookLoad`, `Get-EpicStateHookLiteral`, and `Get-EpicStateLibraryDirectory` are in `EpicStateIsolation.Discovery.Helpers.ps1`, so [P1-T4] adds their memos. [P1-T3] changes only the callers in the other helper files.
  - The probe-call and form F2 checks use native subset lists instead of script predicates.
- DD-4 (CR-1), load order. Suites load the Discovery helpers, then `EpicStateIsolation.Helpers.ps1`, then the Compliance helpers, and some load only one of the first two. Each helper file that reads the index dot-sources it. A later dot-source empties the index, which costs one more walk and changes no result. The new helper reads no file.
- DD-5 (CR-2), early return in `Test-SpeedFirstModuleReadOnly` of `BlastRadiusSpeedFirst.psm1`. The steps, in this order:
  1. A radius with no path returns `$false`, as today, without a configuration read.
  2. The module map is read and validated once with `Get-ConfigModuleEntry`. An invalid module configuration therefore raises the same error as today, also when no access list exists.
  3. When `Access` is null or its `read_paths` is absent, null, or empty, the result is `$false` and no module is resolved. These are the conditions under which `Test-SpeedFirstAccessMatch` returns `$false` for every entry.
  4. Otherwise each path is resolved once, in the present order, and only a path inside the module is compared with `read_paths`. The first inside path that is not read returns `$false`. With no inside path the result is `$false`, and otherwise `$true`.
  - Verdicts equal those of the Python reference `_module_read_only`, which is not edited. No memo is added.
  - List memos are not added: they gave no reduction alone (9.0 s to 9.82 s) and add a risk of stale entries. `BlastRadiusConflict.psm1` and its copy stay unedited. The verdict memo of `Test-MergeablePath` stays unbounded and unchanged, as R17 and AC-12 require. The sentence of CR-2 that a second evaluation of an equal list does no new work is met for verdicts by the existing `MPM-SECOND-CALL`. For the filter and pair functions it is replaced by this measured cause, and the self-review records that.
- DD-6 (R1), measurement and stop rule.
  - CR-1 target: the sum of the traced times of `BeforeAll`, AC-4, AC-5, and AC-6 over the saved suite list falls at least 8-fold against the traced before figure of [P0-T2]. That ratio projects 330.2 s to about 41 s.
  - CR-2 target: the traced time of the `speed_first` case of `harness-learnings-2026-11-09` falls at least 3-fold. That ratio takes about 18 s from the 61.2 s file.
  - Each figure is the larger of two runs in a fresh process, with the same script, host, and suite list before and after. The R13 launcher figures and the R1 product are also recorded, as the spec states.
  - When a target is missed or the R1 product is 60 s or more, one further pass inside the same files is made, led by the recorded attribution. If that still holds after the pass, the measured residual and its attribution are recorded as evidence for the orchestrator, the implementation is kept because its output is identical, and the task closes. No task loops on a time. The limit, the lanes, and the file layout are not changed.
- DD-7 (CR-1), parsing and closure in `EpicStateIsolation.Discovery.Helpers.ps1`. This step addresses parsing (2.25 s), successors (1.84 s), and the closure (2.27 s).
  - Parsing: one parse per text stays, in `EpicStateParseCache`, for suites and hooks alike. The `Literal` list comes from the native subset list and member enumeration, so no statement runs per string. Hook names, `.ps1` and `.psm1` literals, and the `artifacts/` test first filter the whole list with one array operator or one joined-text search. Only the matches are visited, and the present case rules stay.
  - Successors: candidates are built one at a time in the present order, so a literal that resolves beside its file does not build the library candidates. The result is kept per reader, library list, folder, and literal, and the library search per reader, library list, and leaf.
  - Closure: one node record per reader, library list, and path holds the path, the text, and the successor list. Every suite walks these shared records. A path is marked when it is first queued, which gives the present breadth-first order, because the first queue position of a path decides its place. The mark ignores letter case, as the present ordered table does, and a path without text is never marked, so a missing seed does not hide a seed that differs only in letter case. A walk runs no resolution and builds no new object for a known node.
  - Census: the memo is found by path and an ordinal comparison of the text, not by a joined key that is rebuilt for each lookup. A file whose text holds neither a read primitive nor one of the four named seams, both tested without regard to case and after backticks are removed from the text, yields no record without a function walk. `FunctionDefinitionAst.Name` carries no backtick, so an escaped seam name must still pass the filter. The string search over function bodies runs only where it can change the result.
  - Memos that are not bound to a tree compare the whole content, keep the reader identity where a reader is an input, and are empty after a dot-source. `EpicStateCensusCache`, `EpicStateClosureNodeCache`, `EpicStateReaderCache`, and `EpicStateParseCache` keep their names and `.Count` behavior, and each path is read as often as now, which the `Memo` suite asserts.
- Steps that the probe measured as not helpful are left out: constant patterns, records per variable key, requirements per literal list, a per-expression check for references, and a cheaper binding table.

## Pre-Mortem

- Review checklists: a memo or an early return could be read as a smaller scan. [P0-T2] saves the output for the saved suite list, [P1-T2], [P1-T3], [P1-T4], and [P2-T2] compare bytes, and [P3-T2] shows that no existing `Should` line changed. [P3-T3] walks the three review templates.
- Coverage: every new branch of `BlastRadiusSpeedFirst.psm1` is tested in [P2-T1]. [P3-T2] reads the final full run and requires 85% line coverage and no drop from the recorded 100%. Test helpers are not in the denominator. PowerShell has no branch gate.
- Mirror parity: `BlastRadiusSpeedFirst.psm1` has one bundle copy, changed in the same task [P2-T2]. The guard helpers have no copy. The execution-environment brief and the process-reduction ledger are not touched because no stated fact changes.
- File size: index code goes to a new helper. [P0-T1] records the counts and [P3-T2] asserts that no changed file reaches the 700-line tier, which keeps all below the 800-line limit.
- Test isolation: memos compare content or tree identity, hand out fresh objects where a caller could mutate them, and reset on load. Tests use in-memory fixtures and no temporary file. Gates are one `Invoke-PoshQCParallelTest` run and one `pytest -n auto` run through the launcher. Jest is not applicable because no TypeScript changes.
- CI-only behavior: seconds on the Windows shards cannot be shown locally, so DD-6 measures under the tracer emulation, and `## CI-Dependent Criteria` assigns the CI figures to the orchestrator. New files in the hook test folder run in the Linux hook job, so paths use `Join-Path`, forward slashes, and exact case. The new suite is itself scanned by the guard and must satisfy it.
- Evidence: figures come from real runs only, local ones are labeled as ratios, projections are labeled as decision inputs and never as results, and raw snapshots stay in SCRATCH while their SHA-256 values are recorded.

### Phase 0 — Static Baselines and Before Snapshots
- [x] [P0-T1] Capture the static baseline of the `## Write Set` files in `<FEATURE>/evidence/baseline/remediation-static-baseline.<timestamp>.md`: format in check-only mode, analyze, `Invoke-PoshQCLeakScan`, line counts, and byte identity of `BlastRadiusSpeedFirst.psm1` and its bundle copy.
  - No suite runs. The artifact cites the existing `Phase 0 baseline` in `<FEATURE>/evidence/baseline/ci-baseline.2027-01-01T20-28.md` (CI run 53187705660).
  - Acceptance: `git status --porcelain` is equal before and after, and the artifact holds the result of each check.
- [x] [P0-T2] Record the before snapshots and the before figures of both files in `<FEATURE>/evidence/regression-testing/remediation-before.<timestamp>.md`, from SCRATCH scripts and scoped launcher runs.
  - Epic guard snapshot: the list of discovered suites of both surfaces and, for each suite, serialized in returned order: compliance findings; probe findings; the process-spawning and variable-load reports; the census line of `Format-EpicStateCensusLine` over `Get-EpicStateSuiteCensusRow`, which the preflight probe did not cover; the closure paths; the requirements with the findings of each one; the hook-reference records; and the offsets, anchor, and helper seams of each block context.
  - Blast-radius snapshot: for every file in `tests/fixtures/blast_radius/historical-runs/`, the detected conflicts, edges, tolerated overlaps, costs, and reasons under both scheduling modes and at the tolerances that `BlastRadius.HistoricalRuns.Tests.ps1` uses, and the same for the items of `tests/fixtures/blast_radius/speed_first/`, which carry access lists, in returned order.
  - Figures: the traced figures of DD-6 with an attribution by function, and the R13 seconds of each file, of its slowest cases, and of the Describe `BeforeAll`.
  - Acceptance: two runs of each snapshot script give equal SHA-256 values, and the artifact records the values, the suite count, and every figure.

### Phase 1 — Epic-State Guard (CR-1)
- [x] [P1-T1] [expect-fail] Add `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.SyntaxIndex.Tests.ps1` with the `SIX-*` cases of the inventory, over in-memory fixtures, and record the failures in `<FEATURE>/evidence/regression-testing/remediation-fail-before-index.<timestamp>.md`.
  - The file loads no hook and composes at run time any fixture text that the guard would read as a hook load. Reuse is observed by object identity, by a counting reader, or by a mock of the computing function.
  - Acceptance: the cases that need the index or the shared results fail because that code is missing, each is named in the artifact, and any case that describes present behavior passes.
- [x] [P1-T2] Implement DD-1, DD-2, and DD-4 in `tests/scripts/claude-hooks/EpicStateIsolation.SyntaxIndex.Helpers.ps1` (new) and `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1`, so that each tree is walked natively and references are found from candidates.
  - Context:
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` | `Get-EpicStateIsolationVariableBinding`
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` | `Get-EpicStateIsolationReferenceRecord`
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` | `Get-EpicStateIsolationHookReference`
    - Match: `tests/scripts/claude-runtime/HookDependencyGraph.Helpers.ps1` | `HookGraphEdgeVisitor`
    - Test: `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1` | `F-3 detects <Form>`
  - The callers in the other helper files, including `Get-EpicStateIsolationBoundConstant` in `EpicStateIsolation.Helpers.ps1`, move to the index in [P1-T3] and [P1-T4].
  - Before rewiring, a SCRATCH script compares each list of each chosen form with the script-predicate `FindAll` over every discovered suite, by node identity and order. The task-check evidence states the chosen forms.
  - Acceptance: the list comparison and the hook-reference records of the saved suite list show no difference, the index, binding, and reference cases of [P1-T1] pass, and the `HookReference`, `Branches`, and `Predicate` suites pass unedited.
- [x] [P1-T3] Implement DD-3 and the remaining index callers of DD-1 and DD-2 in `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1`, `tests/scripts/claude-hooks/EpicStateIsolation.BlockContext.Helpers.ps1`, and `tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1`.
  - Context:
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` | `Get-EpicStateIsolationDirectCommand`
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` | `Get-EpicStateIsolationFinding`
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.BlockContext.Helpers.ps1` | `Get-EpicStateIsolationBlockContext`
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1` | `Get-EpicStateSuiteState`
    - Test: `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1` | `BC-FINDING-EQUAL`
  - Acceptance: the direct-command and finding cases of [P1-T1] pass (the suite-reuse cases pass at the latest after [P1-T4]), the epic guard snapshot has the same SHA-256 as in [P0-T2], and the `BlockContext`, `Branches`, `Predicate`, and `Memo` suites pass unedited.
- [x] [P1-T4] Implement DD-7 and the memos of DD-3 that belong to this file in `tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1`, then compare, measure, and apply DD-6 to the whole guard.
  - Context:
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1` | `Get-EpicStateParsedSource`
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1` | `Get-EpicStateClosureSuccessor`
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1` | `Get-EpicStateLoadedSourceClosure`
    - Edit: `tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1` | `Get-EpicStateFileSeamCensus`
    - Test: `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Memo.Tests.ps1` | `PERF closure memo reads each file once for a repeated closure`
  - Unedited and green: the `Discovery`, `Memo`, `BlockContext`, `HookReference`, `Branches`, `Predicate`, `Probe`, and base suites of the guard. A further pass of DD-6 stays inside the guard helper files of [P1-T2] to [P1-T4].
  - Acceptance: every `SIX-*` case passes, the epic guard snapshot, census lines included, has the same SHA-256 as in [P0-T2] after the last edit, and `<FEATURE>/evidence/regression-testing/remediation-after-epic-guard.<timestamp>.md` holds the comparison, the traced and R13 figures before and after of the `BeforeAll` and of the AC-4, AC-5, and AC-6 rows, and the DD-6 decision.
- [ ] [P1-T5] [phase-gate] Run the gate over the union of the [P1-T1] to [P1-T4] selections (all `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation*.Tests.ps1` files and `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`) and record `<FEATURE>/evidence/qa-gates/remediation-phase-gate.P1.<timestamp>.md`. Acceptance: one clean pass of format, analyze, leak scan, and the unit stage with zero failures, including the former expected failures.

### Phase 2 — Speed-First Module Check (CR-2)
- [ ] [P2-T1] [expect-fail] Add `tests/scripts/claude-lib/blast-radius/BlastRadiusSpeedFirst.ModuleReadOnly.Tests.ps1` with the `SMR-*` cases of the inventory, and record the failures in `<FEATURE>/evidence/regression-testing/remediation-fail-before-module-read-only.<timestamp>.md`.
  - Verdicts and errors are observed through `Get-BlastRadiusSpeedFirstPairDecision`. Work is observed by module-scoped mocks of `Resolve-BlastRadiusModule` and `Get-ConfigModuleEntry`.
  - Acceptance: the cases that count module resolutions or configuration reads fail, each is named in the artifact, and the verdict and error cases, which describe present behavior, pass.
- [ ] [P2-T2] Implement DD-5 in `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1`, copy it byte for byte to `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1`, then compare and measure.
  - Context:
    - Edit: `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` | `Test-SpeedFirstModuleReadOnly`
    - Match: `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` | `Test-SpeedFirstAccessMatch`
    - Match: `.claude/lib/blast-radius/BlastRadiusConfig.psm1` | `Get-ConfigModuleEntry`
    - Test: `tests/scripts/claude-lib/blast-radius/BlastRadiusSpeedFirst.Tests.ps1` | `classifies a module with no path inside it on either side as mergeable`
  - Unedited and green: every existing suite in `tests/scripts/claude-lib/blast-radius/`, which includes the pinned `speed_first` fixtures and the `MPM-*` cases, and the suites of the callers. None asserts the number of module resolutions, so none needs an update.
  - Acceptance: every `SMR-*` case passes, the blast-radius snapshot has the same SHA-256 as in [P0-T2], both copies are byte-identical, and `<FEATURE>/evidence/regression-testing/remediation-after-blast-radius.<timestamp>.md` holds the comparison, the traced `speed_first` figures, the R13 figures, and the DD-6 decision.
- [ ] [P2-T3] [phase-gate] Run the gate over the union of the [P2-T1] and [P2-T2] selections (all suites in `tests/scripts/claude-lib/blast-radius/`, `tests/scripts/claude-lib/parallel-admission/`, and `tests/scripts/claude-lib/parallel-drift/`, `tests/scripts/claude-lib/project-file-merge/Resolve-MergeableConflict.Tests.ps1`, `tests/scripts/dev-tools/Invoke-TaskTrial.Tests.ps1`, and `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`) and record `<FEATURE>/evidence/qa-gates/remediation-phase-gate.P2.<timestamp>.md`. Acceptance: as [P1-T5], with the bundle contract test `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` also passing.

### Phase 3 — Final QA
- [ ] [P3-T1] Run the final QA loop in order until one clean pass and record it under `<FEATURE>/evidence/qa-gates/`: format, analyze, and leak scan in `remediation-final-static-powershell.<timestamp>.md`; one full `pester` run with coverage in `remediation-final-pester.<timestamp>.md`; the selected contract tests in `remediation-final-pytest.<timestamp>.md`.
  - No Python file changes, so Python static stages and the full pytest suite do not apply. The selection is `test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, `test_blast_radius_historical_runs.py`, `test_blast_radius_speed_first.py`, and `test_blast_radius_parity.py` in `tests/scripts/dev_tools/`, which read the changed module, its copy, or its fixtures.
  - Acceptance: format changes no file (`git status --porcelain` equal before and after), zero findings, zero failing tests, and the Pester case count is not below the 38094 cases of `final-pester.2027-01-01T23-44.md`. Each test artifact carries the `### Runtime Tiers` evidence fields.
- [ ] [P3-T2] Verify coverage, scope, size, and assertion identity in `<FEATURE>/evidence/qa-gates/remediation-coverage-and-scope.<timestamp>.md`, and add both files to a new table `<FEATURE>/evidence/regression-testing/remediation-runtime.<timestamp>.md`.
  - Coverage: baseline, post-change, and new-code line figures of `BlastRadiusSpeedFirst.psm1`, at or above 85% and not below the baseline figure.
  - Scope: the paths changed in this cycle equal the `## Write Set` plus the feature folder. None of the files listed as not edited, `BlastRadiusConflict.psm1`, `config/poshqc-leak-allowlist.json`, or an existing test suite is in the cycle diff, so every existing `Should` line is unchanged. No changed file reaches the 700-line tier.
  - Runtime table: CI figures of runs 53187705660 and 53218578094, local before and after figures (R13 and traced) labeled as ratios, the DD-6 decision, any residual, and the new PR-head cell marked pending CI.
  - Acceptance: every stated check passes, and the table holds no estimate.
- [ ] [P3-T3] Perform the final self-review of this cycle in `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`. Resolve the three templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, and walk them against the merge-base diff, including this plan and the evidence of this cycle.
  - It includes the rows `Superseded statements` (comments and help text about walks, memo keys, closure reads, and shared results) and `Multi-runtime edge values` (the Python reference gives the same speed-first verdicts for null, absent, and empty `read_paths`).
  - Checked criteria stay checked only where this cycle's evidence still supports them. The CI-dependent criteria are left as they are.
  - Acceptance: no FAIL row, and CR-1 and CR-2 each name their evidence.

## CI-Dependent Criteria

- The orchestrator owns these after CI. No task waits for CI, and the executor does not check them off.
- On the new PR-head run: AC-9, AC-16 (PR-head figures), AC-17 (`diagnose` reports `LANES_OK`, and both files of this plan are below 60 s), and AC-20.
- After the merge: AC-23. A residual leaves AC-17 and AC-23 unchecked with the measured figure, as rule R1 states, and the orchestrator handles the follow-up.

## Requirement Test Inventory

- R-001 | DD-1 each index list and subset list equals the script-predicate FindAll in content and order, for each list kind | P1-T1, P1-T2 | TEST: SIX-LIST-EQUALS-FINDALL, one row per kind
- R-002 | DD-1 the index keeps the difference between nested and non-nested script blocks | P1-T1, P1-T2 | TEST: SIX-NESTED-SETTING, both settings
- R-003 | DD-1 a list that is empty gives no value | P1-T1, P1-T2 | TEST: SIX-EMPTY-LIST
- R-004 | DD-1 one tree is walked once per list | P1-T1, P1-T2 | TEST: SIX-SAME-TREE
- R-005 | DD-1 two trees with equal text, or with the same path and different text, share no entry | P1-T1, P1-T2 | TEST: SIX-OTHER-TREE
- R-006 | DD-2 bindings come as assignments and then hashtable pairs, in tree order | P1-T1, P1-T2 | TEST: SIX-BINDING-ORDER
- R-007 | DD-2 a binding key differing in letter case is found, and an unbound key gives an empty result | P1-T1, P1-T2 | TEST: SIX-BINDING-KEY
- R-008 | DD-2 references keep their order: loads, own records with strings before Join-Path, then variable and binding order, without duplicates | P1-T1, P1-T2 | TEST: SIX-REFERENCE-ORDER
- R-009 | DD-2 a candidate in a nested script block of a load, or outside every load and used binding, or in a function or class method inside a bound expression, gives no record | P1-T1, P1-T2 | TEST: SIX-REFERENCE-OUTSIDE, one row per case
- R-010 | DD-2 a tree without a candidate gives no record and builds no binding table | P1-T1, P1-T2 | TEST: SIX-REFERENCE-NONE
- R-011 | DD-2 hook-reference records are unchanged for every recognized and ignored form | P1-T2 | TEST: F-3 detects, F-3 ignores, and CR-N3 cases (existing)
- R-012 | DD-3 direct commands leave out nested blocks, function bodies, and conditional ancestors, and keep the single Get-Command guard | P1-T1, P1-T3 | TEST: SIX-DIRECT-COMMAND, one row per ancestor type and one without any
- R-013 | DD-3 a finding for the same tree and requirement is computed once and is equal on the second read | P1-T1, P1-T3 | TEST: SIX-FINDING-REUSE
- R-014 | DD-3 requirements that differ in seam, module name, or module file keep separate findings | P1-T1, P1-T3 | TEST: SIX-FINDING-REQUIREMENT, one row per field
- R-015 | DD-3 a change to a returned finding list does not change the next result | P1-T1, P1-T3 | TEST: SIX-FINDING-MUTATED
- PF-001 | CR-1 with several requirements and a block whose dot-source loads no hook, the load finding and the pair findings keep their order on the first and the second read | P1-T1, P1-T3 | TEST: SIX-FINDING-ORDER
- PF-002 | DD-3 two requirements that differ only in letter case keep their own finding text | P1-T1, P1-T3 | TEST: SIX-FINDING-REQUIREMENT, a letter-case row
- R-016 | DD-3 the AC-5 and AC-6 readers reuse the suite result, and another suite text or reader does not | P1-T1, P1-T3, P1-T4 | TEST: SIX-SUITE-REUSE, SIX-SUITE-OTHER-TEXT, SIX-SUITE-OTHER-READER
- R-017 | DD-7 the literal list leaves out barewords and keeps order and repeats, and the file-name filter keeps an upper-case extension and drops a literal with a wildcard | P1-T1, P1-T4 | TEST: SIX-LITERAL-FILTER, one row per case
- R-018 | DD-7 successor precedence is beside the file, then by leaf beside the file, then each library directory | P1-T1, P1-T4 | TEST: SIX-SUCCESSOR-ORDER
- R-019 | DD-7 the same literal in files of two folders, or under two library lists, resolves separately, and a repeated one is resolved once | P1-T1, P1-T4 | TEST: SIX-SUCCESSOR-KEY, SIX-SUCCESSOR-ONCE
- R-020 | DD-7 the closure keeps its breadth-first order with several seeds, shared nodes, a cycle, and a missing seed | P1-T1, P1-T4 | TEST: SIX-CLOSURE-ORDER
- PF-003 | DD-7 two seeds that differ only in letter case give one file when the reader ignores case, and the existing file when only the second one exists | P1-T1, P1-T4 | TEST: SIX-CLOSURE-CASE, one row per case
- R-021 | DD-7 two suites that load the same hook share its node record, and another reader does not | P1-T1, P1-T4 | TEST: SIX-CLOSURE-SHARED-NODE
- R-022 | DD-7 the census of a path with changed text is computed again | P1-T1, P1-T4 | TEST: SIX-CENSUS-CHANGED-TEXT
- R-023 | DD-7 the census text filter keeps a file with a read primitive only, a named seam only, and a case variant of each, and a seam name written with a backtick, and a file with neither gives no record | P1-T1, P1-T4 | TEST: SIX-CENSUS-FILTER, one row per case
- R-024 | CR-1 existing memo behavior, counts, and reader calls are unchanged | P1-T3, P1-T4 | TEST: enforce-gate-suites.EpicStateIsolation.Memo.Tests.ps1 and BlockContext.Tests.ps1 (existing)
- R-025 | DD-4 every load order works, and a dot-source starts with an empty index and empty memos | P1-T1, P1-T2, P1-T4 | TEST: SIX-RESET, SIX-LOAD-ORDER
- R-026 | CR-1 the new suite satisfies the guard | P1-T4, P1-T5 | TEST: AC-4 and AC-6 rows of the SyntaxIndex suite in the Discovery suite
- R-027 | CR-1 findings, census lines, closures, and report lines of all saved suites are byte-identical | P0-T2, P1-T3, P1-T4 | NO-TEST: a before and after comparison; remediation-after-epic-guard evidence
- R-028 | CR-5 the tree index does not keep a tree alive | P1-T2, P3-T3 | NO-TEST: collection timing is not deterministic; the self-review confirms the weak table
- R-029 | DD-5 with null access no module is resolved and the class is mergeable | P2-T1, P2-T2 | TEST: SMR-NO-ACCESS
- R-030 | DD-5 with read_paths absent, null, or empty no module is resolved and the class is mergeable | P2-T1, P2-T2 | TEST: SMR-EMPTY-READ-PATHS, one row per case
- R-031 | DD-5 when all inside paths are read the class is read_only, for either side of the pair | P2-T1, P2-T2 | TEST: SMR-ALL-INSIDE-READ, one row per side
- R-032 | DD-5 when one inside path is not read the class is mergeable, and no later path is resolved | P2-T1, P2-T2 | TEST: SMR-ONE-INSIDE-NOT-READ, SMR-STOPS-AT-FIRST
- R-033 | DD-5 with read_paths and no inside path the class is mergeable | P2-T1, P2-T2 | TEST: SMR-NO-INSIDE-PATH
- R-034 | DD-5 an invalid module configuration raises the same error with and without an access list | P2-T1, P2-T2 | TEST: SMR-INVALID-CONFIG, one row per case
- R-035 | DD-5 a radius with no path returns false without a configuration read | P2-T1, P2-T2 | TEST: SMR-NO-PATH
- R-036 | DD-5 the module check itself reads the module map once per call | P2-T1, P2-T2 | TEST: SMR-CONFIG-ONCE
- R-037 | R17, AC-12 the verdict memo of Test-MergeablePath is unchanged | P2-T2 | TEST: BlastRadiusConflict.MergeableMemo.Tests.ps1 (existing)
- R-038 | CR-2 verdicts, edges, costs, and order of all recorded runs are unchanged | P0-T2, P2-T2 | TEST: BlastRadius.HistoricalRuns.Tests.ps1 (existing), with the byte comparison in remediation-after-blast-radius evidence
- R-039 | CR-2 the bundle copy is byte-identical | P2-T2, P3-T1 | TEST: test_push_down_claude_resource_contracts.py (existing)
- R-040 | R1, DD-6 traced targets and the stop rule with at most one further pass | P0-T2, P1-T4, P2-T2 | NO-TEST: measurements and a process rule; both remediation-after artifacts show the figures and the decision
- R-041 | AC-1, AC-3, AC-21 policy files, assertions, allowlist, and size tiers unchanged | P3-T2 | NO-TEST: diff properties; remediation-coverage-and-scope evidence
- R-042 | AC-19, AC-22 coverage and one clean loop | P3-T1, P3-T2 | NO-TEST: gate results; the remediation-final artifacts

## Write Set

- `tests/scripts/claude-hooks/EpicStateIsolation.SyntaxIndex.Helpers.ps1` (create)
- `tests/scripts/claude-hooks/EpicStateIsolation.HookReference.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.BlockContext.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.Compliance.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/EpicStateIsolation.Discovery.Helpers.ps1` (modify)
- `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.SyntaxIndex.Tests.ps1` (create)
- `tests/scripts/claude-lib/blast-radius/BlastRadiusSpeedFirst.ModuleReadOnly.Tests.ps1` (create)
- `.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` (modify)
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1` (modify)
