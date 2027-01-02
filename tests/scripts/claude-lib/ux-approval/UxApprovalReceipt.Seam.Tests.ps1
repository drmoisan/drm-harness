#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Seam integration tests of the receipt lookup with the merged ux-workflow library (issue #1327, DD-14).

.DESCRIPTION
    The scriptblock of Get-UxApprovalReceiptLookup is passed as -ReceiptLookup to the merged
    Test-UxApprovalRecord and Get-UxResumptionReport. Each case builds one fixture run in memory
    with the upstream fixture factories, builds a fixture receipt with New-UxApprovalReceipt, and
    serves its bytes at the DD-5 store path beside the run files through one fixture byte reader.
    Every record, receipt, state, and manifest is a synthetic fixture; no file is created.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-approval/UxApprovalReceipt.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-approval/UxApprovalReceiptLookup.psm1') -Force -ErrorAction Stop
    . (Join-Path $script:RepoRoot 'tests/scripts/claude-lib/ux-workflow/UxWorkflow.Fixtures.ps1')

    $script:SeamRoot = '/synthetic-worktrees/fixture-app'
    $script:SeamStoreRoot = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval'
    $script:StatePath = 'artifacts/orchestration/ux-state.json'

    function Get-SeamFixture {
        <#
        .SYNOPSIS
            Return a fixture run of one approved gate whose record references a stored fixture receipt.
        .DESCRIPTION
            The receipt reference of the record is copied from the result of
            Get-UxApprovalReceiptByHash, and scope.repository of the record and repository of the
            state are the fixture repository key.
        #>
        param([string] $Gate = 'G1')
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $script:SeamRoot
        $run = Get-UxFixtureRun -Approved $Gate
        $record = $run.Record[$Gate]
        $receipt = New-UxApprovalReceipt -Gate $Gate -Option $record.option -RepositoryRoot $script:SeamRoot -Workflow $record.scope.workflow_slug `
            -Prompt "/ux-approve $Gate $($record.option)" -SessionId 'fixture-session-1' -Runtime 'claude' -CaptureEvent 'UserPromptExpansion' `
            -Now ([datetime]::new(2026, 12, 31, 0, 0, 0, [System.DateTimeKind]::Utc))
        $byte = [System.Text.UTF8Encoding]::new($false).GetBytes((ConvertTo-Json -InputObject $receipt -Compress -Depth 4))
        $sha256 = [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($byte)).ToLowerInvariant()
        $run.File["$($script:SeamStoreRoot)/$key/$($record.scope.workflow_slug)/$Gate.$sha256.json"] = $byte
        $stored = Get-UxApprovalReceiptByHash -ReceiptSha256 $sha256 -Session 'fixture-session-1' -RepositoryRoot $script:SeamRoot -Repository $key `
            -WorkflowSlug $record.scope.workflow_slug -ByteReader (Get-UxFixtureReader -File $run.File) -StoreRoot $script:SeamStoreRoot
        $record.receipt = @{ receipt_sha256 = $stored.receipt_sha256; session = $stored.session; recorded_at = $stored.recorded_at; expires_at = $stored.expires_at }
        $record.scope.repository = $key
        $run.State.repository = $key
        return @{ Run = $run; Gate = $Gate; Key = $key; Sha256 = $sha256; Stored = $stored }
    }

    function Get-SeamLookup {
        <# .SYNOPSIS Return the real lookup scriptblock over the files of a fixture run. #>
        param([hashtable] $Fixture, [string] $Repository = $Fixture.Key)
        return Get-UxApprovalReceiptLookup -RepositoryRoot $script:SeamRoot -Repository $Repository -WorkflowSlug $Fixture.Run.Record[$Fixture.Gate].scope.workflow_slug `
            -ByteReader (Get-UxFixtureReader -File $Fixture.Run.File) -StoreRoot $script:SeamStoreRoot
    }

    function Invoke-SeamRecordCheck {
        <# .SYNOPSIS Validate the fixture record through the real lookup; Override replaces call arguments. #>
        param([hashtable] $Fixture, [hashtable] $Override = @{}, [string] $Repository = $Fixture.Key, [string] $At = '2026-12-31T00:15:00Z')
        $run = $Fixture.Run
        $argument = @{
            Record = $run.Record[$Fixture.Gate]; ExpectedRepository = $Repository; ExpectedWorkflowSlug = $run.Record[$Fixture.Gate].scope.workflow_slug
            ExpectedGate = $Fixture.Gate; ExpectedOption = $run.Record[$Fixture.Gate].option; ManifestPath = $run.ManifestPath[$Fixture.Gate]
            ReceiptLookup = (Get-SeamLookup -Fixture $Fixture -Repository $Repository); ByteReader = (Get-UxFixtureReader -File $run.File)
            Clock = (Get-UxFixtureClock -At $At); AllowFixture = $true
        }
        foreach ($name in $Override.Keys) { $argument[$name] = $Override[$name] }
        return Test-UxApprovalRecord @argument
    }

    function Invoke-SeamResumption {
        <# .SYNOPSIS Report on the fixture run with the fixture state served at the state path. #>
        param([hashtable] $Fixture, [string] $Repository = $Fixture.Key)
        $run = $Fixture.Run
        $run.File[$script:StatePath] = $run.State
        return Get-UxResumptionReport -StatePath $script:StatePath -ByteReader (Get-UxFixtureReader -File $run.File) -Clock (Get-UxFixtureClock) `
            -ReceiptLookup (Get-SeamLookup -Fixture $Fixture -Repository $Repository) -AllowFixture
    }
}

AfterAll {
    Remove-Module -Name UxApprovalReceiptLookup -Force -ErrorAction SilentlyContinue
    Remove-Module -Name UxApprovalReceipt -Force -ErrorAction SilentlyContinue
    Remove-Module -Name UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'Receipt lookup behind the -ReceiptLookup seam' {
    It 'validates a fixture record through the real lookup' {
        $fixture = Get-SeamFixture

        $result = Invoke-SeamRecordCheck -Fixture $fixture

        $fixture.Stored.receipt_sha256 | Should -BeExactly $fixture.Sha256
        $result.ReasonCode | Should -BeNullOrEmpty
        $result.Valid | Should -BeTrue
    }

    It 'rejects <Case> with <Code>' -ForEach @(
        @{ Case = 'a fixture record whose receipt session differs from the stored session_id'; Code = 'RECEIPT_NOT_FOUND'; Change = 'session' }
        @{ Case = 'a fixture record whose receipt hash names no stored file'; Code = 'RECEIPT_NOT_FOUND'; Change = 'hash' }
        @{ Case = 'a fixture record and an expected repository of another value'; Code = 'RECEIPT_NOT_FOUND'; Change = 'repository' }
        @{ Case = 'a fixture record whose option differs from the stored option'; Code = 'RECEIPT_MISMATCH'; Change = 'option' }
        @{ Case = 'a fixture record whose receipt expires_at is later than the effective expiry'; Code = 'RECEIPT_MISMATCH'; Change = 'expires' }
    ) {
        $fixture = Get-SeamFixture
        $record = $fixture.Run.Record[$fixture.Gate]
        $argument = @{ Fixture = $fixture }
        switch ($Change) {
            'session' { $record.receipt.session = 'fixture-session-2' }
            'hash' { $record.receipt.receipt_sha256 = '0' * 64 }
            'repository' { $record.scope.repository = 'fixture-owner/fixture-app'; $argument.Repository = 'fixture-owner/fixture-app' }
            'option' { $record.option = 'fixture-option-a'; $argument.Override = @{ ExpectedOption = 'fixture-option-a' } }
            'expires' { $record.receipt.expires_at = '2026-12-31T02:00:00Z' }
        }

        $result = Invoke-SeamRecordCheck @argument

        $result.Valid | Should -BeFalse
        $result.ReasonCode | Should -BeExactly $Code
    }

    It 'reports the approved fixture gate as valid at resumption' {
        $fixture = Get-SeamFixture

        $report = Invoke-SeamResumption -Fixture $fixture

        @($report.Decisions).Count | Should -Be 1
        $report.Decisions[0].Gate | Should -BeExactly 'G1'
        $report.Decisions[0].Valid | Should -BeTrue
    }

    It 'reports the fixture gate as invalid for another repository value' {
        $fixture = Get-SeamFixture
        $fixture.Run.State.repository = 'fixture-owner/fixture-app'
        $fixture.Run.Record[$fixture.Gate].scope.repository = 'fixture-owner/fixture-app'

        $report = Invoke-SeamResumption -Fixture $fixture -Repository 'fixture-owner/fixture-app'

        $report.Decisions[0].Valid | Should -BeFalse
        $report.Decisions[0].ReasonCode | Should -BeExactly 'RECEIPT_NOT_FOUND'
    }

    It 'keeps a consumed approval valid after the receipt expired' {
        $fixture = Get-SeamFixture

        $result = Invoke-SeamRecordCheck -Fixture $fixture -At '2027-06-01T00:00:00Z'
        $atRecordTime = Invoke-SeamRecordCheck -Fixture $fixture -At '2027-06-01T00:00:00Z' -Override @{ AtRecordTime = $true }

        $result.Valid | Should -BeTrue
        $atRecordTime.ReasonCode | Should -BeExactly 'RECEIPT_EXPIRED'
    }
}
