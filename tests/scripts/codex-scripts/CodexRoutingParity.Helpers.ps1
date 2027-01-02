<#
    Comparison and wrapper functions of the Resolve-CodexRouting.Parity suites (issue #1376), moved from
    Resolve-CodexRouting.Parity.Tests.ps1. Functions only: the file sets no variable and runs no command
    when it is dot-sourced in BeforeAll. The caller sets the script variables RepoRoot and PwshPath.
#>

function ConvertTo-ParityText {
    <#
        Applies the parity normalization: CRLF to LF, trailing whitespace stripped.
    #>
    param([AllowNull()][AllowEmptyString()][string] $Text)

    if ($null -eq $Text) {
        return ''
    }
    return $Text.Replace("`r`n", "`n").TrimEnd()
}

function Test-ParsedJsonEqual {
    <#
        Compares two values produced by ConvertFrom-Json -AsHashtable key by key.
    #>
    param([AllowNull()] $Expected, [AllowNull()] $Actual)

    if ($null -eq $Expected -or $null -eq $Actual) {
        return ($null -eq $Expected -and $null -eq $Actual)
    }
    if ($Expected -is [System.Collections.IDictionary]) {
        if ($Actual -isnot [System.Collections.IDictionary] -or $Expected.Count -ne $Actual.Count) {
            return $false
        }
        foreach ($key in $Expected.Keys) {
            if (-not $Actual.Contains($key) -or -not (Test-ParsedJsonEqual $Expected[$key] $Actual[$key])) {
                return $false
            }
        }
        return $true
    }
    if ($Expected -is [string] -or $Actual -is [string]) {
        return ($Expected -is [string] -and $Actual -is [string] -and $Expected -ceq $Actual)
    }
    if ($Expected -is [System.Collections.IEnumerable]) {
        $left = @($Expected)
        $right = @($Actual)
        if ($left.Count -ne $right.Count) {
            return $false
        }
        for ($index = 0; $index -lt $left.Count; $index++) {
            if (-not (Test-ParsedJsonEqual $left[$index] $right[$index])) {
                return $false
            }
        }
        return $true
    }
    return ($Expected.GetType() -eq $Actual.GetType() -and $Expected -eq $Actual)
}

function Assert-CorpusOutcome {
    <#
        Asserts one wrapper outcome against its corpus record.
    #>
    param(
        [Parameter(Mandatory)][hashtable] $Record,
        [Parameter(Mandatory)][int] $ExitCode,
        [AllowNull()][AllowEmptyString()][string] $Stdout,
        [AllowNull()][AllowEmptyString()][string] $Stderr
    )

    $normalized = ConvertTo-ParityText $Stdout
    $ExitCode | Should -Be $Record.expected_exit -Because "stderr was '$Stderr'"
    if ($Record.expected_exit -eq 0) {
        $normalized | Should -BeExactly $Record.expected_stdout
        $expectedObject = $Record.expected_stdout | ConvertFrom-Json -AsHashtable
        $actualObject = $normalized | ConvertFrom-Json -AsHashtable
        Test-ParsedJsonEqual $expectedObject $actualObject | Should -BeTrue
        return
    }
    $normalized | Should -BeNullOrEmpty
    if ($Record.expected_exit -eq 1) {
        ([string]$Stderr).Contains([string]$Record.expected_stderr_contains) |
            Should -BeTrue -Because "stderr '$Stderr' must contain the Python message"
    } else {
        $Stderr | Should -Match 'error:'
    }
}

function Invoke-WrapperProcess {
    <#
        Runs a wrapper through pwsh -NoProfile -File, passing each corpus
        token through ProcessStartInfo.ArgumentList.
    #>
    param([Parameter(Mandatory)][string] $WrapperPath, [Parameter(Mandatory)][AllowEmptyCollection()][AllowEmptyString()][string[]] $Argv)

    $startInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $startInfo.FileName = $script:PwshPath
    $startInfo.ArgumentList.Add('-NoProfile')
    $startInfo.ArgumentList.Add('-File')
    $startInfo.ArgumentList.Add($WrapperPath)
    foreach ($token in $Argv) {
        $startInfo.ArgumentList.Add($token)
    }
    $startInfo.WorkingDirectory = $script:RepoRoot
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $startInfo.UseShellExecute = $false

    $process = [System.Diagnostics.Process]::Start($startInfo)
    $stdout = $process.StandardOutput.ReadToEnd()
    $stderr = $process.StandardError.ReadToEnd()
    $process.WaitForExit()
    return [pscustomobject]@{ ExitCode = $process.ExitCode; Stdout = $stdout; Stderr = $stderr }
}

function Invoke-WrapperEntryInProcess {
    <#
        Runs a wrapper's own entry block in the Pester session, capturing the
        console streams with StringWriter instances restored in finally.
    #>
    param([Parameter(Mandatory)][string] $WrapperPath, [Parameter(Mandatory)][AllowEmptyCollection()][AllowEmptyString()][string[]] $Argv)

    $originalOut = [System.Console]::Out
    $originalError = [System.Console]::Error
    $outWriter = [System.IO.StringWriter]::new()
    $errorWriter = [System.IO.StringWriter]::new()
    try {
        [System.Console]::SetOut($outWriter)
        [System.Console]::SetError($errorWriter)
        & $WrapperPath @Argv
        $exitCode = $LASTEXITCODE
    } finally {
        [System.Console]::SetOut($originalOut)
        [System.Console]::SetError($originalError)
    }
    return [pscustomobject]@{ ExitCode = $exitCode; Stdout = $outWriter.ToString(); Stderr = $errorWriter.ToString() }
}
