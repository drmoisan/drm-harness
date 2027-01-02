Timestamp: 2027-01-01T20-08
Command: sh SCRATCH/issue-1367-qc.sh -Leak (branch-current PoshQC module: Invoke-PoshQCFormat with a non-writing WriteFile seam, Invoke-PoshQCAnalyze, Invoke-PoshQCLeakScan, each over the whole repository)
EXIT_CODE: 0
Output Summary:
- Format check: 1205 files read, 0 files the formatter would change. No file was written.
- Analyzer: "PSScriptAnalyzer passed: no findings", 0 findings.
- Leak scan: 1044 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.
- The run ended before the first change of this plan to a tracked or new file outside the feature folder.
