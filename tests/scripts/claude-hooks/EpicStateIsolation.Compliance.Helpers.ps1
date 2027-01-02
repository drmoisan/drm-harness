<#
.SYNOPSIS
    Compliance helpers for the epic-state isolation guard (issue #737).

.DESCRIPTION
    Dot-sourced after EpicStateIsolation.Discovery.Helpers.ps1 and EpicStateIsolation.Helpers.ps1,
    whose functions these helpers call. For one suite they compute the loaded-source closure and
    the seam census, map each seam to a requirement, and decide compliance by form F1 (a direct
    null Mock in the outermost BeforeAll, or the Register-EpicStateBaselineMock helper form), form
    F2 (seam under test, with synthetic-path literals), or form F3 (a cwd-derived resolver pinned
    to a synthetic root). Process-spawning suites are reported and never fail the guard.

    Every function takes an optional -ReadSource script block (repository-relative path in, text
    or $null out), so fixtures run over in-memory text. No function creates a file, runs a
    process, or reads gitignored state. This file is not mirrored under
    extensions/drm-harness/resources/.

    $script:EpicStateSuiteStateCache is a deliberate memo exception to the no-mutable-state rule
    (issue #1307), as in EpicStateIsolation.Discovery.Helpers.ps1: it is deterministic and keyed by
    reader instance and suite path, so the compliance, probe-seam, and probe rows of one suite share one
    suite state. The report rows read the suite text through the same per-reader memo as the closure and
    reuse the loads computed for that text. Dot-sourcing this file replaces the memo with an empty one.
    Callers do not modify a state.
#>
. (Join-Path $PSScriptRoot 'EpicStateIsolation.SyntaxIndex.Helpers.ps1')

$script:EpicStateSuiteStateCache = [System.Collections.Generic.Dictionary[object, object]]::new()

function Test-EpicStateSeamUnderTestForm {
    # Pure: form F2. True when every direct call to the seam passes a /synthetic-worktrees/ literal
    # and the suite mocks Test-Path and Get-Content with a ParameterFilter on that literal.
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Ast,
        [Parameter(Mandatory)] [string] $Seam
    )
    $calls = Get-EpicStateSyntaxNode -Node $Ast -Kind "Command:$Seam"
    if ($calls.Count -eq 0) { return $false }
    foreach ($call in $calls) {
        $synthetic = @((Get-EpicStateSyntaxValue -Node $call) -cmatch '^/synthetic-worktrees/')
        if ($synthetic.Count -eq 0) { return $false }
    }
    foreach ($target in 'Test-Path', 'Get-Content') {
        $filtered = $false
        foreach ($mock in (Get-EpicStateSyntaxNode -Node $Ast -Kind 'Command:Mock')) {
            if ((Get-EpicStateIsolationMockBinding -Command $mock).CommandName -ne $target) { continue }
            $elements = $mock.CommandElements
            for ($index = 1; $index -lt $elements.Count; $index++) {
                $element = $elements[$index]
                if ($element -isnot [System.Management.Automation.Language.CommandParameterAst] -or $element.ParameterName -ne 'ParameterFilter') { continue }
                $filterNode = if ($null -ne $element.Argument) { $element.Argument } elseif (($index + 1) -lt $elements.Count) { $elements[$index + 1] } else { $null }
                if ($null -ne $filterNode -and $filterNode.Extent.Text.Contains('/synthetic-worktrees/')) { $filtered = $true }
            }
        }
        if (-not $filtered) { return $false }
    }
    return $true
}

function Test-EpicStateResolverPinnedForm {
    # Pure: form F3. True when an outermost BeforeAll mocks the named cwd-derived resolver to
    # return a value containing a /synthetic-worktrees/ literal.
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)] [System.Management.Automation.Language.ScriptBlockAst] $Ast,
        [Parameter(Mandatory)] [string] $Resolver
    )
    foreach ($block in @(Get-EpicStateIsolationOutermostBlock -Ast $Ast)) {
        foreach ($command in (Select-EpicStateSyntaxNode -List @(Get-EpicStateIsolationDirectCommand -Block $block) -Kind 'Command:Mock')) {
            $binding = Get-EpicStateIsolationMockBinding -Command $command
            if ($binding.CommandName -ne $Resolver -or $null -eq $binding.MockWith) { continue }
            if ($binding.MockWith.Extent.Text.Contains('/synthetic-worktrees/')) { return $true }
        }
    }
    return $false
}

function Get-EpicStateSeamRequirement {
    # Pure: one requirement per distinct census seam and scope. A seam defined in a lib .psm1 is a
    # module seam (ModuleName and ModuleFile from that file); any other seam is script-scope
    # (ModuleName $null). A name defined both ways in one closure yields both requirements.
    # DefaultParameterSeam entries are report-only and produce no requirement.
    [OutputType([hashtable])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [object[]] $Census)
    $required = @($Census | Where-Object { $_.Class -ne 'DefaultParameterSeam' })
    $modulePattern = '(^|/)lib/.+\.psm1$'
    $groups = $required | Group-Object -Property { if ($_.DefiningFile -match $modulePattern) { $_.Name + '|' + $_.DefiningFile } else { $_.Name + '|script' } }
    foreach ($group in $groups) {
        $chosen = $group.Group[0]
        $moduleName = $null
        $moduleFile = $null
        if ($chosen.DefiningFile -match $modulePattern) {
            $moduleFile = $chosen.DefiningFile.Split('/')[-1]
            $moduleName = [System.IO.Path]::GetFileNameWithoutExtension($moduleFile)
        }
        @{ Seam = $chosen.Name; ModuleName = $moduleName; ModuleFile = $moduleFile; Class = $chosen.Class }
    }
}

function Get-EpicStateSuiteState {
    # Deterministic over the reader: the AST and requirements of one suite, or an error finding.
    # Memoized per reader instance and path; the key also states whether the reader is the repository
    # reader, because only that call adds the library directories (issue #1307).
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $RelativePath,
        [scriptblock] $ReadSource
    )
    $isRepositoryReader = $null -eq $ReadSource
    $reader = if ($isRepositoryReader) { Get-EpicStateSourceReader -RepoRoot $RepoRoot } else { $ReadSource }
    $key = [System.Tuple[object, string]]::new($reader, "$isRepositoryReader" + [char]0 + $RelativePath)
    $known = $null
    if ($script:EpicStateSuiteStateCache.TryGetValue($key, [ref] $known)) { return $known }
    $library = @(if ($isRepositoryReader) { Get-EpicStateLibraryDirectory -RepoRoot $RepoRoot })
    $state = New-EpicStateSuiteState -RelativePath $RelativePath -ReadSource $reader -LibraryDirectory $library
    $script:EpicStateSuiteStateCache[$key] = $state
    return $state
}

function New-EpicStateSuiteState {
    # Deterministic over the reader: compute one suite state without the memo of Get-EpicStateSuiteState.
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Builds one in-memory object and changes no system state.')]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [string] $RelativePath,
        [Parameter(Mandatory)] [scriptblock] $ReadSource,
        [string[]] $LibraryDirectory = @()
    )
    $text = Get-EpicStateMemoSourceText -Path $RelativePath -ReadSource $ReadSource
    if ($null -eq $text) { return [pscustomobject]@{ Error = "${RelativePath}: suite file not found"; Ast = $null; Requirement = @() } }
    $parsed = Get-EpicStateParsedSource -Text $text
    if ($parsed.ErrorCount -gt 0) { return [pscustomobject]@{ Error = "${RelativePath}: parse error: $($parsed.FirstError)"; Ast = $null; Requirement = @() } }
    # Suites that name the same hooks have the same closure, so they share one requirement list (issue #1307).
    $table = Get-EpicStateClosureNodeTable -ReadSource $ReadSource -LibraryDirectory $LibraryDirectory
    $seed = @(Get-EpicStateHookLiteral -SuiteText $text) -join [char]0
    if (-not $table.Requirement.ContainsKey($seed)) {
        $closure = @(Get-EpicStateLoadedSourceClosure -SuiteText $text -ReadSource $ReadSource -LibraryDirectory $LibraryDirectory)
        $table.Requirement[$seed] = [object[]]@(Get-EpicStateSeamRequirement -Census @(Get-EpicStateSeamCensus -ClosureFile $closure))
    }
    return [pscustomobject]@{ Error = $null; Ast = $parsed.Ast; Requirement = $table.Requirement[$seed] }
}

function Get-EpicStateSuiteCompliance {
    # Findings for one suite, each in the form "<path>: seam <name>: <violated rule>"; empty when
    # compliant. A missing or unparseable suite yields one finding that names the path.
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $RelativePath,
        [scriptblock] $ReadSource
    )
    $state = Get-EpicStateSuiteState -RepoRoot $RepoRoot -RelativePath $RelativePath -ReadSource $ReadSource
    if ($null -ne $state.Error) { return $state.Error }
    foreach ($item in $state.Requirement) {
        $form1 = @(Get-EpicStateIsolationFinding -Ast $state.Ast -Requirement @($item))
        if ($form1.Count -eq 0) { continue }
        if (Test-EpicStateSeamUnderTestForm -Ast $state.Ast -Seam $item.Seam) { continue }
        if ($item.Class -eq 'CwdDerivedResolver' -and (Test-EpicStateResolverPinnedForm -Ast $state.Ast -Resolver $item.Seam)) { continue }
        "${RelativePath}: seam $($item.Seam): $($form1[0])"
    }
}

function Get-EpicStateProbeSeam {
    # The named seams (PI-2) for which the suite complies by form F1 or the helper form, in the order
    # the closure census reports them. A suite that complies only by form F2 or F3 returns nothing.
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $RelativePath,
        [scriptblock] $ReadSource
    )
    $named = @('Get-EpicScopeCheckpointText', 'Get-WorktreeRunCheckpointText', 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot')
    $state = Get-EpicStateSuiteState -RepoRoot $RepoRoot -RelativePath $RelativePath -ReadSource $ReadSource
    if ($null -ne $state.Error) { return }
    $found = [System.Collections.Generic.List[string]]::new()
    foreach ($item in $state.Requirement) {
        if ($named -cnotcontains $item.Seam) { continue }
        if (@(Get-EpicStateIsolationFinding -Ast $state.Ast -Requirement @($item)).Count -eq 0 -and -not $found.Contains($item.Seam)) { $found.Add($item.Seam) }
    }
    return [string[]]$found.ToArray()
}

function Test-EpicStateProbeCalledFromIt {
    # Pure: true when the suite AST calls Invoke-EpicStateInterceptionProbe from inside an It script block.
    [OutputType([bool])]
    param([Parameter(Mandatory)] [System.Management.Automation.Language.Ast] $Ast)
    foreach ($call in (Get-EpicStateSyntaxNode -Node $Ast -Kind 'Command:Invoke-EpicStateInterceptionProbe')) {
        $parent = $call.Parent
        while ($null -ne $parent) {
            if ($parent -is [System.Management.Automation.Language.CommandAst] -and $parent.GetCommandName() -eq 'It') { return $true }
            $parent = $parent.Parent
        }
    }
    return $false
}

function Get-EpicStateProbeFinding {
    # One finding when a suite that complies by form F1 or the helper form for a named seam (PI-2)
    # never calls the interception probe from inside an It; nothing otherwise. A caller that already
    # holds the probe seams of the suite passes them as -Seam, which skips the scan (issue #935, PERF).
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $RelativePath,
        [scriptblock] $ReadSource,
        [string[]] $Seam
    )
    $probeSeam = @(if ($PSBoundParameters.ContainsKey('Seam')) { $Seam } else { Get-EpicStateProbeSeam -RepoRoot $RepoRoot -RelativePath $RelativePath -ReadSource $ReadSource })
    if ($probeSeam.Count -eq 0) { return }
    $state = Get-EpicStateSuiteState -RepoRoot $RepoRoot -RelativePath $RelativePath -ReadSource $ReadSource
    if ($null -ne $state.Error) { return $state.Error }
    if (-not (Test-EpicStateProbeCalledFromIt -Ast $state.Ast)) {
        "${RelativePath}: complies for $($probeSeam -join ', ') but never calls Invoke-EpicStateInterceptionProbe from inside an It"
    }
}

function Get-EpicStateProcessSpawningReport {
    # One REPORT line for a process-spawning suite and nothing otherwise; never a finding.
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $RelativePath,
        [scriptblock] $ReadSource
    )
    $reader = $ReadSource
    if ($null -eq $reader) { $reader = Get-EpicStateSourceReader -RepoRoot $RepoRoot }
    $text = Get-EpicStateMemoSourceText -Path $RelativePath -ReadSource $reader
    if ($null -eq $text) { return }
    $launched = @(Get-EpicStateProcessSpawningHook -SuiteText $text)
    if ($launched.Count -gt 0) { "REPORT: $RelativePath launches $($launched -join ', ')" }
}

function Get-EpicStateVariableHookLoadReport {
    # One REPORT-VARIABLE-LOAD line for a suite with variable-built hook loads and nothing otherwise;
    # report-only, never a finding (issue #935, #737 F-3).
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $RepoRoot,
        [Parameter(Mandatory)] [string] $RelativePath,
        [scriptblock] $ReadSource
    )
    $reader = $ReadSource
    if ($null -eq $reader) { $reader = Get-EpicStateSourceReader -RepoRoot $RepoRoot }
    $text = Get-EpicStateMemoSourceText -Path $RelativePath -ReadSource $reader
    if ($null -eq $text) { return }
    $loads = @(Get-EpicStateVariableHookLoad -SuiteText $text)
    if ($loads.Count -gt 0) { "REPORT-VARIABLE-LOAD: $RelativePath loads $($loads -join ', ')" }
}
