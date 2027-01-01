#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of UxPenpotObservation.psm1 over labeled synthetic fixtures (issue #1329).

.DESCRIPTION
    Cases that need a live source change the source and fixture fields of a fixture in memory. They
    test the rule only and are no live Penpot result.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxPenpotObservation.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxCommon.psm1') -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxPenpot.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxPenpotObservation, UxEvidenceCapture, UxWorkflow, UxCommon -Force -ErrorAction SilentlyContinue
}

Describe 'ConvertTo-UxPenpotClassification' {
    It 'classifies the fixture <Name>' -ForEach @(
        @{ Name = 'connected'; Code = $null; Reason = $null }
        @{ Name = 'not-configured'; Code = 'PENPOT_NOT_CONFIGURED'; Reason = $null }
        @{ Name = 'configured-unauthenticated'; Code = 'PENPOT_DISCONNECTED'; Reason = 'no_session' }
        @{ Name = 'unverified'; Code = 'PENPOT_DISCONNECTED'; Reason = 'no_session' }
        @{ Name = 'disconnected-no-session'; Code = 'PENPOT_DISCONNECTED'; Reason = 'no_session' }
        @{ Name = 'tab-suspended'; Code = 'PENPOT_DISCONNECTED'; Reason = 'tab_suspended' }
        @{ Name = 'unsupported-operation'; Code = 'PENPOT_UNSUPPORTED_OPERATION'; Reason = $null }
        @{ Name = 'unknown-error'; Code = 'PENPOT_UNKNOWN_ERROR'; Reason = $null }
    ) {
        $result = ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture $Name)
        $result.Ok | Should -Be ($null -eq $Code)
        $result.Code | Should -BeExactly $Code
        $result.Reason | Should -BeExactly $Reason
        $result.Source | Should -BeExactly 'fixture'
    }

    It 'keeps the raw text of an unknown error' {
        $result = ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'unknown-error')
        $result.ErrorText | Should -BeExactly 'fixture: unexpected plugin failure 17'
        $result.Detail.error_text | Should -BeExactly 'fixture: unexpected plugin failure 17'
        $result.Detail.code | Should -BeExactly 'PENPOT_UNKNOWN_ERROR'
    }

    It 'does not accept <Name> as a success' -ForEach @(
        @{ Name = 'an absent ok'; Ok = $null; ErrorText = $null }
        @{ Name = 'ok as text'; Ok = 'true'; ErrorText = $null }
        @{ Name = 'ok with an error text'; Ok = $true; ErrorText = 'fixture: something failed' }
        @{ Name = 'the suspended phrase in another letter case'; Ok = $false; ErrorText = 'APPEARS TO BE SUSPENDED' }
    ) {
        (ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'connected' @{ ok = $Ok; error_text = $ErrorText })).Code | Should -BeExactly 'PENPOT_UNKNOWN_ERROR'
    }

    It 'does not accept prose as a success' {
        $result = ConvertTo-UxPenpotClassification -Observation 'The board was created successfully.'
        $result.Code | Should -BeExactly 'PENPOT_UNKNOWN_ERROR'
        $result.ErrorText | Should -BeExactly 'The board was created successfully.'
    }

    It 'treats an error_text that is <Name> as an error and keeps it as JSON text' -ForEach @(
        @{ Name = 'an empty list'; Value = @(); Text = '[]'; Code = 'PENPOT_UNKNOWN_ERROR' }
        @{ Name = 'a list with null'; Value = @($null); Text = '[null]'; Code = 'PENPOT_UNKNOWN_ERROR' }
        @{ Name = 'an object'; Value = @{ message = 'fixture: failed' }; Text = '{"message":"fixture: failed"}'; Code = 'PENPOT_UNKNOWN_ERROR' }
        @{ Name = 'an object with the suspended phrase'; Value = @{ message = 'fixture: the tab appears to be suspended' }; Text = '{"message":"fixture: the tab appears to be suspended"}'; Code = 'PENPOT_DISCONNECTED' }
        @{ Name = 'a list with the suspended phrase'; Value = @('fixture: the tab appears to be suspended'); Text = '["fixture: the tab appears to be suspended"]'; Code = 'PENPOT_DISCONNECTED' }
    ) {
        $result = ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'connected' @{ error_text = $Value })
        $result.Ok | Should -BeFalse
        $result.Code | Should -BeExactly $Code
        $result.ErrorText | Should -BeExactly $Text
    }

    It 'does not accept a tagging value that is <Name> as a success' -ForEach @(
        @{ Name = 'a list with unavailable'; Value = @('unavailable') }
        @{ Name = 'true'; Value = $true }
        @{ Name = 'an empty list'; Value = @() }
        @{ Name = 'Unavailable in another letter case'; Value = 'Unavailable' }
    ) {
        (ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'connected' @{ tagging = $Value })).Code | Should -BeExactly 'PENPOT_UNKNOWN_ERROR'
    }

    It 'accepts a null tagging value' {
        (ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'connected' @{ tagging = $null })).Ok | Should -BeTrue
    }

    It 'copies unavailable tagging into the record detail' {
        (ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'connected' @{ tagging = 'unavailable' })).Detail.tagging | Should -BeExactly 'unavailable'
        (ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'connected')).Detail.Count | Should -Be 0
    }

    Context 'source' {
        It 'records the fixture-guard file as a fixture although it claims a live source' {
            $fixture = Get-PenpotFixture 'fixture-guard'
            $fixture.source | Should -BeExactly 'live'
            (ConvertTo-UxPenpotClassification -Observation $fixture).Source | Should -BeExactly 'fixture'
        }

        It 'gives <Expected> for <Name>' -ForEach @(
            @{ Name = 'an absent source'; Source = $null; Fixture = $false; Expected = 'fixture' }
            @{ Name = 'the source LIVE'; Source = 'LIVE'; Fixture = $false; Expected = 'fixture' }
            @{ Name = 'a list with live'; Source = @('live'); Fixture = $false; Expected = 'fixture' }
            @{ Name = 'the source true'; Source = $true; Fixture = $false; Expected = 'fixture' }
            @{ Name = 'a fixture flag that is text'; Source = 'live'; Fixture = 'true'; Expected = 'fixture' }
            @{ Name = 'an unmarked source live'; Source = 'live'; Fixture = $false; Expected = 'live' }
        ) {
            (ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'connected' @{ source = $Source; fixture = $Fixture })).Source | Should -BeExactly $Expected
        }
    }
}

Describe 'Get-UxPenpotCapability' {
    It 'reports <State> for the fixture <Name>' -ForEach @(
        @{ Name = 'not-configured'; State = 'not_configured'; Code = 'PENPOT_NOT_CONFIGURED' }
        @{ Name = 'configured-unauthenticated'; State = 'configured_unauthenticated'; Code = $null }
        @{ Name = 'connected'; State = 'connected'; Code = $null }
        @{ Name = 'disconnected-no-session'; State = 'disconnected'; Code = 'PENPOT_DISCONNECTED' }
        @{ Name = 'tab-suspended'; State = 'disconnected'; Code = 'PENPOT_DISCONNECTED' }
        @{ Name = 'unverified'; State = 'unverified'; Code = $null }
        @{ Name = 'unknown-error'; State = 'unverified'; Code = 'PENPOT_UNKNOWN_ERROR' }
    ) {
        $report = Get-UxPenpotCapability -Observation (Get-PenpotFixture $Name)
        $report.State | Should -BeExactly $State
        $report.Code | Should -BeExactly $Code
    }

    It 'reports not_configured when there is no observation' {
        (Get-UxPenpotCapability -Observation $null).State | Should -BeExactly 'not_configured'
    }

    It 'does not report connected without a <_>' -ForEach 'file_id', 'page_id' {
        (Get-UxPenpotCapability -Observation (Get-PenpotFixture 'connected' @{ $_ = $null })).State | Should -BeExactly 'unverified'
    }
}

Describe 'Test-UxPenpotScope' {
    It 'accepts the observed target' {
        (Test-UxPenpotScope -Observation (Get-PenpotFixture 'connected') -Target $script:PenpotTarget).Ok | Should -BeTrue
    }

    It 'refuses the scope-mismatch fixture' {
        $result = Test-UxPenpotScope -Observation (Get-PenpotFixture 'scope-mismatch') -Target $script:PenpotTarget
        $result.Ok | Should -BeFalse
        $result.Code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
        $result.Message | Should -Match 'file_id'
    }

    It 'refuses a different <_>' -ForEach 'file_id', 'page_id', 'board_id' {
        (Test-UxPenpotScope -Observation (Get-PenpotFixture 'connected' @{ $_ = 'fixture-other' }) -Target $script:PenpotTarget).Code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
    }

    It 'refuses a <Field> that is <Name> and names it' -ForEach @(
        foreach ($field in 'file_id', 'page_id', 'board_id') {
            @{ Field = $field; Name = 'an empty list'; Build = { , @() } }
            @{ Field = $field; Name = 'a list with null'; Build = { , @($null) } }
            @{ Field = $field; Name = 'a list with the correct text'; Build = { param($Text) , @($Text) } }
            @{ Field = $field; Name = 'true'; Build = { $true } }
        }
    ) {
        $value = & $Build $script:PenpotTarget[$Field]
        $result = Test-UxPenpotScope -Observation (Get-PenpotFixture 'connected' @{ $Field = $value }) -Target $script:PenpotTarget
        $result.Ok | Should -BeFalse
        $result.Code | Should -BeExactly 'PENPOT_SCOPE_MISMATCH'
        $result.Message | Should -BeLike "*$Field*"
    }

    It 'refuses the implicit target <_>' -ForEach 'selection', 'page-focus', 'browser-focus' {
        (Test-UxPenpotScope -Observation (Get-PenpotFixture 'connected') -Target $_).Code | Should -BeExactly 'PENPOT_UNSUPPORTED_OPERATION'
        $target = $script:PenpotTarget.Clone()
        $target.board_id = $_
        (Test-UxPenpotScope -Observation (Get-PenpotFixture 'connected' @{ board_id = $_ }) -Target $target).Code | Should -BeExactly 'PENPOT_UNSUPPORTED_OPERATION'
    }

    It 'refuses a target without a <_>' -ForEach 'file_id', 'page_id', 'board_id' {
        $target = $script:PenpotTarget.Clone()
        $target.Remove($_)
        (Test-UxPenpotScope -Observation (Get-PenpotFixture 'connected') -Target $target).Code | Should -BeExactly 'PENPOT_UNSUPPORTED_OPERATION'
    }

    It 'does not verify a scope from a failed observation' {
        $result = Test-UxPenpotScope -Observation (Get-PenpotFixture 'unknown-error') -Target $script:PenpotTarget
        $result.Ok | Should -BeFalse
        $result.Code | Should -BeExactly 'PENPOT_UNKNOWN_ERROR'
    }
}

Describe 'Test-UxPenpotWrite' {
    It 'gives <Expected> for the kind "<Kind>"' -ForEach @(
        @{ Kind = 'create'; Expected = $true }
        @{ Kind = 'property-change'; Expected = $true }
        @{ Kind = 'delete'; Expected = $false }
        @{ Kind = 'replace'; Expected = $false }
        @{ Kind = 'move'; Expected = $false }
        @{ Kind = $null; Expected = $false }
    ) {
        Test-UxPenpotWrite -Kind $Kind -Target $script:PenpotTarget | Should -Be $Expected
    }
}

Describe 'New-UxPenpotExportEntry' {
    BeforeEach {
        $script:Stored = [System.Text.Encoding]::UTF8.GetBytes($script:PenpotSvg)
        $script:ExportPath = '.dev/ux/demo/evidence/penpot/fixture-board-0001.svg'
        Mock -ModuleName UxPenpotObservation Read-UxEvidenceBytes { if ($null -ne $script:Stored) { return , $script:Stored } }
    }

    It 'returns the export and target entries of a valid export' {
        # Act
        $result = New-UxPenpotExportEntry -ExportPath $script:ExportPath -Target $script:PenpotTarget -PluginDigest (Get-UxByteSha256 -Byte $script:Stored)

        # Assert
        $result.Failure | Should -BeNullOrEmpty
        $result.Entries.Count | Should -Be 2
        "$($result.Entries[0].kind) $($result.Entries[0].path) $($result.Entries[0].sha256)" | Should -BeExactly "penpot-export $($script:ExportPath) $(Get-UxByteSha256 -Byte $script:Stored)"
        "$($result.Entries[1].kind) $($result.Entries[1].file_id) $($result.Entries[1].page_id) $($result.Entries[1].board_id)" | Should -BeExactly 'penpot-target fixture-file-0001 fixture-page-0001 fixture-board-0001'
        @($result.Entries[1].PSObject.Properties.Name) | Should -Not -Contain 'sha256'
    }

    It 'gives the approval manifest the same export hash for a path with <Name>' -ForEach @(
        @{ Name = 'forward slashes'; Separator = '/' }
        @{ Name = 'backslashes'; Separator = '\' }
    ) {
        # Arrange
        $stored = $script:Stored
        $result = New-UxPenpotExportEntry -ExportPath $script:ExportPath.Replace('/', $Separator) -Target $script:PenpotTarget

        # Act
        $manifest = New-UxApprovalManifest -Gate G2 -WorkflowSlug demo -EvidencePaths $result.Entries[0].path -Penpot $result.Penpot -ByteReader { return , $stored }.GetNewClosure()

        # Assert
        $penpot = (ConvertFrom-Json $manifest.Text).penpot[0]
        $penpot.export_sha256 | Should -BeExactly $result.Entries[0].sha256
        $penpot.export_path | Should -BeExactly $script:ExportPath
        @($result.Penpot.PSObject.Properties.Name) | Should -BeExactly @('file_id', 'page_id', 'board_id', 'export_path')
    }

    It 'refuses a stored export that is <Name>' -ForEach @(
        @{ Name = 'absent, as in the export-absent fixture'; Fixture = 'export-absent'; Text = $null }
        @{ Name = 'empty, as in the export-empty fixture'; Fixture = 'export-empty'; Text = $null }
        @{ Name = 'prose'; Fixture = $null; Text = 'The export succeeded.' }
        @{ Name = 'truncated'; Fixture = $null; Text = '<svg xmlns="http://www.w3.org/2000/svg"><rect width="10"' }
        @{ Name = 'another document'; Fixture = $null; Text = '<html><body>fixture</body></html>' }
        @{ Name = 'an svg element inside another root'; Fixture = $null; Text = '<div><svg/></div>' }
    ) {
        $text = if ($Fixture) { (Get-PenpotFixture $Fixture).export_text } else { $Text }
        $script:Stored = if ($null -ne $text) { [System.Text.Encoding]::UTF8.GetBytes($text) } else { $null }
        $result = New-UxPenpotExportEntry -ExportPath $script:ExportPath -Target $script:PenpotTarget
        $result.Failure.code | Should -BeExactly 'PENPOT_EXPORT_MISSING'
        $result.Entries.Count | Should -Be 0
        $result.Penpot | Should -BeNullOrEmpty
    }

    It 'does not resolve an external reference of the document' {
        $script:Stored = [System.Text.Encoding]::UTF8.GetBytes('<!DOCTYPE svg SYSTEM "file:///fixture-absent.dtd"><svg/>')
        (New-UxPenpotExportEntry -ExportPath $script:ExportPath -Target $script:PenpotTarget).Failure | Should -BeNullOrEmpty
    }

    It 'refuses the export path "<_>" without reading it' -ForEach '', '/abs/board.svg', 'C:/abs/board.svg', '.dev/../board.svg', '..\board.svg' {
        $result = New-UxPenpotExportEntry -ExportPath $_ -Target $script:PenpotTarget
        $result.Failure.code | Should -BeExactly 'PENPOT_EXPORT_MISSING'
        $result.Entries.Count | Should -Be 0
        Should -Invoke -ModuleName UxPenpotObservation Read-UxEvidenceBytes -Times 0 -Exactly
    }

    It 'refuses the plugin digest of the digest-mismatch fixture' {
        $result = New-UxPenpotExportEntry -ExportPath $script:ExportPath -Target $script:PenpotTarget -PluginDigest (Get-PenpotFixture 'digest-mismatch').plugin_digest
        $result.Failure.code | Should -BeExactly 'PENPOT_EXPORT_DIGEST_MISMATCH'
        $result.Entries.Count | Should -Be 0
        $result.Penpot | Should -BeNullOrEmpty
    }

    It 'refuses an incomplete target' {
        (New-UxPenpotExportEntry -ExportPath $script:ExportPath -Target @{ file_id = 'fixture-file-0001' }).Failure.code | Should -BeExactly 'PENPOT_UNSUPPORTED_OPERATION'
    }
}

Describe 'Get-UxPenpotLiveCheckStatus' {
    BeforeAll {
        function Get-StatusJournal {
            # Return the three records of the live check with the given source and change detail.
            param([string] $Source, [hashtable] $Detail = @{})
            return @(
                @{ state = 'scope_verified'; kind = $null; source = $Source; detail = @{} }
                @{ state = 'confirmed'; kind = 'property-change'; source = $Source; detail = $Detail }
                @{ state = 'export_verified'; kind = $null; source = $Source; detail = @{} }
            )
        }
    }

    It 'is verified for live records of all three steps' {
        $result = Get-UxPenpotLiveCheckStatus -Journal (Get-StatusJournal -Source 'live')
        $result.Status | Should -BeExactly 'verified'
        $result.MissingPrerequisite | Should -BeNullOrEmpty
    }

    It 'is unverified for <Name>' -ForEach @(
        @{ Name = 'an empty journal'; Build = { @() } }
        @{ Name = 'fixture records only'; Build = { Get-StatusJournal -Source (ConvertTo-UxPenpotClassification -Observation (Get-PenpotFixture 'fixture-guard')).Source } }
        @{ Name = 'a fixture among live records'; Build = { $all = Get-StatusJournal -Source 'live'; $all[2].source = 'fixture'; $all } }
        @{ Name = 'two live steps'; Build = { (Get-StatusJournal -Source 'live')[0, 1] } }
        @{ Name = 'a live create instead of a property change'; Build = { $all = Get-StatusJournal -Source 'live'; $all[1].kind = 'create'; $all } }
        @{ Name = 'a change confirmed by the owner only'; Build = { Get-StatusJournal -Source 'live' -Detail @{ owner_decision = 'fixture decision' } } }
    ) {
        $result = Get-UxPenpotLiveCheckStatus -Journal @(. $Build)
        $result.Status | Should -BeExactly 'unverified'
        $result.MissingPrerequisite | Should -BeExactly 'owner_authentication'
    }
}
