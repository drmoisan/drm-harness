#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the citation list, the potential entry, and the write of the UX implementation handoff (issue #1330).

.DESCRIPTION
    Every approval, receipt, and Penpot reference is an in-memory fixture of the workflow sample, and
    the clock is fixed at 2026-12-31.
#>

BeforeDiscovery {
    # Each place of the input whose text reaches the entry, for the section patterns of the promotion and of the folder creation.
    $place = [ordered]@{
        'the mapping text'         = { param($Fixture, $Text) $Fixture.HandoffInput.screen_state_transition_mapping = $Text }
        'the component text'       = { param($Fixture, $Text) $Fixture.HandoffInput.components_styles_tokens_assets = $Text }
        'a platform boundary text' = { param($Fixture, $Text) $Fixture.HandoffInput.platform_boundaries.react = $Text }
        'the first slice'          = { param($Fixture, $Text) $Fixture.HandoffInput.first_slice = $Text }
        'an exclusion item'        = { param($Fixture, $Text) $Fixture.HandoffInput.exclusions = @($Text) }
        'an object key'            = { param($Fixture, $Text) $Fixture.HandoffInput.screen_state_transition_mapping = @{ $Text = 'value' } }
        'an object value'          = { param($Fixture, $Text) $Fixture.HandoffInput.screen_state_transition_mapping = @{ outer = @{ inner = $Text } } }
        'a criterion'              = { param($Fixture, $Text) $Fixture.HandoffInput.acceptance_criteria[0].criterion = $Text }
        'an evidence text'         = { param($Fixture, $Text) $Fixture.HandoffInput.acceptance_criteria[0].evidence = $Text }
        'an accepted uncertainty'  = { param($Fixture, $Text) $Fixture.Record.G3.accepted_uncertainties = @($Text) }
        'a gate option'            = { param($Fixture, $Text) $Fixture.Record.G4.option = $Text; $Fixture.Receipt.G4.option = $Text }
        'an input tag'             = { param($Fixture, $Text) $Fixture.Record.G2.depends_on = @($Fixture.Record.G2.depends_on) + "input:$Text" }
        'the path of a cited file' = { param($Fixture, $Text) $Fixture.File[$Text] = 'fixture evidence'; Set-UxHandoffFixtureManifest -Fixture $Fixture -Gate 'G1' -EvidencePath $Text }
    }
    $reader = [ordered]@{ promotion = '^##\s+'; folder = '^\s*##\s+' }
    $script:PlaceRow = @(foreach ($name in $place.Keys) { foreach ($kind in $reader.Keys) { @{ Place = $name; Reader = $kind; Edit = $place[$name]; Pattern = $reader[$kind] } } })
}

BeforeAll {
    $script:LibraryRoot = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/ux-workflow").Path
    Import-Module (Join-Path $script:LibraryRoot 'UxWorkflow.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:LibraryRoot 'UxImplementationHandoff.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
    . (Join-Path $PSScriptRoot 'UxImplementationHandoff.Fixtures.ps1')

    function Invoke-HandoffWriter {
        # Runs the writer over one fixture, or again over the files of an earlier result.
        param([hashtable] $Fixture, [hashtable] $Io = (Get-UxHandoffFixtureSeam -Fixture $Fixture), [string] $RepositoryRoot = '/fixture/repo')
        $seam = $Io.Seam
        $message = Invoke-UxImplementationHandoff -WorkflowSlug 'sample' -SliceNumber 1 -RepositoryRoot $RepositoryRoot -AllowFixture @seam
        $text = @{}
        foreach ($path in $script:HandoffEntryPath, $script:HandoffCitationPath) { $text[$path] = if ($Io.File.ContainsKey($path)) { [System.Text.Encoding]::UTF8.GetString($Io.File[$path]) } else { $null } }
        return [pscustomobject]@{ Message = $message; Entry = $text[$script:HandoffEntryPath]; Citation = $text[$script:HandoffCitationPath]; Io = $Io; Log = $Io.Log }
    }
    function Get-EntrySection {
        # Returns the lines below one heading, up to the next heading of level 2 or 3.
        param([string] $Entry, [string] $Heading)
        $line = @($Entry -split "`n")
        $start = [array]::IndexOf($line, $Heading)
        $start | Should -BeGreaterOrEqual 0 -Because "the entry has the heading $Heading"
        $body = foreach ($item in $line[($start + 1)..($line.Count - 1)]) { if ($item -cmatch '^#{2,3} ') { break } $item }
        return @($body | Where-Object { $_.Trim() })
    }
    function Get-CitationRow {
        param([object] $Result)
        return @((ConvertFrom-UxFixtureJson -Text $Result.Citation).citations)
    }
}

AfterAll {
    Remove-Module -Name UxImplementationHandoff, UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'Invoke-UxImplementationHandoff' {
    Context 'entry shape' {
        BeforeAll { $script:Shape = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture -DependsOn @{ G2 = 'input:brand-colors' }) }

        It 'entry starts with the potential heading (fixture)' {
            ($script:Shape.Entry -split "`n")[0] | Should -BeExactly '# ux-sample-slice-1 (Potential)'
        }

        It 'entry metadata lines appear in order (fixture)' {
            $line = @($script:Shape.Entry -split "`n")[2..6]

            $line[0..3] | Should -BeExactly @('- Date captured: 2026-12-31', '- Author: ux-implementation-handoff (generated)', '- Status: Draft', '- UX Workflow: sample')
            $line[4] | Should -MatchExactly '^- UX Handoff Manifest SHA-256: [0-9a-f]{64}$'
        }

        It 'entry section headings appear in order (fixture)' {
            @($script:Shape.Entry -split "`n" | Where-Object { $_ -cmatch '^## ' }) | Should -BeExactly @(
                '## Problem / Why', '## Proposed Behavior', '## Acceptance Criteria (early draft)', '## Constraints & Risks', '## Test Conditions to Consider', '## Next Step'
            )
        }

        It 'entry subsections appear in order and are non-empty (fixture)' {
            $heading = @($script:Shape.Entry -split "`n" | Where-Object { $_ -cmatch '^### ' })

            $heading | Should -BeExactly @(
                '### Approved Scope and Revisions', '### Approved Artifacts (SHA-256)', '### Screen, State, and Transition Mapping', '### Components, Styles, Tokens, and Assets'
                '### Platform Boundaries to Preserve', '### First Bounded Slice', '### Exclusions', '### Return-to-Design Conditions', '### Accepted Uncertainties', '### Enforcement Limits'
            )
            foreach ($item in $heading) { (Get-EntrySection -Entry $script:Shape.Entry -Heading $item).Count | Should -BeGreaterThan 0 -Because "$item has content" }
        }

        It 'next step names the promotion path in order (fixture)' {
            $text = (Get-EntrySection -Entry $script:Shape.Entry -Heading '## Next Step') -join "`n"

            $position = @('mcp__drm-harness__potential_to_issue', 'full-feature', 'mcp__drm-harness__new_active_feature_folder', '/orchestrate' | ForEach-Object { $text.IndexOf($_, [System.StringComparison]::Ordinal) })
            $position | Should -Not -Contain -1
            $position | Should -BeExactly @($position | Sort-Object)
            $text.Contains('/epic-plan') | Should -BeTrue
        }
    }

    Context 'entry content' {
        It 'acceptance criteria carry their evidence (fixture)' {
            $result = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture)

            Get-EntrySection -Entry $result.Entry -Heading '## Acceptance Criteria (early draft)' | Should -BeExactly @(
                '- [ ] The ready state shows each saved value.', '  - Evidence: Component test of SettingsPanel'
                '- [ ] A failed load offers a retry.', '  - Evidence:', '    - Renderer test', '    - Screenshot at 390 px'
            )
        }

        It 'platform boundaries and mappings repeat the handoff input (fixture)' {
            $result = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture)

            Get-EntrySection -Entry $result.Entry -Heading '### Platform Boundaries to Preserve' | Should -BeExactly @(
                '- Electron main: The main process keeps window lifecycle.', '- Electron preload: The preload script exposes settings.read only.'
                '- Electron renderer: The renderer holds no Node access.', '- React: State stays in the settings store.', '- Sidecar HTTP and IPC: GET /settings keeps its response shape.'
            )
            Get-EntrySection -Entry $result.Entry -Heading '### Components, Styles, Tokens, and Assets' | Should -BeExactly @('- SettingsPanel', '- token color.surface')
            Get-EntrySection -Entry $result.Entry -Heading '### First Bounded Slice' | Should -BeExactly @('Read-only settings panel.')
            Get-EntrySection -Entry $result.Entry -Heading '### Exclusions' | Should -BeExactly @('- Editing of settings')
        }

        It 'return-to-design lists one condition per input tag (fixture)' {
            $fixture = Get-UxHandoffFixture -DependsOn @{ G1 = 'input:user-roles'; G2 = @('input:brand-colors', 'input:user-roles') }
            Mock Get-UxInvalidatedGates -ModuleName UxImplementationHandoff { [pscustomobject]@{ ReopenedGates = if ($ChangedInputTags[0] -ceq 'user-roles') { 'G1', 'G2' } else { , 'G2' }; StaleApprovals = @(); Corrections = @() } }

            $result = Invoke-HandoffWriter -Fixture $fixture

            @(Get-EntrySection -Entry $result.Entry -Heading '### Return-to-Design Conditions' | Where-Object { $_.StartsWith('- ') }) | Should -BeExactly @(
                '- `input:brand-colors`: a change of this input reopens G2.', '- `input:user-roles`: a change of this input reopens G1, G2.'
            )
            Should -Invoke Get-UxInvalidatedGates -ModuleName UxImplementationHandoff -Times 2 -Exactly
            foreach ($tag in 'brand-colors', 'user-roles') {
                Should -Invoke Get-UxInvalidatedGates -ModuleName UxImplementationHandoff -Times 1 -Exactly -ParameterFilter { $ChangedInputTags.Count -eq 1 -and $ChangedInputTags[0] -ceq $tag -and @($ChangedPaths).Count -eq 0 }
            }
        }

        It 'return-to-design names the gates that the library reopens (fixture)' {
            $result = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture -DependsOn @{ G3 = 'input:density' })

            (Get-EntrySection -Entry $result.Entry -Heading '### Return-to-Design Conditions')[0] | Should -BeExactly '- `input:density`: a change of this input reopens G3, G4.'
        }

        It 'scope and uncertainties repeat the approval records (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.Record.G2.option = 'fixture-option-c'
            $fixture.Record.G3.accepted_uncertainties = @('Load time on slow disks is not measured.')

            $result = Invoke-HandoffWriter -Fixture $fixture

            $scope = (Get-EntrySection -Entry $result.Entry -Heading '### Approved Scope and Revisions') -join "`n"
            foreach ($gate in 'G1', 'G2', 'G3', 'G4') {
                $record = $fixture.Record[$gate]
                $scope.Contains("- ${gate}: option ``$($record.option)``, approved at $($record.approved_at), next permitted scope ``$($record.next_permitted_scope)``") | Should -BeTrue -Because $scope
                $scope.Contains("``.dev/ux/sample/approvals/$gate-1.json``; manifest SHA-256 ``$($record.manifest_sha256)``") | Should -BeTrue -Because $scope
            }
            $scope.Contains("repository ``$($fixture.Record.G4.scope.repository)``, workflow ``sample``") | Should -BeTrue
            Get-EntrySection -Entry $result.Entry -Heading '### Accepted Uncertainties' | Should -BeExactly @('- G3: Load time on slow disks is not measured.')
        }
    }

    Context 'citations' {
        It 'cites each manifest entry with its recomputed hash (fixture)' {
            $fixture = Get-UxHandoffFixture

            $row = Get-CitationRow -Result (Invoke-HandoffWriter -Fixture $fixture)

            $row.Count | Should -Be 4
            foreach ($item in $row) {
                $item.sha256 | Should -MatchExactly '^[0-9a-f]{64}$'
                $item.sha256 | Should -BeExactly ([System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([byte[]] (ConvertTo-UxFixtureByte -Content $fixture.File[$item.target]))).ToLowerInvariant())
            }
            $row.gate | Should -BeExactly @('G1', 'G2', 'G3', 'G4')
        }

        It 'citations sort ordinally by gate then target (fixture)' {
            $fixture = Get-UxHandoffFixture
            foreach ($path in 'B.png', 'a.png') { $fixture.File[$path] = "fixture $path" }
            Set-UxHandoffFixtureManifest -Fixture $fixture -Gate 'G2' -EvidencePath 'a.png', 'B.png'

            $row = Get-CitationRow -Result (Invoke-HandoffWriter -Fixture $fixture)

            @($row | ForEach-Object { "$($_.gate) $($_.target)" }) | Should -BeExactly @(
                'G1 .dev/ux/sample/evidence/fixture-G1.md', 'G2 B.png', 'G2 a.png', 'G3 .dev/ux/sample/evidence/fixture-G3.md', 'G4 .dev/ux/sample/evidence/fixture-G4.md'
            )
        }

        It 'cites a Penpot target by IDs and export hash (fixture)' {
            $fixture = Get-UxHandoffFixture -WithPenpot

            $result = Invoke-HandoffWriter -Fixture $fixture

            $row = @(Get-CitationRow -Result $result | Where-Object { $_.kind -ceq 'penpot-board' -and $_.gate -ceq 'G4' })
            $row.Count | Should -Be 1
            "$($row[0].file_id) $($row[0].page_id) $($row[0].board_id)" | Should -BeExactly 'fixture-file-1 fixture-page-1 fixture-board-1'
            $manifest = ConvertFrom-UxFixtureJson -Text $fixture.File['.dev/ux/sample/approvals/G4-1.manifest.json']
            $row[0].sha256 | Should -BeExactly $manifest.penpot[0].export_sha256
            $line = @(Get-EntrySection -Entry $result.Entry -Heading '### Approved Artifacts (SHA-256)' | Where-Object { $_.StartsWith('- G4: Penpot') })
            $line | Should -BeExactly @("- G4: Penpot file ``fixture-file-1``, page ``fixture-page-1``, board ``fixture-board-1``, export ``.dev/ux/sample/evidence/fixture-G4.png``, SHA-256 ``$($row[0].sha256)``")
        }

        It 'cites a G3 combined candidate alone (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.Record.G3.option = 'fixture-option-combined'
            $fixture.Record.G3.candidate_lineage = @('fixture-candidate-one', 'fixture-candidate-two')

            $result = Invoke-HandoffWriter -Fixture $fixture

            $row = @(Get-CitationRow -Result $result | Where-Object { $_.gate -ceq 'G3' })
            $row.Count | Should -Be 1
            $row[0].approval.option | Should -BeExactly 'fixture-option-combined'
            foreach ($text in $result.Citation, $result.Entry) { $text.Contains('fixture-candidate-') | Should -BeFalse }
        }

        It 'cites a shared foundation with its own approval (fixture)' {
            $fixture = Get-UxHandoffFixture
            $base = Get-UxFixtureRun -Approved 'G2' -Slug 'shared-base'
            $base.Record.G2.option = 'fixture-base-option'
            foreach ($path in $base.File.Keys) { $fixture.File[$path] = $base.File[$path] }
            $recordPath = '.dev/ux/shared-base/approvals/G2-1.json'
            $fixture.Record.G2.reuses = @(@{ workflow_slug = 'shared-base'; gate = 'G2'; approval_record_path = $recordPath; manifest_sha256 = $base.Record.G2.manifest_sha256 })

            $result = Invoke-HandoffWriter -Fixture $fixture

            $row = @(Get-CitationRow -Result $result | Where-Object { $_.kind -ceq 'shared-foundation' })
            $row.Count | Should -Be 1
            "$($row[0].gate) $($row[0].target) $($row[0].sha256)" | Should -BeExactly "G2 $recordPath $($base.Record.G2.manifest_sha256)"
            "$($row[0].approval.record_path) $($row[0].approval.workflow_slug) $($row[0].approval.gate) $($row[0].approval.option)" | Should -BeExactly "$recordPath shared-base G2 fixture-base-option"
            ((Get-EntrySection -Entry $result.Entry -Heading '### Approved Scope and Revisions')[-1]) | Should -BeExactly "- G2 reuses the shared foundation ``$recordPath``: workflow ``shared-base``, gate G2, option ``fixture-base-option``, approved at $($base.Record.G2.approved_at)"
        }

        It 'manifest hash equals the citations text hash (fixture)' {
            $result = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture -WithPenpot)

            $expected = [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([byte[]] $result.Io.File[$script:HandoffCitationPath])).ToLowerInvariant()
            $result.Entry.Contains("`n- UX Handoff Manifest SHA-256: $expected`n") | Should -BeTrue
        }
    }

    Context 'determinism' {
        It 'two renders are byte-identical (fixture)' {
            $first, $second = 1..2 | ForEach-Object { Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture -WithPenpot -DependsOn @{ G2 = 'input:b', 'input:a' }) }

            $second.Entry | Should -BeExactly $first.Entry
            $second.Citation | Should -BeExactly $first.Citation
        }

        It 'rerun over identical targets returns Unchanged (fixture)' {
            $first = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture)
            $first.Message | Should -BeExactly 'Created: .dev/potential/2026-12-31-ux-sample-slice-1.md'
            $first.Log.WriteText.Clear()

            $second = Invoke-HandoffWriter -Io $first.Io

            $second.Message | Should -BeExactly 'Unchanged: .dev/potential/2026-12-31-ux-sample-slice-1.md'
            $second.Log.WriteText.Count | Should -Be 0
        }

        It 'an identical entry without citations gets only the citations (fixture)' {
            $first = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture)
            $first.Io.File.Remove($script:HandoffCitationPath)
            $first.Log.WriteText.Clear()

            $second = Invoke-HandoffWriter -Io $first.Io

            $second.Message | Should -BeExactly 'Created: .dev/potential/2026-12-31-ux-sample-slice-1.md'
            @($second.Log.WriteText) | Should -BeExactly @($script:HandoffCitationPath)
        }

        It 'renders U+2014 and emits only ASCII (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.first_slice = "Panel $([char]0x2014) read only $([char]::ConvertFromUtf32(0x1F600))$([char]0x0C)## x"
            $fixture.Record.G1.option = "option $([char]0x2014) one"
            $fixture.Receipt.G1.option = $fixture.Record.G1.option

            $result = Invoke-HandoffWriter -Fixture $fixture

            Get-EntrySection -Entry $result.Entry -Heading '### First Bounded Slice' | Should -BeExactly @('Panel U+2014 read only U+1F600U+000C## x')
            foreach ($text in $result.Entry, $result.Citation) { $text | Should -Not -MatchExactly '[^\x0A\x20-\x7E]' }
        }
    }

    Context 'heading guard' {
        It 'heading guard escapes <Name> (fixture)' -ForEach @(
            @{ Name = 'an unfenced heading'; Value = "Before`n## Injected`nAfter"; Expected = @('Before', '\## Injected', 'After') }
            @{ Name = 'a fenced heading'; Value = "``````text`n## Fenced`n``````"; Expected = @('```text', '\## Fenced', '```') }
            @{ Name = 'a heading marker with a tab'; Value = "Before`n##`tInjected"; Expected = @('Before', "\##`tInjected") }
            @{ Name = 'a heading marker alone on a line'; Value = "Before`n##`nAfter"; Expected = @('Before', '\##', 'After') }
        ) {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.first_slice = $Value

            $result = Invoke-HandoffWriter -Fixture $fixture

            Get-EntrySection -Entry $result.Entry -Heading '### First Bounded Slice' | Should -BeExactly $Expected
            @($result.Entry -split "`n" | Where-Object { $_.StartsWith('## ') }).Count | Should -Be 6
        }

        It 'input text in <Place> starts no section for the <Reader> reader (fixture)' -ForEach $script:PlaceRow {
            $fixture = Get-UxHandoffFixture
            $null = & $Edit $fixture "Before`n##`tInjected`n##`n## Injected`n  ## Injected"

            $entry = (Invoke-HandoffWriter -Fixture $fixture).Entry

            $entry.Contains('Injected') | Should -BeTrue -Because "the text of $Place is in the entry"
            [regex]::Matches($entry, "(?m)$Pattern").Count | Should -Be 6
            $section = [regex]::Match($entry, "(?ms)${Pattern}Proposed Behavior\s*\r?\n(.*?)(?=$Pattern|\z)").Groups[1].Value
            @($section -split "`n" | Where-Object { $_ -cmatch '^### ' }) | Should -BeExactly @(
                '### Approved Scope and Revisions', '### Approved Artifacts (SHA-256)', '### Screen, State, and Transition Mapping', '### Components, Styles, Tokens, and Assets'
                '### Platform Boundaries to Preserve', '### First Bounded Slice', '### Exclusions'
            )
        }
    }

    Context 'read and write sets' {
        BeforeAll { $script:Success = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture) }

        It 'success ReadText read set is exact (fixture)' {
            @($script:Success.Log.ReadText | Sort-Object -Unique) | Should -BeExactly @('.dev/ux/sample/handoff/handoff-input.json')
            @($script:Success.Log.ReadBytes) | Should -Contain 'artifacts/orchestration/ux-state.json'
        }

        It 'success WriteText write set is exact (fixture)' {
            $script:Success.Log.WriteText.Count | Should -Be 2
            @($script:Success.Log.WriteText | Sort-Object) | Should -BeExactly @(@($script:HandoffEntryPath, $script:HandoffCitationPath) | Sort-Object)
        }

        It 'citations path is under the ux handoff folder (fixture)' {
            @($script:Success.Log.WriteText) | Should -Contain '.dev/ux/sample/handoff/handoff-citations.json'
        }
    }

    Context 'docs root' {
        It 'entry path for docs root <Case> (fixture)' -ForEach @(
            @{ Case = '.dev'; Routing = '{ "development_docs_root": ".dev" }'; Expected = '.dev/potential/2026-12-31-ux-sample-slice-1.md' }
            @{ Case = 'docs/features'; Routing = '{ "development_docs_root": "docs/features" }'; Expected = 'docs/features/potential/2026-12-31-ux-sample-slice-1.md' }
            @{ Case = 'null default'; Routing = $null; Expected = 'docs/features/potential/2026-12-31-ux-sample-slice-1.md' }
        ) {
            $io = Get-UxHandoffFixtureSeam -Fixture (Get-UxHandoffFixture) -RoutingText $Routing

            $result = Invoke-HandoffWriter -Io $io

            $result.Message | Should -BeExactly "Created: $Expected"
            @($result.Log.WriteText | Sort-Object) | Should -BeExactly @(@($Expected, '.dev/ux/sample/handoff/handoff-citations.json') | Sort-Object)
            @($result.Log.DocsRootReadText) | Should -BeExactly @('config/orchestration-routing.json')
        }

        It 'a docs root resolver failure throws before any write (fixture)' {
            $io = Get-UxHandoffFixtureSeam -Fixture (Get-UxHandoffFixture) -RoutingText '{ "development_docs_root": "fixture-root" }'

            { Invoke-HandoffWriter -Io $io } | Should -Throw '*development_docs_root*fixture-root*'
            $io.Log.WriteText.Count | Should -Be 0
        }
    }

    Context 'receipt lookup' {
        It 'default receipt lookup is built from the repository root (fixture)' {
            $fixture = Get-UxHandoffFixture
            $io = Get-UxHandoffFixtureSeam -Fixture $fixture
            $script:InjectedLookup = $io.Seam.ReceiptLookup
            $io.Seam.Remove('ReceiptLookup')
            Mock Get-UxApprovalReceiptLookup -ModuleName UxImplementationHandoff { $script:InjectedLookup }

            $result = Invoke-HandoffWriter -Io $io -RepositoryRoot 'C:\fixture\repo'

            $result.Message | Should -BeLike 'Created: *'
            $repository = $fixture.State.repository
            Should -Invoke Get-UxApprovalReceiptLookup -ModuleName UxImplementationHandoff -Times 1 -Exactly -ParameterFilter { $RepositoryRoot -ceq 'C:/fixture/repo' -and $Repository -ceq $repository -and $WorkflowSlug -ceq 'sample' -and $null -ne $ByteReader }
        }

        It 'an injected receipt lookup replaces the default one (fixture)' {
            Mock Get-UxApprovalReceiptLookup -ModuleName UxImplementationHandoff { throw 'fixture: the default lookup was built' }

            (Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture)).Message | Should -BeLike 'Created: *'
            Should -Invoke Get-UxApprovalReceiptLookup -ModuleName UxImplementationHandoff -Times 0 -Exactly
        }
    }

    Context 'platform independence' {
        It 'output is independent of the repository root (fixture)' {
            $first, $second = '/fixture/repo', 'D:\fixture\other' | ForEach-Object { Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture) -RepositoryRoot $_ }

            $second.Entry | Should -BeExactly $first.Entry
            $second.Citation | Should -BeExactly $first.Citation
        }

        It 'writer output holds no CR for CRLF input (fixture)' {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.first_slice = "line 1`r`n## line 2`rline 3`r`n"
            $fixture.HandoffInput.exclusions = @("a`r`nb")

            $result = Invoke-HandoffWriter -Fixture $fixture

            Get-EntrySection -Entry $result.Entry -Heading '### First Bounded Slice' | Should -BeExactly @('line 1', '\## line 2', 'line 3')
            Get-EntrySection -Entry $result.Entry -Heading '### Exclusions' | Should -BeExactly @('- a', '  b')
            foreach ($text in $result.Entry, $result.Citation) {
                $text.Contains("`r") | Should -BeFalse
                $text | Should -MatchExactly '[^\n]\n\z'
            }
        }

        It 'seam paths hold no backslash for a backslash root (fixture)' {
            $result = Invoke-HandoffWriter -Fixture (Get-UxHandoffFixture -WithPenpot) -RepositoryRoot 'C:\fixture\repo'

            $path = @($result.Log.Values | ForEach-Object { $_ } | Where-Object { $_ -notlike '*|*' })
            $path.Count | Should -BeGreaterThan 10
            @($path | Where-Object { $_.Contains('\') -or $_ -cmatch '^(?:/|[A-Za-z]:)' }) | Should -BeNullOrEmpty
        }
    }
}
