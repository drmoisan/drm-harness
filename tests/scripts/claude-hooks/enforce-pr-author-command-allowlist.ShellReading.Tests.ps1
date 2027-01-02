#Requires -Version 7.0
<#
.SYNOPSIS
    Pester tests for the shell reading in enforce-pr-author-command-allowlist.ps1 (issue #1382).

.DESCRIPTION
    The hook evaluates the command text and then its shell reading, and denies when either is denied.
    Every row is a pure string decision: no process, no temporary file, and no network access.
#>

BeforeAll {
    $script:HookPath = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../../.claude/hooks/enforce-pr-author-command-allowlist.ps1')).ProviderPath
    . $script:HookPath
}

Describe 'allowlist shell reading' {
    It 'denies a command that only the shell reading shows: <Case>' -ForEach @(
        @{ Case = 'an even run'; Command = "git log \\`nrm x" }
        @{ Case = 'a backslash before CRLF'; Command = "git log \`r`nrm x" }
        @{ Case = 'a comment that ends in a backslash'; Command = "git log # c\`nrm x" }
    ) {
        # The text alone is allowed, so the deny comes from the shell reading.
        Get-PrAuthorCommandSingleReadingReason -CommandText $Command | Should -BeNullOrEmpty
        $reason = Get-PrAuthorCommandAllowlistReason -CommandText $Command
        $reason | Should -BeLike "PR_AUTHOR_COMMAND_NOT_ALLOWED: the segment 'rm x' is rejected *"
        $reason | Should -BeLike '*`[Shell reading, issue #1382: *'
    }

    It 'allows <Case>, as the text alone is allowed' -ForEach @(
        @{ Case = 'a continued git log'; Command = "git log \`n --oneline" }
        @{ Case = 'a continued gh pr create'; Command = "gh pr create --title t \`n --body-file artifacts/pr_body_1.md" }
        @{ Case = 'two allowed commands that an even run separates'; Command = "git log \\`ngit rev-parse HEAD" }
        @{ Case = 'an empty command'; Command = '' }
    ) {
        Get-PrAuthorCommandAllowlistReason -CommandText $Command | Should -BeNullOrEmpty
    }

    It 'returns the deny of the text unchanged and evaluates no shell reading' {
        Mock ConvertTo-HookCommandShellReadingText { throw 'must not run' }
        $command = "rm x\\`ngit log"
        $reason = Get-PrAuthorCommandAllowlistReason -CommandText $command
        $reason | Should -BeExactly (Get-PrAuthorCommandSingleReadingReason -CommandText $command)
        Should -Invoke ConvertTo-HookCommandShellReadingText -Times 0 -Exactly
    }

    It 'evaluates one reading when the shell reading equals the text' {
        Mock Get-PrAuthorCommandSingleReadingReason { $null }
        Get-PrAuthorCommandAllowlistReason -CommandText 'git log' | Should -BeNullOrEmpty
        Should -Invoke Get-PrAuthorCommandSingleReadingReason -Times 1 -Exactly
    }

    It 'denies with the token first when the rewriter fails' {
        Mock ConvertTo-HookCommandShellReadingText { throw 'rewriter failed' }
        Get-PrAuthorCommandAllowlistReason -CommandText 'git log' | Should -BeExactly 'PR_AUTHOR_COMMAND_NOT_ALLOWED: the shell reading of the command (issue #1382) failed: rewriter failed'
    }

    It 'denies with the token first when the helper cannot be loaded' {
        # Arrange: run only the guarded load statement of the hook, with a directory that holds no helper.
        $tokens = $null; $parseErrors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:HookPath, [ref] $tokens, [ref] $parseErrors)
        $load = @($ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.TryStatementAst] -and $_.Extent.Text.Contains('hook-command-shell-reading.ps1') })
        $load.Count | Should -Be 1
        $statement = [scriptblock]::Create($load[0].Extent.Text.Replace('$PSScriptRoot', "'/no-such-directory-1382'"))
        $script:PrAuthorAllowlistShellReadingMissing | Should -BeFalse
        try {
            # Act
            . $statement
            $reason = Get-PrAuthorCommandAllowlistReason -CommandText 'git log'
        } finally {
            $missing = $script:PrAuthorAllowlistShellReadingMissing
            $script:PrAuthorAllowlistShellReadingMissing = $false
        }

        # Assert
        $missing | Should -BeTrue
        $reason | Should -BeLike 'PR_AUTHOR_COMMAND_NOT_ALLOWED: the helper hook-command-shell-reading.ps1 could not be loaded*'
    }
}
