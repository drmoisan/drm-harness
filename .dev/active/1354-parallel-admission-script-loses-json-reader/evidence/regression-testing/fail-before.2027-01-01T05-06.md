Timestamp: 2027-01-01T05-06
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/hook-command-invocation.Issue824.Tests.ps1 tests/scripts/claude-lib/docs/DocsInventory.Tests.ps1 tests/scripts/claude-lib/docs/DocsInventorySnapshot.Tests.ps1 tests/scripts/claude-lib/docs/DocsValidation.Tests.ps1 tests/scripts/dev-tools/Get-ReviewFindingReport.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- unchanged TARGET (sha256 b018db01873c2ff2f4e6b694d70d99aa6ad6df5ddf25df641d8f39f313f3c36c); workers=4; runner reported exit code=1, wall-clock 110.5 s
- tests: 259; passed 257; failed 2 (shard 1: 15/0, shard 2: 13/0, shard 3: 28/0, shard 4: 201/2); shards 1-3 exit 0, shard 4 exit 2
- failure: Get-ReviewFindingReport.ps1 entry.RE-SAMPLE prints a sample for seed 0 and reads no label file
- failure: Get-ReviewFindingReport.ps1 entry.RE-SAMPLE prints a sample for seed 5 and reads no label file
- both: Read-ReviewFindingSource expected 0 times with filter { $Path }, called once with -Root 'given'
- shard-files.json: shard 4 selected hook-command-invocation.Issue824.Tests.ps1 then Get-ReviewFindingReport.Tests.ps1 (both files in one shard)
