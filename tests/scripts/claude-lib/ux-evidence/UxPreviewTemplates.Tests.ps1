#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract tests of the preview templates of the gated UX workflow (issue #1329).

.DESCRIPTION
    Files are read only. Whitespace is collapsed before a match, so a line break cannot hide a token.
#>

BeforeDiscovery {
    $script:TemplateFile = 'storybook-story.tsx.template', 'msw-handlers.ts.template', 'ipc-mock-adapter.ts.template', 'sidecar-mock-adapter.ts.template', 'preview-guidance.md'
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:TemplateRoot = Join-Path $script:RepoRoot '.claude/lib/ux-evidence/templates'

    function Get-TemplateText {
        # Return the text of one template file with collapsed whitespace.
        param([string] $Name)
        return (Get-Content -LiteralPath (Join-Path $script:TemplateRoot $Name) -Raw) -replace '\s+', ' '
    }
}

Describe 'Preview templates' {
    It 'starts <_> with the disclaimer' -ForEach $script:TemplateFile {
        # Act
        $line = @(Get-Content -LiteralPath (Join-Path $script:TemplateRoot $_) -TotalCount 20)
        $text = Get-TemplateText $_

        # Assert
        $line[0] | Should -Match 'UX-13 PREVIEW DISCLAIMER'
        foreach ($check in 'native Electron focus', 'shortcuts', 'native dialogs', 'window sizing or scaling', 'sidecar lifecycle') {
            @($line | Where-Object { $_ -match "^(// )?- $([regex]::Escape($check))$" }).Count | Should -Be 1 -Because "the line of '$check' is required"
        }
        $text | Should -Match 'recorded as not performed until run in the shell'
    }

    It 'holds the tokens of <Name>' -ForEach @(
        @{ Name = 'storybook-story.tsx.template'; Token = 'satisfies Meta<', 'StoryObj', 'CSF4', '__COMPONENT__' }
        @{ Name = 'msw-handlers.ts.template'; Token = 'http.get(', 'HttpResponse.json(', "from 'msw'", "from 'msw/http'", '__ENDPOINT__' }
        @{ Name = 'ipc-mock-adapter.ts.template'; Token = 'interface ElectronApi', 'window.electronAPI', 'exposeInMainWorld', 'ipcRenderer.invoke' }
        @{ Name = 'sidecar-mock-adapter.ts.template'; Token = 'http.get(', 'HttpResponse.json(', 'ElectronApi', 'simulateStart', 'simulateReady', 'simulateCrash', '__ENDPOINT__' }
    ) {
        $text = Get-TemplateText $Name
        foreach ($item in $Token) { $text | Should -Match ([regex]::Escape($item)) }
    }

    It 'does not expose ipcRenderer in <_>' -ForEach 'ipc-mock-adapter.ts.template', 'sidecar-mock-adapter.ts.template' {
        # Comment markers are removed, so a call that is shown as an example is checked too.
        $text = (Get-TemplateText $_) -replace '// ', ''
        $text | Should -Not -Match "exposeInMainWorld\(\s*['`"]ipcRenderer['`"]"
        $text | Should -Not -Match 'exposeInMainWorld\([^,]*,\s*ipcRenderer\s*\)'
        $text | Should -Not -Match '[{,]\s*ipcRenderer\s*[,}]'
        $text | Should -Not -Match '\bipcRenderer\s*:|:\s*ipcRenderer\s*[,}]'
    }

    It 'documents every placeholder in the guidance' {
        $guidance = Get-TemplateText 'preview-guidance.md'
        $used = foreach ($file in Get-ChildItem -LiteralPath $script:TemplateRoot -Filter '*.template') { [regex]::Matches((Get-TemplateText $file.Name), '__[A-Z]+__').Value }
        $used = @($used | Sort-Object -Unique)
        $used | Should -BeExactly @('__COMPONENT__', '__ENDPOINT__')
        foreach ($placeholder in $used) { $guidance | Should -Match "\| ``$placeholder`` \|" }
    }

    It 'gives every other file the template suffix' {
        $name = @(Get-ChildItem -LiteralPath $script:TemplateRoot -File -Recurse | ForEach-Object { $_.Name } | Where-Object { $_ -cne 'preview-guidance.md' })
        $name.Count | Should -Be 4
        $name | Should -Match '\.template$'
    }

    It 'adds no preview package to <_>' -ForEach 'package.json', 'extensions/drm-harness/package.json' {
        $package = ConvertFrom-Json -AsHashtable -InputObject (Get-Content -LiteralPath (Join-Path $script:RepoRoot $_) -Raw)
        $dependency = foreach ($map in $package.Keys | Where-Object { $_ -like '*dependencies' }) { $package[$map].Keys }
        $dependency | Should -Not -BeNullOrEmpty
        @($dependency | Where-Object { $_ -cmatch '^(msw|storybook|@storybook/.*)$' }) | Should -BeNullOrEmpty
    }
}
