Set-StrictMode -Version Latest

# Time-limit contract of every CI job (issue #1370). The job set starts at .github/workflows/ci.yml and follows local
# workflow calls, so a new job or a new called workflow is checked without an edit here. Workflows are read in place.

BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'HarnessSelfTestWorkflow.Helpers.ps1')
    $script:WorkflowRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../../.github/workflows')).ProviderPath
    $script:MaximumMinutes = 15

    # Returns the lines of one workflow: an in-memory replacement when it is given, otherwise the committed file.
    $script:ReadWorkflow = {
        param([string] $Name, [hashtable] $Replacement)
        $text = if ($Replacement.ContainsKey($Name)) { $Replacement[$Name] } else { Get-Content -Raw -LiteralPath (Join-Path -Path $script:WorkflowRoot -ChildPath $Name) }
        , [string[]] $text.Replace("`r`n", "`n").Split("`n")
    }

    # Follows ci.yml and returns the checked jobs, the jobs without a valid limit, and the skipped files. A harness-*.yml
    # file is skipped, because it ships to destination repositories and a limit would change their CI.
    $script:GetReport = {
        param([hashtable] $Replacement = @{})
        $queue = [System.Collections.Generic.Queue[string]]::new()
        $seen = [System.Collections.Generic.HashSet[string]]::new()
        $jobs = [System.Collections.Generic.List[string]]::new()
        $findings = [System.Collections.Generic.List[string]]::new()
        $skipped = [System.Collections.Generic.SortedSet[string]]::new([System.StringComparer]::Ordinal)
        $queue.Enqueue('ci.yml')
        while ($queue.Count -gt 0) {
            $name = $queue.Dequeue()
            if (-not $seen.Add($name)) { continue }
            if ($name -clike 'harness-*.yml') { $null = $skipped.Add($name); continue }
            $lines = & $script:ReadWorkflow $name $Replacement
            foreach ($job in (Get-HstwKeyMap -Block (Get-HstwBlock -Line $lines -Header 'jobs:') -Indent 2).Keys) {
                $keys = Get-HstwKeyMap -Block (Get-HstwJob -Line $lines -Job $job) -Indent 4
                if ($keys.Contains('uses') -and $keys['uses'] -match '^\./\.github/workflows/(?<file>[^/\s]+)$') { $queue.Enqueue($Matches['file']) }
                if (-not $keys.Contains('runs-on')) { continue }
                $jobs.Add("$name/$job")
                $limit = if ($keys.Contains('timeout-minutes')) { [string] $keys['timeout-minutes'] } else { '' }
                if ($limit -notmatch '^[1-9]\d{0,2}$' -or [int] $limit -gt $script:MaximumMinutes) { $findings.Add("$name/$job") }
            }
        }
        [pscustomobject]@{ Job = $jobs.ToArray(); Finding = $findings.ToArray(); Skipped = @($skipped) }
    }
}

Describe 'CI job time limits (issue #1370)' {
    It 'TL01-EVERY-JOB-HAS-LIMIT gives every job reached from ci.yml a limit from 1 to 15 minutes' {
        $report = & $script:GetReport

        $report.Finding -join ', ' | Should -BeExactly '' -Because 'a job without timeout-minutes can run for 360 minutes'
        foreach ($job in 'ci.yml/changes', '_poshqc.yml/poshqc-shard', '_poshqc.yml/poshqc-linux-hooks', '_harness-self-test.yml/verify', '_shell-coverage.yml/shell-coverage') {
            $report.Job | Should -Contain $job -Because 'the search must reach jobs of called workflows'
        }
    }

    It 'TL02-MISSING-LIMIT-DETECTED reports <Case>' -ForEach @(
        @{ Case = 'a removed limit'; File = '_build-check.yml'; Find = "    timeout-minutes: 15`n"; Put = ''; Expected = '_build-check.yml/build-check' }
        @{ Case = 'a limit above 15 minutes'; File = '_build-check.yml'; Find = 'timeout-minutes: 15'; Put = 'timeout-minutes: 16'; Expected = '_build-check.yml/build-check' }
        @{ Case = 'a limit that is not a whole number'; File = '_build-check.yml'; Find = 'timeout-minutes: 15'; Put = 'timeout-minutes: 0.5'; Expected = '_build-check.yml/build-check' }
        @{ Case = 'a new job without a limit'; File = 'ci.yml'; Find = "jobs:`n"; Put = "jobs:`n  added-job:`n    runs-on: ubuntu-latest`n`n"; Expected = 'ci.yml/added-job' }
    ) {
        $committed = (& $script:ReadWorkflow $File @{}) -join "`n"
        $changed = $committed.Replace($Find, $Put)
        $changed | Should -Not -BeExactly $committed

        $report = & $script:GetReport @{ $File = $changed }

        $report.Finding -join ', ' | Should -BeExactly $Expected
    }

    It 'TL03-HARNESS-EXCEPTION skips exactly the harness workflows, which ship to destination repositories' {
        $report = & $script:GetReport
        $report.Skipped -join ',' | Should -BeExactly 'harness-dotnet.yml,harness-powershell.yml,harness-python.yml,harness-typescript.yml' -Because 'a limit in these files would change CI in destination repositories'
    }
}
