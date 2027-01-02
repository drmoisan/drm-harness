#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    One pull request command for each text through the pull request author gate (issue #1367), rows
    PA-01 to PA-04.

.DESCRIPTION
    Rule G4 of the issue #1367 spec: after the existing checks admit a text, it is denied when it
    holds more than one create or edit command and one of them is a create or carries a body. The
    mocks supply a body file, a matching receipt, and a passing preflight, so each first command is
    admitted on its own.

    The command reader joins two backslashes before a line break and the next line to the command
    before them, so the gate reads one command in such a text and rule G4 does not apply. The PA-04
    rows are the texts of this kind that the existing body check denies. They keep that denial.

    No row starts a process, runs git or gh, or writes a file; every text is data for the decision
    function.
#>

BeforeDiscovery {
    $lf = "`n"
    $create = 'gh pr create --title t --body-file artifacts/pr_body_12.md'
    $bodyEdit = 'gh pr edit 5 --body-file artifacts/pr_body_12.md'
    $labelEdit = 'gh pr edit 5 --add-label l'
    $otherLabelEdit = 'gh pr edit 6 --add-label l'
    $newRow = { param([string] $Name, [string] $Text) @{ Name = $Name; Text = $Text } }
    $pairs = [ordered]@{
        'two creates'                = @($create, $create)
        'create, then label edit'    = @($create, $labelEdit)
        'label edit, then create'    = @($labelEdit, $create)
        'create, then body edit'     = @($create, 'gh pr edit 6 --body y')
        'body edit, then label edit' = @($bodyEdit, $otherLabelEdit)
        'label edit, then body edit' = @($labelEdit, $bodyEdit)
        'title edit, then --body'    = @('gh pr edit 5 --title t', 'gh pr edit 6 --body y')
        'title edit, then --body=y'  = @('gh pr edit 5 --title t', 'gh pr edit 6 --body=y')
        'body edit, then other edit' = @($bodyEdit, 'gh pr edit 6 --body-file artifacts/pr_body_12.md')
    }
    $script:PairRows = @(
        foreach ($name in $pairs.Keys) { & $newRow "$name, semicolon" ($pairs[$name] -join '; ') }
    )
    $script:InlineBodyRows = @(
        foreach ($name in 'title edit, then --body', 'title edit, then --body=y') { & $newRow "$name, 2 before LF" ($pairs[$name] -join "\\$lf") }
    )
    $script:UnreadRows = @(
        & $newRow 'edit with a variable command word and a body' "gh pr edit 5 --title t; `$GH pr edit 6 --body y"
        & $newRow 'create with a variable command word after a create' "$create; `$GH pr create --fill"
        & $newRow 'option between pr and edit' "$create; `$GH pr -R o/r edit 6"
    )
    $script:AdmittedRows = @(
        & $newRow 'create alone' $create
        & $newRow 'body edit alone' $bodyEdit
        & $newRow 'label edit alone' $labelEdit
        & $newRow 'other label edit alone' $otherLabelEdit
        & $newRow 'title edit alone' 'gh pr edit 5 --title t'
        & $newRow 'two label edits' "$labelEdit; $otherLabelEdit"
        & $newRow 'two title edits' 'gh pr edit 5 --title t; gh pr edit 6 --title u'
        & $newRow 'push, then create' "git push && $create"
        & $newRow 'create, then view' "$create && gh pr view 1"
        & $newRow 'create whose title names a command' "gh pr create --title 'pr create tool' --body-file artifacts/pr_body_12.md"
        & $newRow 'two label edits with variable command words' '$GH pr edit 5 --add-label l; $GH pr edit 6 --add-label l'
    )
}

Describe 'enforce-pr-author-skill one command for each text (issue #1367)' {
    BeforeAll {
        $script:UnderTest = (Resolve-Path "$PSScriptRoot/../../../.claude/hooks/enforce-pr-author-skill.ps1").Path
        . $script:UnderTest
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/EpicScopeResolution.psm1')).Path -ErrorAction Stop
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/orchestrator-state/OrchestratorState.psm1')).Path -ErrorAction Stop
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeItemResolution.psm1')).Path -ErrorAction Stop
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1')).Path -ErrorAction Stop
        Mock Get-EpicScopeCheckpointText -ModuleName EpicScopeResolution { $null }
        Mock Get-OrchestratorStateCheckpoint -ModuleName OrchestratorState { $null }
        Mock Get-WorktreeItemCheckpointText -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
        Register-EpicStateBaselineMock -Seam 'Get-CleanupWorktreeManifestContent' -Surface 'Claude'
        Mock Get-PrAuthorCheckpointContent { $null }
        Mock Get-PrContextArtifactExistence { $true }
        Mock Invoke-OrchestratorStatePreflight { @{ HasErrors = $false; ErrorText = '' } }
        Mock Get-PrAuthorReceiptContent { $null }
        Mock Get-PrBodyFileBytes { [byte[]]@(0x41) }
        Mock Get-PrContextSummaryLastWriteUtc { [DateTime]::Parse('2026-06-24T12:00:00Z').ToUniversalTime() }
        Mock Resolve-PrAuthorWorktreeTarget { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/synthetic-worktrees/session-1367'; ReasonCode = $null; Detail = 'session root' } }

        function Invoke-PullRequestGate {
            <#
            .SYNOPSIS
                Return the decision of the gate for one command text, and its reason.
            #>
            [CmdletBinding()]
            param([Parameter(Mandatory)][string] $Command)

            $decision = Invoke-PrAuthorSkillDecision -ToolInputRaw (@{ tool_name = 'Bash'; tool_input = @{ command = $Command } } | ConvertTo-Json -Compress -Depth 5)
            return [pscustomobject]@{ Decision = [string]$decision.hookSpecificOutput.permissionDecision; Reason = [string]$decision.hookSpecificOutput.permissionDecisionReason }
        }
    }

    BeforeEach {
        # The body is the single byte 0x41; the receipt holds its SHA-256 and is newer than the summary.
        Mock Get-PrAuthorReceiptContent { '{"number":12,"sha256":"559aead08264d5795d3909718cdd05abd49572e84fe55590eef31a88a08fdffd","created_at":"2026-06-24T12:00:05Z"}' }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It 'PA-01 denies <Name>' -ForEach $script:PairRows {
        $result = Invoke-PullRequestGate -Command $Text

        $result.Decision | Should -Be 'deny'
        $result.Reason | Should -BeLike 'PR_AUTHOR_SKILL_BLOCKED: PR_AUTHOR_MULTIPLE_COMMANDS: *must be submitted on its own*'
    }

    It 'PA-02 admits <Name>' -ForEach $script:AdmittedRows {
        $result = Invoke-PullRequestGate -Command $Text

        $result.Decision | Should -Be 'allow' -Because $result.Reason
    }

    It 'PA-03 counts the written words of <Name>' -ForEach $script:UnreadRows {
        $result = Invoke-PullRequestGate -Command $Text

        $result.Decision | Should -Be 'deny'
        $result.Reason | Should -BeLike 'PR_AUTHOR_SKILL_BLOCKED: PR_AUTHOR_MULTIPLE_COMMANDS: *'
    }

    It 'PA-04 denies the inline body of <Name>' -ForEach $script:InlineBodyRows {
        $result = Invoke-PullRequestGate -Command $Text

        $result.Decision | Should -Be 'deny'
        $result.Reason | Should -BeLike 'PR_AUTHOR_SKILL_BLOCKED: *'
        $result.Reason | Should -Not -BeLike '*PR_AUTHOR_MULTIPLE_COMMANDS*'
    }
}
