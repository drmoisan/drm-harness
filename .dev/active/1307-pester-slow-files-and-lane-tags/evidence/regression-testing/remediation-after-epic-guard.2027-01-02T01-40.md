Timestamp: 2027-01-02T01-40
Command: SCRATCH scripts over the committed helper files: issue-1307-snap-epic.ps1, issue-1307-lists.ps1, issue-1307-trace-epic.ps1 (two traced runs, one profiled run); `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath <the two files>` without coverage
EXIT_CODE: 0
Output Summary: the epic guard snapshot is byte-identical; the traced sum falls from 78.68 s to 7.40 s (10.6-fold, target 8-fold met); the Discovery suite falls from 35.393 s to 6.988 s in the launcher (5.1-fold). One further pass was made. The R1 product stays above 60 s, so the measured residual is recorded below. The CI figure decides.

Local times are ratios only.

## Output identity

| Snapshot | Before | After |
|---|---|---|
| Epic guard, 456 suites, 20802 lines, census lines included | `16cbb566462e592acb10c4ba895c0607ac8b3d5dc550e4ee43c43246c5ad750f` | `16cbb566462e592acb10c4ba895c0607ac8b3d5dc550e4ee43c43246c5ad750f` |
| Report and finding lines of each traced run (SHA-256, first 16 digits) | `65ABF28D6C2304BD` | `65ABF28D6C2304BD` |

The list comparison of [P1-T2] was repeated on the final files, because subset lists are now selected from the list of their base kind: 22 kinds, 20064 comparisons, 545151 nodes, 0 differences.

## Traced figures (DD-6), seconds

The before figures of [P0-T2] were taken while the host load average was 6 to 10. The original helpers were therefore measured again at a load average of 3 to 4, next to the after runs. The ratio uses this second set, which is the less favorable one.

| Part | Before, [P0-T2] | Before, same load | After the implementation, before the further pass | After | Ratio (same load) |
|---|---|---|---|---|---|
| BeforeAll | 69.18 | 59.74 | 5.68 | 3.63 | 16.5 |
| AC-4 rows | 16.11 | 13.77 | 3.67 | 3.89 | 3.5 |
| AC-6 rows | 2.12 | 1.82 | 0.10 | 0.11 | 16.5 |
| AC-5 rows | 4.26 | 3.57 | 0.04 | 0.05 | 71 |
| Sum | 91.59 | 78.68 | 9.48 | 7.40 | 10.6 |

Each figure is the larger of two runs in a fresh process.

## R13 figures (launcher, no coverage, 2 workers, same selection), seconds

| Part of the Discovery suite | Before | Before the further pass | After | Ratio |
|---|---|---|---|---|
| Suite | 35.393 | 10.090 | 6.988 | 5.1 |
| Outside the cases (Describe BeforeAll) | 24.54 | 4.69 | 2.97 | 8.3 |
| AC-4 rows | 8.03 | 4.68 | 3.29 | 2.4 |
| AC-6 rows | 1.15 | 0.55 | 0.56 | 2.1 |
| AC-5 rows | 1.57 | 0.06 | 0.06 | 26 |
| Slowest case | 1.20 | 0.35 | 0.25 | 4.8 |

The suite had 937 cases before and has 939 after: the new SyntaxIndex suite adds one AC-4 and one AC-6 row.

## DD-6 decision

- The traced target (at least 8-fold) was met before the further pass.
- The decision input of rule R1 (slowest CI figure, multiplied by the local after time and divided by the local before time) was above 60 s after the implementation, so the one further pass was made inside the guard helper files. It reads files through System.IO.File, selects subset lists from the list of their base kind, builds the binding table with a native lookup, selects the commands of a block from one list, and shares the seam requirements between suites that name the same hooks.
- After that pass the same input is 65 s. It is a decision input and not a result. No further pass is made.
- The input uses runs without coverage, in which the fixed costs below weigh more than in CI, where the time follows the number of traced statements.

## Residual and its attribution (one profiled traced run, inclusive seconds, total 7.79)

- Get-EpicStateIsolationHookReference 2.94 (456 calls), of which Get-EpicStateIsolationRecordMap 1.72 and Get-EpicStateIsolationBindingTable 0.47
- Get-EpicStateSuiteState 1.74 (1151 calls), of which Get-EpicStateLoadedSourceClosure 1.05 (156 calls) and Get-EpicStateClosureSuccessor 0.88 (289 calls)
- Get-EpicStateSyntaxNode 1.44 (11429 calls)
- Get-EpicStateParsedSource 1.37 (2061 calls); parsing the 456 suite texts alone takes 0.79
- Get-EpicStateIsolationBlockContext 1.17 (2449 calls)
- Without the tracer, a second evaluation of all suites in one process takes 3.1 s and the first takes 5.4 s, so about 2.3 s is start-up compilation of the process.
