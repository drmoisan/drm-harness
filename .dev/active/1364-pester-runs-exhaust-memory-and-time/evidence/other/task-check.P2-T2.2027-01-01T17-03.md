# Task check P2-T2 (issue #1364)

Timestamp: 2027-01-01T17-03
Command: launcher `pester -TestPath tests/scripts/powershell/PoshQC tests/scripts/claude-skills/test-execution-policy/Invoke-PesterSuite.Tests.ps1 tests/scripts/claude-hooks/validate-feature-review-coverage-freshness.Tests.ps1`; launcher `pytest` on `test_poshqc_bundled_parity.py`
EXIT_CODE: 0
Output Summary: Pester 624 passed, 0 failed, 7 skipped, in 4.66 s (the same kind of selection took 102 to 112 s before); pytest 1 passed. CS01 passes now, and so does every other CS, PR, PS, and PM case. After the run, `artifacts/pester/` holds no merged coverage file.

- Format and analyzer on the changed files: no change, no finding.
- The first run failed in CS01, CS04, CS06, and CS09, because the fixture of the new test file cut the name `shard-files.json`. The fixture was corrected.
- One case was added to the inventory: CS11 covers the default deletion seam.

## Changed assertions in existing tests

| Case | Before | After | Reason |
|---|---|---|---|
| PR01 | the command has `-CoverageOutputPath '<shard>/powershell-coverage.xml'` and ends with `-DisableKoverageCopy` | the command ends exactly with `-DisableCoverage -CoveragePointPath '<points file>' -CoverageHitPath '<shard>/coverage-hits.tsv'` | a shard writes hits and no report (D5) |
| PR02 | reason text "coverage is merged by maximum hit count" | reason text "the report holds the union of the hits of all shards" | same expected value of 1; only the explanation changed |
| PR06 | fixture: malformed coverage XML of shard 2 | fixture: malformed hits file of shard 2; the title says "output" in place of "report" | same message, exit code 1, and nothing written |

PR03 to PR05, PR07 to PR11, and PS03, PS04, PS07, PS08 received new seams only.
