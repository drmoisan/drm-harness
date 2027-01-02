#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Pure decision of the standalone worktree-removal branch, hook-standalone-worktree-removal.ps1 (issue #1298).

.DESCRIPTION
    The decision rows start from facts that allow the removal and change one fact per row, so each
    row shows which step refuses. The parity rows compare two predicates with their green-CI
    counterparts over one table. Every value is in memory.
#>

Describe 'hook-standalone-worktree-removal.ps1' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:HelperFile = Join-Path $script:RepoRoot '.claude/hooks/hook-standalone-worktree-removal.ps1'
        $script:ExpectedFunction = @('ConvertFrom-StandaloneWorktreeCheckpointText', 'Format-StandaloneWorktreeRefusalSentence', 'Get-RemovalGateNestedRoot', 'Get-StandaloneWorktreeDenySuffix', 'Get-StandaloneWorktreeRemovalDecision', 'Test-RemovalGateJsonObject', 'Test-StandaloneWorktreeNotParallel', 'Test-StandaloneWorktreeObjectId')
        . (Join-Path $script:RepoRoot '.claude/hooks/hook-planner-worktree-removal.ps1')
        . $script:HelperFile

        function Get-StandaloneFactFixture {
            # Facts that satisfy every step; each row overrides or removes facts.
            param([hashtable] $Override = @{}, [string[]] $Remove = @())
            $facts = @{
                CheckpointPresent = $true; Parsed = $true; NotParallel = $true; CommandPlain = $true
                PrNumber = 4321; MergeCommitSha = 'a' * 40; TargetBranch = 'main'
                ListingExitCode = 0; Registered = $true; IsMain = $false; InSession = $false; Locked = $false
                RunRecorded = $false; StatusExitCode = 0; StatusOutput = ''; MergeAncestorExitCode = 0; HeadAncestorExitCode = 0
            }
            foreach ($key in $Override.Keys) { $facts[$key] = $Override[$key] }
            foreach ($key in $Remove) { $facts.Remove($key) }
            return $facts
        }

        function Get-CheckpointFactFixture {
            # Parse checkpoint text and return the facts the adapter would hold, with a plain command.
            param([string] $Text)
            $parsed = ConvertFrom-StandaloneWorktreeCheckpointText -Text $Text
            $facts = Get-StandaloneFactFixture
            foreach ($name in 'Parsed', 'NotParallel', 'PrNumber', 'MergeCommitSha', 'TargetBranch') { $facts[$name] = $parsed.$name }
            return $facts
        }
    }

    It 'parses a standalone checkpoint into facts' {
        $facts = ConvertFrom-StandaloneWorktreeCheckpointText -Text ('{"pr_gate":{"pr_number":4321},"pr_merge":{"merge_commit_sha":"' + ('a' * 40) + '","target_branch":"main"}}')
        $facts.Parsed | Should -BeTrue
        $facts.NotParallel | Should -BeTrue
        $facts.PrNumber | Should -BeOfType [int]
        $facts.PrNumber | Should -Be 4321
        $facts.MergeCommitSha | Should -BeExactly ('a' * 40)
        $facts.TargetBranch | Should -BeExactly 'main'
    }

    Context 'decision order' {
        It 'step 0 returns NoRecord for an absent checkpoint' {
            (Get-StandaloneWorktreeRemovalDecision -Facts @{ CheckpointPresent = $false }).Outcome | Should -BeExactly 'NoRecord'
        }
        It 'step 1 refuses CHECKPOINT_INVALID for <Case>' -ForEach @(@{ Case = 'unparseable text'; Text = '{broken' }, @{ Case = 'blank text'; Text = ' ' }, @{ Case = 'a JSON array'; Text = '[{"pr_gate":{"pr_number":1}}]' }) {
            $decision = Get-StandaloneWorktreeRemovalDecision -Facts (Get-CheckpointFactFixture -Text $Text)
            $decision.Outcome | Should -BeExactly 'Refuse'
            $decision.Code | Should -BeExactly 'CHECKPOINT_INVALID'
        }
        It 'step 2 returns NoRecord for <Case>' -ForEach @(@{ Case = 'epic_mode true'; Text = '{"epic_mode":true}' }, @{ Case = 'parallel_mode true'; Text = '{"parallel_mode":true}' }, @{ Case = 'a non-blank parallel_slug'; Text = '{"parallel_slug":"run-a"}' }) {
            $decision = Get-StandaloneWorktreeRemovalDecision -Facts (Get-CheckpointFactFixture -Text $Text)
            $decision.Outcome | Should -BeExactly 'NoRecord'
            Get-StandaloneWorktreeDenySuffix -Decision $decision | Should -BeExactly ''
        }
        It 'step 2a refuses COMMAND_NOT_PLAIN for <Case>' -ForEach @(@{ Case = 'a false fact'; Override = @{ CommandPlain = $false }; Remove = @() }, @{ Case = 'an absent fact'; Override = @{}; Remove = @('CommandPlain') }) {
            # An invalid PR number shows that the step precedes step 3; an epic marker shows that step 2 precedes it.
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture -Override ($Override + @{ PrNumber = 0 }) -Remove $Remove)).Code | Should -BeExactly 'COMMAND_NOT_PLAIN'
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture -Override ($Override + @{ NotParallel = $false }) -Remove $Remove)).Outcome | Should -BeExactly 'NoRecord'
        }
        It 'step 3 refuses PR_NUMBER_INVALID for <Case>' -ForEach @(
            @{ Case = 'absent'; Json = '{}'; Parsed = $null }
            @{ Case = 'a string'; Json = '{"pr_number":"4321"}'; Parsed = $null }
            @{ Case = 'zero'; Json = '{"pr_number":0}'; Parsed = 0 }
            @{ Case = 'negative'; Json = '{"pr_number":-3}'; Parsed = -3 }
            @{ Case = 'fractional'; Json = '{"pr_number":4321.5}'; Parsed = $null }
            @{ Case = 'boolean'; Json = '{"pr_number":true}'; Parsed = $null }
            @{ Case = 'inside an array'; Json = '[{"pr_number":4321}]'; Parsed = $null }
            @{ Case = 'above the integer range'; Json = '{"pr_number":99999999999}'; Parsed = $null }
        ) {
            $facts = Get-CheckpointFactFixture -Text ('{"pr_gate":' + $Json + ',"pr_merge":{"merge_commit_sha":"' + ('a' * 40) + '","target_branch":"main"}}')
            $facts.PrNumber | Should -Be $Parsed
            (Get-StandaloneWorktreeRemovalDecision -Facts $facts).Code | Should -BeExactly 'PR_NUMBER_INVALID'
        }
        It 'step 4 refuses NOT_MERGED for pr_merge <Case>' -ForEach @(@{ Case = 'absent'; Merge = '' }, @{ Case = 'a string'; Merge = ',"pr_merge":"merged"' }, @{ Case = 'an array'; Merge = ',"pr_merge":[{"merge_commit_sha":"' + ('a' * 40) + '","target_branch":"main"}]' }) {
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-CheckpointFactFixture -Text ('{"pr_gate":{"pr_number":4321}' + $Merge + '}'))).Code | Should -BeExactly 'NOT_MERGED'
        }
        It 'step 4 refuses NOT_MERGED for merge id <Case>' -ForEach @(
            @{ Case = 'of 39 characters'; Value = 'a' * 39 }, @{ Case = 'with uppercase'; Value = 'A' + ('a' * 39) }, @{ Case = 'absent'; Value = $null }, @{ Case = 'with a trailing newline'; Value = ('a' * 40) + "`n" }
        ) {
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ MergeCommitSha = $Value })).Code | Should -BeExactly 'NOT_MERGED'
        }
        It 'step 4 refuses NOT_MERGED for target_branch <Case>' -ForEach @(@{ Case = 'Main'; Value = 'Main' }, @{ Case = 'develop'; Value = 'develop' }, @{ Case = 'absent'; Value = $null }) {
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ TargetBranch = $Value })).Code | Should -BeExactly 'NOT_MERGED'
        }
        It 'requests Listing after step 4' {
            $decision = Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture -Remove 'ListingExitCode', 'Registered', 'IsMain', 'InSession', 'Locked', 'RunRecorded', 'StatusExitCode', 'MergeAncestorExitCode', 'HeadAncestorExitCode')
            $decision.Outcome | Should -BeExactly 'Pending'
            $decision.Pending | Should -BeExactly 'Listing'
        }
        It 'step 5 refuses GIT_FAILED for exit <Code>' -ForEach @(@{ Code = 128 }, @{ Code = -1 }) {
            $decision = Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ ListingExitCode = $Code; Registered = $false })
            $decision.Code | Should -BeExactly 'GIT_FAILED'
            $decision.Detail | Should -BeExactly "git worktree list exited $Code"
        }
        It 'step 6 refuses NOT_REGISTERED for <Case>' -ForEach @(
            @{ Case = 'no stanza'; Porcelain = @('worktree /synthetic-worktrees/main', 'branch refs/heads/main', '') }
            @{ Case = 'a bare stanza'; Porcelain = @('worktree /synthetic-worktrees/standalone-a', 'bare', '') }
        ) {
            $found = @(ConvertFrom-PlannerWorktreePorcelain -Text $Porcelain | Where-Object { Test-PlannerWorktreePathEqual -Left $_.Root -Right '/synthetic-worktrees/standalone-a' })
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ Registered = ($found.Count -gt 0); Locked = $true })).Code | Should -BeExactly 'NOT_REGISTERED'
        }
        It 'step 7 refuses IN_USE when the target <Case>' -ForEach @(
            @{ Case = 'is the main checkout'; Override = @{ IsMain = $true } }
            @{ Case = 'is the session root'; Session = '/synthetic-worktrees/standalone-a'; Override = @{} }
            @{ Case = 'encloses the session root'; Session = '/synthetic-worktrees/standalone-a/src'; Override = @{} }
        ) {
            if ($Session) { $Override.InSession = Test-PlannerWorktreePathEnclosure -Outer '/synthetic-worktrees/standalone-a' -Inner $Session }
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture $Override)).Code | Should -BeExactly 'IN_USE'
        }
        It 'step 8 refuses LOCKED for <Case>' -ForEach @(@{ Case = 'a bare locked line'; Line = 'locked' }, @{ Case = 'a locked line with a reason'; Line = 'locked claude agent a (pid 7)' }) {
            $stanza = @(ConvertFrom-PlannerWorktreePorcelain -Text @('worktree /synthetic-worktrees/standalone-a', 'branch refs/heads/a', $Line, ''))[0]
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ Locked = $stanza.Locked; RunRecorded = $null })).Code | Should -BeExactly 'LOCKED'
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ Locked = $stanza.Locked; IsMain = $true })).Code | Should -BeExactly 'IN_USE'
        }
        It 'evaluates the nested root between IN_USE and LOCKED' {
            $inner = '/synthetic-worktrees/standalone-a/inner'
            $decision = Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ NestedRoot = $inner; Locked = $true; RunRecorded = $null })
            $decision.Code | Should -BeExactly 'IN_USE'
            $decision.Detail | Should -BeExactly "the worktree contains the registered worktree '$inner'"
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ NestedRoot = $inner; IsMain = $true })).Detail | Should -BeExactly 'the target is the main checkout, or is or encloses the session root'
        }
        It 'requests RunRecord, then refuses RUN_RECORDED' {
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ RunRecorded = $null; StatusExitCode = $null })).Pending | Should -BeExactly 'RunRecord'
            (Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ RunRecorded = $true; StatusExitCode = $null })).Code | Should -BeExactly 'RUN_RECORDED'
        }
        It 'step 10 returns <Outcome> for <Case>' -ForEach @(
            @{ Outcome = 'Status'; Case = 'a missing fact'; Exit = $null; Output = $null }
            @{ Outcome = 'GIT_FAILED'; Case = 'exit 128'; Exit = 128; Output = '' }
            @{ Outcome = 'DIRTY'; Case = 'an untracked file'; Exit = 0; Output = '?? a.txt' }
            @{ Outcome = 'DIRTY'; Case = 'a modified file'; Exit = 0; Output = ' M a.txt' }
        ) {
            $decision = Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ StatusExitCode = $Exit; StatusOutput = $Output; MergeAncestorExitCode = $null })
            "$($decision.Code)$($decision.Pending)" | Should -BeExactly $Outcome
        }
        It 'step 11 returns <Outcome> for exit <Code>' -ForEach @(@{ Outcome = 'MergeAncestor'; Code = $null }, @{ Outcome = 'MERGE_NOT_ON_MAIN'; Code = 1 }, @{ Outcome = 'GIT_FAILED'; Code = 128 }, @{ Outcome = 'GIT_FAILED'; Code = -1 }) {
            $decision = Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ MergeAncestorExitCode = $Code; HeadAncestorExitCode = $null })
            "$($decision.Code)$($decision.Pending)" | Should -BeExactly $Outcome
        }
        It 'step 12 returns <Outcome> for exit <Code>' -ForEach @(@{ Outcome = 'HeadAncestor'; Code = $null }, @{ Outcome = 'Allow'; Code = 0 }, @{ Outcome = 'HEAD_AFTER_MERGE'; Code = 1 }, @{ Outcome = 'GIT_FAILED'; Code = 128 }) {
            $decision = Get-StandaloneWorktreeRemovalDecision -Facts (Get-StandaloneFactFixture @{ HeadAncestorExitCode = $Code })
            $observed = if ($decision.Outcome -eq 'Allow') { 'Allow' } else { "$($decision.Code)$($decision.Pending)" }
            $observed | Should -BeExactly $Outcome
        }
    }

    Context 'nested root and JSON object' {
        It 'nested root excludes the target for <Form>' -ForEach @(@{ Form = 'the plain path'; Path = '/synthetic-worktrees/standalone-a' }, @{ Form = 'a trailing slash'; Path = '/synthetic-worktrees/standalone-a/' }) {
            $listing = @('worktree /synthetic-worktrees/main', '', 'worktree /synthetic-worktrees/standalone-a', '', 'worktree /synthetic-worktrees/standalone-ab', '')
            @(Get-RemovalGateNestedRoot -Listing $listing -WorktreePath $Path).Count | Should -Be 0
            Get-RemovalGateNestedRoot -Listing ($listing + 'worktree /synthetic-worktrees/standalone-a/inner') -WorktreePath $Path | Should -BeExactly '/synthetic-worktrees/standalone-a/inner'
        }
        It 'nested root is empty for an empty listing' {
            @(Get-RemovalGateNestedRoot -Listing @() -WorktreePath '/synthetic-worktrees/standalone-a').Count | Should -Be 0
            @(Get-RemovalGateNestedRoot -Listing $null -WorktreePath '/synthetic-worktrees/standalone-a').Count | Should -Be 0
        }
        It 'JSON object test is <Expected> for <Case>' -ForEach @(
            @{ Expected = $true; Case = 'an object'; Text = '{"items":[]}' }
            @{ Expected = $true; Case = 'an empty object'; Text = '{}' }
            @{ Expected = $false; Case = 'null'; Text = $null }
            @{ Expected = $false; Case = 'empty text'; Text = '' }
            @{ Expected = $false; Case = 'blank text'; Text = " `n" }
            @{ Expected = $false; Case = 'truncated text'; Text = '{"items":[' }
            @{ Expected = $false; Case = 'an array'; Text = '[{"items":[]}]' }
            @{ Expected = $false; Case = 'a scalar'; Text = '5' }
            @{ Expected = $false; Case = 'JSON null'; Text = 'null' }
        ) {
            Test-RemovalGateJsonObject -Text $Text | Should -Be $Expected
        }
    }

    Context 'suffix' {
        It 'formats the suffix for <Code>' -ForEach @('CHECKPOINT_INVALID', 'COMMAND_NOT_PLAIN', 'PR_NUMBER_INVALID', 'NOT_MERGED', 'GIT_FAILED', 'NOT_REGISTERED', 'IN_USE', 'LOCKED', 'RUN_RECORDED', 'DIRTY', 'MERGE_NOT_ON_MAIN', 'HEAD_AFTER_MERGE' | ForEach-Object { @{ Code = $_ } }) {
            Get-StandaloneWorktreeDenySuffix -Decision ([pscustomobject]@{ Outcome = 'Refuse'; Code = $Code; Detail = 'the detail' }) | Should -BeExactly " Standalone worktree: STANDALONE_WORKTREE_${Code}: the detail."
        }
        It 'returns an empty suffix for <Case>' -ForEach @(@{ Case = 'Allow'; Decision = [pscustomobject]@{ Outcome = 'Allow'; Code = ''; Detail = '' } }, @{ Case = 'NoRecord'; Decision = [pscustomobject]@{ Outcome = 'NoRecord'; Code = ''; Detail = '' } }, @{ Case = 'null'; Decision = $null }) {
            Get-StandaloneWorktreeDenySuffix -Decision $Decision | Should -BeExactly ''
        }
    }

    Context 'purity (AST)' {
        BeforeAll {
            $tokens = $null
            $errors = $null
            $script:Ast = [System.Management.Automation.Language.Parser]::ParseFile($script:HelperFile, [ref] $tokens, [ref] $errors)
            $script:ParseErrors = $errors
            $script:CommandName = @($script:Ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() })
        }
        It 'parses without errors' { @($script:ParseErrors).Count | Should -Be 0 }
        It 'holds exactly the specified functions and nothing else at the top level' {
            $statements = @($script:Ast.EndBlock.Statements) + @($script:Ast.BeginBlock.Statements) + @($script:Ast.ProcessBlock.Statements)
            @($statements | Where-Object { $_ -and $_ -isnot [System.Management.Automation.Language.FunctionDefinitionAst] }).Count | Should -Be 0
            @($statements | Where-Object { $_ } | ForEach-Object { $_.Name } | Sort-Object) | Should -Be $script:ExpectedFunction
        }
        It 'calls no I/O, session-state, or process command' {
            # The process cmdlet name is composed so this file does not spell it.
            $forbidden = @('Set-StrictMode', 'Get-Content', 'Set-Content', 'Test-Path', 'Get-Item', 'Get-ChildItem', 'Get-Location', 'Import-Module', (('Start', 'Process') -join '-'), 'git')
            @($script:CommandName | Where-Object { $forbidden -contains $_ -or ($_ -like 'Invoke-*' -and $_ -like '*Exe') }).Count | Should -Be 0
        }
        It 'starts no gh' { @($script:CommandName | Where-Object { $_ -match '(^|-)gh(Exe)?$' }).Count | Should -Be 0 }
        It 'makes no member call on a System.IO or Console type' {
            $calls = @($script:Ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and $node.Static }, $true))
            @($calls | Where-Object { $_.Expression.TypeName.FullName -match '^(System\.)?(IO\.|Console$)' }).Count | Should -Be 0
        }
    }

    It 'discloses the policy-level control' { ((Get-Content -Raw -LiteralPath $script:HelperFile) -split '#>', 2, 'SimpleMatch')[0] | Should -Match 'policy-level control' }
}

Describe 'green-CI parity' {
    BeforeAll {
        $hooks = Join-Path (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path '.claude/hooks'
        . (Join-Path $hooks 'hook-standalone-worktree-removal.ps1')
        . (Join-Path $hooks 'enforce-epic-merge-gate-green-ci.ps1')
    }

    It 'gives the not-parallel result of the green-CI predicate for <Json>' -ForEach @(
        @{ Json = '{}'; Expected = $true }
        @{ Json = '{"epic_mode":null,"parallel_mode":null,"parallel_slug":null}'; Expected = $true }
        @{ Json = '{"epic_mode":false,"parallel_mode":false}'; Expected = $true }
        @{ Json = '{"epic_mode":true}'; Expected = $false }
        @{ Json = '{"parallel_mode":true}'; Expected = $false }
        @{ Json = '{"epic_mode":"true"}'; Expected = $false }
        @{ Json = '{"parallel_mode":"true"}'; Expected = $false }
        @{ Json = '{"epic_mode":"false"}'; Expected = $false }
        @{ Json = '{"parallel_slug":""}'; Expected = $true }
        @{ Json = '{"parallel_slug":"   "}'; Expected = $true }
        @{ Json = '{"parallel_slug":"run-a"}'; Expected = $false }
    ) {
        $checkpoint = $Json | ConvertFrom-Json
        Test-StandaloneWorktreeNotParallel -Checkpoint $checkpoint | Should -Be $Expected
        Test-EpicMergeGateGreenCiNotParallel -Checkpoint $checkpoint | Should -Be $Expected
    }

    It 'gives the object-id result of the green-CI predicate for <Case>' -ForEach @(
        @{ Case = '39 characters'; Value = 'a' * 39 }
        @{ Case = '40 characters'; Value = 'a' * 40 }
        @{ Case = '41 characters'; Value = 'a' * 41 }
        @{ Case = '63 characters'; Value = 'b' * 63 }
        @{ Case = '64 characters'; Value = 'b' * 64 }
        @{ Case = '65 characters'; Value = 'b' * 65 }
        @{ Case = 'uppercase'; Value = 'A' * 40 }
        @{ Case = 'a non-hexadecimal character'; Value = 'g' + ('a' * 39) }
        @{ Case = 'a trailing newline'; Value = ('a' * 40) + "`n" }
        @{ Case = 'a number'; Value = 5 }
        @{ Case = 'null'; Value = $null }
    ) {
        $expected = Test-EpicMergeGateGreenCiObjectId -Value $Value
        Test-StandaloneWorktreeObjectId -Value $Value | Should -Be $expected
        if ($Case -in '40 characters', '64 characters') { $expected | Should -BeTrue }
    }
}
