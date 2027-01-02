#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the ordered refusal decision of the UX implementation handoff writer (issue #1330).

.DESCRIPTION
    Every approval, receipt, and Penpot reference is an in-memory fixture. Each refusal row asserts the
    code, the stated detail, and that no text was written.
#>

BeforeDiscovery {
    $script:Code = @(
        'STATE_MISSING', 'G4_NOT_APPROVED', 'APPROVAL_RECORD_INVALID', 'UPSTREAM_GATE_NOT_CURRENT'
        'MANIFEST_HASH_MISMATCH', 'BLOCKING_FINDING_OPEN', 'HANDOFF_INPUT_INCOMPLETE', 'TARGET_EXISTS_DIFFERENT'
    )
    $script:PairRow = @(0..6 | ForEach-Object { @{ Case = "$($script:Code[$_]) before $($script:Code[$_ + 1])"; First = $script:Code[$_]; Second = $script:Code[$_ + 1] } })
}

BeforeAll {
    $script:LibraryRoot = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/ux-workflow").Path
    Import-Module (Join-Path $script:LibraryRoot 'UxWorkflow.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:LibraryRoot 'UxImplementationHandoff.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
    . (Join-Path $PSScriptRoot 'UxImplementationHandoff.Fixtures.ps1')

    function Invoke-HandoffDecision {
        # Runs the decision over one fixture; the targets are two fixed texts.
        param([hashtable] $Fixture, [switch] $NoFixtureApproval, [string] $Slug = 'sample')
        $io = Get-UxHandoffFixtureSeam -Fixture $Fixture
        $entry, $citation = $script:HandoffEntryPath, $script:HandoffCitationPath
        $builder = { @([pscustomobject]@{ Path = $entry; Text = "fixture entry`n" }, [pscustomobject]@{ Path = $citation; Text = "fixture citations`n" }) }.GetNewClosure()
        $run = Get-UxHandoffRun -WorkflowSlug $Slug -SliceNumber 1 -Seam $io.Seam -TargetBuilder $builder -AllowFixture:(-not $NoFixtureApproval)
        return [pscustomobject]@{ Refusal = (Get-UxHandoffRefusal -Run $run); Log = $io.Log }
    }
    function Assert-HandoffRefusal {
        # Asserts the code, each detail text, and zero writes.
        param([object] $Result, [string] $Code, [string[]] $Detail = @())
        $Result.Refusal | Should -Not -BeNullOrEmpty
        $Result.Refusal.StartsWith("UX_HANDOFF_REFUSED: ${Code}: ", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $Result.Refusal
        foreach ($text in $Detail) { $Result.Refusal.Contains($text) | Should -BeTrue -Because "'$($Result.Refusal)' states $text" }
        $Result.Log.WriteText.Count | Should -Be 0
    }
}

AfterAll {
    Remove-Module -Name UxImplementationHandoff, UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'Get-UxHandoffRefusal' {
    It 'a complete run is not refused (fixture)' {
        (Invoke-HandoffDecision -Fixture (Get-UxHandoffFixture -WithPenpot)).Refusal | Should -BeNullOrEmpty
    }

    Context 'STATE_MISSING' {
        It 'STATE_MISSING for <Case> (fixture)' -ForEach @(
            @{ Case = 'absent'; Detail = 'is unreadable'; Edit = { $args[0].File.Remove('artifacts/orchestration/ux-state.json') } }
            @{ Case = 'unparseable'; Detail = 'STATE_MALFORMED'; Edit = { $args[0].File['artifacts/orchestration/ux-state.json'] = '{ fixture' } }
            @{ Case = 'malformed'; Detail = 'STATE_MALFORMED'; Edit = { $args[0].State.gates.Remove('G2') } }
            @{ Case = 'other workflow'; Detail = 'not the run state of the requested workflow'; Edit = { $args[0].State.workflow_slug = 'other-flow' } }
        ) {
            $fixture = Get-UxHandoffFixture
            $null = & $Edit $fixture

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'STATE_MISSING' -Detail 'artifacts/orchestration/ux-state.json', $Detail
        }

        It 'refuses a slug that is not kebab-case even when the state repeats it (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.State.workflow_slug = '../sample'

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture -Slug '../sample') -Code 'STATE_MISSING'
        }
    }

    Context 'G4_NOT_APPROVED' {
        It 'G4_NOT_APPROVED when G4 is pending (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.State.gates.G4.status = 'in_review'

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'G4_NOT_APPROVED' -Detail 'G4', 'in_review'
        }
    }

    Context 'APPROVAL_RECORD_INVALID' {
        It 'APPROVAL_RECORD_INVALID for <Case> (fixture)' -ForEach @(
            @{ Case = 'a missing required field'; Detail = 'RECORD_MALFORMED', 'option'; Edit = { $args[0].Record.G4.Remove('option') } }
            @{ Case = 'a missing receipt reference'; Detail = @('RECEIPT_REFERENCE_MISSING'); Edit = { $args[0].Record.G4.receipt = $null } }
            @{ Case = 'a receipt expired at the approval'; Detail = @('RECEIPT_EXPIRED'); Edit = { foreach ($item in $args[0].Record.G4.receipt, $args[0].Receipt.G4) { $item.expires_at = '2026-12-31T00:05:00Z' } } }
            @{ Case = 'a receipt that is not found'; Detail = @('RECEIPT_NOT_FOUND'); Edit = { $args[0].Receipt.Remove('G4') } }
            @{ Case = 'a mismatched repository'; Detail = @('SCOPE_MISMATCH'); Edit = { $args[0].Record.G4.scope.repository = '/fixture/other' } }
            @{ Case = 'a mismatched workflow scope'; Detail = @('SCOPE_MISMATCH'); Edit = { $args[0].Record.G4.scope.workflow_slug = 'other-flow' } }
            @{ Case = 'a mismatched gate'; Detail = @('GATE_MISMATCH'); Edit = { $record = $args[0].Record.G4; $record.gate = 'G3'; $record.next_permitted_scope = 'preview'; $record.depends_on = @('gate:G2') } }
        ) {
            $fixture = Get-UxHandoffFixture
            $null = & $Edit $fixture

            $result = Invoke-HandoffDecision -Fixture $fixture

            Assert-HandoffRefusal -Result $result -Code 'APPROVAL_RECORD_INVALID' -Detail (@('.dev/ux/sample/approvals/G4-1.json') + $Detail)
            $result.Refusal.Contains('/fixture/other') | Should -BeFalse
        }

        It 'refuses a G4 record that is <Case> (fixture)' -ForEach @(
            @{ Case = 'outside the approvals folder'; Edit = { $args[0].State.gates.G4.approval_record_path = '/fixture/G4-1.json' } }
            @{ Case = 'unreadable'; Edit = { $args[0].File.Remove('.dev/ux/sample/approvals/G4-1.json') } }
            @{ Case = 'bound to an unusable shared foundation'; Edit = { $args[0].Record.G4.reuses = @(@{ workflow_slug = 'shared-base'; gate = 'G2'; approval_record_path = '.dev/ux/shared-base/approvals/G2-1.json'; manifest_sha256 = 'a' * 64 }) } }
        ) {
            $fixture = Get-UxHandoffFixture
            $null = & $Edit $fixture

            $result = Invoke-HandoffDecision -Fixture $fixture

            Assert-HandoffRefusal -Result $result -Code 'APPROVAL_RECORD_INVALID'
            $result.Refusal.Contains('/fixture/G4-1.json') | Should -BeFalse
        }

        It 'record manifest codes are deferred to the manifest check (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.File['.dev/ux/sample/evidence/fixture-G4.md'] = 'changed after the approval'

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'MANIFEST_HASH_MISMATCH' -Detail '.dev/ux/sample/evidence/fixture-G4.md'
        }

        It 'receipt lookup is invoked once with the record reference (fixture)' {
            $fixture = Get-UxHandoffFixture

            $result = Invoke-HandoffDecision -Fixture $fixture

            $result.Refusal | Should -BeNullOrEmpty
            @($result.Log.Receipt) | Should -BeExactly @("$($fixture.Record.G4.receipt.receipt_sha256)|$($fixture.Record.G4.receipt.session)")
        }

        It 'a receipt that expired after the approval is not refused (fixture)' {
            # The fixture clock is 2026-12-31T12:00:00Z, and the receipt expired at 00:30.
            $fixture = Get-UxHandoffFixture
            $fixture.Record.G4.receipt.expires_at | Should -BeExactly '2026-12-31T00:30:00Z'

            (Invoke-HandoffDecision -Fixture $fixture).Refusal | Should -BeNullOrEmpty
        }

        It 'a fixture record is refused without AllowFixture' {
            $fixture = Get-UxHandoffFixture

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture -NoFixtureApproval) -Code 'APPROVAL_RECORD_INVALID' -Detail 'FIXTURE_NOT_ALLOWED'
            (Invoke-HandoffDecision -Fixture $fixture).Refusal | Should -BeNullOrEmpty
        }
    }

    Context 'UPSTREAM_GATE_NOT_CURRENT' {
        It 'UPSTREAM_GATE_NOT_CURRENT for <Case> (fixture)' -ForEach @(
            @{ Case = 'a stale G1'; Gate = 'G1'; Edit = { $args[0].State.gates.G1.status = 'stale' } }
            @{ Case = 'a G2 reopened by a tagged input'; Gate = 'G2'; Edit = {
                    $run = $args[0]
                    $change = Get-UxInvalidatedGates -State $run.State -ApprovalRecords @($run.Record.Values) -ChangedInputTags 'brand-colors' -ChangedPaths @() -ByteReader (Get-UxFixtureReader -File $run.File)
                    $run.State.gates[$change.ReopenedGates[0]].status = 'reopened'
                }
            }
            @{ Case = 'a stale G3'; Gate = 'G3'; Edit = { $args[0].State.gates.G3.status = 'stale' } }
            @{ Case = 'an unreadable G1 record'; Gate = 'G1'; Edit = { $args[0].File.Remove('.dev/ux/sample/approvals/G1-1.json') } }
            @{ Case = 'a G1 record path outside the approvals folder'; Gate = 'G1'; Edit = { $args[0].State.gates.G1.approval_record_path = '.dev/ux/sample/approvals/../G1-1.json' } }
            @{ Case = 'a G2 record with another manifest hash'; Gate = 'G2'; Edit = { $args[0].Record.G2.manifest_sha256 = 'c' * 64 } }
            @{ Case = 'a G2 record of another workflow'; Gate = 'G2'; Edit = { $args[0].Record.G2.scope.workflow_slug = 'other-flow' } }
            @{ Case = 'a G3 record without an owner receipt'; Gate = 'G3'; Edit = { $args[0].Record.G3.source = 'recommendation' } }
        ) {
            $fixture = Get-UxHandoffFixture -DependsOn @{ G2 = 'input:brand-colors' }
            $null = & $Edit $fixture

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'UPSTREAM_GATE_NOT_CURRENT' -Detail "${Gate}: "
        }

        It 'an upstream fixture record is refused without AllowFixture' {
            # Only the G2 record is labeled as a fixture; the other labels are removed for this row.
            $fixture = Get-UxHandoffFixture
            foreach ($gate in 'G1', 'G3', 'G4') { $fixture.Record[$gate].Remove('fixture') }

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture -NoFixtureApproval) -Code 'UPSTREAM_GATE_NOT_CURRENT' -Detail 'G2', 'fixture'
        }

        It 'refuses a shared foundation that is <Case> (fixture)' -ForEach @(
            @{ Case = 'at an absolute path'; Detail = 'not repository-relative'; Edit = { $args[1].approval_record_path = '/fixture/G2-1.json' } }
            @{ Case = 'unreadable'; Detail = 'unreadable'; Edit = { $args[0].File.Remove('.dev/ux/shared-base/approvals/G2-1.json') } }
            @{ Case = 'another approval'; Detail = 'does not match its reference'; Edit = { $args[1].manifest_sha256 = 'a' * 64 } }
            @{ Case = 'without an owner receipt'; Detail = 'no owner receipt'; Edit = { $args[2].source = 'recommendation' } }
            @{ Case = 'changed after its approval'; Detail = 'ENTRY_HASH_MISMATCH'; Edit = { $args[0].File['.dev/ux/shared-base/evidence/fixture-G2.md'] = 'changed' } }
        ) {
            $fixture = Get-UxHandoffFixture
            $base = Get-UxFixtureRun -Approved 'G2' -Slug 'shared-base'
            foreach ($path in $base.File.Keys) { $fixture.File[$path] = $base.File[$path] }
            $reference = @{ workflow_slug = 'shared-base'; gate = 'G2'; approval_record_path = '.dev/ux/shared-base/approvals/G2-1.json'; manifest_sha256 = $base.Record.G2.manifest_sha256 }
            $fixture.Record.G2.reuses = @($reference)
            (Invoke-HandoffDecision -Fixture $fixture).Refusal | Should -BeNullOrEmpty
            $null = & $Edit $fixture $reference $base.Record.G2

            $result = Invoke-HandoffDecision -Fixture $fixture

            Assert-HandoffRefusal -Result $result -Code 'UPSTREAM_GATE_NOT_CURRENT' -Detail 'G2: ', $Detail
            $result.Refusal.Contains('/fixture/G2-1.json') | Should -BeFalse
        }

        It 'refuses a shared foundation marked as a fixture without AllowFixture' {
            # Only the shared foundation is labeled as a fixture.
            $fixture = Get-UxHandoffFixture
            $base = Get-UxFixtureRun -Approved 'G2' -Slug 'shared-base'
            foreach ($path in $base.File.Keys) { $fixture.File[$path] = $base.File[$path] }
            $fixture.Record.G2.reuses = @(@{ workflow_slug = 'shared-base'; gate = 'G2'; approval_record_path = '.dev/ux/shared-base/approvals/G2-1.json'; manifest_sha256 = $base.Record.G2.manifest_sha256 })
            foreach ($record in $fixture.Record.Values) { $record.Remove('fixture') }

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture -NoFixtureApproval) -Code 'UPSTREAM_GATE_NOT_CURRENT' -Detail 'G2: ', 'shared-base', 'fixture'
        }
    }

    Context 'MANIFEST_HASH_MISMATCH' {
        It 'MANIFEST_HASH_MISMATCH for <Case> (fixture)' -ForEach @(
            @{ Case = 'changed'; Path = '.dev/ux/sample/evidence/fixture-G2.md'; Detail = 'ENTRY_HASH_MISMATCH'; Edit = { $args[0].File['.dev/ux/sample/evidence/fixture-G2.md'] = 'changed after the approval' } }
            @{ Case = 'deleted'; Path = '.dev/ux/sample/evidence/fixture-G3.md'; Detail = 'ENTRY_MISSING'; Edit = { $args[0].File.Remove('.dev/ux/sample/evidence/fixture-G3.md') } }
            @{ Case = 'malformed manifest'; Path = '.dev/ux/sample/approvals/G1-1.manifest.json'; Detail = 'MANIFEST_MALFORMED'; Edit = { $args[0].File['.dev/ux/sample/approvals/G1-1.manifest.json'] = '[]' } }
            @{ Case = 'another G4 hash in the state'; Path = '.dev/ux/sample/approvals/G4-1.manifest.json'; Detail = 'different hashes'; Edit = { $args[0].State.gates.G4.manifest_sha256 = 'd' * 64 } }
        ) {
            $fixture = Get-UxHandoffFixture
            $null = & $Edit $fixture

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'MANIFEST_HASH_MISMATCH' -Detail $Path, $Detail
        }

        It 'MANIFEST_HASH_MISMATCH names the ordinal-first path (fixture)' {
            $fixture = Get-UxHandoffFixture
            foreach ($path in 'evidence/b.png', 'evidence/a.png') { $fixture.File[$path] = "fixture $path" }
            Set-UxHandoffFixtureManifest -Fixture $fixture -Gate 'G1' -EvidencePath 'evidence/b.png', 'evidence/a.png'
            foreach ($path in 'evidence/b.png', 'evidence/a.png') { $fixture.File[$path] = 'changed' }

            $result = Invoke-HandoffDecision -Fixture $fixture

            Assert-HandoffRefusal -Result $result -Code 'MANIFEST_HASH_MISMATCH' -Detail 'evidence/a.png'
            $result.Refusal.Contains('evidence/b.png') | Should -BeFalse
        }

        It 'MANIFEST_HASH_MISMATCH names an evidence file called Keys (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.File['Keys'] = 'fixture evidence'
            Set-UxHandoffFixtureManifest -Fixture $fixture -Gate 'G1' -EvidencePath 'Keys'
            (Invoke-HandoffDecision -Fixture $fixture).Refusal | Should -BeNullOrEmpty
            $fixture.File['Keys'] = 'changed after the approval'

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'MANIFEST_HASH_MISMATCH' -Detail 'Keys differs from the approval', 'G1: ENTRY_HASH_MISMATCH'
        }

        It 'MANIFEST_HASH_MISMATCH hashes CRLF bytes unnormalized (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.File['evidence/crlf.md'] = "line 1`r`nline 2`r`n"
            Set-UxHandoffFixtureManifest -Fixture $fixture -Gate 'G1' -EvidencePath 'evidence/crlf.md'
            (Invoke-HandoffDecision -Fixture $fixture).Refusal | Should -BeNullOrEmpty
            $fixture.File['evidence/crlf.md'] = "line 1`nline 2`n"

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'MANIFEST_HASH_MISMATCH' -Detail 'evidence/crlf.md'
        }

        It 'refusal detail carries no workspace root (fixture)' {
            $fixture = Get-UxHandoffFixture
            Set-UxHandoffFixtureDefect -Fixture $fixture -Code 'MANIFEST_HASH_MISMATCH'
            $io = Get-UxHandoffFixtureSeam -Fixture $fixture
            $io.Seam.RepositoryRoot = '/fixture/repo'

            $refusal = Get-UxHandoffRefusal -Run (Get-UxHandoffRun -WorkflowSlug 'sample' -SliceNumber 1 -Seam $io.Seam -TargetBuilder { } -AllowFixture)

            $detail = ($refusal -split ': ', 3)[2]
            $detail.StartsWith('.dev/ux/sample/', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $detail
            $detail.Contains('/fixture/repo') | Should -BeFalse
        }
    }

    Context 'BLOCKING_FINDING_OPEN' {
        It 'BLOCKING_FINDING_OPEN for <Case> (fixture)' -ForEach @(@{ Case = 'open'; Refused = $true }, @{ Case = 'resolved'; Refused = $false }, @{ Case = 'accepted'; Refused = $false }) {
            $fixture = Get-UxHandoffFixture
            $fixture.State.blocking_findings = @(@{ id = 'F-7'; gate = 'G3'; disposition = $Case })

            $result = Invoke-HandoffDecision -Fixture $fixture

            if ($Refused) { Assert-HandoffRefusal -Result $result -Code 'BLOCKING_FINDING_OPEN' -Detail 'F-7', 'G3' } else { $result.Refusal | Should -BeNullOrEmpty }
        }
    }

    Context 'HANDOFF_INPUT_INCOMPLETE' {
        It 'HANDOFF_INPUT_INCOMPLETE names member <Case> (fixture)' -ForEach @(
            'workflow_slug', 'slice_number', 'screen_state_transition_mapping', 'components_styles_tokens_assets', 'platform_boundaries', 'acceptance_criteria', 'first_slice', 'exclusions' | ForEach-Object { @{ Case = $_ } }
        ) {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.Remove($Case)

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'HANDOFF_INPUT_INCOMPLETE' -Detail "the member $Case is missing"
        }

        It 'HANDOFF_INPUT_INCOMPLETE names platform boundary <Case> (fixture)' -ForEach @(
            'electron_main', 'electron_preload', 'electron_renderer', 'react', 'sidecar_http_ipc' | ForEach-Object { @{ Case = $_ } }
        ) {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.platform_boundaries.Remove($Case)

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'HANDOFF_INPUT_INCOMPLETE' -Detail 'platform_boundaries', $Case
        }

        It 'HANDOFF_INPUT_INCOMPLETE names acceptance evidence (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.acceptance_criteria[1].Remove('evidence')

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'HANDOFF_INPUT_INCOMPLETE' -Detail 'acceptance_criteria[1]', 'evidence'
        }

        It 'HANDOFF_INPUT_INCOMPLETE for <Case> input (fixture)' -ForEach @(@{ Case = 'absent'; Value = $null }, @{ Case = 'unparseable'; Value = '{ fixture' }) {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput = $Value

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'HANDOFF_INPUT_INCOMPLETE' -Detail '.dev/ux/sample/handoff/handoff-input.json'
        }

        It 'refuses an input whose member <Member> is <Case> (fixture)' -ForEach @(
            @{ Member = 'workflow_slug'; Case = 'another workflow'; Value = 'other-flow' }
            @{ Member = 'slice_number'; Case = 'another slice'; Value = 2 }
            @{ Member = 'first_slice'; Case = 'blank'; Value = ' ' }
            @{ Member = 'exclusions'; Case = 'a list with a blank item'; Value = @('a', '') }
            @{ Member = 'platform_boundaries'; Case = 'an empty object'; Value = @{} }
            @{ Member = 'acceptance_criteria'; Case = 'not a list'; Value = @{ evidence = 'fixture' } }
            @{ Member = 'screen_state_transition_mapping'; Case = 'a list with an object of blank members'; Value = @(, @{ screen = ''; states = @() }) }
            @{ Member = 'screen_state_transition_mapping'; Case = 'an object with a filled member and a list that holds an empty list'; Value = @{ screen = 'Editor'; transitions = @(, @()) } }
            @{ Member = 'components_styles_tokens_assets'; Case = 'an object with a filled member and a list that holds an empty object'; Value = @{ component = 'SettingsPanel'; tokens = @('color.surface', @{}) } }
            @{ Member = 'first_slice'; Case = 'an object with a filled member and an empty object in a nested list'; Value = @{ screen = 'Editor'; detail = @{ steps = @('open', @(, @{})) } } }
        ) {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput[$Member] = $Value

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'HANDOFF_INPUT_INCOMPLETE' -Detail $Member
        }

        It 'refuses evidence that is an object of blank members (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.acceptance_criteria[0].evidence = @{ b = '' }

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'HANDOFF_INPUT_INCOMPLETE' -Detail 'acceptance_criteria', 'evidence'
        }

        It 'accepts a mapping object with one filled member and an empty list (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.screen_state_transition_mapping = @{ screen = 'Editor'; transitions = @() }

            (Invoke-HandoffDecision -Fixture $fixture).Refusal | Should -BeNullOrEmpty
        }
    }

    Context 'TARGET_EXISTS_DIFFERENT' {
        It 'TARGET_EXISTS_DIFFERENT for <Case> (fixture)' -ForEach @(
            @{ Case = 'entry'; Entry = 'another entry'; Path = '.dev/potential/2026-12-31-ux-sample-slice-1.md' }
            @{ Case = 'citations'; Entry = "fixture entry`n"; Path = '.dev/ux/sample/handoff/handoff-citations.json' }
        ) {
            $fixture = Get-UxHandoffFixture
            $fixture.File[$script:HandoffEntryPath] = $Entry
            $fixture.File[$script:HandoffCitationPath] = 'other citations'

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code 'TARGET_EXISTS_DIFFERENT' -Detail $Path
        }

        It 'identical entry with absent citations is not refused (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.File[$script:HandoffEntryPath] = "fixture entry`n"

            (Invoke-HandoffDecision -Fixture $fixture).Refusal | Should -BeNullOrEmpty
        }
    }

    Context 'order' {
        It 'precedence <Case> reports the earlier code (fixture)' -ForEach $script:PairRow {
            $fixture = Get-UxHandoffFixture
            foreach ($code in $First, $Second) { Set-UxHandoffFixtureDefect -Fixture $fixture -Code $code }

            Assert-HandoffRefusal -Result (Invoke-HandoffDecision -Fixture $fixture) -Code $First
        }
    }
}
