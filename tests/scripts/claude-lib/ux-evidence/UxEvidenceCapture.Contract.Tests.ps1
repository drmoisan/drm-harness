#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract tests of UxEvidenceCapture.psm1 with the UX workflow library and its own host seams (issue #1329).
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxEvidenceCapture.psm1') -Force -ErrorAction Stop
    . (Join-Path $PSScriptRoot 'UxEvidence.Fixtures.ps1')
}

AfterAll {
    Remove-Module -Name UxEvidenceCapture, UxWorkflow, UxCommon -Force -ErrorAction SilentlyContinue
}

Describe 'UxEvidenceCapture contracts' {
    Context 'approval manifest' {
        BeforeEach { Initialize-CaptureFixture }

        It 'gives the same hashes as the approval manifest over the same bytes' {
            # Arrange
            Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxWorkflow.psm1') -ErrorAction Stop
            $run = Invoke-FixtureCapture -Without 'Viewport'
            $reader = { param($Path) return , $script:File[$Path] }

            # Act
            $manifest = New-UxApprovalManifest -Gate G2 -WorkflowSlug demo -EvidencePaths $run.Entries.path -ByteReader $reader

            # Assert
            $listed = @((ConvertFrom-Json $manifest.Text).entries | ForEach-Object { "$($_.path) $($_.sha256)" })
            $listed.Count | Should -Be 3
            $listed | Sort-Object | Should -BeExactly ($run.Entries | ForEach-Object { "$($_.path) $($_.sha256)" } | Sort-Object)
        }

        It 'returns only paths that the approval manifest accepts' {
            Import-Module (Join-Path $script:RepoRoot '.claude/lib/ux-workflow/UxCommon.psm1') -ErrorAction Stop
            foreach ($path in (Invoke-FixtureCapture @{ SourcePath = 'a\index.html' }).Entries.path) {
                Test-UxRepositoryPath -Value $path | Should -BeTrue
                $path | Should -Not -Match '\\'
            }
        }

        It 'hashes through the shared byte-hash function' {
            Mock -ModuleName UxEvidenceCapture Get-UxByteSha256 { 'fixture-hash' }
            Get-UxEvidenceSha256 -Bytes @(1, 2) | Should -BeExactly 'fixture-hash'
            Should -Invoke -ModuleName UxEvidenceCapture Get-UxByteSha256 -Times 1 -Exactly -ParameterFilter { $Byte.Count -eq 2 }
        }
    }

    Context 'source text' {
        BeforeAll {
            $script:Ast = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $script:RepoRoot '.claude/lib/ux-evidence/UxEvidenceCapture.psm1'), [ref] $null, [ref] $null)

            function Get-StaticCallOwner {
                # Return the enclosing function name of every static call of a member.
                param([string] $Member)
                $calls = @($script:Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and $Node.Static }, $true) | Where-Object { $_.Member.Value -eq $Member })
                foreach ($call in $calls) {
                    $parent = $call.Parent
                    while ($null -ne $parent -and $parent -isnot [System.Management.Automation.Language.FunctionDefinitionAst]) { $parent = $parent.Parent }
                    "$($call.Expression.TypeName.FullName) $($parent.Name)"
                }
            }
            $script:CommandName = @($script:Ast.FindAll({ param($Node) $Node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })
        }

        It 'starts a process only in Invoke-UxChromeExe' {
            Get-StaticCallOwner -Member 'Start' | Should -BeExactly 'System.Diagnostics.Process Invoke-UxChromeExe'
            $script:CommandName | Should -Not -Contain ('Start' + '-Process')
        }

        It 'reads bytes only in Read-UxEvidenceBytes' {
            Get-StaticCallOwner -Member 'ReadAllBytes' | Should -BeExactly 'System.IO.File Read-UxEvidenceBytes'
            $script:CommandName | Should -Not -Contain 'Get-Content'
        }

        It 'does not import a Penpot module' {
            $script:Ast.Extent.Text | Should -Not -Match 'UxPenpot'
        }

        It 'writes no warning stream output' {
            $script:CommandName | Should -Not -Contain 'Write-Warning'
        }
    }
}
