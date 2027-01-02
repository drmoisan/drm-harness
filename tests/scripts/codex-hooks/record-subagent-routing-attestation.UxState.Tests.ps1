#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests that the Codex routing attestation reads the receipts of ux-state.json (issue #1386, AC-1).

.DESCRIPTION
    The command function runs with the real attestation function and the checked-in profile
    ux-designer-c3. Every checkpoint, receipt, start envelope, head, and clock value is a synthetic
    fixture served from memory; the authority path, the existence test of a checkpoint, and the
    attestation write are replaced, so no file is created and no checkpoint is read from disk.
#>

BeforeDiscovery {
    $valid = @{ deployment_agent = 'ux-designer-c3'; model = 'gpt-6.1-sol'; model_reasoning_effort = 'high' }
    $script:UxStateRow = @(
        @{ Case = 'a valid receipt'; Receipt = @($valid); Text = $null; Expected = $true }
        @{ Case = 'no receipt'; Receipt = @(); Text = $null; Expected = $false }
        @{ Case = 'a receipt of another agent'; Receipt = @(@{ deployment_agent = 'ux-reviewer-c3'; model = 'gpt-6.1-sol'; model_reasoning_effort = 'high' }); Text = $null; Expected = $false }
        @{ Case = 'a receipt of another profile'; Receipt = @(@{ deployment_agent = 'ux-designer-c3'; model = 'gpt-6.1-sol'; model_reasoning_effort = 'low' }); Text = $null; Expected = $false }
        @{ Case = 'a receipt of another model'; Receipt = @(@{ deployment_agent = 'ux-designer-c3'; model = 'fixture-other-model'; model_reasoning_effort = 'high' }); Text = $null; Expected = $false }
        @{ Case = 'malformed text'; Receipt = @(); Text = '{fixture-not-json'; Expected = $false }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    $script:HookRoot = Join-Path $script:RepoRoot '.codex/hooks'
    . (Join-Path $script:HookRoot 'record-subagent-routing-attestation.ps1')

    function Get-FixtureCheckpointText {
        <# .SYNOPSIS Return the text of a fixture checkpoint that holds the given Codex routing receipts. #>
        param([AllowEmptyCollection()] [object[]] $Receipt)
        return ConvertTo-Json -Depth 5 -InputObject @{ fixture = $true; codex_model_routing_receipts = @($Receipt) }
    }
}

Describe 'Codex routing attestation: ux-state.json' {
    BeforeEach {
        $script:CheckpointText = @{}
        $script:Recorded = $null
        # Only the four checkpoint paths are replaced; the profile file of the repository is tested for real.
        Mock Test-Path { if ($LiteralPath -like '*-state.json') { $script:CheckpointText.ContainsKey([IO.Path]::GetFileName($LiteralPath)) } else { [IO.File]::Exists($LiteralPath) } }
        Mock Get-CodexAuthorityReceiptPath { 'memory-authority/fixture-root.json' }
        Mock Write-CodexSubagentAttestation { $script:Recorded = $Attestation; 'memory-authority/fixture-attestation.json' }
        $script:CommandParameters = @{
            RepositoryRoot = $script:RepoRoot
            ReadInput      = { '{"session_id":"fixture-session","turn_id":"fixture-turn","agent_id":"fixture-child","agent_type":"ux-designer-c3","model":"gpt-6.1-sol"}' }
            ReadCheckpoint = { param($Path) $script:CheckpointText[[IO.Path]::GetFileName($Path)] }
            ReadHead       = { @{ sha = 'a' * 40; exit_code = 0 } }
            GetNow         = { [datetimeoffset]'2026-07-10T15:00:00Z' }
        }
    }

    It 'AC-1 <Case> in ux-state.json gives routing_valid <Expected>' -ForEach $script:UxStateRow {
        $script:CheckpointText['ux-state.json'] = if ($null -ne $Text) { $Text } else { Get-FixtureCheckpointText -Receipt $Receipt }

        $result = Invoke-CodexSubagentAttestationCommand @script:CommandParameters

        $result.exit_code | Should -Be 0 -Because ([string] $result.stderr)
        $script:Recorded.routing_valid | Should -Be $Expected
        if ($Expected) { $result.stdout | Should -BeNullOrEmpty } else { $result.stdout | Should -Match 'MODEL_ROUTING_ATTESTATION' }
    }

    It 'AC-1 keeps the receipt of <File> over the one in ux-state.json' -ForEach @(
        @{ File = 'epic-planner-state.json' }
        @{ File = 'epic-orchestrator-state.json' }
        @{ File = 'orchestrator-state.json' }
    ) {
        $script:CheckpointText['ux-state.json'] = Get-FixtureCheckpointText -Receipt @{ deployment_agent = 'ux-designer-c3'; model = 'fixture-old-model'; model_reasoning_effort = 'high' }
        $script:CheckpointText[$File] = Get-FixtureCheckpointText -Receipt @{ deployment_agent = 'ux-designer-c3'; model = 'gpt-6.1-sol'; model_reasoning_effort = 'high' }

        $null = Invoke-CodexSubagentAttestationCommand @script:CommandParameters

        $script:Recorded.expected_model | Should -BeExactly 'gpt-6.1-sol'
        $script:Recorded.routing_valid | Should -BeTrue
    }
}
