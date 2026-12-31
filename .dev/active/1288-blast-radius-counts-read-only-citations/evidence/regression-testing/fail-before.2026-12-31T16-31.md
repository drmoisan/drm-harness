# Fail-before evidence (issue #1288)

Timestamp: 2026-12-31T16-31
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1 tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.WriteSetReproduction.Tests.ps1 tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.PrecedenceGate.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Run on the tree before the P2-T1 fix: 57 passed, 12 failed.
- Failing ([expect-fail]) cases, each reporting "Expected <path list>, but got $null" because Get-BlastRadiusReadOnlyPath has no write-set branch:
- Write-set read-only derivation: derives a path cited only in an Update task body; derives a path cited only in plan prose; ends the section at a level-1 heading; keeps a path equal to a write-set entry written; keeps a glob radius entry that overlaps a literal write-set entry written; keeps a literal radius path covered by a glob write-set entry written; never derives the feature-folder glob; ignores a trailing create, modify, or delete parenthetical; parses CRLF plan text the same as LF text; returns write-set paths in RadiusPath order without repeats.
- Write-set reproduction of issue 1288: schedules the three items without an edge when each plan carries a write set.
- Invoke-ParallelAdmission precedence gate subcommands: access-paths derives read paths from a plan write set.
- Passing as designed before the fix: the eight falls back to the title heuristic cases, serializes the three items when no plan carries a write set, keeps blast_radius.paths unchanged when a write set is added, access-paths exits 1 with the failure prefix for an unreadable plan path, and every pre-existing case.
