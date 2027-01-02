#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Record parsing, item_branch validation, and the U6 fact of hook-planner-worktree-removal-parallel.ps1 (issue #1298).

.DESCRIPTION
    Every row passes in-memory text or objects to pure functions. No row reads or writes a
    checkpoint file or starts a process, and every root is a synthetic forward-slash path.
#>

Describe 'hook-planner-worktree-removal-parallel.ps1' {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:HelperFile = Join-Path $script:RepoRoot '.claude/hooks/hook-planner-worktree-removal-parallel.ps1'
        $script:ExpectedFunction = @('Get-ParallelPlannerWorktreeCandidateRecord', 'Get-PlannerWorktreeParallelItemFact', 'Test-ParallelPlannerWorktreeItemBranch', 'Test-PlainWorktreeRemovalCommand')
        Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunRecordPath.psm1') -ErrorAction Stop
        . (Join-Path $script:RepoRoot '.claude/hooks/hook-planner-worktree-removal.ps1')
        . $script:HelperFile
        $script:Target = '/synthetic-worktrees/main/.claude/worktrees/plan-a'

        function Get-CandidateFixture {
            # Parse one planner_worktrees[] entry given as JSON text.
            param([string] $Entry)
            return @(Get-ParallelPlannerWorktreeCandidateRecord -Text "{""planner_worktrees"":[$Entry]}")
        }

        function Get-ItemFactFixture {
            # The U6 fact for one items[] entry given as JSON text.
            param([string] $Item, [string] $Branch = 'replan/item-a', [string[]] $BaseRoot = @('/synthetic-worktrees/main'), [string] $Route = '"route_id":"parallel",')
            $checkpoint = ConvertFrom-Json "{$Route""items"":[$Item]}"
            return Get-PlannerWorktreeParallelItemFact -Checkpoint $checkpoint -Branch $Branch -TargetPath $script:Target -BaseRoot $BaseRoot
        }
    }

    Context 'candidate records' {
        It 'emits a named candidate' {
            $candidate = @(Get-CandidateFixture -Entry '{"branch":"replan/item-a","path":".claude/worktrees/plan-a","purpose":"preparation"}')
            $candidate.Count | Should -Be 1
            $candidate[0].Branch | Should -BeExactly 'replan/item-a'
            $candidate[0].Record.purpose | Should -BeExactly 'preparation'
            $candidate[0].Detached | Should -BeFalse
            $candidate[0].Source | Should -BeExactly 'parallel'
        }
        It 'emits a detached candidate' {
            $candidate = @(Get-CandidateFixture -Entry '{"branch":null,"path":".claude/worktrees/plan-a"}')
            $candidate.Count | Should -Be 1
            $null -eq $candidate[0].Branch | Should -BeTrue
            $candidate[0].Detached | Should -BeTrue
            $candidate[0].Source | Should -BeExactly 'parallel'
        }
        It 'emits a named candidate without path' {
            @(Get-CandidateFixture -Entry '{"branch":"replan/item-a"}').Count | Should -Be 1
        }
        It 'ignores a detached record without path' {
            @(Get-CandidateFixture -Entry '{"branch":null}').Count | Should -Be 0
        }
        It 'ignores a detached record with unsafe path <Path>' -ForEach @(
            @{ Path = '"/abs/plan"' }, @{ Path = '"C:/plan"' }, @{ Path = '"a\\b"' }, @{ Path = '"a//b"' }, @{ Path = '"./plan"' }, @{ Path = '"a/../b"' }, @{ Path = '""' }, @{ Path = '7' }
        ) {
            @(Get-CandidateFixture -Entry "{""branch"":null,""path"":$Path}").Count | Should -Be 0
        }
        It 'ignores a non-object entry' {
            $candidate = @(Get-CandidateFixture -Entry '"replan/item-a",null,{"branch":"replan/item-b"}')
            $candidate.Count | Should -Be 1
            $candidate[0].Branch | Should -BeExactly 'replan/item-b'
        }
        It 'ignores an entry with branch <Case>' -ForEach @(
            @{ Case = 'empty'; Entry = '{"branch":"","path":"a/b"}' }
            @{ Case = 'number 5'; Entry = '{"branch":5,"path":"a/b"}' }
            @{ Case = 'true'; Entry = '{"branch":true,"path":"a/b"}' }
            @{ Case = 'absent'; Entry = '{"path":"a/b"}' }
        ) {
            @(Get-CandidateFixture -Entry $Entry).Count | Should -Be 0
        }
        It 'yields no candidate for <Case>' -ForEach @(
            @{ Case = 'absent planner_worktrees'; Text = '{"items":[]}' }
            @{ Case = 'a non-list planner_worktrees'; Text = '{"planner_worktrees":{"branch":"replan/item-a"}}' }
            @{ Case = 'a non-object root'; Text = '[{"planner_worktrees":[{"branch":"replan/item-a"}]}]' }
            @{ Case = 'unparseable text'; Text = '{broken' }
            @{ Case = 'blank text'; Text = '  ' }
            @{ Case = 'null text'; Text = $null }
        ) {
            { @(Get-ParallelPlannerWorktreeCandidateRecord -Text $Text -ErrorAction Stop) } | Should -Not -Throw
            @(Get-ParallelPlannerWorktreeCandidateRecord -Text $Text).Count | Should -Be 0
        }
        It 'derives IntegrationBranch for <Case>' -ForEach @(
            @{ Case = 'a valid item_branch'; Field = ',"item_branch":"feature/item-a"'; Expected = 'feature/item-a' }
            @{ Case = 'an absent item_branch'; Field = ''; Expected = '' }
            @{ Case = 'an invalid item_branch'; Field = ',"item_branch":"a..b"'; Expected = '' }
        ) {
            (Get-CandidateFixture -Entry "{""branch"":""replan/item-a""$Field}")[0].IntegrationBranch | Should -BeExactly $Expected
        }
        It 'derives ItemBranchValid for <Case>' -ForEach @(
            @{ Case = 'a valid item_branch'; Field = ',"item_branch":"feature/item-a"'; Expected = $true }
            @{ Case = 'an absent item_branch'; Field = ''; Expected = $true }
            @{ Case = 'an invalid item_branch'; Field = ',"item_branch":"-x"'; Expected = $false }
            @{ Case = 'a present null'; Field = ',"item_branch":null'; Expected = $false }
        ) {
            (Get-CandidateFixture -Entry "{""branch"":""replan/item-a""$Field}")[0].ItemBranchValid | Should -Be $Expected
        }
    }

    Context 'item_branch' {
        It 'accepts item_branch <Value>' -ForEach @(@{ Value = 'feature/item-a' }, @{ Value = 'release/1.2_rc-1' }, @{ Value = 'A' }) {
            Test-ParallelPlannerWorktreeItemBranch -Value $Value | Should -BeTrue
        }
        It 'rejects item_branch <Value> by pattern' -ForEach @(@{ Value = '' }, @{ Value = '-item' }, @{ Value = '.item' }, @{ Value = '/item' }, @{ Value = '_item' }, @{ Value = 'item a' }) {
            Test-ParallelPlannerWorktreeItemBranch -Value $Value | Should -BeFalse
        }
        It 'rejects item_branch <Value> by content' -ForEach @(@{ Value = 'a..b' }, @{ Value = 'a//b' }, @{ Value = 'a@{b' }) {
            Test-ParallelPlannerWorktreeItemBranch -Value $Value | Should -BeFalse
        }
        It 'rejects item_branch <Value> by ending' -ForEach @(@{ Value = 'item/' }, @{ Value = 'item.' }, @{ Value = 'item.lock' }) {
            Test-ParallelPlannerWorktreeItemBranch -Value $Value | Should -BeFalse
        }
        It 'rejects item_branch case <Name>' -ForEach @(
            @{ Name = 'a trailing newline'; Value = "feature/item-a`n" }
            @{ Name = 'the Kelvin sign'; Value = "item$([char]0x212A)" }
            @{ Name = 'a number'; Value = 5 }
            @{ Name = 'null'; Value = $null }
        ) {
            Test-ParallelPlannerWorktreeItemBranch -Value $Value | Should -BeFalse
        }
    }

    Context 'U6 fact' {
        It 'U6 is true for a path match with merge_status <Case>' -ForEach @(@{ Case = 'absent'; Field = '' }, @{ Case = 'ci_green'; Field = ',"merge_status":"ci_green"' }, @{ Case = 'null'; Field = ',"merge_status":null' }) {
            Get-ItemFactFixture -Item "{""worktree_path"":""/synthetic-worktrees/main/.claude/worktrees/plan-a""$Field}" | Should -BeTrue
        }
        It 'U6 is true for a branch_name match' {
            Get-ItemFactFixture -Item '{"branch_name":"replan/item-a","worktree_path":"/elsewhere"}' | Should -BeTrue
        }
        It 'U6 compares branch_name ordinally' {
            Get-ItemFactFixture -Item '{"branch_name":"Replan/item-a"}' | Should -BeFalse
        }
        It 'U6 never matches a detached record by branch_name' {
            Get-ItemFactFixture -Item '{"branch_name":""}' -Branch '' | Should -BeFalse
        }
        It 'U6 is false for merge_status <Value>' -ForEach @(@{ Value = 'merged' }, @{ Value = 'worktree_removed' }) {
            Get-ItemFactFixture -Item "{""branch_name"":""replan/item-a"",""merge_status"":""$Value""}" | Should -BeFalse
        }
        It 'U6 treats state <Value> as <Expected>' -ForEach @(@{ Value = 'withdrawn'; Expected = $false }, @{ Value = 'Withdrawn'; Expected = $true }) {
            Get-ItemFactFixture -Item "{""branch_name"":""replan/item-a"",""state"":""$Value""}" | Should -Be $Expected
        }
        It 'U6 is false for route_id <Value>' -ForEach @(@{ Value = 'absent'; Route = '' }, @{ Value = 'epic'; Route = '"route_id":"epic",' }, @{ Value = 'Parallel'; Route = '"route_id":"Parallel",' }) {
            Get-ItemFactFixture -Item '{"branch_name":"replan/item-a"}' -Route $Route | Should -BeFalse
        }
        It 'U6 is false for <Case>' -ForEach @(
            @{ Case = 'an unparseable checkpoint'; Text = '{broken' }
            @{ Case = 'a non-object root'; Text = '[{"route_id":"parallel","items":[{"branch_name":"replan/item-a"}]}]' }
            @{ Case = 'absent items'; Text = '{"route_id":"parallel"}' }
            @{ Case = 'a non-object item'; Text = '{"route_id":"parallel","items":["replan/item-a",null]}' }
        ) {
            $checkpoint = ConvertFrom-PlannerWorktreeJson -Text $Text
            Get-PlannerWorktreeParallelItemFact -Checkpoint $checkpoint -Branch 'replan/item-a' -TargetPath $script:Target -BaseRoot @('/synthetic-worktrees/main') | Should -BeFalse
        }
        It 'U6 matches a relative path at the main root' {
            Get-ItemFactFixture -Item '{"worktree_path":".claude/worktrees/plan-a"}' | Should -BeTrue
        }
        It 'U6 matches a relative path only through the supplied checkpoint root' {
            $item = '{"worktree_path":"worktrees/plan-a"}'
            Get-ItemFactFixture -Item $item -BaseRoot @('/synthetic-worktrees/main', '/synthetic-worktrees/main/.claude') | Should -BeTrue
            Get-ItemFactFixture -Item $item -BaseRoot @('/synthetic-worktrees/main') | Should -BeFalse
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
