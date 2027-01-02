Set-StrictMode -Version Latest

# Workflow-invariant suite for .github/workflows/_poshqc.yml (issue #743).
#
# Location note: the Pester runner discovers tests only under the roots declared in
# scripts/powershell/PoshQC/settings/pester.runsettings.psd1 ('scripts',
# 'tests/powershell', 'tests/scripts'), so this file lives under 'tests/scripts/workflows/'
# beside VerifyPublishedReleasesWorkflow.Tests.ps1.
#
# The workflow is read from disk as text and partitioned into job blocks: a job begins at a
# line of exactly two spaces, an identifier, and a colon under the top-level 'jobs:' key, and
# runs to the line before the next job start. No YAML parser module is imported, and no
# external process, temporary file, or network call is made.

Describe '_poshqc.yml workflow invariants' {
    BeforeAll {
        $workflowPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../../.github/workflows/_poshqc.yml')).Path
        $workflowLines = @(Get-Content -LiteralPath $workflowPath)

        $jobLines = @{}
        $inJobs = $false
        $current = $null
        foreach ($line in $workflowLines) {
            if ($line -match '^jobs:[ \t]*$') {
                $inJobs = $true
                continue
            }
            if (-not $inJobs) {
                continue
            }
            if ($line -match '^\S') {
                break
            }
            if ($line -match '^ {2}(?<JobId>[A-Za-z0-9_-]+):[ \t]*$') {
                $current = [System.Collections.Generic.List[string]]::new()
                $jobLines[$Matches['JobId']] = $current
                continue
            }
            if ($null -ne $current) {
                $current.Add($line)
            }
        }

        $script:JobText = @{}
        foreach ($jobId in $jobLines.Keys) {
            $script:JobText[$jobId] = ($jobLines[$jobId] -join "`n")
        }

        # Issue #953 (CR-7): returns the reasons a poshqc job text fails to gate on the static and shard job
        # results. An empty result means the gate step reads both results, compares each with 'success' under
        # -or, exits 1, carries no step-level if condition other than the issue #962 run-heavy gate, and precedes the completeness and merge steps.
        $script:GetResultGateViolation = {
            param([string] $JobText)
            $steps = [System.Collections.Generic.List[object]]::new()
            foreach ($line in ($JobText -split "`n")) {
                if ($line -match '^ {6}- name:[ \t]*(?<Name>.+?)[ \t]*$') {
                    $steps.Add([pscustomobject]@{ Name = $Matches['Name']; Body = [System.Collections.Generic.List[string]]::new() })
                } elseif ($steps.Count -gt 0) {
                    $steps[$steps.Count - 1].Body.Add($line)
                }
            }

            $gateIndex = -1
            for ($index = 0; $index -lt $steps.Count; $index++) {
                $body = $steps[$index].Body -join "`n"
                if ($body.Contains('${{ needs.poshqc-static.result }}') -and $body.Contains('${{ needs.poshqc-shard.result }}')) {
                    $gateIndex = $index
                    break
                }
            }
            if ($gateIndex -lt 0) {
                return 'no step reads both needs.poshqc-static.result and needs.poshqc-shard.result'
            }

            $gate = $steps[$gateIndex].Body -join "`n"
            $violations = [System.Collections.Generic.List[string]]::new()
            foreach ($required in @('$staticResult = ''${{ needs.poshqc-static.result }}''', '$shardResult = ''${{ needs.poshqc-shard.result }}''', 'if ($staticResult -ne ''success'' -or $shardResult -ne ''success'') {')) {
                if (-not $gate.Contains($required)) {
                    $violations.Add("the gate step does not contain: $required")
                }
            }
            if ($gate -notmatch '(?m)^ +exit 1[ \t]*$') {
                $violations.Add('the gate step does not exit 1')
            }
            if ($gate -match '(?m)^ {8}if:' -and $gate -notmatch '(?m)^ {8}if:[ \t]*\$\{\{ inputs\.run-heavy \}\}[ \t]*$') {
                $violations.Add('the gate step carries a step-level if condition')
            }
            $names = @($steps | ForEach-Object { $_.Name })
            foreach ($laterStep in @('Verify shard completeness', 'Merge PowerShell shard coverage')) {
                $laterIndex = [array]::IndexOf($names, $laterStep)
                if ($laterIndex -le $gateIndex) {
                    $violations.Add("the gate step does not precede the '$laterStep' step")
                }
            }
            $violations
        }

        # Issue #1370: returns the non-blank, trimmed lines of the runner step of a job; exactly one step calls the runner.
        $script:GetRunnerStep = {
            param([string] $JobText)
            $steps = @(($JobText -split '(?m)^ {6}- name:') | Where-Object { $_ -match 'Invoke-PoshQCParallelTest' })
            $steps.Count | Should -Be 1 -Because 'exactly one step runs the tests'
            @($steps[0] -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        }
        $script:GetRunnerCall = {
            param([string] $JobText)
            $calls = @(& $script:GetRunnerStep $JobText | Where-Object { $_ -match 'Invoke-PoshQCParallelTest' })
            $calls.Count | Should -Be 1 -Because 'the step calls the runner once'
            $calls[0]
        }

        # Issue #1307: the three lines that read the suffixes of every excluded lane from the repository policy.
        # Both the shard job and the integration lane job must hold them, so neither names a suffix itself.
        $script:LanePolicyLine = @(
            '. ./.claude/hooks/test-execution-policy.ps1'
            '$policy = Get-TestExecutionPolicy -ReadText { Get-Content -Raw -LiteralPath config/test-execution-policy.json }'
            '$laneSuffixes = [string[]] @(Get-TestExecutionExcludedLane -Policy $policy | ForEach-Object { $_.Lane[''fileNameSuffixes''] })'
        )
    }

    It 'declares exactly the poshqc, poshqc-integration-lane, poshqc-linux-hooks, poshqc-shard, and poshqc-static jobs' {
        (@($script:JobText.Keys | Sort-Object) -join ',') | Should -BeExactly 'poshqc,poshqc-integration-lane,poshqc-linux-hooks,poshqc-shard,poshqc-static'
    }

    It 'keeps the poshqc job as the PowerShell QC merge job on windows-latest after the static, shard, and integration lane jobs' {
        $job = $script:JobText['poshqc']
        $job | Should -Match '(?m)^ {4}name:[ \t]*PowerShell QC[ \t]*$'
        $job | Should -Match '(?m)^ {4}runs-on:[ \t]*windows-latest[ \t]*$'
        $job | Should -Match '(?m)^ {4}needs:[ \t]*\[[ \t]*poshqc-static[ \t]*,[ \t]*poshqc-shard[ \t]*,[ \t]*poshqc-integration-lane[ \t]*\][ \t]*$'
        $job | Should -Match 'Test-PoshQCLaneCompleteness -ShardManifest' -Because 'this function also runs Test-PoshQCShardCompleteness over the shard manifests (issue #1307)'
        $job | Should -Match 'Merge-PoshQCCoverageReport'
        $job | Should -Match '(?m)^ +name:[ \t]*poshqc-test-results[ \t]*$'
    }

    It 'runs the poshqc-linux-hooks job on ubuntu-latest under its check name' {
        $job = $script:JobText['poshqc-linux-hooks']
        $job | Should -Match '(?m)^ {4}name:[ \t]*PowerShell hook suites \(Linux\)[ \t]*$'
        $job | Should -Match '(?m)^ {4}runs-on:[ \t]*ubuntu-latest[ \t]*$'
    }

    It 'grants the poshqc-linux-hooks job read-only repository contents' {
        $job = $script:JobText['poshqc-linux-hooks']
        $job | Should -Match '(?m)^ {4}permissions:[ \t]*\n {6}contents:[ \t]*read[ \t]*$'
    }

    It 'limits the poshqc-linux-hooks TestPath to the two hook-suite folders' {
        $call = & $script:GetRunnerCall $script:JobText['poshqc-linux-hooks']
        $list = [regex]::Match($call, '-TestPath @\(([^)]*)\)')
        $list.Success | Should -BeTrue
        $folders = @([regex]::Matches($list.Groups[1].Value, "'([^']+)'") | ForEach-Object { $_.Groups[1].Value })
        ($folders -join ',') | Should -BeExactly 'tests/scripts/claude-hooks,tests/scripts/codex-hooks'
    }

    It 'fails the poshqc-linux-hooks job on a failed test and collects no coverage' {
        $job = $script:JobText['poshqc-linux-hooks']
        $call = & $script:GetRunnerCall $job
        $call | Should -Match ' -WorkerCount 3( |$)'
        $call | Should -Match ' -FilesPerBatch 500( |$)'
        $call | Should -Not -Match '-Coverage'
        (& $script:GetRunnerStep $job)[-1] | Should -BeExactly 'exit $result.ExitCode'
        $job | Should -Not -Match 'Invoke-PoshQCTest'
    }

    It 'uploads the poshqc-linux-hooks JUnit result under a distinct artifact name' {
        $job = $script:JobText['poshqc-linux-hooks']
        $step = (& $script:GetRunnerStep $job) -join "`n"
        $step | Should -Match "if \(Test-Path -LiteralPath 'artifacts/pester/pester-junit\.xml'\) \{\nCopy-Item -LiteralPath 'artifacts/pester/pester-junit\.xml' -Destination 'artifacts/pester/pester-junit-linux-hooks\.xml'\n\}" -Because 'a missing merged file must not hide the failure'
        @([regex]::Matches($step, 'Copy-Item')).Count | Should -Be 1
        $job | Should -Match '(?m)^ +path:[ \t]*artifacts/pester/pester-junit-linux-hooks\.xml[ \t]*$'
        $job | Should -Match '(?m)^ +name:[ \t]*poshqc-linux-hook-test-results[ \t]*$'
        $job | Should -Not -Match '(?m)^ +name:[ \t]*poshqc-test-results[ \t]*$'
    }

    It 'runs the poshqc-shard job as a six-shard matrix that does not cancel sibling shards (issues #953 and #1190)' {
        $job = $script:JobText['poshqc-shard']
        $job | Should -Match '(?m)^ {6}fail-fast:[ \t]*false[ \t]*$'
        $job | Should -Match '(?m)^ {8}shard:[ \t]*\[1, 2, 3, 4, 5, 6\][ \t]*$'
        $job | Should -Match '(?m)^ {4}runs-on:[ \t]*windows-latest[ \t]*$'
    }

    It 'runs the concurrent runner with the shard parameters and uploads the shard results even on failure (issues #953 and #1370)' {
        $job = $script:JobText['poshqc-shard']
        $call = & $script:GetRunnerCall $job
        $call | Should -Match ' -ShardIndex \$\{\{ matrix\.shard \}\} '
        $call | Should -Match ' -ShardFileListPath artifacts/pester/shard-files\.json( |$)'
        $call | Should -Match ' -WorkerCount 4( |$)'
        $call | Should -Not -Match '-FilesPerBatch'
        $call | Should -Not -Match '-TestPath'
        $job | Should -Not -Match 'Invoke-PoshQCTest'
        $job | Should -Match '(?m)^ +- name:[ \t]*Test PowerShell[ \t]*$'
        $job | Should -Match '(?m)^ {8}if:[ \t]*always\(\)[ \t]*\n {8}uses:[ \t]*actions/upload-artifact@'
        $job | Should -Match '(?m)^ +name:[ \t]*poshqc-test-results-shard-\$\{\{ matrix\.shard \}\}[ \t]*$'
    }

    It 'runs the format and analyze gates in the poshqc-static job (issue #953)' {
        $job = $script:JobText['poshqc-static']
        $job | Should -Match '(?m)^ {4}name:[ \t]*PowerShell QC static[ \t]*$'
        $job | Should -Match 'Invoke-PoshQCFormat -Root'
        $job | Should -Match 'Invoke-PoshQCAnalyze -Root'
        $job | Should -Not -Match 'Invoke-PoshQCTest'
    }

    It 'WF01-POSHQC-MERGE-JOB-RUNS-ALWAYS runs the poshqc merge job on every run outcome so a failed or cancelled shard run fails the check (issue #953, CR-7)' {
        $job = $script:JobText['poshqc']
        @([regex]::Matches($job, '(?m)^ {4}if:[ \t]*always\(\)[ \t]*$')).Count | Should -Be 1 -Because 'a skipped required check does not block a merge; always() runs the result gate step'
        $job | Should -Not -Match '(?m)^ {4}if:[ \t]*\$\{\{ !cancelled\(\) \}\}'
    }

    It 'WF02-POSHQC-RESULT-GATE-PRECEDES-MERGE fails the poshqc check unless the static and shard jobs succeeded (issue #953, CR-7)' {
        $violations = @(& $script:GetResultGateViolation $script:JobText['poshqc'])
        ($violations -join '; ') | Should -BeExactly '' -Because 'the gate step is the only link between a failed shard and the poshqc / PowerShell QC check'
    }

    It 'WF03-RESULT-GATE-CHECK-DETECTS-MUTATIONS reports a removed, weakened, non-exiting, or moved gate step (issue #953, CR-7)' {
        # Arrange: every mutation is applied to an in-memory copy of the committed poshqc job text.
        $job = $script:JobText['poshqc']
        $gateBlock = [regex]::Match($job, '(?s) {6}- name:[ \t]*Require the static and shard jobs to succeed\n.*?(?= {6}- name:)').Value
        $gateBlock | Should -Not -BeNullOrEmpty -Because 'the committed poshqc job contains the gate step'
        $mutations = [ordered]@{
            removed  = $job.Replace($gateBlock, '')
            weakened = $job.Replace('-ne ''success'' -or $shardResult', '-ne ''success'' -and $shardResult')
            noExit   = $job.Replace('exit 1', 'exit 0')
            moved    = $job.Replace($gateBlock, '') + "`n" + $gateBlock.TrimEnd("`n")
        }

        # Act / Assert
        foreach ($name in $mutations.Keys) {
            $mutations[$name] | Should -Not -BeExactly $job -Because "the $name mutation changes the job text"
            @(& $script:GetResultGateViolation $mutations[$name]).Count | Should -BeGreaterThan 0 -Because "the $name mutation must be reported"
        }
    }

    It 'WF04-SHARD-COUNT-FROM-MATRIX passes strategy.job-total as the shard count and lists shard indices 1..N (issue #953, CR-11)' {
        $job = $script:JobText['poshqc-shard']
        $job | Should -Match '-ShardIndex \$\{\{ matrix\.shard \}\} -ShardCount \$\{\{ strategy\.job-total \}\}'
        $matrixLines = @($job -split "`n" | Where-Object { $_ -match '^ {8}shard:[ \t]*\[' })
        $matrixLines.Count | Should -Be 1
        $indices = @([regex]::Matches($matrixLines[0], '\d+') | ForEach-Object { [int] $_.Value })
        $indices.Count | Should -BeGreaterThan 1
        ($indices -join ',') | Should -BeExactly ((1..$indices.Count) -join ',') -Because 'shard indices must be 1..N, and strategy.job-total supplies N'
    }

    It 'WF05-MERGE-LOOPS-DERIVE-SHARD-COUNT reads the shard count from the shard 1 manifest instead of a literal (issue #953, CR-11)' {
        $job = $script:JobText['poshqc']
        $job | Should -Not -Match '\b1\.\.\d'
        $job | Should -Match '(?m)^ +\$shardCount = \[int\] \(Get-Content -Raw -LiteralPath artifacts/shards/poshqc-test-results-shard-1/shard-files\.json \| ConvertFrom-Json\)\.shardCount[ \t]*$'
        @([regex]::Matches($job, '1\.\.\$shardCount')).Count | Should -Be 2
    }

    It 'WF06-LEAK-SCAN-STEP runs Invoke-PoshQCLeakScan in poshqc-static right after Analyze PowerShell, with no continue-on-error and no step-level if (issue #1096)' {
        # Arrange: split the poshqc-static job into steps, each with its own body.
        $steps = [System.Collections.Generic.List[object]]::new()
        foreach ($line in ($script:JobText['poshqc-static'] -split "`n")) {
            if ($line -match '^ {6}- name:[ \t]*(?<Name>.+?)[ \t]*$') {
                $steps.Add([pscustomobject]@{ Name = $Matches['Name']; Body = [System.Collections.Generic.List[string]]::new() })
            } elseif ($steps.Count -gt 0) {
                $steps[$steps.Count - 1].Body.Add($line)
            }
        }
        $names = @($steps | ForEach-Object { $_.Name })

        # Act
        $scanIndex = [array]::IndexOf($names, 'Scan Pester tests for leaked state')
        $analyzeIndex = [array]::IndexOf($names, 'Analyze PowerShell')

        # Assert
        $scanIndex | Should -BeGreaterThan -1 -Because 'poshqc-static carries the leak-scan step'
        $scanIndex | Should -Be ($analyzeIndex + 1) -Because 'the scan follows Analyze PowerShell'
        $body = $steps[$scanIndex].Body -join "`n"
        $body | Should -Match '(?m)^ +Invoke-PoshQCLeakScan -Root "\$\{\{ github\.workspace \}\}"[ \t]*$'
        $body | Should -Match '(?m)^ {8}shell:[ \t]*pwsh[ \t]*$'
        $body | Should -Not -Match '(?m)^ {8}continue-on-error:'
        $body | Should -Not -Match '(?m)^ {8}if:'
    }

    It 'WF07-DURATION-BELOW-JOB-LIMIT ends the runner of <_> before the job limit (issue #1370)' -ForEach @('poshqc-shard', 'poshqc-linux-hooks') {
        $job = $script:JobText[$_]
        $limits = @([regex]::Matches($job, '(?m)^ {4}timeout-minutes:[ \t]*(\d+)[ \t]*$'))
        $limits.Count | Should -Be 1
        $duration = [regex]::Match((& $script:GetRunnerCall $job), ' -DurationLimitMinutes (\d+)( |$)')
        $duration.Success | Should -BeTrue
        [int] $duration.Groups[1].Value | Should -BeGreaterThan 0
        [int] $duration.Groups[1].Value | Should -BeLessThan ([int] $limits[0].Groups[1].Value) -Because 'the step must print the child logs before the job is cancelled'
    }

    It 'WF08-FAILURE-LOGS-AND-EXIT prints both logs of each child of <_> that did not exit 0 and ends with the runner exit code (issue #1370)' -ForEach @('poshqc-shard', 'poshqc-linux-hooks') {
        $lines = & $script:GetRunnerStep $script:JobText[$_]
        $call = [array]::FindIndex([string[]] $lines, [Predicate[string]] { param($line) $line.StartsWith('$result = Invoke-PoshQCParallelTest ') })
        $call | Should -BeGreaterThan -1
        ($lines[$call..($lines.Count - 1)] -join "`n").Contains((@(
                    'foreach ($child in @($result.Shards | Where-Object { $_.ExitCode -ne 0 })) {'
                    'foreach ($log in $child.LogPath, "$($child.LogPath).err") {'
                    'Write-Output "--- $log"'
                    'if (Test-Path -LiteralPath $log) { Get-Content -LiteralPath $log -ErrorAction Continue }'
                    '}'
                    '}'
                ) -join "`n")) | Should -BeTrue
        $lines[-1] | Should -BeExactly 'exit $result.ExitCode'
        @($lines | Where-Object { $_ -match '^exit\b' }).Count | Should -Be 1
    }

    It 'WF09-LOG-ARTIFACTS uploads the child logs of <Job> as <Name> only when the job did not succeed (issue #1370)' -ForEach @(
        @{ Job = 'poshqc-shard'; Name = 'poshqc-shard-logs-${{ matrix.shard }}' }
        @{ Job = 'poshqc-linux-hooks'; Name = 'poshqc-linux-hook-logs' }
    ) {
        $steps = @(($script:JobText[$Job] -split '(?m)^ {6}- name:') | Where-Object { $_.Contains("name: $Name`n") })
        $steps.Count | Should -Be 1
        $steps[0] | Should -Match '(?m)^ {8}if:[ \t]*\$\{\{ !success\(\) \}\}[ \t]*$'
        $steps[0] | Should -Match 'uses:[ \t]*actions/upload-artifact@'
        $steps[0] | Should -Match '(?m)^ +artifacts/pester/parallel/shard-\*/shard\.log$'
        $steps[0] | Should -Match '(?m)^ +artifacts/pester/parallel/shard-\*/shard\.log\.err$'

        $pattern = [regex]::Match($script:JobText['poshqc'], '(?m)^ +pattern:[ \t]*(\S+)[ \t]*$').Groups[1].Value
        $pattern | Should -Not -BeNullOrEmpty
        $Name | Should -Not -BeLike $pattern -Because 'the merge job must not read the logs as shard results'
    }

    It 'WF10-AGGREGATOR-REQUIRES-LANE fails the poshqc check in its result gate step unless the lane job succeeded (issue #1307)' {
        # Arrange: the body of the result gate step.
        $gate = [regex]::Match($script:JobText['poshqc'], '(?s) {6}- name:[ \t]*Require the static and shard jobs to succeed\n.*?(?= {6}- name:)').Value

        # Assert
        $gate.Contains('$laneResult = ''${{ needs.poshqc-integration-lane.result }}''') | Should -BeTrue -Because 'the gate step must read the lane job result'
        $gate | Should -Match '(?m)^ +if \(\$laneResult -ne ''success''\) \{\n +exit 1\n +\}[ \t]*$'
    }

    It 'WF11-AGGREGATOR-MERGES-LANE downloads the lane artifact and adds its coverage report to the merge (issue #1307)' {
        $job = $script:JobText['poshqc']
        $job | Should -Match '(?m)^ {10}name:[ \t]*poshqc-test-results-integration-lane[ \t]*\n {10}path:[ \t]*artifacts/lane[ \t]*$'
        $job | Should -Match '(?m)^ +\$coverageXml = @\(1\.\.\$shardCount .+\) \+ @\(Get-Content -Raw -LiteralPath artifacts/lane/powershell-coverage\.xml\)[ \t]*$'
        $job | Should -Match '(?m)^ {12}artifacts/pester/pester-junit-integration-lane\.xml[ \t]*$'
    }

    It 'WF12-AGGREGATOR-VERIFIES-LANE-COMPLETENESS checks every discovered file and the test count across the shards and the lane (issue #1307)' {
        $job = $script:JobText['poshqc']
        $job | Should -Match '(?m)^ +\$laneManifest = Get-Content -Raw -LiteralPath artifacts/lane/lane-files\.json \| ConvertFrom-Json[ \t]*$'
        $job | Should -Match '(?m)^ +Test-PoshQCLaneCompleteness -ShardManifest \$manifests -LaneManifest \$laneManifest \| Out-Null[ \t]*$'
        $job | Should -Match '(?m)^ +\$discovery\.Run\.Path = \[string\[\]\] @\(\$laneManifest\.all\)[ \t]*$'
        $job | Should -Match '(?m)^ +\$shardTestCounts = @\(Get-ChildItem -LiteralPath artifacts/shards, artifacts/lane -Recurse -Filter pester-junit\.xml '
        $job | Should -Match 'Test-PoshQCShardTestCount'
    }

    It 'WF13-SHARD-EXCLUDES-LANE-FROM-POLICY excludes the suffixes of every excluded lane, read from the policy, and no tag (issue #1307)' {
        $job = $script:JobText['poshqc-shard']
        foreach ($line in $script:LanePolicyLine) { $job.Contains($line) | Should -BeTrue -Because "the shard job must hold: $line" }
        $job | Should -Match '(?m)^ +\$result = Invoke-PoshQCParallelTest -Root .+ -ExcludeTestFileSuffix \$laneSuffixes[ \t]*$'
        $job | Should -Not -Match '(?i)(?:integration|golden)\.tests\.ps1' -Because 'a literal suffix would differ from the policy after a policy edit'
        $job | Should -Not -Match '-ExcludeTag'
    }

    It 'WF14-LANE-JOB-SHAPE runs the lane job with coverage on windows-latest and uploads its own artifact (issue #1307)' {
        # Arrange: the cadence configuration names the unit shard jobs and the unit JUnit artifacts.
        $job = $script:JobText['poshqc-integration-lane']
        $job | Should -Not -BeNullOrEmpty -Because 'the workflow declares the poshqc-integration-lane job'
        $cadence = Get-Content -Raw -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../../config/test-cadence.json') | ConvertFrom-Json

        # Assert
        $job | Should -Match '(?m)^ {4}name:[ \t]*PowerShell QC integration lane[ \t]*$'
        $job | Should -Match '(?m)^ {4}runs-on:[ \t]*windows-latest[ \t]*$'
        $job | Should -Match '(?m)^ {4}timeout-minutes:[ \t]*15[ \t]*$'
        $job | Should -Match '(?m)^ {4}if:[ \t]*\$\{\{ inputs\.run-heavy \}\}[ \t]*$'
        $job | Should -Not -Match '-DisableCoverage'
        $job | Should -Match '(?m)^ {8}if:[ \t]*always\(\)[ \t]*\n {8}uses:[ \t]*actions/upload-artifact@'
        $job | Should -Match '(?m)^ {10}name:[ \t]*poshqc-test-results-integration-lane[ \t]*$'
        foreach ($file in 'pester-junit.xml', 'powershell-coverage.xml', 'lane-files.json') {
            $job.Contains("            artifacts/pester/$file") | Should -BeTrue -Because "the lane artifact must hold $file"
        }
        @($cadence.suites.pester.junitArtifacts) | Should -Not -BeNullOrEmpty
        @($cadence.suites.pester.junitArtifacts) | Should -Not -Contain 'poshqc-test-results-integration-lane'
        foreach ($prefix in @($cadence.suites.pester.jobNamePrefixes)) {
            'poshqc / PowerShell QC integration lane'.StartsWith($prefix, [System.StringComparison]::Ordinal) | Should -BeFalse -Because "the diagnostic reads the jobs that start with '$prefix' as unit shards"
        }
    }

    It 'WF15-LANE-SELECTS-FROM-POLICY runs only the files with a suffix of an excluded lane, read from the same policy (issue #1307)' {
        $job = $script:JobText['poshqc-integration-lane']
        foreach ($line in $script:LanePolicyLine) { "$job".Contains($line) | Should -BeTrue -Because "the lane job must hold: $line" }
        $job | Should -Match '(?m)^ +Invoke-PoshQCTest -Root .+ -IncludeTestFileSuffix \$laneSuffixes -LaneFileListPath artifacts/pester/lane-files\.json '
        $job | Should -Not -Match '(?i)(?:integration|golden)\.tests\.ps1'
        $job | Should -Not -Match 'continue-on-error'
    }
}
