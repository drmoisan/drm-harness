# CI log and local reproduction evidence (issue #1368)

Timestamp: 2027-01-01T19-31
Command: gh api --allow-escape-sequences repos/drmoisan/drm-harness/actions/jobs/<job id>/logs for jobs 164688442245 and 164530592962; gh run view for runs 53182208976 and 53131826180; sh SCRATCH/issue-1368-run.sh
EXIT_CODE: 0
Output Summary: Two failing steps with one trigger (the runner has no registered PSGallery) and two mechanisms. The occurrence reported on head a13f4ce3b of PR #1363 is run 53182208976 itself, so the record holds two occurrences, not three.

## Run 53182208976, job 164688442245 (poshqc / PowerShell QC shard 2), head a13f4ce3b, image windows-2025-vs2026

Step "Install PoshQC tooling" of `.github/workflows/_poshqc.yml`, which calls `Install-PoshQCTools`.

```text
2027-01-01T18:43:34.2728031Z Import-Module "WORKSPACE/scripts/powershell/PoshQC/PoshQC.psm1"
2027-01-01T18:43:34.2728524Z Install-PoshQCTools
2027-01-01T18:43:34.9211594Z shell: pwsh.EXE -command ". '{0}'"
2027-01-01T18:43:34.9212060Z ##[endgroup]
2027-01-01T18:43:41.7981464Z PSGallery not found; registering.
2027-01-01T18:43:44.7616797Z Missing option value for: '-source'
2027-01-01T18:43:44.8133919Z NuGet.Commands.CommandException: Missing option value for: '-source'
2027-01-01T18:43:44.8134936Z    at NuGet.CommandLine.CommandLineParser.ExtractOptions(ICommand command, IEnumerator`1 argsEnumerator)
2027-01-01T18:43:44.8136041Z    at NuGet.CommandLine.CommandLineParser.ParseCommandLine(IEnumerable`1 commandLineArgs)
2027-01-01T18:43:44.8137378Z    at NuGet.CommandLine.Program.MainCore(String workingDirectory, String[] args, IEnvironmentVariableReader environmentVariableReader)
2027-01-01T18:43:44.8798984Z PSScriptAnalyzer 1.25.0 already present.
2027-01-01T18:43:45.1121326Z Installing Pester 6.2.0 (CurrentUser scope)...
2027-01-01T18:43:49.9153301Z Pester 6.2.0 installed.
2027-01-01T18:43:49.9656688Z ##[error]Process completed with exit code 1.
```

## Run 53131826180, job 164530592962 (harness-self-test / powershell-reference / PowerShell QC), push to main, image windows-2025-vs2026 20261213.340.1

Step "Install Pester and PSScriptAnalyzer" of `.github/workflows/harness-powershell.yml`, which runs inline commands and does not call `Install-PoshQCTools`. No registration was attempted.

```text
2027-01-01T11:29:37.0651333Z Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
2027-01-01T11:29:37.0652005Z Install-Module -Name Pester -RequiredVersion 6.2.0 -Scope CurrentUser -Force -SkipPublisherCheck
2027-01-01T11:29:37.0652751Z Install-Module -Name PSScriptAnalyzer -RequiredVersion 1.25.0 -Scope CurrentUser -Force
2027-01-01T11:29:37.0721444Z shell: pwsh.EXE -command ". '{0}'"
2027-01-01T11:29:37.0721955Z ##[endgroup]
2027-01-01T11:30:43.2011185Z Set-PSRepository: RUNNER_TEMP\fad7b9aa-6c13-4ca5-baf6-0c8054a2392a.ps1:2
2027-01-01T11:30:43.2013133Z Line |
2027-01-01T11:30:43.2014099Z    2 |  Set-PSRepository -Name PSGallery -InstallationPolicy Trusted
2027-01-01T11:30:43.2015537Z      |  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
2027-01-01T11:30:43.2016651Z      | No repository with the name 'PSGallery' was found.
2027-01-01T11:30:43.2447341Z ##[error]Process completed with exit code 1.
```

## Source of the native exit code

Read from PowerShellGet 2.2.6, the version installed with PowerShell 7 on the local host. End block of `Register-PSRepository.ps1`. Under `-Default`, `$Name` and `$SourceLocation` are not bound, so nuget.exe receives an empty `-source` value:

```powershell
if ($nugetCmd) {
    $nugetSourceExists = nuget sources list | where-object { $_.Trim() -in $SourceLocation }
    if (!$nugetSourceExists) {
        nuget sources add -name $Name -source $SourceLocation
    }
}
```

The PowerShellGet version on the runner image is not stated in the log.

## Local reproduction (PowerShell 7 on Linux, injected seams, no network, no install)

The step text was run as `pwsh -command ". '<file>'"` with the GitHub `shell: pwsh` prefix and suffix (`$ErrorActionPreference = 'stop'` and `if ((Test-Path -LiteralPath variable:\LASTEXITCODE)) { exit $LASTEXITCODE }`).

| Case | Process exit |
|---|---|
| Registration seam runs a native command that exits 1; both modules reported present | 1 (defect reproduced) |
| The same, with the global LASTEXITCODE set to 0 after Install-PoshQCTools returned | 0 |
| Registration seam throws; both modules reported present | 1 (a second way the step fails with the modules present) |

PSScriptAnalyzer 1.25.0 with the PoshQC settings reports no finding for `$global:LASTEXITCODE = 0` or for `Set-Variable -Name LASTEXITCODE -Scope Global -Value 0`.
