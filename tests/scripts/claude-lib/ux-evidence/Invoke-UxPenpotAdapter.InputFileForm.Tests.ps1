#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Joint test of the preimplementation gates and the Penpot adapter for the input-file form (issue #1386, AC-6).

.DESCRIPTION
    The documented form is a .json file that holds one JSON object, in a folder under the temporary
    folder of the operating system, outside every registered worktree. Each row takes one file path
    from one variable, asks the unchanged gate of one runtime for its decision on the write, and
    then lets the adapter read the same path.

    Each gate is loaded in its own block, because both define the same function names. The worktree
    listing, the temporary root, the head branch, the merge state, the worktree lookup, and every
    checkpoint text come from memory: a reader returns only what the row supplies, and nothing
    otherwise. The file content is a labeled synthetic fixture, and no file is created.
#>

BeforeDiscovery {
    # Listing: plain, or under-temp (a second worktree under the temporary root). Session: feature or epic branch.
    $base = @{ Use = 'observation'; Tool = 'Write'; Listing = 'plain'; Ready = $false; Epic = $false; Session = 'bug/fixture'; Merge = $false }
    $row = {
        param([string] $Case, [hashtable] $Change)
        $value = $base.Clone()
        $value.Case = $Case
        foreach ($name in $Change.Keys) { $value[$name] = $Change[$name] }
        return $value
    }
    $epicSession = @{ Epic = $true; Session = 'epic/fixture-integration'; Code = 'target-unresolvable' }
    $admitted = @(
        & $row 'as an observation through Write with no checkpoint' @{}
        & $row 'through Write with a worktree under the temporary root and a ready checkpoint' @{ Listing = 'under-temp'; Ready = $true }
        & $row 'through Write in a feature worktree beside an epic checkpoint and with a ready checkpoint' @{ Epic = $true; Ready = $true }
    )
    $refused = @(
        & $row 'through Write with a worktree under the temporary root and no checkpoint' @{ Listing = 'under-temp' }
        & $row 'through Write in an epic scope with no single-feature checkpoint' $epicSession
        & $row 'through Write in an epic scope with a ready single-feature checkpoint' ($epicSession + @{ Ready = $true })
        & $row 'through Write in an epic scope with the ready epic checkpoint and a merge in progress' ($epicSession + @{ Merge = $true })
    )
    $script:AdmittedRow = @{
        Claude = $admitted + @(& $row 'as a payload through Write with no checkpoint' @{ Use = 'payload' })
        Codex  = $admitted + @(& $row 'through apply_patch with a ready checkpoint' @{ Tool = 'apply_patch'; Ready = $true })
    }
    $script:RefusedRow = @{
        Claude = $refused
        Codex  = $refused + @(& $row 'through apply_patch with no checkpoint' @{ Tool = 'apply_patch' })
    }
}

Describe 'Penpot input file form' -ForEach @(
    @{ Runtime = 'Claude'; HookFolder = '.claude/hooks' }
    @{ Runtime = 'Codex'; HookFolder = '.codex/hooks' }
) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
        $script:Adapter = Join-Path $script:RepoRoot '.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1'
        foreach ($name in 'UxEvidenceCapture', 'UxPenpotObservation', 'UxPenpotJournal') { Import-Module (Join-Path $script:RepoRoot ".claude/lib/ux-evidence/$name.psm1") -ErrorAction Stop }
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxCommon.psm1') -ErrorAction Stop
        . (Join-Path $PSScriptRoot 'UxPenpot.Fixtures.ps1')
        . (Join-Path $script:RepoRoot "$HookFolder/enforce-orchestration-preimplementation-gate.ps1")
        . (Join-Path $script:RepoRoot 'tests/scripts/claude-hooks/EpicStateIsolation.Baseline.Helpers.ps1')
        Register-EpicStateBaselineMock -Seam 'Get-EpicScopeCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeResolution.psm1')
        Register-EpicStateBaselineMock -Seam 'Get-CheckpointContent', 'Get-EpicCheckpointContent', 'Get-EpicScopeCheckpointText', 'Get-ParallelCheckpointContent', 'Get-WorktreeResolutionGitFileText' -Surface 'Codex'

        $script:SessionRoot = (Get-Location).Path.Replace('\', '/')
        $script:TemporaryRoot = '/synthetic-temp'
        $script:InputFile = "$($script:TemporaryRoot)/fixture-penpot-input/fixture-input.json"
        $script:ReadyCheckpoint = '{"issue-num":"1","feature-folder":".dev/active/1-fixture","route_id":"large","lifecycle_ready":true}'
        $script:ReadyEpic = '{"route_id":"epic","epic_feature_folder":"fixture-epic","epic_manifest_path":".dev/epics/fixture-epic/epic.md","integration_branch":"epic/fixture-integration","epic_issue_num":9,"features":[{"feature_folder":"1-fixture","merge_status":"merged"}]}'

        function Set-FixtureGateSeam {
            <# .SYNOPSIS Supply every gate input of one row from memory. #>
            [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Registers Pester mocks for one test only; it changes no system state.')]
            param([hashtable] $Row)
            $listing = "worktree $($script:SessionRoot)`nbranch refs/heads/$($Row.Session)`n"
            if ($Row.Listing -ceq 'under-temp') { $listing += "`nworktree $($script:TemporaryRoot)/fixture-worktree`nbranch refs/heads/fixture-other`n" }
            $script:Seam = @{
                Listing    = $listing
                Checkpoint = if ($Row.Ready) { $script:ReadyCheckpoint } else { '' }
                Epic       = if ($Row.Epic) { $script:ReadyEpic } else { $null }
                Head       = $Row.Session
                Merge      = $Row.Merge
            }
            Mock Get-OrchestrationGateWorktreeList { $script:Seam.Listing }
            Mock Get-OrchestrationGateTemporaryRoot { , [string[]] @($script:TemporaryRoot) }
            Mock Get-CheckpointContent { $script:Seam.Checkpoint }
            # The Claude gate reads the epic scope inside its module; the Codex gate holds the same functions itself.
            $module = if ($Runtime -ceq 'Claude') { @{ ModuleName = 'EpicScopeResolution' } } else { @{} }
            # The input file belongs to no worktree; every other path is in the session worktree.
            Mock Find-WorktreeResolutionRoot @module { if ($Path -like "$($script:TemporaryRoot)*") { $null } else { $script:SessionRoot } }
            Mock Get-EpicScopeCheckpointText @module { $script:Seam.Epic }
            Mock Get-EpicScopeWorktreeHeadBranch @module { $script:Seam.Head }
            Mock Test-EpicScopeMergeInProgress @module { $script:Seam.Merge }
            if ($Runtime -ceq 'Claude') {
                Mock Get-EpicScopeWorktreeHeadBranch { $script:Seam.Head }
                Mock Get-WorktreeRunCheckpointText { $null }
                Mock Resolve-WorktreeEpicTarget @module { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = $SessionRoot; ReasonCode = $null; Detail = 'fixture' } }
            }
        }

        function Get-FixtureGateDecision {
            <# .SYNOPSIS Return the permission decision and the reason of the gate for one write of the input file. #>
            param([string] $Tool, [string] $Path, [string] $Content)
            $toolInput = if ($Tool -ceq 'apply_patch') { @{ command = "*** Begin Patch`n*** Add File: $Path`n+$Content`n*** End Patch" } } else { @{ file_path = $Path; content = $Content } }
            # The Claude gate takes the envelope, and the Codex gate takes the mapped tool input.
            $payload = if ($Runtime -ceq 'Claude') { @{ tool_name = $Tool; tool_input = $toolInput } } else { $toolInput }
            $output = (Invoke-OrchestrationPreimplementationGateDecision -ToolInputRaw (ConvertTo-Json -InputObject $payload -Compress -Depth 5)).hookSpecificOutput
            return @{ Decision = $output['permissionDecision']; Reason = [string] $output['permissionDecisionReason'] }
        }

        function Assert-FixtureAdapterAcceptance {
            <# .SYNOPSIS Let the adapter read the input file at the given path, and assert that it took the content. #>
            param([string] $Use, [string] $Path, [string] $Content)
            $inputRead = @{ Path = [System.IO.Path]::GetFullPath($Path); Byte = [System.Text.Encoding]::UTF8.GetBytes($Content); Payload = $null }
            Mock Read-UxEvidenceBytes { if ($Path -ceq $inputRead.Path) { return , $inputRead.Byte } }
            Mock Get-UxPenpotNextAction { $inputRead.Payload = $Operation.payload; [pscustomobject]@{ Action = 'none'; Code = $null; Message = $null; OpId = $null; Marker = $null } }
            Mock -ModuleName UxPenpotJournal Read-UxPenpotJournalLine { return , [string[]] @() }
            Mock -ModuleName UxPenpotJournal Add-UxPenpotJournalLine { throw 'the fixture journal is not written' }
            $argument = if ($Use -ceq 'payload') {
                @{ Action = 'next'; SessionId = 'fixture-session'; FileId = 'fixture-file-0001'; PageId = 'fixture-page-0001'; BoardId = 'fixture-board-0001'; Kind = 'create'; PayloadPath = $Path }
            } else { @{ Action = 'capability'; ObservationPath = $Path } }

            $result = ConvertFrom-Json -InputObject ((& $script:Adapter -WorkflowSlug 'fixture-flow' @argument) -join "`n") -AsHashtable

            if ($Use -ceq 'payload') { $inputRead.Payload.shapes[0].name | Should -BeExactly 'fixture-shape' } else { $result.state | Should -BeExactly 'connected' }
        }

        function Get-FixtureContent {
            <# .SYNOPSIS Return the one-line JSON text of the fixture observation or payload. #>
            param([string] $Use)
            $value = if ($Use -ceq 'payload') { $script:PenpotPayload } else { Get-PenpotFixture 'connected' }
            return ConvertTo-Json -InputObject $value -Compress -Depth 8
        }
    }

    AfterEach { $global:LASTEXITCODE = 0 }

    AfterAll {
        Remove-Module -Name UxPenpotJournal, UxPenpotObservation, UxEvidenceCapture, UxCommon -Force -ErrorAction SilentlyContinue
    }

    It 'AC-6 the <Runtime> gate admits the .json file <Case> and the adapter accepts it' -ForEach $script:AdmittedRow[$Runtime] {
        $file = $script:InputFile
        $content = Get-FixtureContent -Use $Use
        Set-FixtureGateSeam -Row $_

        $gate = Get-FixtureGateDecision -Tool $Tool -Path $file -Content $content

        $gate.Decision | Should -BeExactly 'allow' -Because $gate.Reason
        Assert-FixtureAdapterAcceptance -Use $Use -Path $file -Content $content
    }

    It 'AC-6 the <Runtime> gate refuses the .json file <Case> and the adapter accepts it' -ForEach $script:RefusedRow[$Runtime] {
        $file = $script:InputFile
        $content = Get-FixtureContent -Use $Use
        Set-FixtureGateSeam -Row $_

        $gate = Get-FixtureGateDecision -Tool $Tool -Path $file -Content $content

        $gate.Decision | Should -BeExactly 'deny'
        $gate.Reason | Should -Match '^PREIMPLEMENTATION_GATE'
        if ($_['Code']) { $gate.Reason | Should -Match ([regex]::Escape($_['Code'])) } else { $gate.Reason | Should -Not -Match 'target-unresolvable' }
        Assert-FixtureAdapterAcceptance -Use $Use -Path $file -Content $content
    }
}
