#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the text rules of the UX implementation handoff document module (issue #1330).

.DESCRIPTION
    Pure functions over in-memory values. The writer tests of UxImplementationHandoff.Render.Tests.ps1
    cover the citation list and the entry shape.
#>

BeforeAll {
    $script:LibraryRoot = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/ux-workflow").Path
    Import-Module (Join-Path $script:LibraryRoot 'UxHandoffDocument.psm1') -Force -ErrorAction Stop
}

AfterAll {
    Remove-Module -Name UxHandoffDocument -Force -ErrorAction SilentlyContinue
}

Describe 'UxHandoffDocument' {
    Context 'ConvertTo-UxHandoffAscii' {
        It 'renders <Case>' -ForEach @(
            @{ Case = 'a null text as an empty text'; Text = $null; Expected = '' }
            @{ Case = 'CRLF and a lone CR as LF'; Text = "a`r`nb`rc"; Expected = "a`nb`nc" }
            @{ Case = 'a tab as written'; Text = "a`tb"; Expected = "a`tb" }
            @{ Case = 'a form feed as its code'; Text = "a$([char]0x0C)b"; Expected = 'aU+000Cb' }
            @{ Case = 'the delete character as its code'; Text = "a$([char]0x7F)"; Expected = 'aU+007F' }
            @{ Case = 'a surrogate pair as one code point'; Text = [char]::ConvertFromUtf32(0x1F600); Expected = 'U+1F600' }
            @{ Case = 'an unpaired surrogate as its code'; Text = "$([char]0xD83D)x"; Expected = 'U+D83Dx' }
        ) {
            ConvertTo-UxHandoffAscii -Text $Text | Should -BeExactly $Expected
        }

        It 'renders one line with Inline' {
            ConvertTo-UxHandoffAscii -Text "a`r`n`tb`nc" -Inline | Should -BeExactly 'a b c'
        }
    }

    Context 'ConvertTo-UxHandoffBlock' {
        It 'renders <Case>' -ForEach @(
            @{ Case = 'null'; Value = $null; Expected = @('none') }
            @{ Case = 'a number in the invariant culture'; Value = 1.5; Expected = @('1.5') }
            @{ Case = 'a boolean'; Value = $true; Expected = @('true') }
            @{ Case = 'a text without its outer line ends'; Value = "`na`n`nb`n"; Expected = @('a', '', 'b') }
            @{ Case = 'a multi-line list item with an indent'; Value = @("a`n## b", 'c'); Expected = @('- a', '  \## b', '- c') }
            @{ Case = 'object members in ordinal order'; Value = 'replaced below'; Expected = $null }
            @{ Case = 'an object in a list'; Value = @(, @{ k = @{ n = 2 } }); Expected = @('- - k:', '    - n: 2') }
            @{ Case = 'an object with a member named Keys'; Value = @{ Screen = 'Editor'; Keys = 'Ctrl+S saves' }; Expected = @('- Keys: Ctrl+S saves', '- Screen: Editor') }
            @{ Case = 'an object with members named Values and Count'; Value = @{ Values = @('a', 'b'); Count = 3 }; Expected = @('- Count: 3', '- Values:', '  - a', '  - b') }
            @{ Case = 'a heading marker with a tab'; Value = "a`n##`tb"; Expected = @('a', "\##`tb") }
            @{ Case = 'a heading marker alone on a line'; Value = "a`n##`nb"; Expected = @('a', '\##', 'b') }
            @{ Case = 'a heading marker after a blank or a tab'; Value = " ## a`n`t## b"; Expected = @(' \## a', "`t\## b") }
            @{ Case = 'a heading marker in a nested object value'; Value = @{ outer = @(, @{ inner = "x`n## y`n ## z" }) }; Expected = @('- outer:', '  - - inner: x', '      \## y', '       \## z') }
            @{ Case = 'a heading marker as the first line of a list item'; Value = @('## b', 'c'); Expected = @('- \## b', '- c') }
            @{ Case = 'a level-three heading, a marker without white space, and a marker after a list marker as written'; Value = "### c`n##c`n- ## d"; Expected = @('### c', '##c', '- ## d') }
        ) {
            if ($null -eq $Expected) {
                # A case-sensitive table, as the JSON reader of the library returns it.
                $Value = ConvertFrom-Json -InputObject '{ "b": "x", "B": "y", "a": ["p", "q"] }' -AsHashtable
                $Expected = @('- B: y', '- a:', '  - p', '  - q', '- b: x')
            }

            $line = & (Get-Module UxHandoffDocument) { param($Item) ConvertTo-UxHandoffBlock -Value $Item } $Value

            @($line) | Should -BeExactly $Expected
        }
    }

    Context 'Test-UxHandoffContent' {
        It 'reads <Case> as <Expected>' -ForEach @(
            @{ Case = 'an object of blank members'; Value = @{ screen = ' '; states = @() }; Expected = $false }
            @{ Case = 'an object with one filled member beside an empty list'; Value = @{ screen = 'Editor'; transitions = @() }; Expected = $true }
            @{ Case = 'a nested object of blank members'; Value = @{ a = @{ b = ''; c = $null } }; Expected = $false }
            @{ Case = 'an object with a blank member named Values'; Value = @{ Values = '' }; Expected = $false }
            @{ Case = 'an object with a filled member named Values'; Value = @{ Values = 'x' }; Expected = $true }
            @{ Case = 'an object whose only member is the boolean false'; Value = @{ enabled = $false }; Expected = $true }
        ) {
            & (Get-Module UxHandoffDocument) { param($Item) Test-UxHandoffContent -Value $Item } $Value | Should -Be $Expected
        }
    }

    Context 'New-UxHandoffCitationList' {
        It 'sorts boards and a shared foundation with their own hash and approval' {
            # Arrange: G2 has two boards in descending order and one reused foundation; the other gates cite nothing.
            $foundationPath = '.dev/ux/base/approvals/G2-1.json'
            $record = @{}; $recordPath = @{}; $manifest = @{}
            foreach ($gate in 'G1', 'G2', 'G3', 'G4') {
                $record[$gate] = @{ scope = @{ workflow_slug = 'sample' }; gate = $gate; option = 'fixture'; approved_at = '2027-01-02T00:00:00Z'; next_permitted_scope = 'fixture'; reuses = @() }
                $recordPath[$gate] = ".dev/ux/sample/approvals/$gate-1.json"
                $manifest[$gate] = @{ entries = @(); penpot = @() }
            }
            $manifest.G2.penpot = @('board-2', 'board-1' | ForEach-Object { @{ file_id = 'file'; page_id = 'page'; board_id = $_; export_sha256 = "hash-$_"; export_path = "$_.png" } })
            $record.G2.reuses = @(@{ approval_record_path = $foundationPath; manifest_sha256 = 'hash-foundation' })
            $foundation = @{ $foundationPath = @{ scope = @{ workflow_slug = 'base' }; gate = 'G2'; option = 'base'; approved_at = '2027-01-01T00:00:00Z'; next_permitted_scope = 'fixture' } }

            # Act
            $list = New-UxHandoffCitationList -WorkflowSlug 'sample' -Record $record -RecordPath $recordPath -Manifest $manifest -Foundation $foundation

            # Assert: raw order, and each target keeps its own hash and approval.
            @($list.Row | ForEach-Object { "$($_.target)|$($_.sha256)|$($_.approval.record_path)" }) | Should -BeExactly @(
                "$foundationPath|hash-foundation|$foundationPath"
                'penpot:file/page/board-1|hash-board-1|.dev/ux/sample/approvals/G2-1.json'
                'penpot:file/page/board-2|hash-board-2|.dev/ux/sample/approvals/G2-1.json'
            )
            @((ConvertFrom-Json -InputObject $list.Text).citations.target) | Should -BeExactly @($foundationPath, 'penpot:file/page/board-1', 'penpot:file/page/board-2')
        }
    }

    Context 'Get-UxHandoffInputDefect' {
        It 'returns the first missing member of an empty input' {
            Get-UxHandoffInputDefect -WorkflowSlug 'sample' -SliceNumber 1 -InputObject @{} | Should -BeExactly 'the member workflow_slug is missing or empty'
        }

        It 'returns <Expected> for <Case>' -ForEach @(
            # Issue #1385: such an item passes the content rule beside a filled member, and the renderer has no line for it.
            @{ Case = 'a list that holds an empty list'; Value = '{ "screen": "Editor", "steps": [[]] }'; Expected = 'the member first_slice has a list with an empty item' }
            @{ Case = 'a list that holds an empty object'; Value = '{ "screen": "Editor", "steps": ["open", {}] }'; Expected = 'the member first_slice has a list with an empty item' }
            @{ Case = 'an empty object in a list of a nested list'; Value = '{ "screen": "Editor", "detail": { "steps": ["open", [{}]] } }'; Expected = 'the member first_slice has a list with an empty item' }
            @{ Case = 'an empty list in an object of a list'; Value = '[{ "screen": "Editor", "steps": [[]] }]'; Expected = 'the member first_slice has a list with an empty item' }
            @{ Case = 'an empty list that is a member of an object'; Value = '{ "screen": "Editor", "steps": [] }'; Expected = $null }
            @{ Case = 'a filled object with a member named Count'; Value = '{ "screen": "Editor", "steps": [{ "Count": 0 }] }'; Expected = $null }
        ) {
            # The fixture input is complete apart from first_slice, which is read as the library reads JSON.
            $fixture = @{
                workflow_slug = 'sample'; slice_number = 1; screen_state_transition_mapping = 'fixture'; components_styles_tokens_assets = 'fixture'; exclusions = 'fixture'
                platform_boundaries = @{ electron_main = 'fixture'; electron_preload = 'fixture'; electron_renderer = 'fixture'; react = 'fixture'; sidecar_http_ipc = 'fixture' }
                acceptance_criteria = @(, @{ criterion = 'fixture'; evidence = 'fixture' })
                first_slice         = ConvertFrom-Json -InputObject $Value -AsHashtable -NoEnumerate
            }

            $defect = Get-UxHandoffInputDefect -WorkflowSlug 'sample' -SliceNumber 1 -InputObject $fixture

            if ($null -eq $Expected) { $defect | Should -BeNullOrEmpty } else { $defect | Should -BeExactly $Expected }
        }
    }
}
