#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    The plain-command check Test-PlainWorktreeRemovalCommand (issue #1298).

.DESCRIPTION
    Each row passes one command text to the pure predicate. The predicate decides whether the two
    recorded removal branches may act at all, so the rejected forms carry most of the rows.
#>

Describe 'Test-PlainWorktreeRemovalCommand' {
    BeforeAll {
        . (Join-Path (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path '.claude/hooks/hook-planner-worktree-removal-parallel.ps1')
    }

    Context 'accepted forms' {
        It 'accepts the <Form> argument form' -ForEach @(
            @{ Form = 'unquoted'; Argument = '/wt/plan-a' }
            @{ Form = 'double-quoted'; Argument = '"/wt/plan a"' }
            @{ Form = 'single-quoted'; Argument = "'/wt/plan a'" }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText "git worktree remove $Argument" | Should -BeTrue
        }
        It 'accepts -C with the <Form> form' -ForEach @(
            @{ Form = 'unquoted'; Argument = '/wt/main' }
            @{ Form = 'double-quoted'; Argument = '"/wt/the main"' }
            @{ Form = 'single-quoted'; Argument = "'/wt/the main'" }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText "git -C $Argument worktree remove /wt/plan-a" | Should -BeTrue
        }
        It 'accepts global options <Case>' -ForEach @(
            @{ Case = '-c alone'; Option = '-c core.longpaths=true' }
            @{ Case = '-C before -c'; Option = '-C /wt/main -c core.longpaths=true' }
            @{ Case = '-C after -c'; Option = '-c core.longpaths=true -C /wt/main' }
            @{ Case = 'both repeated'; Option = '-C /wt -c core.longpaths=true -C main -c core.longpaths=true' }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText "git $Option worktree remove /wt/plan-a" | Should -BeTrue
        }
    }

    It 'handles separator <Case>' -ForEach @(
        @{ Case = 'tab'; Separator = "`t"; Expected = $true }
        @{ Case = 'several spaces'; Separator = '   '; Expected = $true }
        @{ Case = 'space and tab'; Separator = " `t "; Expected = $true }
        @{ Case = 'non-breaking space'; Separator = [string][char]0xA0; Expected = $false }
        @{ Case = 'vertical tab'; Separator = [string][char]0x0B; Expected = $false }
    ) {
        $text = @('git', 'worktree', 'remove', '/wt/plan-a') -join $Separator
        Test-PlainWorktreeRemovalCommand -CommandText $text | Should -Be $Expected
    }

    Context 'rejected forms' {
        It 'rejects force flag <Flag> <Position> the path' -ForEach @(
            foreach ($flag in '--force', '-f', '--force --force', '-ff', '--forc') {
                @{ Flag = $flag; Position = 'before'; Tail = "$flag /wt/plan-a" }
                @{ Flag = $flag; Position = 'after'; Tail = "/wt/plan-a $flag" }
            }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText "git worktree remove $Tail" | Should -BeFalse
            Test-PlainWorktreeRemovalCommand -CommandText "git -c core.longpaths=true worktree remove $Tail" | Should -BeFalse
        }
        It 'rejects a leading hyphen in <Case>' -ForEach @(
            @{ Case = 'an unquoted path'; Text = 'git worktree remove -plan' }
            @{ Case = 'a double-quoted path'; Text = 'git worktree remove "-plan"' }
            @{ Case = 'a single-quoted path'; Text = "git worktree remove '-plan'" }
            @{ Case = 'a double-quoted force flag'; Text = 'git worktree remove "--force"' }
            @{ Case = 'an unquoted -C value'; Text = 'git -C -main worktree remove /wt/plan-a' }
            @{ Case = 'a double-quoted -C value'; Text = 'git -C "-main" worktree remove /wt/plan-a' }
            @{ Case = 'a single-quoted -C value'; Text = "git -C '-main' worktree remove /wt/plan-a" }
            @{ Case = 'the option terminator'; Text = 'git worktree remove -- /wt/plan-a' }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText $Text | Should -BeFalse
        }
        It 'rejects a second operand' -ForEach @(@{ Tail = '/wt/plan-a /wt/plan-b' }, @{ Tail = '"/wt/plan-a" "/wt/plan-b"' }, @{ Tail = '"/wt/plan-a""/wt/plan-b"' }) {
            Test-PlainWorktreeRemovalCommand -CommandText "git worktree remove $Tail" | Should -BeFalse
        }
        It 'rejects chaining by <Operator>' -ForEach @(
            @{ Operator = 'semicolon'; Text = '; ls' }, @{ Operator = 'adjacent semicolon'; Text = ';ls' }, @{ Operator = 'and'; Text = ' && ls' }, @{ Operator = 'pipe'; Text = ' | cat' }
            @{ Operator = 'ampersand'; Text = ' & ls' }, @{ Operator = 'line break'; Text = "`nls" }, @{ Operator = 'carriage return and line feed'; Text = "`r`nls" }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText "git worktree remove /wt/plan-a$Text" | Should -BeFalse
            Test-PlainWorktreeRemovalCommand -CommandText "git worktree remove ""/wt/plan-a""$Text" | Should -BeFalse
        }
        It 'rejects surrounding text <Case>' -ForEach @(
            @{ Case = 'leading space'; Text = ' git worktree remove /wt/plan-a' }
            @{ Case = 'leading text'; Text = 'echo git worktree remove /wt/plan-a' }
            @{ Case = 'trailing space'; Text = 'git worktree remove /wt/plan-a ' }
            @{ Case = 'trailing text'; Text = 'git worktree remove /wt/plan-a 2>&1' }
            @{ Case = 'trailing LF'; Text = "git worktree remove /wt/plan-a`n" }
            @{ Case = 'trailing CR LF'; Text = "git worktree remove /wt/plan-a`r`n" }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText $Text | Should -BeFalse
        }
        It 'rejects config option <Case>' -ForEach @(
            @{ Case = 'false'; Option = '-c core.longpaths=false' }
            @{ Case = 'no value'; Option = '-c core.longpaths' }
            @{ Case = 'another key'; Option = '-c user.name=x' }
            @{ Case = 'quoted'; Option = '-c "core.longpaths=true"' }
            @{ Case = 'a longer value'; Option = '-c core.longpaths=truex' }
            @{ Case = 'another separator'; Option = '-c core_longpaths=true' }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText "git $Option worktree remove /wt/plan-a" | Should -BeFalse
        }
        It 'rejects invocation <Case>' -ForEach @(
            @{ Case = 'another global option'; Text = 'git --git-dir=x worktree remove /wt/plan-a' }
            @{ Case = 'path-qualified git'; Text = '/usr/bin/git worktree remove /wt/plan-a' }
            @{ Case = 'git.exe'; Text = 'git.exe worktree remove /wt/plan-a' }
            @{ Case = 'environment prefix'; Text = 'A=b git worktree remove /wt/plan-a' }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText $Text | Should -BeFalse
        }
        It 'is case-sensitive for <Case>' -ForEach @(
            @{ Case = 'Git'; Text = 'Git worktree remove /wt/plan-a' }
            @{ Case = 'WORKTREE'; Text = 'git WORKTREE remove /wt/plan-a' }
            @{ Case = 'Remove'; Text = 'git worktree Remove /wt/plan-a' }
            @{ Case = 'CORE.LONGPATHS=TRUE'; Text = 'git -c CORE.LONGPATHS=TRUE worktree remove /wt/plan-a' }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText $Text | Should -BeFalse
        }
        It 'rejects <Character> in a double-quoted argument' -ForEach @(
            @{ Character = 'an inner quote'; Value = '"' }, @{ Character = 'a dollar sign'; Value = '$' }, @{ Character = 'a backtick'; Value = '`' }, @{ Character = 'LF'; Value = "`n" }, @{ Character = 'CR'; Value = "`r" }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText "git worktree remove ""/wt/pl${Value}an""" | Should -BeFalse
        }
        It 'rejects <Character> in a single-quoted argument' -ForEach @(@{ Character = 'an inner quote'; Value = "'" }, @{ Character = 'LF'; Value = "`n" }, @{ Character = 'CR'; Value = "`r" }) {
            Test-PlainWorktreeRemovalCommand -CommandText "git worktree remove '/wt/pl${Value}an'" | Should -BeFalse
        }
        It 'rejects <Character> in an unquoted argument' -ForEach @('"', "'", '$', '`', '\', ';', '&', '|', '<', '>', '(', ')', '{', '}', '[', ']', '*', '?', '~' | ForEach-Object { @{ Character = $_ } }) {
            Test-PlainWorktreeRemovalCommand -CommandText "git worktree remove /wt/pl${Character}an" | Should -BeFalse
            Test-PlainWorktreeRemovalCommand -CommandText "git -C /wt/pl${Character}an worktree remove /wt/plan-a" | Should -BeFalse
        }
        It 'rejects an empty argument <Case>' -ForEach @(
            @{ Case = 'double-quoted'; Text = 'git worktree remove ""' }, @{ Case = 'single-quoted'; Text = "git worktree remove ''" }, @{ Case = 'missing'; Text = 'git worktree remove' }, @{ Case = 'missing after a space'; Text = 'git worktree remove ' }
        ) {
            Test-PlainWorktreeRemovalCommand -CommandText $Text | Should -BeFalse
        }
        It 'rejects missing text <Case>' -ForEach @(@{ Case = 'null'; Text = $null }, @{ Case = 'empty'; Text = '' }, @{ Case = 'whitespace'; Text = " `t`n" }) {
            Test-PlainWorktreeRemovalCommand -CommandText $Text | Should -BeFalse
        }
        It 'rejects command <Case>' -ForEach @(@{ Case = 'worktree add'; Text = 'git worktree add /wt/plan-a' }, @{ Case = 'worktree prune'; Text = 'git worktree prune' }, @{ Case = 'another command'; Text = 'ls /wt/plan-a' }) {
            Test-PlainWorktreeRemovalCommand -CommandText $Text | Should -BeFalse
        }
    }
}
