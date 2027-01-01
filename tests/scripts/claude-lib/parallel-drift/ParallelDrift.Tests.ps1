<#
.SYNOPSIS
    Unit tests for the pure parallel drift-detection module.

.DESCRIPTION
    Covers .claude/lib/parallel-drift/ParallelDrift.psm1 (issue #763), the
    PowerShell port of the checkpoint readers in
    scripts/dev_tools/_parallel_drift_cli_io.py, the detection and recomputation
    functions of scripts/dev_tools/parallel_drift_detection.py and
    scripts/dev_tools/_parallel_drift_scheduling.py, and evaluate_drift. Every
    checkpoint and truth table is an inline, ordinal (case-sensitive) hashtable;
    no file other than the module under test is read, no temporary file is
    created, and no external process is started.
#>

BeforeAll {
    # Resolve the module four levels up: parallel-drift -> claude-lib -> scripts
    # -> tests -> repo root, then into .claude/lib/parallel-drift.
    $script:ModulePath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/parallel-drift/ParallelDrift.psm1").Path
    Import-Module $script:ModulePath -Force -ErrorAction Stop

    # Build an ordinal (case-sensitive) hashtable from alternating keys and values,
    # the shape the entry script's JSON reader produces. The @{} literal is
    # case-insensitive, so the rule below, which flags every case-sensitive
    # hashtable construction, is suppressed for this one helper.
    function Get-OrdinalTable {
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseLiteralInitializerForHashtable', '', Justification = 'Test records mirror the case-sensitive JSON object keys the production reader builds (issue #763, D1).')]
        param([object[]] $Pair)
        $table = [hashtable]::new([System.StringComparer]::Ordinal)
        for ($index = 0; $index -lt $Pair.Count; $index += 2) { $table[[string]$Pair[$index]] = $Pair[$index + 1] }
        return $table
    }

    # The C1 base truth table: one shared surface and two module globs.
    function Get-TestConfig {
        $modules = Get-OrdinalTable -Pair @('python-dev-tools', @('scripts/dev_tools/**'), 'mcp-server', @('packages/mcp-server/**'))
        return Get-OrdinalTable -Pair @('shared_surfaces', @('.claude/settings.json'), 'shared_surface_globs', @(), 'modules', $modules)
    }

    # A declared radius over the given paths, in the six-key invariant-9 shape.
    function Get-TestRadius {
        param([string[]] $Path, [string] $ComputedAt = '2026-08-08T09-00')
        return Get-OrdinalTable -Pair @('paths', @($Path), 'modules', @(), 'shared_surfaces', @(), 'contracts', @(),
            'source', 'declared', 'computed_at', $ComputedAt)
    }

    # One in-flight item record; the radius may be replaced by any value.
    function Get-TestItem {
        param([long] $ItemKey, [object] $Radius, [string] $State = 'in_flight')
        return Get-OrdinalTable -Pair @('issue_num', $ItemKey, 'state', $State, 'blast_radius', $Radius)
    }

    # A checkpoint holding the given items and edges.
    function Get-TestState {
        param([object[]] $Item, [object[]] $Edge = @())
        return Get-OrdinalTable -Pair @('items', $Item, 'conflict_edges', $Edge)
    }

    $script:Config = Get-TestConfig
    $script:Drifter = Get-TestItem -ItemKey 446 -Radius (Get-TestRadius -Path @('scripts/dev_tools/**'))
}

Describe 'ParallelDrift.psm1' {
    It 'imports the blast-radius library and defines none of its functions' {
        # Arrange
        $text = Get-Content -LiteralPath $script:ModulePath -Raw
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ModulePath, [ref] $null, [ref] $null)
        $defined = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true) |
                ForEach-Object { $_.Name })
        $library = @('Test-PathSubsumed', 'Get-BlastRadiusFromObservedPaths', 'Test-BlastRadiusConflict',
            'Get-BlastRadiusPairDecision', 'ConvertTo-NormalizedBlastRadius', 'Get-OrdinalSortedEntry')

        # Assert
        $text.Contains('../blast-radius/BlastRadius.psm1') | Should -BeTrue
        @($defined | Where-Object { $library -contains $_ }) | Should -BeNullOrEmpty
    }

    It 'calls the subsumption, observed-radius, conflict, and pair-decision functions' {
        # Arrange
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:ModulePath, [ref] $null, [ref] $null)
        $commands = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) |
                ForEach-Object { $_.GetCommandName() })
        $references = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.VariableExpressionAst] }, $true) |
                ForEach-Object { $_.VariablePath.UserPath })

        # Assert
        $commands | Should -Contain 'Test-PathSubsumed'
        $commands | Should -Contain 'Get-BlastRadiusFromObservedPaths'
        $commands | Should -Contain 'Get-BlastRadiusPairDecision'
        $references | Should -Contain 'function:Test-BlastRadiusConflict'
    }

    It 'Get-ParallelDriftCheckpointItem rejects a non-list items collection' {
        $state = Get-OrdinalTable -Pair @('items', (Get-OrdinalTable -Pair @('446', @{})), 'conflict_edges', @())

        { Get-ParallelDriftCheckpointItem -State $state } | Should -Throw '*items must be a list*'
    }

    It 'Get-ParallelDriftCheckpointItem rejects a non-object items entry' {
        $state = Get-TestState -Item @(5)

        { Get-ParallelDriftCheckpointItem -State $state } | Should -Throw '*items`[`] entries must be objects*'
    }

    It 'Get-ParallelDriftCheckpointItem returns every object entry in order' {
        $items = Get-ParallelDriftCheckpointItem -State (Get-TestState -Item @($script:Drifter))

        $items.Count | Should -Be 1
        $items[0]['issue_num'] | Should -Be 446
    }

    It 'Get-ParallelDriftCheckpointEdge rejects a non-list conflict_edges collection' {
        $state = Get-OrdinalTable -Pair @('items', @(), 'conflict_edges', 'none')

        { Get-ParallelDriftCheckpointEdge -State $state } | Should -Throw '*conflict_edges must be a list*'
    }

    It 'Get-ParallelDriftCheckpointEdge omits a non-object edge' {
        $edge = Get-OrdinalTable -Pair @('a', [long]445, 'b', [long]446)

        $edges = Get-ParallelDriftCheckpointEdge -State (Get-TestState -Item @() -Edge @('445-446', $edge))

        $edges.Count | Should -Be 1
        $edges[0]['a'] | Should -Be 445
    }

    It 'Get-ParallelDriftItemRecord rejects an item key absent from the checkpoint' {
        { Get-ParallelDriftItemRecord -Item @($script:Drifter) -ItemKey 999 } |
            Should -Throw '*records no items`[`] entry with issue_num 999*'
    }

    It 'Get-ParallelDriftDeclaredPath rejects a non-object blast_radius' {
        { Get-ParallelDriftDeclaredPath -Item (Get-TestItem -ItemKey 446 -Radius 1) } |
            Should -Throw '*blast_radius must be an object*'
    }

    It 'Get-ParallelDriftDeclaredPath rejects a non-list paths value' {
        $radius = Get-OrdinalTable -Pair @('paths', 'src/app.py')

        { Get-ParallelDriftDeclaredPath -Item (Get-TestItem -ItemKey 446 -Radius $radius) } |
            Should -Throw '*blast_radius.paths must be a list*'
    }

    It 'Get-ParallelDriftEscapedPath returns an empty array when every path is subsumed' {
        # Act
        $escaped = Get-ParallelDriftEscapedPath -ChangedPath @('scripts/dev_tools/a.py') -DeclaredPath @('scripts/dev_tools/**')

        # Assert
        , $escaped | Should -BeOfType [string[]]
        $escaped.Count | Should -Be 0
    }

    It 'Get-ParallelDriftEscapedPath returns the paths no declared entry covers' {
        $escaped = Get-ParallelDriftEscapedPath -ChangedPath @('src/b.py', 'docs', 'src/a.py', 'docs/x.md') -DeclaredPath @('docs')

        $escaped | Should -Be @('src/a.py', 'src/b.py')
    }

    It 'Get-ParallelDriftEvent carries exactly the six drift-event keys' {
        # Act
        $driftEvent = Get-ParallelDriftEvent -ItemKey 446 -DeclaredPath @('scripts/**') -ObservedPath @('src/app.py') `
            -EscapedPath @('src/app.py') -At '2026-08-08T10-00' -Action 'raised_blocking_finding'

        # Assert
        @($driftEvent.Keys) | Should -Be @('item_key', 'declared', 'observed', 'escaped_paths', 'at', 'action')
        $driftEvent['escaped_paths'] | Should -Be @('src/app.py')
    }

    It 'Get-ParallelDriftEvent rejects an empty escaped-path list' {
        { Get-ParallelDriftEvent -ItemKey 446 -DeclaredPath @() -ObservedPath @() -EscapedPath @() -At 'x' -Action 'raised_blocking_finding' } |
            Should -Throw '*escaped_paths must not be empty*'
    }

    It 'Get-ParallelDriftExistingEdgePair canonicalizes a reversed edge' {
        $edge = Get-OrdinalTable -Pair @('a', [long]446, 'b', [long]445)

        $pairs = Get-ParallelDriftExistingEdgePair -Edge @($edge)

        $pairs.Count | Should -Be 1
        $pairs[0] | Should -Be @(445, 446)
    }

    It 'Get-ParallelDriftExistingEdgePair omits an edge with identical endpoints' {
        $same = Get-OrdinalTable -Pair @('a', [long]445, 'b', [long]445)
        $unreadable = Get-OrdinalTable -Pair @('a', 'x', 'b', [long]445)

        $pairs = Get-ParallelDriftExistingEdgePair -Edge @($same, $unreadable)

        $pairs.Count | Should -Be 0
    }

    It 'Get-ParallelDriftItemBand returns null for an unreadable band' {
        # Arrange
        $banded = Get-TestItem -ItemKey 445 -Radius $null
        $banded['complexity_band'] = 'C2'
        $unreadable = Get-TestItem -ItemKey 447 -Radius $null
        $unreadable['complexity_band'] = 'C9'

        # Act / Assert
        Get-ParallelDriftItemBand -Item @($banded, $unreadable) -ItemKey 447 | Should -BeNullOrEmpty
        Get-ParallelDriftItemBand -Item @($banded, $unreadable) -ItemKey 999 | Should -BeNullOrEmpty
        Get-ParallelDriftItemBand -Item @($banded, $unreadable) -ItemKey 445 | Should -BeExactly 'C2'
    }

    It 'Test-ParallelDriftObservedPairEdge fails closed for a non-object peer radius' {
        $observed = Get-ParallelDriftObservedRadius -ObservedPath @('docs/notes.md') -Config $script:Config -ComputedAt '2026-08-08T10-05'

        Test-ParallelDriftObservedPairEdge -ObservedRadius $observed -PeerRadius 'not-a-radius' -Config $script:Config | Should -BeTrue
    }

    It 'Test-ParallelDriftObservedPairEdge fails closed for an unparseable peer radius' {
        $observed = Get-ParallelDriftObservedRadius -ObservedPath @('docs/notes.md') -Config $script:Config -ComputedAt '2026-08-08T10-05'
        $peer = Get-OrdinalTable -Pair @('paths', @('src/app.py'))

        Test-ParallelDriftObservedPairEdge -ObservedRadius $observed -PeerRadius $peer -Config $script:Config | Should -BeTrue
    }

    It 'Test-ParallelDriftObservedPairEdge reports no edge for a disjoint peer radius' {
        $observed = Get-ParallelDriftObservedRadius -ObservedPath @('docs/notes.md') -Config $script:Config -ComputedAt '2026-08-08T10-05'

        Test-ParallelDriftObservedPairEdge -ObservedRadius $observed -PeerRadius (Get-TestRadius -Path @('src/app.py')) -Config $script:Config |
            Should -BeFalse
    }

    It 'Get-ParallelDriftNewConflictPair skips a peer that is not in flight' {
        $peer = Get-TestItem -ItemKey 445 -Radius (Get-TestRadius -Path @('src/app.py')) -State 'withdrawn'

        $pairs = Get-ParallelDriftNewConflictPair -Item @($script:Drifter, $peer) -DriftingItemKey 446 -ObservedPath @('src/app.py') `
            -Edge @() -Config $script:Config -ComputedAt '2026-08-08T10-05'

        $pairs.Count | Should -Be 0
    }

    It 'Get-ParallelDriftNewConflictPair skips a pair already recorded as an edge' {
        $peer = Get-TestItem -ItemKey 445 -Radius (Get-TestRadius -Path @('src/app.py'))
        $edge = Get-OrdinalTable -Pair @('a', [long]445, 'b', [long]446)

        $pairs = Get-ParallelDriftNewConflictPair -Item @($script:Drifter, $peer) -DriftingItemKey 446 -ObservedPath @('src/app.py') `
            -Edge @($edge) -Config $script:Config -ComputedAt '2026-08-08T10-05'

        $pairs.Count | Should -Be 0
    }

    It 'Get-ParallelDriftNewConflictPair returns canonical pairs in ascending order' {
        $low = Get-TestItem -ItemKey 445 -Radius (Get-TestRadius -Path @('src/app.py'))
        $high = Get-TestItem -ItemKey 447 -Radius (Get-TestRadius -Path @('src/app.py'))

        $pairs = Get-ParallelDriftNewConflictPair -Item @($script:Drifter, $high, $low) -DriftingItemKey 446 -ObservedPath @('src/app.py') `
            -Edge @() -Config $script:Config -ComputedAt '2026-08-08T10-05'

        $pairs.Count | Should -Be 2
        $pairs[0] | Should -Be @(445, 446)
        $pairs[1] | Should -Be @(446, 447)
    }

    It 'Get-ParallelDriftResult returns no_escape with null drift_event and observed_radius' {
        # Act
        $result = Get-ParallelDriftResult -State (Get-TestState -Item @($script:Drifter)) -Config $script:Config -ItemKey 446 `
            -ChangedPath @('scripts/dev_tools/a.py') -At '2026-08-08T10-00' -ComputedAt '2026-08-08T10-05'

        # Assert
        $result['result'] | Should -BeExactly 'no_escape'
        $result['drift_event'] | Should -BeNullOrEmpty
        $result['observed_radius'] | Should -BeNullOrEmpty
        $result['escaped_paths'].Count | Should -Be 0
        @($result.Keys).Count | Should -Be 9
    }

    It 'Get-ParallelDriftResult returns no_new_conflict with a raised_blocking_finding event' {
        $peer = Get-TestItem -ItemKey 445 -Radius (Get-TestRadius -Path @('src/other.py'))

        $result = Get-ParallelDriftResult -State (Get-TestState -Item @($script:Drifter, $peer)) -Config $script:Config -ItemKey 446 `
            -ChangedPath @('docs/notes.md') -At '2026-08-08T10-00' -ComputedAt '2026-08-08T10-05'

        $result['result'] | Should -BeExactly 'no_new_conflict'
        $result['drift_event']['action'] | Should -BeExactly 'raised_blocking_finding'
        $result['observed_radius']['source'] | Should -BeExactly 'observed'
        $result['halted_item_keys'].Count | Should -Be 0
    }

    It 'Get-ParallelDriftResult returns halt_required with a halted_later_started_item event' {
        $peer = Get-TestItem -ItemKey 445 -Radius (Get-TestRadius -Path @('src/app.py'))

        $result = Get-ParallelDriftResult -State (Get-TestState -Item @($script:Drifter, $peer)) -Config $script:Config -ItemKey 446 `
            -ChangedPath @('src/app.py') -At '2026-08-08T10-00' -ComputedAt '2026-08-08T10-05'

        $result['result'] | Should -BeExactly 'halt_required'
        $result['drift_event']['action'] | Should -BeExactly 'halted_later_started_item'
        $result['halted_item_keys'] | Should -Be @(445)
        $result['newly_conflicting_pairs'][0] | Should -Be @(445, 446)
    }
}

Describe 'ParallelDrift scheduling mode (issue #1294)' {
    BeforeAll {
        # The base truth table plus the committed-minute tolerance member.
        $script:MinuteConfig = Get-TestConfig
        $script:MinuteConfig['conflict_tolerance'] = Get-OrdinalTable -Pair @(
            'tolerance_percent', 100,
            'weights', (Get-OrdinalTable -Pair @('same_file', 90, 'possible_overlap', 20, 'append_only', 10, 'module', 10, 'contract', 90)),
            'band_durations', (Get-OrdinalTable -Pair @('C1', 30, 'C2', 45, 'C3', 90, 'C4', 180)),
            'default_band', 'C1',
            'append_only_paths', @('**/CHANGELOG.md'))

        # A drifting item and a peer that writes the shared surface; a null estimate is omitted.
        function Get-SharedSurfaceItem {
            param([object] $ObservedEstimate = 60, [object] $PeerEstimate = 90)
            $drifter = Get-TestItem -ItemKey 446 -Radius (Get-TestRadius -Path @('src/a.py'))
            $drifter['complexity_band'] = 'C2'
            $peerRadius = Get-TestRadius -Path @('.claude/settings.json', 'src/b.py')
            $peerRadius['shared_surfaces'] = @('.claude/settings.json')
            $peer = Get-TestItem -ItemKey 445 -Radius $peerRadius
            $peer['complexity_band'] = 'C3'
            if ($null -ne $ObservedEstimate) { $drifter['estimated_minutes'] = $ObservedEstimate }
            if ($null -ne $PeerEstimate) { $peer['estimated_minutes'] = $PeerEstimate }
            return @($drifter, $peer)
        }

        # Recompute the shared-surface escape under a mode. The function returns its pair
        # array as one object, so the comma keeps it intact through this helper.
        function Get-ModePair {
            param([object[]] $Item, [string] $Mode, [object] $RemediationMinutes = 30)
            $pairs = Get-ParallelDriftNewConflictPair -Item $Item -DriftingItemKey 446 -ObservedPath @('.claude/settings.json') -Edge @() `
                -Config $script:MinuteConfig -ComputedAt '2026-09-27T10-00' -Mode $Mode -RemediationMinutes $RemediationMinutes
            return , $pairs
        }
    }

    It 'AC-15: tolerates a write-write shared surface within the benefit under speed_first only' {
        $item = Get-SharedSurfaceItem

        $fast = Get-ModePair -Item $item -Mode 'speed_first'
        $safe = Get-ModePair -Item $item -Mode 'safety_first'
        $default = Get-ParallelDriftNewConflictPair -Item $item -DriftingItemKey 446 -ObservedPath @('.claude/settings.json') -Edge @() `
            -Config $script:MinuteConfig -ComputedAt '2026-09-27T10-00'

        $fast.Count | Should -Be 0
        $safe.Count | Should -Be 1
        $safe[0] | Should -Be @(445, 446)
        $default.Count | Should -Be 1
    }

    It 'reports the pair under speed_first when the remediation minutes exceed the benefit' {
        $pairs = Get-ModePair -Item (Get-SharedSurfaceItem) -Mode 'speed_first' -RemediationMinutes 61

        $pairs.Count | Should -Be 1
    }

    It 'reads item estimates before bands under speed_first' {
        $short = Get-ModePair -Item (Get-SharedSurfaceItem -ObservedEstimate 20) -Mode 'speed_first'
        $banded = Get-ModePair -Item (Get-SharedSurfaceItem -ObservedEstimate $null -PeerEstimate $null) -Mode 'speed_first'

        # Estimate 20 < 30 is an edge; bands C2 (45) and C3 (90) give a benefit of 45 >= 30.
        $short.Count | Should -Be 1
        $banded.Count | Should -Be 0
    }

    It 'Get-ParallelDriftSchedulingInput reads <Label>' -ForEach @(
        @{ Label = 'speed_first'; Pair = @('scheduling_mode', 'speed_first', 'duration_estimates', @{ remediation_minutes = 42 }); Mode = 'speed_first'; Minutes = 42 }
        @{ Label = 'an absent mode and block'; Pair = @(); Mode = 'safety_first'; Minutes = $null }
        @{ Label = 'a differently cased mode'; Pair = @('scheduling_mode', 'Speed_First'); Mode = 'safety_first'; Minutes = $null }
        @{ Label = 'a boolean remediation value'; Pair = @('duration_estimates', @{ remediation_minutes = $true }); Mode = 'safety_first'; Minutes = $null }
        @{ Label = 'a zero remediation value'; Pair = @('duration_estimates', @{ remediation_minutes = 0 }); Mode = 'safety_first'; Minutes = $null }
        @{ Label = 'a non-object block'; Pair = @('duration_estimates', @(42)); Mode = 'safety_first'; Minutes = $null }
    ) {
        $result = Get-ParallelDriftSchedulingInput -State (Get-OrdinalTable -Pair $Pair)

        $result['Mode'] | Should -BeExactly $Mode
        $result['RemediationMinutes'] | Should -Be $Minutes
    }

    It 'Get-ParallelDriftItemEstimate reads a positive integer and nothing else' {
        $item = @(
            (Get-OrdinalTable -Pair @('issue_num', 1, 'estimated_minutes', 25)),
            (Get-OrdinalTable -Pair @('issue_num', 2, 'estimated_minutes', $true)),
            (Get-OrdinalTable -Pair @('issue_num', 3, 'estimated_minutes', 0)),
            (Get-OrdinalTable -Pair @('issue_num', 4, 'estimated_minutes', '25')),
            (Get-OrdinalTable -Pair @('issue_num', 5))
        )

        Get-ParallelDriftItemEstimate -Item $item -ItemKey 1 | Should -Be 25
        foreach ($key in 2..5) { Get-ParallelDriftItemEstimate -Item $item -ItemKey $key | Should -BeNullOrEmpty }
        Get-ParallelDriftItemEstimate -Item $item -ItemKey 9 | Should -BeNullOrEmpty
    }

    It 'Get-ParallelDriftResult passes the checkpoint mode to the recomputation' {
        $item = Get-SharedSurfaceItem
        $state = Get-TestState -Item $item
        $state['scheduling_mode'] = 'speed_first'
        $state['duration_estimates'] = Get-OrdinalTable -Pair @('remediation_minutes', 30)

        $result = Get-ParallelDriftResult -State $state -Config $script:MinuteConfig -ItemKey 446 -ChangedPath @('.claude/settings.json') `
            -At '2026-09-27T10-00' -ComputedAt '2026-09-27T10-05'

        $result['result'] | Should -BeExactly 'no_new_conflict'
    }
}
