#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Single merges, safety stop texts, and the review guard order through the Claude merge gate (issues #1367
    and #1376).

.DESCRIPTION
    Divided from enforce-epic-merge-gate.MultipleMerge.Tests.ps1, which holds rows MM-01 to MM-06 of texts
    with more than one merge. This file holds the safety stop rows, the admitted texts MM-08, the review
    guard order MM-09, and the parallel checkpoint case. The session state is an epic checkpoint that
    records pull request 99 as green, and nothing records pull request 12.

    Every text is data for the decision function. No row starts a process, runs git or gh, or writes a file.
#>

BeforeDiscovery {
    . (Join-Path $PSScriptRoot 'EpicMergeGateMultipleMerge.Helpers.ps1')
    foreach ($text in (Get-MultipleMergeCommandText).GetEnumerator()) { Set-Variable -Name $text.Key -Value $text.Value }

    $title = "$rest12 -f commit_title=a"
    $script:SafetyStopRows = @(
        & $newRow 'MM-07' 'N1' "$title\\$lf$bare"
        & $newRow 'MM-07' 'N3' "$title\\$crlf$bare"
        & $newRow 'MM-07' 'N4' "$title\\$lf$merge99"
        & $newRow 'MM-07' 'M1' "$rest12\\$lf$bare"
        & $newRow 'MM-07' 'M3' "gh pr merge 12 --body x\$crlf--disable-auto \\$lf--squash"
        # The reader joins these two payloads to one readable merge of 12, so the gate denies them for
        # missing evidence and not by G2.
        & $newRow 'MM-06' 'PowerShell payload with a run before LF' "pwsh -c 'gh pr merge 12 --merge \$lf--squash'"
        & $newRow 'MM-06' 'PowerShell payload with a run attached to an option' "pwsh -c 'gh pr merge 12 --merge\$lf--squash'"
        & $newRow 'MM-10' 'a plain merge of 12 alone' $merge12
    )
    $single = [ordered]@{
        'plain' = $merge99; 'squash and delete' = 'gh pr merge 99 --squash --delete-branch'; 'auto' = 'gh pr merge 99 --auto --merge'
        'head match' = "$merge99 --match-head-commit abc"; 'no number' = $bare; 'URL' = 'gh pr merge https://github.com/o/r/pull/99 --merge'
        'repository option' = 'gh -R o/r pr merge 99 --merge'; 'disable-auto' = $disable99; 'two disable-auto' = "$disable99; $disable12"
        'REST merge' = $rest99; 'mutation' = $graph; 'operation named like the mutation' = $graph.Replace('mutation {', 'mutation mergePullRequest {')
        'sh -c' = "sh -c '$merge99'"; 'bash -lc' = "bash -lc ""$merge99"""; 'nested sh -c' = "sh -c 'sh -c ""$merge99""'"; 'eval' = "eval '$merge99'"
        'pwsh -Command' = "pwsh -NoProfile -Command '$merge99'"; 'env' = "env X=1 $merge99"; 'timeout' = "timeout 60 $merge99"; 'nohup' = "nohup $merge99"
        'time' = "time $merge99"; 'subshell' = "($merge99)"; 'group' = "{ $merge99; }"; 'substitution' = "out=`$($merge99) && echo ""`$out"""
        'continuation before the number' = "gh pr merge \${lf}99 --merge"; 'two continuations' = "gh pr \${lf}merge 99 \${lf}--merge"
        'checks before' = "gh pr checks 99 && $merge99"; 'view after' = "$merge99 && gh pr view 99 --json state"; 'view on the next line' = "$merge99${lf}gh pr view 99"
        'run list after' = "$merge99; gh run list --limit 1"; 'sleep and view after' = "$merge99; sleep 5; gh pr view 99 --json mergedAt"
        'fetch before and pull after' = "git fetch && $merge99 && git pull"; 'echo after' = "$merge99; echo done"; 'read of the pull request' = "$merge99; gh api repos/o/r/pulls/99"
        'body names another merge' = "$merge99 --body ""see $merge12"""; 'quoted separator in the body' = "$merge99 --body 'a; gh pr merge 12'"
        'continuation in the body' = "$merge99 --body ""line one\${lf}gh pr merge 12"""; 'heredoc names another merge' = "$merge99 --body-file - <<'EOF'${lf}text about gh pr merge 12${lf}EOF"
        'grep for merges' = "grep -rn 'gh pr merge' . ; grep -rn 'gh api' ."; 'grep, then one merge' = "grep -n 'gh pr merge' f; $merge99"
        'commit message names merges' = "git commit -m 'gh pr merge 1; gh pr merge 2'"; 'echo of a merge, then one merge' = "echo ""gh pr merge 12"" && $merge99"
    }
    $script:SingleRows = @(foreach ($name in $single.Keys) { & $newRow 'MM-08' $name $single[$name] 'allow' })
}

Describe 'enforce-epic-merge-gate one merge for each text (issue #1367)' {
    BeforeAll {
        $script:UnderTest = (Resolve-Path "$PSScriptRoot/../../../.claude/hooks/enforce-epic-merge-gate.ps1").Path
        . $script:UnderTest
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
        . (Join-Path $PSScriptRoot 'EpicMergeGateReview.Cases.Helpers.ps1')
        . (Join-Path $PSScriptRoot 'EpicMergeGateMultipleMerge.Helpers.ps1')
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeItemResolution.psm1')).Path -ErrorAction Stop
        Import-Module (Resolve-Path (Join-Path $PSScriptRoot '../../../.claude/lib/worktree-resolution/WorktreeRunResolution.psm1')).Path -ErrorAction Stop
        Mock Get-ChildOrchestratorCheckpointContent { $null }
        Mock Get-EpicOrchestratorCheckpointContent { $null }
        Mock Get-ParallelOrchestratorCheckpointContent { $null }
        Mock Get-WorktreeItemCheckpointText -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeItemLiveRoot -ModuleName WorktreeItemResolution { $null }
        Mock Get-WorktreeRunCheckpointText -ModuleName WorktreeRunResolution { $null }
        Mock Invoke-DocsOnlyGhExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
        Mock Invoke-DocsOnlyGitExe { [pscustomobject]@{ ExitCode = 1; Output = '' } }
        Mock Get-EpicMergeGateSessionWorktreeRoot { '/synthetic-worktrees/session-1367' }
        $unresolvedTarget = [pscustomobject]@{ Status = 'NoTarget'; WorktreeRoot = $null; ReasonCode = 'TARGET_WORKTREE_NOT_DERIVABLE'; Detail = 'synthetic (issue #1367)' }
        $sessionTarget = [pscustomobject]@{ Status = 'SessionRoot'; WorktreeRoot = '/synthetic-worktrees/session-1367'; ReasonCode = $null; Detail = '' }
        Mock Resolve-EpicMergeGateItemTarget -MockWith ({ $unresolvedTarget }.GetNewClosure())
        Mock Resolve-EpicMergeGateRunTarget -MockWith ({ $unresolvedTarget }.GetNewClosure())
        Mock Resolve-EpicMergeGateRunTarget -ParameterFilter { $Kind -ceq 'epic' -and $PrNumber -eq 99 } -MockWith ({ $sessionTarget }.GetNewClosure())
    }

    BeforeEach {
        # The baseline reads no state; each row then gets the epic checkpoint that records 99.
        Mock Get-EpicOrchestratorCheckpointContent { '{"epic_merge_pr":{"pr_number":99,"ci_gate":{"conclusion":"success"}}}' }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It '<Id> denies a text without evidence for 12: <Name>' -ForEach $script:SafetyStopRows {
        $result = Invoke-MultipleMergeGate -Command $Text

        $result.Decision | Should -Be 'deny'
        $result.Reason | Should -BeLike 'EPIC_MERGE_GATE_BLOCKED: *'
    }

    It '<Id> admits <Name>' -ForEach $script:SingleRows {
        $result = Invoke-MultipleMergeGate -Command $Text

        $result.Decision | Should -Be 'allow' -Because $result.Reason
    }

    It 'MM-09 keeps the reason of the review guard for two merges in <Name>' -ForEach @(
        @{ Name = 'the order 42, 12'; Text = 'gh pr merge 42 --merge; gh pr merge 12 --merge' }
        @{ Name = 'the order 12, 42'; Text = 'gh pr merge 12 --merge; gh pr merge 42 --merge' }
    ) {
        $checkpoint = ConvertTo-EpicMergeGateReviewCheckpointJson
        Mock Get-ChildOrchestratorCheckpointContent -MockWith ({ $checkpoint }.GetNewClosure())
        Mock Resolve-EpicMergeGateItemTarget { [pscustomobject]@{ Status = 'OtherWorktree'; WorktreeRoot = '/synthetic-worktrees/item-1367'; ReasonCode = $null; Detail = '' } }

        $result = Invoke-MultipleMergeGate -Command $Text

        $result.Decision | Should -Be 'deny'
        $result.Reason | Should -BeLike 'EPIC_MERGE_GATE_BLOCKED: REVIEW_GATE_*'
    }

    It 'the parallel checkpoint binds <Number> past a null item and an item without a number (coverage of AC-18)' -ForEach @(
        @{ Number = 501; Expected = $true }
        @{ Number = 502; Expected = $false }
    ) {
        $checkpoint = '{"route_id":"parallel","items":[null,{"merge_status":"ci_green"},{"pr_number":501,"merge_status":"ci_green"}]}' | ConvertFrom-Json

        Test-ParallelCheckpointAllowsMerge -Checkpoint $checkpoint -CommandPrNumber $Number | Should -Be $Expected
    }
}
