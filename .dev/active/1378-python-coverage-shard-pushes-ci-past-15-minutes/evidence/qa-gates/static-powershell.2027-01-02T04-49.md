Timestamp: 2027-01-02T04-49
Command: pwsh -NoProfile -File SCRATCH/issue-1378-ps-repo.ps1
EXIT_CODE: 0
Output Summary:
- Tree status before the run: clean. After the run: clean. The formatter changed no file.
- Invoke-PoshQCFormat -Root <repository>: exit 0; 0 files reformatted.
- Invoke-PoshQCAnalyze -Root <repository> (PSScriptAnalyzer 1.25.0): exit 0; 0 findings.
- Invoke-PoshQCLeakScan -Root <repository> (additional): exit 0; 0 failures.
