# CI results on the pull request head (AC-17, AC-18)

Timestamp: 2027-01-02T05-01
Command: gh pr checks 1379 --json bucket,name,state,link,workflow; gh run view 53250003215 --json jobs; gh api repos/drmoisan/drm-harness/actions/jobs/<job id>/logs
EXIT_CODE: 0
Output Summary:
- Head bce1c8b9579149ea3406b7d27de48d70ef1e9d92, CI run 53250003215 (pull_request): success. 38 checks pass, 4 skipped (harness-self-test python, typescript, dotnet-modern, dotnet-legacy). ci_gate conclusion success.
- Run duration: 2027-01-02T04:46:00Z to 05:00:03Z, 14 min 3 s.
- AC-17: "poshqc / PowerShell QC static" (job 164904964060) succeeded; its log prints "PSScriptAnalyzer passed: no findings" for the repository, "Already formatted" lines for the format step, and "Leak scan: 1081 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures." The test stage is "poshqc / PowerShell QC" (job 164907076880), which succeeded.
- AC-18: poshqc static, shards 1 to 6, integration lane, and the aggregating job succeeded; harness-self-test powershell-reference (job 164905358616) and powershell-copy (job 164905358657) succeeded on image windows-2025-vs2026.

## Limit of this evidence

The logs of the eleven poshqc and harness PowerShell jobs contain no "PSGallery not found" line and no warning from the new registration, trust, or install paths. These jobs ran with PSGallery already registered. This run shows no regression. It does not prove the fix for a runner without a registered PSGallery; the fail-before and pass-after unit runs are that proof.
