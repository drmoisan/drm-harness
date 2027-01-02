#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract tests of the UX workflow library root module (issue #1326): exports, parameters,
    result shapes, help, and the static rules for files, clocks, and fixtures.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:LibraryRoot = Join-Path $script:RepoRoot '.claude/lib/ux-workflow'
    $script:Module = Import-Module (Join-Path $script:LibraryRoot 'UxWorkflow.psm1') -Force -PassThru -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')

    function Get-TokenMatch {
        # Return 'file: token' for each forbidden token found in the named files.
        param([string[]] $Path, [string[]] $Token)
        foreach ($file in $Path) {
            $text = Get-Content -LiteralPath $file -Raw
            foreach ($item in $Token) { if ($text.IndexOf($item, [System.StringComparison]::OrdinalIgnoreCase) -ge 0) { "$(Split-Path $file -Leaf): $item" } }
        }
    }
}

AfterAll {
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'UxWorkflow' {
    Context 'exports' {
        It '<Id>' -ForEach @(
            @{ Id = 'UxManifest'; Function = @('Get-UxApprovalManifestHash', 'Get-UxReceiptHash', 'New-UxApprovalManifest', 'Test-UxApprovalManifestCurrent') }
            @{ Id = 'UxApprovalRecord'; Function = @('Test-UxApprovalRecord') }
            @{ Id = 'UxProfile'; Function = @('Get-UxApplicationProfile') }
            @{ Id = 'UxGateState'; Function = @('Get-UxGateState', 'Read-UxGateState', 'Get-UxInvalidatedGates', 'Test-UxGateReadiness') }
            @{ Id = 'UxBlockedReason'; Function = @('Get-UxBlockerClassification') }
            @{ Id = 'UxResumption'; Function = @('Get-UxResumptionReport') }
        ) {
            @($Function | Where-Object { $script:Module.ExportedFunctions.Keys -cnotcontains $_ }) | Should -BeNullOrEmpty
        }

        It 'contract-function-set' {
            $script:Module.ExportedFunctions.Keys | Sort-Object | Should -BeExactly @(
                'Get-UxApplicationProfile', 'Get-UxApprovalManifestHash', 'Get-UxBlockerClassification', 'Get-UxGateState', 'Get-UxInvalidatedGates', 'Get-UxReceiptHash'
                'Get-UxResumptionReport', 'New-UxApprovalManifest', 'Read-UxGateState', 'Test-UxApprovalManifestCurrent', 'Test-UxApprovalRecord', 'Test-UxGateReadiness'
            )
        }
    }

    Context 'parameters' {
        It '<Id>' -ForEach @(
            @{ Id = 'Get-UxApprovalManifestHash'; Mandatory = 'ByteReader ManifestPath'; Optional = '' }
            @{ Id = 'Get-UxReceiptHash'; Mandatory = 'ByteReader ReceiptPath'; Optional = '' }
            @{ Id = 'New-UxApprovalManifest'; Mandatory = 'ByteReader EvidencePaths Gate WorkflowSlug'; Optional = 'Penpot' }
            @{ Id = 'Test-UxApprovalManifestCurrent'; Mandatory = 'ByteReader ExpectedSha256 ManifestPath'; Optional = '' }
            @{ Id = 'Test-UxApprovalRecord'; Mandatory = 'ByteReader Clock ExpectedGate ExpectedOption ExpectedRepository ExpectedWorkflowSlug ManifestPath ReceiptLookup Record'; Optional = 'AllowFixture AtRecordTime' }
            @{ Id = 'Get-UxApplicationProfile'; Mandatory = 'ByteReader ProfileRoot SelectionPath'; Optional = '' }
            @{ Id = 'Get-UxGateState'; Mandatory = 'State'; Optional = 'Gate' }
            @{ Id = 'Read-UxGateState'; Mandatory = 'ByteReader StatePath'; Optional = 'Gate' }
            @{ Id = 'Get-UxInvalidatedGates'; Mandatory = 'ApprovalRecords ByteReader ChangedInputTags ChangedPaths State'; Optional = '' }
            @{ Id = 'Test-UxGateReadiness'; Mandatory = 'ByteReader Gate ManifestPath State'; Optional = 'Profile' }
            @{ Id = 'Get-UxBlockerClassification'; Mandatory = 'BlockedReason'; Optional = '' }
            @{ Id = 'Get-UxResumptionReport'; Mandatory = 'ByteReader Clock ReceiptLookup StatePath'; Optional = 'AllowFixture' }
        ) {
            # Arrange
            $common = [System.Management.Automation.PSCmdlet]::CommonParameters
            $parameter = @($script:Module.ExportedFunctions[$Id].Parameters.Values | Where-Object { $common -notcontains $_.Name })

            # Act
            $isMandatory = { @($_.Attributes | Where-Object { $_ -is [System.Management.Automation.ParameterAttribute] -and $_.Mandatory }).Count -gt 0 }
            $actualMandatory = @($parameter | Where-Object $isMandatory | ForEach-Object { $_.Name } | Sort-Object) -join ' '
            $actualOptional = @($parameter | Where-Object { -not (& $isMandatory) } | ForEach-Object { $_.Name } | Sort-Object) -join ' '

            # Assert
            $actualMandatory | Should -BeExactly $Mandatory
            $actualOptional | Should -BeExactly $Optional
        }
    }

    Context 'results' {
        It '<Id>' -ForEach @(
            @{ Id = 'New-UxApprovalManifest'; Property = 'Sha256 Text'; Call = { New-UxApprovalManifest -Gate G1 -WorkflowSlug fixture-checkout -EvidencePaths 'fixture-a' -ByteReader { , [byte[]](1, 2) } } }
            @{ Id = 'Test-UxApprovalManifestCurrent'; Property = 'ChangedPaths Current MissingPaths ReasonCodes'; Call = { Test-UxApprovalManifestCurrent -ManifestPath 'fixture-a' -ExpectedSha256 '' -ByteReader { $null } } }
            @{ Id = 'Test-UxApprovalRecord'; Property = 'Detail ReasonCode Valid'; Call = { Invoke-UxFixtureRecordCheck -Run (Get-UxFixtureRun) } }
            @{ Id = 'Get-UxApplicationProfile'; Property = 'Found NextAction Profile ReasonCode'; Call = { Get-UxApplicationProfile -SelectionPath 'fixture-a' -ProfileRoot 'fixture-b' -ByteReader { $null } } }
            @{ Id = 'Get-UxGateState'; Property = 'Gates PermittedScope'; Call = { Get-UxGateState -State (Get-UxFixtureState) } }
            @{ Id = 'Read-UxGateState'; Property = 'Found Gates NextAction PermittedScope ReasonCode'; Call = { Read-UxGateState -StatePath 'fixture-a' -ByteReader { $null } } }
            @{ Id = 'Get-UxInvalidatedGates'; Property = 'Corrections ReopenedGates StaleApprovals'; Call = { Get-UxInvalidatedGates -State (Get-UxFixtureState) -ApprovalRecords @() -ChangedInputTags @() -ChangedPaths @() -ByteReader { $null } } }
            @{ Id = 'Test-UxGateReadiness'; Property = 'NextAction Ready ReasonCodes'; Call = { Test-UxGateReadiness -State (Get-UxFixtureState) -Gate G1 -ManifestPath 'fixture-a' -ByteReader { $null } } }
            @{ Id = 'Get-UxResumptionReport'; Property = 'Blockers ChangedPaths Decisions MissingPaths NextAction PendingDecision RemainingQuestions Stage StaleGates TargetRefs'; Call = { Get-UxResumptionReport -StatePath 'fixture-a' -ByteReader (Get-UxFixtureReader -File @{ 'fixture-a' = Get-UxFixtureState }) -Clock (Get-UxFixtureClock) -ReceiptLookup { $null } } }
        ) {
            $result = & $Call
            @($result.PSObject.Properties.Name | Sort-Object) -join ' ' | Should -BeExactly $Property
        }
    }

    Context 'help' {
        BeforeAll { $script:HelpText = ((Get-Content -LiteralPath (Join-Path $script:LibraryRoot 'UxWorkflow.psm1') -Raw) -split '#>')[0] -replace '\s+', ' ' }

        It 'not-cryptographic-authentication' {
            $script:HelpText | Should -Match 'prevents an agent from fabricating an approval'
            $script:HelpText | Should -Match 'It is not cryptographic authentication'
        }

        It 'states-record-layout' {
            foreach ($path in '.dev/ux/<workflow-slug>/', 'brief.md', 'alternatives/', 'evidence/', 'approvals/<gate>-<sequence>.json', 'approvals/<gate>-<sequence>.manifest.json', 'corrections.md', 'handoff.md', '.dev/ux/application-profile.json') {
                $script:HelpText.Contains($path) | Should -BeTrue -Because "the help states $path"
            }
        }
    }

    Context 'static' {
        # The tokens are concatenated, so this file does not contain the text it scans for.
        # Invoke-UxImplementationHandoff.ps1 is omitted: a command-line entry script holds the default file
        # and clock seams, while the library modules stay free of them.
        It 'uses-no-direct-file-or-clock-api' {
            $file = @(Get-ChildItem -LiteralPath $script:LibraryRoot -File -Recurse | Where-Object { $_.Name -cne 'Invoke-UxImplementationHandoff.ps1' } | ForEach-Object { $_.FullName })
            $token = @(('Get-' + 'Content'), ('Set-' + 'Content'), ('Out-' + 'File'), ('Test-' + 'Path'), ('Get-' + 'Item'), ('Get-' + 'ChildItem'), ('New-' + 'Item'), ('IO.' + 'File'), ('Get-' + 'Date'), ('::' + 'Now'), ('::' + 'UtcNow'), ('::' + 'Today'))
            $file.Count | Should -BeGreaterThan 2
            Get-TokenMatch -Path $file -Token $token | Should -BeNullOrEmpty
        }

        It 'tests-use-no-temporary-file-or-system-clock' {
            $file = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter '*.ps1' -File | Where-Object { $_.Name -cne 'UxWorkflow.Tests.ps1' } | ForEach-Object { $_.FullName })
            $token = @(('New-' + 'TemporaryFile'), ('GetTemp' + 'Path'), ('GetTemp' + 'FileName'), ('Test' + 'Drive'), ('Get-' + 'Date'), ('::' + 'Now'), ('::' + 'UtcNow'))
            $file.Count | Should -BeGreaterThan 1
            Get-TokenMatch -Path $file -Token $token | Should -BeNullOrEmpty
        }
    }

    Context 'fixtures' {
        It 'every-factory-output-labeled' {
            # Arrange
            $run = Get-UxFixtureRun -Approved 'G1', 'G2' -WithPenpot
            $labeled = @($run.State) + @($run.Record.Values) + @($run.Receipt.Values) + @((Get-UxFixtureLookup -Receipt $run.Receipt.G1).Invoke($run.Receipt.G1.receipt_sha256, 'fixture-session-1'))
            $identifier = @($run.Record.Values.receipt.session) + @($run.Record.Values.option) + @($run.Receipt.Values.session) + @($run.State.workflow_slug, $run.State.repository)
            $penpot = Get-UxFixturePenpot
            $identifier += @($penpot.file_id, $penpot.page_id, $penpot.board_id)

            # Act
            $unlabeled = @($labeled | Where-Object { $_.fixture -isnot [bool] -or -not $_.fixture })
            $unprefixed = @($identifier | Where-Object { $_ -cnotlike 'fixture-*' })

            # Assert
            $labeled.Count | Should -Be 6
            $unlabeled | Should -BeNullOrEmpty
            $unprefixed | Should -BeNullOrEmpty
        }
    }
}
