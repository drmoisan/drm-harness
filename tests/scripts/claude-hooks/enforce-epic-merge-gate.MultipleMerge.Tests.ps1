#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    One merge for each command text through the Claude merge gate (issue #1367), rows MM-01 to MM-10.

.DESCRIPTION
    Rules G1 and G2 of the issue #1367 spec. G1 denies a text that holds more than one merge or
    enqueue action; G2 denies a text in scope whose merge the gate cannot read. The session state is
    an epic checkpoint that records pull request 99 as green, and nothing records pull request 12.
    When both rules apply, the spec accepts either reason, and the row names the observed token.

    The row texts are the same in the Claude and the Codex file. Line breaks are escape sequences.
    Every text is data for the decision function. No row starts a process, runs git or gh, or
    writes a file.
#>

BeforeDiscovery {
    $lf = "`n"; $crlf = "`r`n"
    $merge99 = 'gh pr merge 99 --merge'; $merge12 = 'gh pr merge 12 --merge'; $bare = 'gh pr merge --merge'
    $disable99 = 'gh pr merge 99 --disable-auto'; $disable12 = 'gh pr merge 12 --disable-auto'
    $rest12 = 'gh api -X PUT repos/o/r/pulls/12/merge'; $rest99 = 'gh api -X PUT repos/o/r/pulls/99/merge'
    $mutation = {
        param([string[]] $Field)
        $body = @(foreach ($name in $Field) { "$name(input:{pullRequestId:""A""}) { clientMutationId }" }) -join ' '
        "gh api graphql -f query='mutation { $body }'"
    }
    $graph = & $mutation 'mergePullRequest'
    $multiple = 'EPIC_MERGE_GATE_MULTIPLE_ACTIONS'; $unreadable = 'EPIC_MERGE_GATE_UNREADABLE_ACTION'
    $newRow = { param([string] $Id, [string] $Name, [string] $Text, [string] $Token = $multiple) @{ Id = $Id; Name = $Name; Text = $Text; Token = $Token } }

    $kinds = [ordered]@{
        'pr merge'              = $merge12
        'pr merge, squash'      = 'gh pr merge 12 --squash'
        'pr merge, rebase'      = 'gh pr merge 12 --rebase'
        'pr merge, auto'        = 'gh pr merge 12 --auto --merge'
        'pr merge, admin'       = 'gh pr merge 12 --admin'
        'pr merge, no method'   = 'gh pr merge 12'
        'pr merge, no number'   = $bare
        'REST merge'            = $rest12
        'REST merge path, read' = 'gh api repos/o/r/pulls/12/merge'
        'merge mutation'        = $graph
        'enqueue mutation'      = (& $mutation 'enqueuePullRequest')
        'auto-merge mutation'   = (& $mutation 'enablePullRequestAutoMerge')
    }
    $script:MultipleRows = @(
        foreach ($name in $kinds.Keys) { & $newRow 'MM-01' "merge of 99 and $name" "$merge99; $($kinds[$name])" }
        & $newRow 'MM-01' 'two REST merges' "$rest99; $rest12"
        & $newRow 'MM-01' 'two calls with one mutation each' "$graph; $graph"
        & $newRow 'MM-01' 'one call with two mutations' (& $mutation 'mergePullRequest', 'enqueuePullRequest')

        $separators = [ordered]@{
            'LF' = $lf; 'semicolon' = '; '; 'and' = ' && '; 'or' = ' || '; 'pipe' = ' | '; 'background' = ' & '
            '2 before LF' = "\\$lf"; 'blank and 2 before LF' = " \\$lf"; '2 before CRLF' = "\\$crlf"; 'CRLF' = $crlf
            '4 before LF' = "\\\\$lf"; 'and LF' = " &&$lf"
        }
        foreach ($name in $separators.Keys) {
            & $newRow 'MM-02' "99 then 12, $name" "$merge99$($separators[$name])$merge12"
            & $newRow 'MM-02' "12 then 99, $name" "$merge12$($separators[$name])$merge99"
        }

        $wrapped = [ordered]@{
            'two subshells'                  = "($merge99); ($merge12)"
            'one subshell'                   = "($merge99; $merge12)"
            'group'                          = "{ $merge99; $merge12; }"
            'sh -c'                          = "sh -c '$merge99; $merge12'"
            'sh -c then plain'               = "sh -c '$merge99'; $merge12"
            'plain then sh -c'               = "$merge99; sh -c '$merge12'"
            'nested sh -c'                   = "sh -c 'sh -c ""$merge99""; $merge12'"
            'eval'                           = "eval '$merge99; $merge12'"
            'variable run by eval'           = "X='$merge99; $merge12'; eval ""`$X"""
            'variable run by sh -c'          = "X='$merge99$lf$merge12'; sh -c ""`$X"""
            'pwsh'                           = "pwsh -Command '$merge99; $merge12'"
            'two substitutions'              = "echo `$($merge99) `$($merge12)"
            'plain then substitution'        = "$merge99; echo `$($merge12)"
            'backticks'                      = "``$merge99``; ``$merge12``"
            'timeout and env'                = "timeout 5 $merge99; env X=1 $merge12"
            'function body'                  = "function f { $merge99; }; $merge12"
            'redirection'                    = "$merge99 > o; $merge12"
            'heredoc into sh'                = "sh <<'EOF'$lf$merge99$lf$merge12${lf}EOF"
            'heredoc after the second merge' = "$merge99 --body a\\$lf$merge12 --body-file - <<EOF${lf}x${lf}EOF"
            'heredoc of the first merge'     = "$merge99 <<'EOF'${lf}x\\${lf}EOF$lf$merge12"
            'here-string into bash'          = "bash <<< '$merge99; $merge12'"
            'variable as the command word'   = '$GH pr merge 99 --merge; $GH pr merge 12 --merge'
            'repository option after pr'     = "$merge99; gh pr -R o/r merge 12 --merge"
        }
        # The reader finds no structural merge in these forms, so the reason of G2 is observed.
        $unread = @('variable run by eval', 'variable run by sh -c', 'heredoc into sh',
            'heredoc of the first merge', 'here-string into bash', 'variable as the command word')
        foreach ($name in $wrapped.Keys) { & $newRow 'MM-03' $name $wrapped[$name] $(if ($unread -ccontains $name) { $unreadable } else { $multiple }) }

        & $newRow 'MM-04' 'disable-auto of 99, then merge of 12' "$disable99; $merge12"
        & $newRow 'MM-04' 'merge of 12, then disable-auto of 99' "$merge12; $disable99"
        & $newRow 'MM-04' 'disable-auto of 12, then merge of 99' "$disable12; $merge99"
        & $newRow 'MM-04' 'merge of 99, then disable-auto of 12' "$merge99; $disable12"

        & $newRow 'MM-05' 'the same proven merge twice' "$merge99; $merge99"
        & $newRow 'MM-05' 'two merges that are both admitted alone' "$merge99; $bare"
        & $newRow 'MM-05' 'two merges that are both admitted alone, other order' "$bare; $merge99"
        & $newRow 'MM-05' 'read of the merge path of the same pull request' "$merge99; gh api repos/o/r/pulls/99/merge"
        & $newRow 'MM-05' 'continuation followed by the words of another merge' "$merge99 \$lf$merge12"
        & $newRow 'MM-05' 'unreadable text that names a second merge in prose' "$merge99 # it's not $merge12" $unreadable
        & $newRow 'MM-05' 'unreadable text with a mutation name in prose' "$graph # it's mergePullRequest(input)" $unreadable
        & $newRow 'MM-05' 'readable merge and a merge with a variable command word' "$merge99; `$GH pr merge 12 --merge"

        & $newRow 'MM-06' 'variable as the command word' '$GH pr merge 99 --merge' $unreadable
        & $newRow 'MM-06' 'apostrophe in a comment' "$merge99 # it's the merge" $unreadable
    )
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

        function Invoke-MultipleMergeGate {
            <#
            .SYNOPSIS
                Return the decision of the gate for one command text, and its reason.
            #>
            [CmdletBinding()]
            param([Parameter(Mandatory)][string] $Command)

            $envelope = @{ session_id = 'session-1367'; tool_name = 'Bash'; tool_input = @{ command = $Command } } | ConvertTo-Json -Depth 5 -Compress
            $decision = Invoke-EpicMergeGateDecision -ToolInputRaw $envelope
            return [pscustomobject]@{ Decision = [string]$decision.hookSpecificOutput.permissionDecision; Reason = [string]$decision.hookSpecificOutput.permissionDecisionReason }
        }
    }

    BeforeEach {
        # The baseline reads no state; each row then gets the epic checkpoint that records 99.
        Mock Get-EpicOrchestratorCheckpointContent { '{"epic_merge_pr":{"pr_number":99,"ci_gate":{"conclusion":"success"}}}' }
    }

    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot', 'Get-WorktreeRunCheckpointText' }

    It '<Id> denies with the reason token <Token>: <Name>' -ForEach $script:MultipleRows {
        $result = Invoke-MultipleMergeGate -Command $Text

        $result.Decision | Should -Be 'deny'
        $result.Reason | Should -BeLike "EPIC_MERGE_GATE_BLOCKED: ${Token}: *"
        if ($Token -ceq 'EPIC_MERGE_GATE_MULTIPLE_ACTIONS') { $result.Reason | Should -BeLike '*each merge must be its own command*' }
    }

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
