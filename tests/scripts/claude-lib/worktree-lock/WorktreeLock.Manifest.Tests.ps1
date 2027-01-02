#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Pack-manifest membership and bundle mirror of the worktree-lock helper (issue #1298).

.DESCRIPTION
    Reads the core pack manifest and compares file hashes. No file is written and no process starts.
#>

BeforeAll {
    # Resolve the repository root four levels up: worktree-lock -> claude-lib -> scripts -> tests.
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:Bundle = Join-Path $script:RepoRoot 'extensions/drm-harness/resources/claude-customizations'
    $script:Paths = @((Get-Content -LiteralPath (Join-Path $script:Bundle 'pack-manifests/core.json') -Raw | ConvertFrom-Json).paths)
    $script:LockFile = @('.claude/lib/worktree-lock/AgentWorktreeLock.psm1', '.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1')
}

Describe 'worktree-lock push-down' {
    It 'lists and mirrors <File>' -ForEach @(
        @{ File = '.claude/lib/worktree-lock/AgentWorktreeLock.psm1' }
        @{ File = '.claude/lib/worktree-lock/Invoke-AgentWorktreeUnlock.ps1' }
    ) {
        @($script:Paths | Where-Object { $_ -ceq $File }).Count | Should -Be 1 -Because 'core.json lists the file exactly once'
        $mirror = Join-Path $script:Bundle $File
        Test-Path -LiteralPath $mirror -PathType Leaf | Should -BeTrue
        (Get-FileHash -LiteralPath $mirror -Algorithm SHA256).Hash | Should -BeExactly (Get-FileHash -LiteralPath (Join-Path $script:RepoRoot $File) -Algorithm SHA256).Hash
    }

    It 'leaves no file of the folder unlisted' {
        $onDisk = @(Get-ChildItem -LiteralPath (Join-Path $script:RepoRoot '.claude/lib/worktree-lock') -File | ForEach-Object { ".claude/lib/worktree-lock/$($_.Name)" } | Sort-Object)
        $onDisk | Should -Be @($script:LockFile | Sort-Object)
    }
}
