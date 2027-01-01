#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract tests of the Penpot live-check runbook and of the MCP configuration rule (issue #1329).
#>

Describe 'Penpot live-check runbook' {
    BeforeAll {
        $script:Library = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/ux-evidence").Path
        $script:Text = Get-Content -LiteralPath (Join-Path $script:Library 'penpot-live-check-runbook.md') -Raw
    }

    It 'has the section "<_>"' -ForEach @(
        'Scope and safety', '1. Register the server', '2. Authenticate', '3. Write observations', '4. Scoped read', '5. One reversible change'
        '6. Interrupted write', '7. SVG export with hash', '8. Confirm the open assumptions', '9. Read the status'
    ) {
        $script:Text | Should -Match "(?m)^## $([regex]::Escape($_))\r?$"
    }

    It 'holds the token "<_>"' -ForEach @(
        'claude mcp add', 'codex mcp add', 'https://design.penpot.app/mcp/stream', 'UX workflow test', 'unverified', 'owner_authentication', 'I1', 'I2', 'I3'
        'PENPOT_RESUME_BLOCKED', '-Action resume', '-State failed', 'not performed', 'source: live', 'data:image/svg+xml;base64,', 'Invoke-UxEvidenceCapture.ps1'
        'I1 does not hold', 'The PNG export is saved as a file', 'This check keeps the SVG route of section 7'
        'penpot.currentUser.sessionId', 'An empty value is reported as `PENPOT_DISCONNECTED`.'
    ) {
        $script:Text | Should -Match ([regex]::Escape($_))
    }

    It 'holds no token value' {
        $script:Text | Should -Not -Match 'userToken='
    }

    It 'belongs to a library whose code names no MCP configuration file' {
        $code = @(Get-ChildItem -LiteralPath $script:Library -File -Recurse | Where-Object { $_.Extension -in '.ps1', '.psm1' })
        $code.Count | Should -Be 6
        $code | Select-String -SimpleMatch -Pattern '.claude.json', 'config.toml', '.mcp.json', 'userToken' | Should -BeNullOrEmpty
    }
}
