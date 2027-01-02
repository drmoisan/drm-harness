#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Data-driven rows of the Claude copy of enforce-epic-merge-gate-direct.ps1 (issue #1246).

.DESCRIPTION
    Every entry of the shared row set tests/fixtures/epic_merge_gate_direct/decision-table.json
    (decision DEC-19) is one It against the Claude leg. The three reader scriptblocks are in-memory
    fakes that count their invocations, Invoke-DocsOnlyGitExe answers from the entry, and
    Invoke-DocsOnlyGhExe throws on any call (AC-7). The data-integrity rows check the index against
    the rule of the member plan ## Row-Set Derivation. The entries are divided into two parts (issue
    #1376): this file holds part 1 and all other cases, and
    enforce-epic-merge-gate-direct.RowsPart2.Tests.ps1 holds part 2. Table, functions, fakes, and mocks
    are in EpicMergeGateDirect.Cases.Helpers.ps1. No row writes a file, starts a process, or
    reads a clock; roots are synthetic forward-slash paths under /synthetic-worktrees/.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot 'RowPartition.Helpers.ps1')
    $tablePath = Join-Path $PSScriptRoot '../../fixtures/epic_merge_gate_direct/decision-table.json'
    $discoveryTable = Get-Content -Raw -LiteralPath $tablePath | ConvertFrom-Json
    $script:DirectCases = @(Select-TestRowPartition -Part 1 -PartCount 2 -Row @($discoveryTable.entries | ForEach-Object { @{ Id = $_.id; AlternativeId = $_.alternative_id } }))
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../..").Path
    . (Join-Path $script:RepoRoot '.claude/hooks/enforce-epic-merge-gate.ps1')
    $legPath = Join-Path $script:RepoRoot '.claude/hooks/enforce-epic-merge-gate-direct.ps1'
    if (Test-Path -LiteralPath $legPath) { . $legPath }
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' -Surface 'Claude'
    if (Get-Command Get-ChildOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ChildOrchestratorCheckpointContent' -Surface 'Codex' }
    if (Get-Command Get-EpicOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-EpicOrchestratorCheckpointContent' -Surface 'Codex' }
    if (Get-Command Get-ParallelOrchestratorCheckpointContent -ErrorAction SilentlyContinue) { Register-EpicStateBaselineMock -Seam 'Get-ParallelOrchestratorCheckpointContent' -Surface 'Codex' }

    . (Join-Path $PSScriptRoot 'EpicMergeGateDirect.Cases.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'RowPartition.Helpers.ps1')
    Initialize-DirectTable -RepoRoot $script:RepoRoot
    Register-DirectLegMock
}

AfterAll {
    if ($script:TableDocument) { $script:TableDocument.Dispose() }
    foreach ($name in 'Initialize-DirectEntry', 'Get-DirectExpectedReason', 'Invoke-DirectLeg', 'Get-DirectGateText', 'Invoke-DirectGate', 'Initialize-DirectTable', 'Register-DirectLegMock', 'Assert-DirectEntryDecision') { Remove-Item -LiteralPath "Function:\$name" -ErrorAction SilentlyContinue }
}

Describe 'Claude direct-merge leg of the epic merge gate (issue #1246)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    Context 'shared row set entries' {
        It '<AlternativeId> decides as its entry records (AC-4, AC-6 to AC-9)' -ForEach $script:DirectCases {
            Assert-DirectEntryDecision -Id $Id -AlternativeId $AlternativeId
        }
    }

    Context 'row set bounds and call counts' {
        It 'records git_calls at most the sum of the spec bounds of the stages each entry reaches' {
            # Arrange
            $bound = @{ listing = 1; M = 1; P = 1; R = 2; L3 = 1 }

            # Act
            $over = @(foreach ($row in $script:Table.entries) {
                    $sum = 0
                    foreach ($stage in @($row.stages_reached)) { if ($bound.ContainsKey($stage)) { $sum += $bound[$stage] } }
                    if ([int]$row.git_calls -gt $sum) { $row.alternative_id }
                })

            # Assert
            $over | Should -BeNullOrEmpty -Because 'no entry exceeds the git-call bound of the stages it reaches'
        }

        It 'starts no seam for an entry without a candidate invocation (DEC-21)' {
            # Arrange
            $zero = @($script:Table.entries | Where-Object { @($_.row_ids | Where-Object { @('D22', 'D23', 'D24', 'D33', 'D34') -ccontains $_ }).Count -gt 0 -and $_.alternative_id -like 'A-D*' } | ForEach-Object { $_.alternative_id }) + @('A-CF24-1', 'A-CF26-1', 'A-CF27-1', 'A-SW-29')
            $candidates = @('A-SW-35', 'A-SW-36', 'A-SW-37')

            foreach ($id in $zero) {
                $row = @($script:Table.entries | Where-Object { $_.alternative_id -ceq $id })[0]
                [int]$row.git_calls | Should -Be 0 -Because "$id holds no candidate invocation"
                [int]$row.session_root_calls | Should -Be 0 -Because "$id holds no candidate invocation"

                # Act
                Initialize-DirectEntry -Id $row.id
                $null = Invoke-DirectLeg

                # Assert
                $script:GitCalls.Count | Should -Be 0 -Because "$id makes no git call"
                $script:SessionCalls | Should -Be 0 -Because "$id never reads the session root"
                $script:ReaderCalls | Should -Be 0 -Because "$id reads no checkpoint"
            }
            foreach ($id in $candidates) {
                $zero | Should -Not -Contain $id
                $row = @($script:Table.entries | Where-Object { $_.alternative_id -ceq $id })[0]
                [int]$row.git_calls | Should -Be 1 -Because "$id is a candidate under DEC-21"
                [int]$row.session_root_calls | Should -Be 1 -Because "$id is a candidate under DEC-21"
            }
        }

        It 'reports the earliest failing stage of every multi-fault entry (DEC-2)' {
            # Arrange
            $multi = @($script:Table.entries | Where-Object { @($_.faults).Count -gt 1 })
            $multi.Count | Should -BeGreaterThan 0

            foreach ($row in $multi) {
                $faults = @($row.faults)
                $positions = @($faults | ForEach-Object { [array]::IndexOf($script:StageOrder, $_) })
                ($positions -join ',') | Should -Be ((@($positions | Sort-Object) -join ',')) -Because "$($row.alternative_id) lists its faults in stage order"
                $row.expected.stage | Should -BeExactly $faults[0]

                # Act
                Initialize-DirectEntry -Id $row.id
                $result = Invoke-DirectLeg

                # Assert
                $result.Reason | Should -BeLike ($script:Prefix + "stage $($faults[0]) (*") -Because "$($row.alternative_id) denies at its first fault"
            }
        }
    }

    Context 'gate wiring' {
        BeforeEach {
            Mock Invoke-DocsOnlyGhExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
            Mock Get-EpicMergeGateSessionWorktreeRoot { [string]$script:Row.session_root }
            Mock Resolve-EpicMergeGateItemTarget { [pscustomobject]@{ Status = 'NoTarget'; WorktreeRoot = $null; ReasonCode = $null; Detail = 'no item target (gate wiring rows)' } }
            Mock Resolve-EpicMergeGateRunTarget { [pscustomobject]@{ Status = 'NoTarget'; WorktreeRoot = $null; ReasonCode = $null; Detail = 'no run target (gate wiring rows)' } }
            Mock Resolve-EpicMergeGateRunTarget -ParameterFilter { $Kind -ceq 'epic' } { [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = [string]$script:Row.session_root; ReasonCode = $null; Detail = 'session root (gate wiring rows)' } }
            Mock Get-EpicOrchestratorCheckpointContent { Get-DirectGateText -Map $script:EpicTexts -Path $Path }
            Mock Get-ChildOrchestratorCheckpointContent { Get-DirectGateText -Map $script:ChildTexts -Path $Path }
        }

        It '<AlternativeId> reaches the leg before the scope filter (AC-4, AC-18)' -ForEach @(
            @{ AlternativeId = 'A-D1-1'; Decision = 'allow' }
            @{ AlternativeId = 'A-D9-1'; Decision = 'deny' }
            @{ AlternativeId = 'A-D21-1'; Decision = 'deny' }
        ) {
            # Arrange
            $row = @($script:Table.entries | Where-Object { $_.alternative_id -ceq $AlternativeId })[0]
            Initialize-DirectEntry -Id $row.id
            Mock Test-EpicMergeGateCommandInScope { $true }

            # Act
            $gateResult = Invoke-DirectGate

            # Assert
            $gateResult.hookSpecificOutput.permissionDecision | Should -BeExactly $Decision
            if ($Decision -ceq 'deny') { $gateResult.hookSpecificOutput.permissionDecisionReason | Should -BeExactly (Get-DirectExpectedReason -Row $row) }
            Should -Invoke Invoke-DocsOnlyGitExe -Exactly -Times ([int]$row.git_calls) -Scope It
            Should -Invoke Test-EpicMergeGateCommandInScope -Exactly -Times 0 -Scope It
        }

        It '<AlternativeId> keeps the decision the gate made without the leg (AC-10)' -ForEach @(
            @{ AlternativeId = 'A-D23-1' }
            @{ AlternativeId = 'A-D24-1' }
            @{ AlternativeId = 'A-D33-1' }
            @{ AlternativeId = 'A-D34-1' }
        ) {
            # Arrange
            $row = @($script:Table.entries | Where-Object { $_.alternative_id -ceq $AlternativeId })[0]
            Initialize-DirectEntry -Id $row.id

            # Act
            $wired = Invoke-DirectGate | ConvertTo-Json -Depth 6 -Compress
            Mock Get-EpicMergeGateDirectMergeDecision { [ordered]@{ Applies = $false; Allowed = $false; Reason = $null } }
            $without = Invoke-DirectGate | ConvertTo-Json -Depth 6 -Compress

            # Assert
            $wired | Should -BeExactly $without -Because "$AlternativeId holds no candidate invocation, so the leg does not apply"
            $wired | Should -Not -BeLike '*EPIC_FAST_MERGE_NOT_VERIFIED*'
        }

        It 'decides the integration PR merge by branch 2 as before (D23 deny, D24 allow)' {
            # Arrange
            Initialize-DirectEntry -Id 'E-D23-1'

            # Act
            $denied = Invoke-DirectGate
            Initialize-DirectEntry -Id 'E-D24-1'
            $allowed = Invoke-DirectGate

            # Assert
            $denied.hookSpecificOutput.permissionDecision | Should -BeExactly 'deny'
            $allowed.hookSpecificOutput.permissionDecision | Should -BeExactly 'allow'
        }
    }

    Context 'row set data integrity (PD-9)' {
        It 'holds every entry id in exactly one of the two row parts' {
            # Arrange
            $entries = @($script:Table.entries)

            # Act
            $held = @(foreach ($part in 1, 2) { (Select-TestRowPartition -Row $entries -Part $part -PartCount 2).id })

            # Assert
            $held.Count | Should -Be $entries.Count
            @(Compare-Object -ReferenceObject @($entries.id) -DifferenceObject $held -CaseSensitive) | Should -BeNullOrEmpty
        }

        It 'gives every index alternative exactly one entry and every entry an index alternative' {
            # Arrange
            $ids = @($script:Table.alternatives | ForEach-Object { $_.id })
            $used = @($script:Table.entries | ForEach-Object { $_.alternative_id })

            # Act
            $missing = @(foreach ($id in $ids) { if (@($used | Where-Object { $_ -ceq $id }).Count -ne 1) { $id } })
            $unknown = @(foreach ($id in $used) { if ($ids -cnotcontains $id) { $id } })

            # Assert
            $missing | Should -BeNullOrEmpty
            $unknown | Should -BeNullOrEmpty
            @($ids | Select-Object -Unique).Count | Should -Be $ids.Count
        }

        It 'holds exactly 236 alternatives with the per-source counts of the derivation rule' {
            # Arrange
            $sources = @($script:Table.alternatives | ForEach-Object { [string]$_.source })

            # Act
            $count = { param($Prefix) @($sources | Where-Object { $_.StartsWith($Prefix, [System.StringComparison]::Ordinal) }).Count }

            # Assert
            $sources.Count | Should -Be 236
            (& $count 'table:') | Should -Be 81
            (& $count 'enum:command-forms:') | Should -Be 55
            (& $count 'enum:config-field-values:') | Should -Be 33
            (& $count 'denial:') | Should -Be 28
            (& $count 'sweep:') | Should -Be 39
        }

        It 'covers every decision-table row and every stage label' {
            # Arrange
            $rows = @($script:Table.entries | ForEach-Object { @($_.row_ids) })
            $stages = @($script:Table.entries | ForEach-Object { [string]$_.expected.stage })

            # Act
            $missingRows = @(foreach ($n in 1..36) { if ($rows -cnotcontains "D$n") { "D$n" } })
            $missingStages = @(foreach ($s in 'T', 'X', 'F', 'S', 'O', 'M', 'P', 'C', 'R', 'L1', 'L2', 'L3', 'error') { if ($stages -cnotcontains $s) { $s } })

            # Assert
            $missingRows | Should -BeNullOrEmpty
            $missingStages | Should -BeNullOrEmpty
        }

        It 'uses each denial literal of the spec as the reason template of at least one entry' {
            # Arrange
            $prefix = 'EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED: '
            $literals = @(
                'stage T (target): the merge target worktree could not be resolved from the command text.'
                'stage T (target): the target worktree is on <branch>, which matches the integration branch pattern, but no epic checkpoint resolves for it.'
                'stage X (main push): a fast-mode epic never pushes to main; the integration pull request is the only route to main.'
                'stage F (fast mode): the epic checkpoint does not record fast_mode true and child_ci integration_only; a child reaches the integration branch through a child pull request.'
                'stage S (shape): a fast-mode child merge is one command of the form git [-C <path>] merge --no-ff [--no-edit] [-m <message> | -F <file>] <head_sha>.'
                'stage O (operand): <operand> is not the direct_merge.head_sha of exactly one features[] entry that is not merged.'
                'stage M (merge state): a merge is in progress in the target worktree.'
                'stage P (pushed head): refs/remotes/origin/<branch_name> does not equal the merge operand <operand>.'
                'stage C (child checkpoint): the checkpoint of branch <branch_name> could not be read as a JSON object.'
                'stage C (child checkpoint): the checkpoint of branch <branch_name> does not record epic_mode true, child_ci integration_only, fast_mode true, and a valid epic_context.integration_branch.'
                'stage C (child checkpoint): epic_context.integration_branch <recorded> differs from the target branch <target>.'
                'stage C (child checkpoint): step9_status of branch <branch_name> is not "passed".'
                'stage R (review): fast mode requires review_mode "concurrent".'
                'stage R (review): the last review_outcomes entry is not a PASS with an object-id head_sha.'
                'stage R (review): the review at <reviewed head> is stale against the merge operand <operand>.'
                'stage R (review): the review head state against the merge operand <operand> could not be resolved.'
                'stage L1 (record): the checkpoint records no local_qc_gate object.'
                'stage L1 (record): local_qc_gate.conclusion is not "success".'
                'stage L1 (record): local_qc_gate.head_sha is not a lowercase 40- or 64-character object id.'
                'stage L1 (record): the checkpoint feature-folder is absent or not a clean development-docs path.'
                'stage L1 (record): local_qc_gate.evidence_path is not a clean relative path under <feature-folder>/evidence/qa-gates/ that ends in .md.'
                'stage L2 (binding): local_qc_gate.head_sha <recorded head> differs from the head_sha of the last review_outcomes entry.'
                'stage L3 (evidence): <path> could not be read at the live head <operand>.'
                'stage L3 (evidence): <path> has no EXIT_CODE: line.'
                'stage L3 (evidence): the first EXIT_CODE: line of <path> is not 0.'
                'stage L3 (evidence): <path> has no Timestamp: line.'
                'stage L3 (evidence): <path> has no line Head: <recorded head>.'
                'verification failed with an error: <message>'
            )
            $templates = @($script:Table.entries | ForEach-Object { [string]$_.expected.reason_template })

            # Act
            $unused = @(foreach ($literal in $literals) { if ($templates -cnotcontains ($prefix + $literal)) { $literal } })

            # Assert
            $literals.Count | Should -Be 28
            $unused | Should -BeNullOrEmpty
        }
    }
}
