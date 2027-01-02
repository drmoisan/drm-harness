# Static baseline: powershell format (#1328)

Timestamp: 2027-01-02T06-55
Command: `Invoke-PoshQCFormat` with a non-writing WriteFile seam (check mode), and `Invoke-Formatter` with the PoshQC settings over every tracked PowerShell file that the PoshQC scan does not list
EXIT_CODE: 0
Output Summary: 0 findings: 1309 scanned files and 987 further tracked files (dot folders, bundles) need no formatting. No file was rewritten.

Head: 231e8b9bb
