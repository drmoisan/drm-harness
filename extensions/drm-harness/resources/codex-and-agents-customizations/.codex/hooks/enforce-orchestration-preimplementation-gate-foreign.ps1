<#
.SYNOPSIS
    Foreign-repository predicate of the preimplementation gate command leg (issue #1292).

.DESCRIPTION
    Test-OrchestrationGateForeignRepositoryCommand answers true only for a command made entirely of
    `git -C <absolute path> add` and `git -C <absolute path> commit` segments whose every target
    lies outside the session root and every registered worktree and belongs to a repository with a
    different common directory. Each gate then returns its allow decision before the epic-scope
    decision. Conditions 1 to 3 read the command text only, condition 4 reads the existing worktree
    listing, and condition 5 starts one git process per target plus one for the session root.

    Fail-closed contract: any condition that does not hold, a listing that throws or names no
    worktree, and a common directory that cannot be read each return false, and the gate then
    returns the decision it returned before issue #1292.

    Documented residual: this is a policy-level control, not a security control. `git commit-tree`
    followed by `git update-ref` can create a branch commit without the gate, and a hook or an
    editor configured inside the foreign repository can run any program.
.NOTES
    PowerShell 7+. AUTHORITY: PowerShell-authoritative. Functions only; dot-sourced by
    enforce-orchestration-preimplementation-gate-epic-scope.ps1 on both surfaces. Call-time
    dependencies, loaded by each gate: Get-OrchestrationCommandTarget and
    ConvertTo-OrchestrationTargetPath (-targets.ps1), Get-OrchestrationGateCommandTargetOperand
    (-operands.ps1), Get-OrchestrationGateWorktreeList (-epic-scope.ps1),
    Test-OrchestrationCommandTextUnresolvable (enforce-orchestration-preimplementation-gate-helpers.ps1),
    Read-CommandLineSegment, Test-CommandLineTokenLiteral, ConvertFrom-HookTargetWorktreePorcelain,
    and Get-HookTargetWorktreeRelativePath. Byte-identical in .claude/hooks, .codex/hooks, and both
    bundles (enforce-orchestration-preimplementation-gate-foreign.Parity.Tests.ps1).
#>

function Invoke-OrchestrationGateForeignGitExe {
    <#
    .SYNOPSIS
        Executable wrapper for git; returns ExitCode and standard output as Output.
    .OUTPUTS
        System.Management.Automation.PSCustomObject
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param([Parameter(Mandatory)][string[]] $GitArgs)

    $output = & git @GitArgs 2>$null
    return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = (@($output) -join "`n") }
}

function Get-OrchestrationGateRepositoryCommonDir {
    <#
    .SYNOPSIS
        Returns the absolute common git directory of the repository that holds a path, or $null.
    .DESCRIPTION
        git prints the symlink-resolved directory, so a symlinked spelling of the session repository
        yields the session value. The output is trimmed and written with forward slashes. A
        non-zero exit, empty output, or an exception returns $null.
    .PARAMETER Path
        The absolute directory to read.
    .OUTPUTS
        System.String
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string] $Path)

    try {
        $result = Invoke-OrchestrationGateForeignGitExe -GitArgs @('-C', $Path, 'rev-parse', '--path-format=absolute', '--git-common-dir')
    } catch {
        Write-Debug "PREIMPL_FOREIGN_COMMON_DIR_UNREADABLE: ${Path}: $($_.Exception.Message)"
        return $null
    }
    $commonDirectory = ([string]$result.Output).Trim().Replace('\', '/')
    if ($result.ExitCode -ne 0 -or -not $commonDirectory) { return $null }
    return $commonDirectory
}

function Test-OrchestrationGateForeignRepositoryCommand {
    <#
    .SYNOPSIS
        Reports whether every target of a gated git command lies in another repository.
    .DESCRIPTION
        Evaluates five conditions in order and returns false at the first one that fails:
        1. Get-OrchestrationCommandTarget resolves every segment.
        2. No target is the session root, which a non-git segment or a segment without -C contributes.
        3. The operands resolve, every -C selector is literal and holds no glob, brace, or tilde
           character, every segment has the exact shape `git -C <path> [-C <path>...] add|commit`,
           and the text is read the same way by POSIX shells and PowerShell.
        4. No target and no absolute operand is equal to, under, or an ancestor of the session root
           or a registered worktree root, prunable roots included.
        5. The common directory of every target and of the session root is readable, and no target
           value equals the session value.
    .PARAMETER Command
        The full command line.
    .PARAMETER SessionRoot
        The session root; the current location by default.
    .OUTPUTS
        System.Boolean
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][AllowEmptyString()][string] $Command,
        [string] $SessionRoot = (Get-Location).Path
    )

    # Condition 1: every segment resolves to an absolute target.
    $target = Get-OrchestrationCommandTarget -Command $Command -SessionRoot $SessionRoot
    if (-not $target.Resolved -or @($target.Targets).Count -eq 0) { return $false }
    $targets = [string[]]@($target.Targets)

    # Condition 2: no segment acts on the session root.
    $root = ConvertTo-OrchestrationTargetPath -Path $SessionRoot
    foreach ($path in $targets) {
        if ([string]::Equals($path, $root, [System.StringComparison]::OrdinalIgnoreCase)) { return $false }
    }

    # Condition 3: the text names exactly what it acts on, in every shell.
    $operand = Get-OrchestrationGateCommandTargetOperand -Command $Command
    if ($operand.Unresolved) { return $false }
    foreach ($path in $targets) {
        if (-not (Test-CommandLineTokenLiteral -Token $path) -or $path -match '[*?\[\]{}~]') { return $false }
    }
    # PowerShell passes everything after --% unparsed up to a line end or a pipe, whatever the quotes.
    if ($Command.Contains('--%')) { return $false }
    # The only segment shape a foreign command may have: `git`, one or more `-C <path>` pairs, and `add`
    # or `commit`, case-sensitive. It rejects a leading environment assignment (GIT_EDITOR=...), every
    # other git global option (-c core.editor=... runs its value), and every other subcommand
    # (rebase --exec, submodule foreach), each of which can run a nested command in this repository. A
    # selector is quoted as a whole or not at all, because PowerShell ends an argument at the closing
    # quote of '/a'add while a POSIX shell joins it; white space is limited to characters that both
    # shells treat as separators.
    $segmentPattern = '^[ \t\r\n]*git(?:[ \t]+-C[ \t]+(?:''[^'']*''|"[^"]*"|[^\s''"]+))+[ \t]+(?:add|commit)(?:[ \t\r\n]|$)'
    foreach ($record in @(Read-CommandLineSegment -CommandText $Command)) {
        if ($record.TokenText -cnotmatch $segmentPattern) { return $false }
    }
    if ((Test-OrchestrationCommandTextUnresolvable -CommandText $Command) -or $Command -match '\r(?!\n)') { return $false }

    # Condition 4: textual containment against the session root and every registered root. The listing
    # seam is called directly, so the gate's recorded listing-failure state is not changed.
    try {
        $registered = @(ConvertFrom-HookTargetWorktreePorcelain -Text ([string](Get-OrchestrationGateWorktreeList -SessionRoot $SessionRoot)))
    } catch {
        Write-Debug "PREIMPL_FOREIGN_LISTING_FAILED: $($_.Exception.Message)"
        return $false
    }
    if ($registered.Count -eq 0) { return $false }
    $ownRoots = @($SessionRoot) + @($registered | ForEach-Object { [string]$_.Root })
    foreach ($candidate in @($targets) + @($operand.Paths)) {
        foreach ($own in $ownRoots) {
            if ($null -ne (Get-HookTargetWorktreeRelativePath -Path $candidate -WorktreeRoot $own) -or
                $null -ne (Get-HookTargetWorktreeRelativePath -Path $own -WorktreeRoot $candidate)) { return $false }
        }
    }

    # Condition 5: a different repository, which also catches a symlinked spelling of this one.
    $sessionCommonDirectory = Get-OrchestrationGateRepositoryCommonDir -Path $SessionRoot
    if (-not $sessionCommonDirectory) { return $false }
    foreach ($path in $targets) {
        $commonDirectory = Get-OrchestrationGateRepositoryCommonDir -Path $path
        if (-not $commonDirectory) { return $false }
        if ([string]::Equals($commonDirectory.Replace('\', '/'), $sessionCommonDirectory.Replace('\', '/'), [System.StringComparison]::OrdinalIgnoreCase)) { return $false }
    }
    return $true
}
