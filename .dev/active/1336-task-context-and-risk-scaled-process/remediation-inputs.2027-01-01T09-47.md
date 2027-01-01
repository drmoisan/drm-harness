# Remediation Inputs: Task context and risk-scaled process (Issue #1336)

Timestamp: 2027-01-01T09-47
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1336
Base: main
Head: ebff44390c5b043c9e0ce4887d97b4d726e219c4
Source: CI run 53119834073 on pull request #1361

Remediation plan target: `.dev/active/1336-task-context-and-risk-scaled-process/remediation-plan.2027-01-01T09-47.md`

## Finding CI1

Severity: Blocking
Remediability: autonomous
Finding-Scope: contained

- Failing check: `poshqc / PowerShell QC static`, step `Analyze PowerShell`
- Failing job: https://github.com/drmoisan/drm-harness/actions/runs/53119834073/job/164492531983
- Observed: PSScriptAnalyzer reported 12 issues, all `PSUseLiteralInitializerForHashtable`: the three `[System.Collections.Hashtable]::new($ordinalNames)` constructions in `Test-BatchBudgetLargePathRoute` of `enforce-batch-budget-route.ps1`, in each of its four copies.
- Required: zero analyzer findings in the four copies, without a suppression and without `@{}`, which is case-insensitive. The ordinal, case-sensitive name comparison and every route decision stay as they are. The four copies stay identical.

Verified facts for the fix, on PSScriptAnalyzer 1.25.0:

- `[hashtable]::new([System.StringComparer]::Ordinal)` is also reported by the rule. The files on main that use it carry a `SuppressMessageAttribute` for it, so that spelling alone does not correct the finding.
- `[System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)` is not reported. Reading a missing key through the PowerShell index returns null under strict mode, as the hashtable does, and `Count` behaves the same.

## Why the Local Gates Reported No Finding

The host has the same rule version, and a direct `Invoke-ScriptAnalyzer` call on the file reports the three findings. `Invoke-PoshQCAnalyze` and `Invoke-PoshQCFormat` discover files through `Get-PoshQCFile` in `PoshQC.FileDiscovery.psm1`, whose enumeration is `Get-ChildItem -Recurse` without `-Force`. On Linux a folder whose name starts with a dot is hidden, so every PowerShell file below `.claude/` and `.codex/`, and below their bundle copies, is skipped. Windows runners do not treat these folders as hidden. Every local PoshQC format and analyzer figure of this issue therefore excluded those files.

The discovery defect exists on main, is outside the file inventory of this issue, and is not corrected in this cycle. This cycle's gate must analyze and format-check the changed files below dot folders directly and say so in its evidence.

A direct analyzer run over all 26 PowerShell files that the branch changes reported findings only in the four copies named above.

## Do Not Do

- Do not change `PoshQC.FileDiscovery.psm1`, the analyzer settings, or any other file outside the four copies, their tests, ledger entry 0020 and its patch, and this feature folder.
- Do not rewrite history.
