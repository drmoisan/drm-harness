#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Syntax-index and shared-result tests of the epic-state isolation guard (issue #1307).

.DESCRIPTION
    Proves that the native node lists equal the FindAll calls with a script predicate that they replace,
    that bindings, references, findings, closures, and census records keep their content and order, and
    that each of them is computed once per tree, suite, or reader. Reuse is observed by object identity,
    by a counting reader, or by a mock of the computing function. Every suite and hook text is in memory.
    The marker @@ of a fixture stands for the hooks folder name and is replaced at run time, so this file
    itself names no hook.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Discovery.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Helpers.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Compliance.Helpers.ps1')

    function ConvertTo-FixtureText {
        # The fixture text with the hooks folder name and the process-start cmdlet name in place of their markers.
        param([Parameter(Mandatory)] [string] $Text)
        return $Text.Replace('@@', 'hooks').Replace('%%', 'Start' + '-' + 'Process')
    }

    function ConvertTo-FixtureAst {
        # A new tree for the text on every call; the parse memo of the guard is not used.
        param([Parameter(Mandatory)] [string] $Text, [string] $Path = '')
        return [System.Management.Automation.Language.Parser]::ParseInput((ConvertTo-FixtureText -Text $Text), $Path, [ref] $null, [ref] $null)
    }

    function Get-CountingReader {
        # A reader over an in-memory table that records each path it is asked for. Keys ignore letter case
        # unless the table compares them ordinally.
        param(
            [Parameter(Mandatory)] [System.Collections.IDictionary] $File,
            [AllowEmptyCollection()] [System.Collections.Generic.List[string]] $Record = [System.Collections.Generic.List[string]]::new()
        )
        $table = $File
        $seen = $Record
        return {
            param([string] $RelativePath)
            $seen.Add($RelativePath)
            if ($table.Contains($RelativePath)) { return $table[$RelativePath] }
            return $null
        }.GetNewClosure()
    }

    function Get-ClosurePath {
        # The closure paths of a suite text, joined with a comma.
        param([Parameter(Mandatory)] [string] $SuiteText, [Parameter(Mandatory)] [scriptblock] $Reader, [string[]] $Library = @())
        return (@(Get-EpicStateLoadedSourceClosure -SuiteText $SuiteText -ReadSource $Reader -LibraryDirectory $Library) | ForEach-Object { $_.Path }) -join ','
    }

    function Get-SuiteTextFor {
        # A suite text that names the given hook files, in order.
        param([Parameter(Mandatory)] [string[]] $Hook)
        return 'BeforeAll { ' + (($Hook | ForEach-Object { ". '../$($script:HookFolder)/$_'" }) -join '; ') + ' }'
    }

    $script:Root = '/synthetic-worktrees/fixture'
    $script:SuitePath = 'tests/scripts/fixture/Sample.Tests.ps1'
    $script:HookFolder = '.claude/' + 'hooks'
    $script:SeamText = "function Get-FixtureCheckpoint { Get-Content -Raw 'x' }"
    $script:ListFixture = @'
BeforeAll {
    . (Join-Path $PSScriptRoot '../.claude/@@/one.ps1')
    & $tool "expand $name" bareword 'quoted'
    IMPORT-MODULE 'two.psm1'
    %% -FilePath pwsh -ArgumentList "$root/four.ps1"
    if ($a) { Mock Get-A { $null } } else { Get-Item 'z' }
    switch ($a) { 1 { Mock Get-B { join-path 'e' 'f' } } }
    foreach ($i in 1) { try { Get-Item x } catch { Get-Item y } }
    trap { continue }
    $info.FileName = 'file'
    $map = @{ Key = 'value'; Other = @{ Inner = "in $a" } }
    $info.ArgumentList.Add('x')
    $list.Add('y')
}
function Get-F { join-path 'a' 'b'; $inner = 'c' }
class C { [string] M() { return (Join-Path 'c' "d$this") } }
'@
}

Describe 'Syntax index lists (issue #1307)' {
    It 'SIX-LIST-EQUALS-FINDALL holds for the <Kind> list' -ForEach @(
        @{ Kind = 'Command'; Predicate = { param($n) $n -is [System.Management.Automation.Language.CommandAst] } }
        @{ Kind = 'Assignment'; Predicate = { param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] } }
        @{ Kind = 'Hashtable'; Predicate = { param($n) $n -is [System.Management.Automation.Language.HashtableAst] } }
        @{ Kind = 'MemberInvocation'; Predicate = { param($n) $n -is [System.Management.Automation.Language.InvokeMemberExpressionAst] } }
        @{ Kind = 'Function'; Predicate = { param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] } }
        @{ Kind = 'StringConstant'; Predicate = { param($n) $n -is [System.Management.Automation.Language.StringConstantExpressionAst] } }
        @{ Kind = 'Expandable'; Predicate = { param($n) $n -is [System.Management.Automation.Language.ExpandableStringExpressionAst] } }
        @{ Kind = 'String'; Predicate = { param($n) $n -is [System.Management.Automation.Language.StringConstantExpressionAst] -or $n -is [System.Management.Automation.Language.ExpandableStringExpressionAst] } }
        @{ Kind = 'Variable'; Predicate = { param($n) $n -is [System.Management.Automation.Language.VariableExpressionAst] } }
        @{ Kind = 'Literal'; Predicate = { param($n) ($n -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $n.StringConstantType -ne 'BareWord') -or $n -is [System.Management.Automation.Language.ExpandableStringExpressionAst] } }
        @{ Kind = 'Command:Join-Path'; Predicate = { param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.GetCommandName() -eq 'Join-Path' } }
        @{ Kind = 'DotSource'; Predicate = { param($n) $n -is [System.Management.Automation.Language.CommandAst] -and $n.InvocationOperator -eq 'Dot' } }
        @{ Kind = 'Load'; Predicate = { param($n) $n -is [System.Management.Automation.Language.CommandAst] -and ($n.InvocationOperator -ne 'Unknown' -or $n.GetCommandName() -in 'Import-Module', ('Start' + '-' + 'Process')) } }
        @{ Kind = 'MemberAssignment'; Predicate = { param($n) $n -is [System.Management.Automation.Language.AssignmentStatementAst] -and $n.Left -is [System.Management.Automation.Language.MemberExpressionAst] } }
        @{ Kind = 'MemberCall'; Predicate = { param($n) $n -is [System.Management.Automation.Language.InvokeMemberExpressionAst] -and $n.Expression -is [System.Management.Automation.Language.MemberExpressionAst] } }
        @{ Kind = 'Conditional'; Predicate = { param($n) $n.GetType().Name -in 'IfStatementAst', 'SwitchStatementAst', 'ForEachStatementAst', 'TryStatementAst', 'TrapStatementAst' } }
        @{ Kind = 'HookCandidate'; Predicate = { param($n) $n.GetType().Name -in 'StringConstantExpressionAst', 'ExpandableStringExpressionAst' -and $n.Value -in ('../.claude/' + 'hooks/one.ps1'), '$root/four.ps1' } }
    ) {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text $script:ListFixture
        $expected = @($ast.FindAll($Predicate, $true))

        # Act
        $actual = Get-EpicStateSyntaxNode -Node $ast -Kind $Kind

        # Assert: the same node instances in the same order.
        $expected.Count | Should -BeGreaterThan 0 -Because 'the fixture holds a node of every kind'
        [System.Linq.Enumerable]::SequenceEqual([object[]]$expected, [object[]]$actual) | Should -BeTrue
    }

    It 'SIX-NESTED-SETTING lists strings with nested script blocks set to <Nested>' -ForEach @(
        @{ Nested = $true; Expected = 'outer,inner,body' }
        @{ Nested = $false; Expected = 'outer' }
    ) {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text "'outer'; `$a = { 'inner' }; function Get-F { 'body' }"

        # Act: read the other setting first, so a shared entry would show.
        $null = Get-EpicStateSyntaxValue -Node $ast -SearchNestedScriptBlock (-not $Nested)
        $value = Get-EpicStateSyntaxValue -Node $ast -SearchNestedScriptBlock $Nested

        # Assert
        ($value -join ',') | Should -BeExactly $Expected
    }

    It 'SIX-EMPTY-LIST gives no node and no value for a tree without strings' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text '$a = 1'

        # Act
        $node = Get-EpicStateSyntaxNode -Node $ast -Kind String
        $value = Get-EpicStateSyntaxValue -Node $ast -Kind String

        # Assert
        $node.Count | Should -Be 0
        $value.Count | Should -Be 0
    }

    It 'SIX-UNKNOWN-KIND rejects a kind without a predicate' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text '$a = 1'

        # Act and assert
        { Get-EpicStateSyntaxNode -Node $ast -Kind 'Nothing' } | Should -Throw "Unknown syntax kind 'Nothing'."
    }

    It 'SIX-SAME-TREE walks one tree once per list' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text $script:ListFixture

        # Act
        $first = Get-EpicStateSyntaxNode -Node $ast -Kind Command
        $second = Get-EpicStateSyntaxNode -Node $ast -Kind Command

        # Assert
        [object]::ReferenceEquals($first, $second) | Should -BeTrue
    }

    It 'SIX-OTHER-TREE shares no entry between two trees with <Case>' -ForEach @(
        @{ Case = 'equal text'; FirstText = "Get-A 'x'"; SecondText = "Get-A 'x'"; Expected = 'x' }
        @{ Case = 'one path and different text'; FirstText = "Get-A 'x'"; SecondText = "Get-A 'y'"; Expected = 'y' }
    ) {
        # Arrange
        $firstTree = ConvertTo-FixtureAst -Text $FirstText -Path 'fixture.ps1'
        $secondTree = ConvertTo-FixtureAst -Text $SecondText -Path 'fixture.ps1'

        # Act
        $first = Get-EpicStateSyntaxNode -Node $firstTree -Kind Literal
        $second = Get-EpicStateSyntaxNode -Node $secondTree -Kind Literal

        # Assert
        [object]::ReferenceEquals($first[0], $second[0]) | Should -BeFalse
        $second[0].Value | Should -BeExactly $Expected
    }

    It 'SIX-RESET starts with an empty index and empty memos after a dot-source' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text $script:ListFixture
        $before = Get-EpicStateSyntaxNode -Node $ast -Kind Command
        $null = @(Get-EpicStateLibraryDirectory -RepoRoot $script:Root)
        $populated = $script:EpicStateLibraryDirectoryCache.Count

        # Act
        . (Join-Path $PSScriptRoot 'EpicStateIsolation.Discovery.Helpers.ps1')
        $after = Get-EpicStateSyntaxNode -Node $ast -Kind Command

        # Assert
        $populated | Should -Be 1
        $script:EpicStateLibraryDirectoryCache.Count | Should -Be 0
        [object]::ReferenceEquals($before, $after) | Should -BeFalse
        $after.Count | Should -Be $before.Count
    }

    It 'SIX-LOAD-ORDER works when a suite loads <Order>' -ForEach @(
        @{ Order = 'Discovery, Helpers, Compliance'; File = @('.Discovery', '', '.Compliance'); Call = { param($Text) Get-EpicStateIsolationTextFinding -Text $Text -RelativePath 'x'; Get-EpicStateVariableHookLoad -SuiteText $Text }; Expected = 'x: no outermost BeforeAll,b.ps1' }
        @{ Order = 'Helpers, Discovery, Compliance'; File = @('', '.Discovery', '.Compliance'); Call = { param($Text) Get-EpicStateIsolationTextFinding -Text $Text -RelativePath 'x'; Get-EpicStateVariableHookLoad -SuiteText $Text }; Expected = 'x: no outermost BeforeAll,b.ps1' }
        @{ Order = 'only Helpers'; File = @(''); Call = { param($Text) Get-EpicStateIsolationTextFinding -Text $Text -RelativePath 'x' }; Expected = 'x: no outermost BeforeAll' }
        @{ Order = 'only Discovery'; File = @('.Discovery'); Call = { param($Text) (Get-EpicStateParsedSource -Text $Text).Literal[2] }; Expected = 'b.ps1' }
    ) {
        # Arrange: a new module scope that holds only the named helper files.
        $path = @($File | ForEach-Object { Join-Path $PSScriptRoot "EpicStateIsolation$_.Helpers.ps1" })
        $module = New-Module -ScriptBlock { param([string[]] $Helper) foreach ($name in $Helper) { . $name } } -ArgumentList (, $path)
        $text = ConvertTo-FixtureText -Text "`$a = '../.claude/@@/a.ps1'; `$r = '../.claude/@@'; . (Join-Path `$r 'b.ps1')"

        # Act
        $result = @(& $module ([scriptblock]::Create($Call.ToString())) $text)

        # Assert
        ($result -join ',') | Should -BeExactly $Expected
    }
}

Describe 'Bindings and references from the index (issue #1307)' {
    It 'SIX-BINDING-ORDER gives assignments before hashtable pairs, each in tree order' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text "`$h = @{ A = 'pair1' }; `$a = 'one'; [string] `$script:A = 'two'; `$k = @{ 'a' = 'pair2' }"

        # Act
        $bound = @(Get-EpicStateIsolationVariableBinding -SuiteAst $ast -Key 'a')

        # Assert
        (($bound | ForEach-Object { $_.Extent.Text }) -join ',') | Should -BeExactly "'one','two','pair1','pair2'"
        (@(Get-EpicStateIsolationBoundConstant -SuiteAst $ast -Key 'a') -join ',') | Should -BeExactly 'one,two,pair1,pair2'
    }

    It 'SIX-BINDING-KEY finds <Count> binding(s) for the key <Key>' -ForEach @(
        @{ Key = 'NAME'; Count = 1 }
        @{ Key = 'absent'; Count = 0 }
    ) {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text "`$name = 'x'"

        # Act
        $bound = @(Get-EpicStateIsolationVariableBinding -SuiteAst $ast -Key $Key)

        # Assert
        $bound.Count | Should -Be $Count
    }

    It 'SIX-BINDING-ONCE builds the binding table of a tree once' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text "`$name = 'x'"

        # Act
        $first = Get-EpicStateIsolationBindingTable -SuiteAst $ast
        $second = Get-EpicStateIsolationBindingTable -SuiteAst $ast

        # Assert
        [object]::ReferenceEquals($first, $second) | Should -BeTrue
    }

    It 'SIX-REFERENCE-ORDER keeps loads, own strings, own commands, and variables in order without duplicates' {
        # Arrange: the FileName assignment is first in the source and last among the loads.
        $ast = ConvertTo-FixtureAst -Text @'
$root = Join-Path $PSScriptRoot '../.claude/@@'
$info.FileName = "$root/z.ps1"
$second = "$root/d.ps1"
$second = Join-Path $root 'e.ps1'
. (Join-Path (Join-Path $root 'a.ps1') '@@/b.ps1')
. $second
. "$root/d.ps1"
'@

        # Act
        $reference = @(Get-EpicStateIsolationHookReference -Ast $ast)

        # Assert
        (($reference | ForEach-Object { "$($_.Form):$($_.Name)" }) -join ',') | Should -BeExactly 'Literal:b.ps1,RootVariable:a.ps1,RootVariable:d.ps1,RootVariable:e.ps1,RootVariable:z.ps1'
    }

    It 'SIX-REFERENCE-OUTSIDE gives no record for a name in <Case>' -ForEach @(
        @{ Case = 'a nested script block of a load'; Text = ". (Invoke-It { '@@/a.ps1' })" }
        @{ Case = 'an expression that no load uses'; Text = "`$x = '@@/a.ps1'; Get-FileHash `$x; . ./other.ps1" }
        @{ Case = 'a function inside a bound expression'; Text = "`$x = `$(function Get-F { '@@/a.ps1' }); . `$x" }
        @{ Case = 'a class method inside a bound expression'; Text = "`$x = `$(class C { [string] M() { return '@@/a.ps1' } }); . `$x" }
    ) {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text $Text

        # Act
        $reference = @(Get-EpicStateIsolationHookReference -Ast $ast)

        # Assert
        $reference.Count | Should -Be 0
    }

    It 'SIX-REFERENCE-NONE builds no load list and no binding table for a tree without a candidate' {
        # Arrange
        Mock Get-EpicStateIsolationLoadExpression { }
        Mock Get-EpicStateIsolationBindingTable { }
        $ast = ConvertTo-FixtureAst -Text "`$x = Join-Path 'lib' 'a.ps1'; . `$x; . ./other.ps1"

        # Act
        $reference = @(Get-EpicStateIsolationHookReference -Ast $ast)

        # Assert
        $reference.Count | Should -Be 0
        Should -Invoke Get-EpicStateIsolationLoadExpression -Times 0 -Exactly
        Should -Invoke Get-EpicStateIsolationBindingTable -Times 0 -Exactly
    }
}

Describe 'Block results shared by the requirements (issue #1307)' {
    It 'SIX-DIRECT-COMMAND returns <Expected> for <Case>' -ForEach @(
        @{ Case = 'no ancestor that may skip a command'; Text = 'Mock Get-A; Get-B'; Expected = 'Mock,Get-B' }
        @{ Case = 'a nested script block'; Text = 'Mock Get-A { Get-C }'; Expected = 'Mock' }
        @{ Case = 'a function body'; Text = 'Get-B; function Get-F { Mock Get-A }'; Expected = 'Get-B' }
        @{ Case = 'an if statement'; Text = 'Get-B; if ($a) { Mock Get-A }'; Expected = 'Get-B' }
        @{ Case = 'the single Get-Command guard'; Text = 'if (Get-Command Get-A) { Mock Get-A; Mock Get-B }'; Expected = 'Mock' }
        @{ Case = 'a Get-Command guard with an else clause'; Text = 'if (Get-Command Get-A) { Mock Get-A } else { Get-C }; Get-B'; Expected = 'Get-B' }
        @{ Case = 'a switch statement'; Text = 'switch ($a) { 1 { Mock Get-A } }; Get-B'; Expected = 'Get-B' }
        @{ Case = 'a loop statement'; Text = 'while ($a) { Mock Get-A }; Get-B'; Expected = 'Get-B' }
        @{ Case = 'a try statement'; Text = 'try { Mock Get-A } catch { Get-C }; Get-B'; Expected = 'Get-B' }
        @{ Case = 'a trap statement'; Text = 'trap { Get-C }; Get-B'; Expected = 'Get-B' }
    ) {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text $Text

        # Act
        $command = @(Get-EpicStateIsolationDirectCommand -Block $ast)

        # Assert
        (($command | ForEach-Object { $_.GetCommandName() }) -join ',') | Should -BeExactly $Expected
    }

    It 'SIX-FINDING-REUSE computes the finding of one tree and requirement once' {
        # Arrange
        Mock Get-EpicStateIsolationPairFinding { 'computed' }
        $ast = ConvertTo-FixtureAst -Text 'BeforeAll { Get-Date }'
        $requirement = @(@{ Seam = 'Get-A'; ModuleName = $null; ModuleFile = $null })

        # Act
        $first = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement $requirement)
        $second = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement $requirement)

        # Assert
        ($first -join ',') | Should -BeExactly 'computed'
        ($second -join ',') | Should -BeExactly 'computed'
        Should -Invoke Get-EpicStateIsolationPairFinding -Times 1 -Exactly
    }

    It 'SIX-FINDING-REQUIREMENT keeps the findings of a requirement that differs in <Field>' -ForEach @(
        @{ Field = 'the seam'; First = @('Get-A', 'M', 'M.psm1'); Second = @('Get-B', 'M', 'M.psm1'); Expected = 'Mock of Get-B missing from outermost BeforeAll,Import-Module of M.psm1 missing from outermost BeforeAll' }
        @{ Field = 'the module name'; First = @('Get-A', 'M', 'M.psm1'); Second = @('Get-A', 'N', 'M.psm1'); Expected = 'Mock lacks -ModuleName N,Import-Module of M.psm1 missing from outermost BeforeAll' }
        @{ Field = 'the module file'; First = @('Get-A', 'M', 'M.psm1'); Second = @('Get-A', 'M', 'N.psm1'); Expected = 'Mock lacks -ModuleName M,Import-Module of N.psm1 missing from outermost BeforeAll' }
        @{ Field = 'letter case only'; First = @('Get-B', $null, $null); Second = @('GET-B', $null, $null); Expected = 'Mock of GET-B missing from outermost BeforeAll' }
    ) {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text "BeforeAll { . '../.claude/@@/a.ps1'; Mock Get-A { `$null } }"
        $null = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement @(@{ Seam = $First[0]; ModuleName = $First[1]; ModuleFile = $First[2] }))

        # Act
        $finding = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement @(@{ Seam = $Second[0]; ModuleName = $Second[1]; ModuleFile = $Second[2] }))

        # Assert
        ($finding -join ',') | Should -BeExactly $Expected
    }

    It 'SIX-FINDING-MUTATED returns an unchanged list after a caller changes the previous one' {
        # Arrange
        $ast = ConvertTo-FixtureAst -Text "BeforeAll { . '../.claude/@@/a.ps1' }"
        $requirement = @(@{ Seam = 'Get-A'; ModuleName = 'M'; ModuleFile = 'M.psm1' })
        $first = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement $requirement)
        $text = $first -join ','

        # Act
        $first[0] = 'changed'
        $second = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement $requirement)

        # Assert
        $second.Count | Should -Be 2
        ($second -join ',') | Should -BeExactly $text
    }

    It 'SIX-FINDING-ORDER keeps the load finding before the requirements on each read' {
        # Arrange: the dot-source loads neither a hook nor a test helper.
        $ast = ConvertTo-FixtureAst -Text "BeforeAll { . './setup.ps1' }"
        $requirement = @(foreach ($seam in 'Get-Second', 'Get-First') { @{ Seam = $seam; ModuleName = $null; ModuleFile = $null } })
        $expected = 'no dot-source loads the hook,Mock of Get-Second missing from outermost BeforeAll,Mock of Get-First missing from outermost BeforeAll'

        # Act
        $first = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement $requirement)
        $second = @(Get-EpicStateIsolationFinding -Ast $ast -Requirement $requirement)

        # Assert
        ($first -join ',') | Should -BeExactly $expected
        ($second -join ',') | Should -BeExactly $expected
    }
}

Describe 'Suite results shared by the guard rows (issue #1307)' {
    BeforeAll {
        $script:LoadText = ConvertTo-FixtureText -Text "BeforeAll { `$r = '../.claude/@@'; . (Join-Path `$r 'a.ps1') }"
        $script:OtherLoadText = $script:LoadText.Replace('a.ps1', 'b.ps1')
    }

    It 'SIX-SUITE-REUSE computes the references and reads the suite once for all report rows' {
        # Arrange
        Mock Get-EpicStateIsolationHookReference { [pscustomobject]@{ Name = 'a.ps1'; Form = 'RootVariable'; Root = $null } }
        $record = [System.Collections.Generic.List[string]]::new()
        $target = @{ RepoRoot = $script:Root; RelativePath = $script:SuitePath; ReadSource = (Get-CountingReader -File @{ $script:SuitePath = $script:LoadText } -Record $record) }

        # Act
        $first = @(Get-EpicStateVariableHookLoadReport @target)
        $null = @(Get-EpicStateSuiteCompliance @target)
        $null = @(Get-EpicStateProbeFinding @target)
        $null = @(Get-EpicStateProcessSpawningReport @target)
        $second = @(Get-EpicStateVariableHookLoadReport @target)

        # Assert
        $first[0] | Should -BeExactly "REPORT-VARIABLE-LOAD: $($script:SuitePath) loads a.ps1"
        $second[0] | Should -BeExactly $first[0]
        Should -Invoke Get-EpicStateIsolationHookReference -Times 1 -Exactly
        @($record | Where-Object { $_ -ceq $script:SuitePath }).Count | Should -Be 1
    }

    It 'SIX-SUITE-OTHER-TEXT computes the result of another suite text' {
        # Arrange
        $otherPath = 'tests/scripts/fixture/Other.Tests.ps1'
        $reader = Get-CountingReader -File @{ $script:SuitePath = $script:LoadText; $otherPath = $script:OtherLoadText }

        # Act
        $first = @(Get-EpicStateVariableHookLoadReport -RepoRoot $script:Root -RelativePath $script:SuitePath -ReadSource $reader)
        $second = @(Get-EpicStateVariableHookLoadReport -RepoRoot $script:Root -RelativePath $otherPath -ReadSource $reader)

        # Assert
        $first[0] | Should -BeLike '* loads a.ps1'
        $second[0] | Should -BeLike '* loads b.ps1'
    }

    It 'SIX-SUITE-OTHER-READER computes the result of another reader for the same path' {
        # Arrange
        $firstReader = Get-CountingReader -File @{ $script:SuitePath = $script:LoadText }
        $secondReader = Get-CountingReader -File @{ $script:SuitePath = $script:OtherLoadText }

        # Act
        $first = @(Get-EpicStateVariableHookLoadReport -RepoRoot $script:Root -RelativePath $script:SuitePath -ReadSource $firstReader)
        $second = @(Get-EpicStateVariableHookLoadReport -RepoRoot $script:Root -RelativePath $script:SuitePath -ReadSource $secondReader)

        # Assert
        $first[0] | Should -BeLike '* loads a.ps1'
        $second[0] | Should -BeLike '* loads b.ps1'
    }

    It 'SIX-SUITE-REQUIREMENT shares the requirements of suites that name the same hooks only' {
        # Arrange: two suites name the hook a.ps1, and a third one names b.ps1, which holds another seam.
        $file = @{
            "$($script:HookFolder)/a.ps1" = $script:SeamText
            "$($script:HookFolder)/b.ps1" = $script:SeamText.Replace('Fixture', 'Other')
            'one.Tests.ps1'               = Get-SuiteTextFor -Hook 'a.ps1'
            'two.Tests.ps1'               = "$(Get-SuiteTextFor -Hook 'a.ps1') # two"
            'three.Tests.ps1'             = Get-SuiteTextFor -Hook 'b.ps1'
        }
        $reader = Get-CountingReader -File $file

        # Act
        $one, $two, $three = foreach ($name in 'one', 'two', 'three') { Get-EpicStateSuiteState -RepoRoot $script:Root -RelativePath "$name.Tests.ps1" -ReadSource $reader }

        # Assert
        $one.Requirement[0].Seam | Should -BeExactly 'Get-FixtureCheckpoint'
        [object]::ReferenceEquals($one.Requirement, $two.Requirement) | Should -BeTrue
        $three.Requirement[0].Seam | Should -BeExactly 'Get-OtherCheckpoint'
    }
}

Describe 'Parsed literals, closure, and census (issue #1307)' {
    It 'SIX-LITERAL-LIST leaves out barewords and keeps order and repeats' {
        # Act
        $parsed = Get-EpicStateParsedSource -Text "Get-A bare 'b' `"c `$d`" 'a' 'b'"

        # Assert
        ($parsed.Literal -join ',') | Should -BeExactly 'b,c $d,a,b'
    }

    It 'SIX-LITERAL-FILTER gives the closure <Expected> for a hook that holds <Case>' -ForEach @(
        @{ Case = 'an upper-case extension'; Hook = "Import-Module 'M.PSM1'"; Expected = 'a.ps1,M.PSM1' }
        @{ Case = 'a wildcard'; Hook = "Get-Item '*.psm1'"; Expected = 'a.ps1' }
        @{ Case = 'another extension'; Hook = "Get-Item 'm.psd1'"; Expected = 'a.ps1' }
        @{ Case = 'a bareword'; Hook = 'Import-Module m.psm1'; Expected = 'a.ps1' }
    ) {
        # Arrange: every path that a filter must drop exists for the reader.
        $file = @{}
        foreach ($name in 'm.psm1', '*.psm1', 'm.psd1') { $file["$($script:HookFolder)/$name"] = 'Get-Date' }
        $file["$($script:HookFolder)/a.ps1"] = $Hook

        # Act
        $path = Get-ClosurePath -SuiteText (Get-SuiteTextFor -Hook 'a.ps1') -Reader (Get-CountingReader -File $file)

        # Assert
        $path.Replace("$($script:HookFolder)/", '') | Should -BeExactly $Expected
    }

    It 'SIX-SUCCESSOR-ORDER prefers <Expected> when <Missing> path(s) before it are missing' -ForEach @(
        @{ Missing = 0; Expected = '.claude/@@/sub/m.psm1' }
        @{ Missing = 1; Expected = '.claude/@@/m.psm1' }
        @{ Missing = 2; Expected = '.claude/lib/one/m.psm1' }
        @{ Missing = 3; Expected = '.claude/lib/two/m.psm1' }
    ) {
        # Arrange
        $candidate = @("$($script:HookFolder)/sub/m.psm1", "$($script:HookFolder)/m.psm1", '.claude/lib/one/m.psm1', '.claude/lib/two/m.psm1')
        $file = @{ "$($script:HookFolder)/a.ps1" = "Import-Module 'sub/m.psm1'" }
        foreach ($name in $candidate | Select-Object -Skip $Missing) { $file[$name] = 'Get-Date' }

        # Act
        $path = Get-ClosurePath -SuiteText (Get-SuiteTextFor -Hook 'a.ps1') -Reader (Get-CountingReader -File $file) -Library '.claude/lib/one', '.claude/lib/two'

        # Assert
        $path | Should -BeExactly "$($script:HookFolder)/a.ps1,$(ConvertTo-FixtureText -Text $Expected)"
    }

    It 'SIX-SUCCESSOR-KEY resolves one literal separately for two folders and two library lists' {
        # Arrange: the module beside each file is found first; the leaf n.psm1 exists only in a library.
        $file = @{
            "$($script:HookFolder)/a.ps1"  = "Import-Module '../lib/one/b.psm1'; Import-Module 'm.psm1'; Import-Module 'n.psm1'"
            "$($script:HookFolder)/m.psm1" = 'Get-Date'
            '.claude/lib/one/b.psm1'       = "Import-Module 'm.psm1'"
            '.claude/lib/one/m.psm1'       = 'Get-Date'
            '.claude/lib/one/n.psm1'       = 'Get-Date'
            '.claude/lib/two/n.psm1'       = 'Get-Date'
        }
        $reader = Get-CountingReader -File $file
        $suite = Get-SuiteTextFor -Hook 'a.ps1'
        $common = "$($script:HookFolder)/a.ps1,.claude/lib/one/b.psm1,$($script:HookFolder)/m.psm1"

        # Act
        $one = Get-ClosurePath -SuiteText $suite -Reader $reader -Library '.claude/lib/one'
        $two = Get-ClosurePath -SuiteText $suite -Reader $reader -Library '.claude/lib/two'

        # Assert
        $one | Should -BeExactly "$common,.claude/lib/one/n.psm1,.claude/lib/one/m.psm1"
        $two | Should -BeExactly "$common,.claude/lib/two/n.psm1,.claude/lib/one/m.psm1"
    }

    It 'SIX-SUCCESSOR-ONCE resolves a literal that two files of one folder share once' {
        # Arrange
        Mock Resolve-EpicStateRelativePath { '.claude/lib/one/m.psm1' }
        $file = @{ '.claude/lib/one/m.psm1' = 'Get-Date' }
        $file["$($script:HookFolder)/a.ps1"] = "Import-Module '../lib/one/m.psm1' -Force"
        $file["$($script:HookFolder)/b.ps1"] = "Import-Module '../lib/one/m.psm1'"

        # Act
        $path = Get-ClosurePath -SuiteText (Get-SuiteTextFor -Hook 'a.ps1', 'b.ps1') -Reader (Get-CountingReader -File $file)

        # Assert
        $path | Should -BeExactly "$($script:HookFolder)/a.ps1,$($script:HookFolder)/b.ps1,.claude/lib/one/m.psm1"
        Should -Invoke Resolve-EpicStateRelativePath -Times 1 -Exactly
    }

    It 'SIX-CLOSURE-ORDER walks breadth first over several seeds, a shared node, a cycle, and a missing seed' {
        # Arrange: a and b both load c; c loads d; d loads a again. The seed x does not exist.
        $file = @{}
        $file["$($script:HookFolder)/a.ps1"] = "'e.ps1'; 'c.ps1'"
        $file["$($script:HookFolder)/b.ps1"] = "'c.ps1'; 'f.ps1'"
        $file["$($script:HookFolder)/c.ps1"] = "'d.ps1'"
        $file["$($script:HookFolder)/d.ps1"] = "'a.ps1'"
        foreach ($name in 'e.ps1', 'f.ps1') { $file["$($script:HookFolder)/$name"] = 'Get-Date' }

        # Act
        $path = Get-ClosurePath -SuiteText (Get-SuiteTextFor -Hook 'x.ps1', 'a.ps1', 'b.ps1') -Reader (Get-CountingReader -File $file)

        # Assert
        $path.Replace("$($script:HookFolder)/", '') | Should -BeExactly 'a.ps1,b.ps1,e.ps1,c.ps1,f.ps1,d.ps1'
    }

    It 'SIX-CLOSURE-CASE gives <Expected> for two seeds that differ in letter case when <Case>' -ForEach @(
        @{ Case = 'the reader ignores case'; Comparer = [System.StringComparer]::OrdinalIgnoreCase; Expected = 'A.ps1' }
        @{ Case = 'only the second file exists'; Comparer = [System.StringComparer]::Ordinal; Expected = 'a.ps1' }
    ) {
        # Arrange
        $file = [System.Collections.SortedList]::new($Comparer)
        $file["$($script:HookFolder)/a.ps1"] = 'Get-Date'

        # Act
        $path = Get-ClosurePath -SuiteText (Get-SuiteTextFor -Hook 'A.ps1', 'a.ps1') -Reader (Get-CountingReader -File $file)

        # Assert
        $path | Should -BeExactly "$($script:HookFolder)/$Expected"
    }

    It 'SIX-CLOSURE-SHARED-NODE shares a node record between suites of one reader only' {
        # Arrange
        $file = @{ "$($script:HookFolder)/a.ps1" = 'Get-Date' }
        $reader = Get-CountingReader -File $file
        $suite = Get-SuiteTextFor -Hook 'a.ps1'

        # Act
        $first = @(Get-EpicStateLoadedSourceClosure -SuiteText $suite -ReadSource $reader)
        $second = @(Get-EpicStateLoadedSourceClosure -SuiteText "$suite # other" -ReadSource $reader)
        $other = @(Get-EpicStateLoadedSourceClosure -SuiteText $suite -ReadSource (Get-CountingReader -File $file))

        # Assert
        $other[0].Path | Should -BeExactly $first[0].Path
        [object]::ReferenceEquals($first[0], $second[0]) | Should -BeTrue
        [object]::ReferenceEquals($first[0], $other[0]) | Should -BeFalse
    }

    It 'SIX-CENSUS-CHANGED-TEXT computes the census of a path again for another text' {
        # Arrange
        $path = "$($script:HookFolder)/a.ps1"

        # Act: the original text, a changed text, and the original text again.
        $name = foreach ($text in $script:SeamText, $script:SeamText.Replace('Fixture', 'Changed'), $script:SeamText) { (Get-EpicStateFileSeamCensus -Path $path -Text $text).Name }

        # Assert
        ($name -join ',') | Should -BeExactly 'Get-FixtureCheckpoint,Get-ChangedCheckpoint,Get-FixtureCheckpoint'
    }

    It 'SIX-CENSUS-FILTER gives <Expected> for a file with <Case>' -ForEach @(
        @{ Case = 'a read primitive only'; Text = "function Get-XCheckpoint { Get-Content 'x' }"; Expected = 'Get-XCheckpoint' }
        @{ Case = 'a read primitive in another letter case'; Text = "function Get-XCheckpoint { [IO.File]::readalltext('x') }"; Expected = 'Get-XCheckpoint' }
        @{ Case = 'a named seam only'; Text = 'function Get-EpicScopeCheckpointText { 1 }'; Expected = 'Get-EpicScopeCheckpointText' }
        @{ Case = 'a named seam in another letter case'; Text = 'function get-epicscopecheckpointtext { 1 }'; Expected = 'get-epicscopecheckpointtext' }
        @{ Case = 'a named seam written with a backtick'; Text = 'function Get-Epic`ScopeCheckpointText { 1 }'; Expected = 'Get-EpicScopeCheckpointText' }
        @{ Case = 'neither of them'; Text = 'function Get-XCheckpoint { 1 }'; Expected = '' }
        @{ Case = 'a read primitive and no state marker'; Text = "function Get-X { Get-Content 'x' }"; Expected = '' }
        @{ Case = 'a read primitive and a state path in the body'; Text = "function Get-X { Get-Content 'artifacts/x' }"; Expected = 'Get-X' }
    ) {
        # Act
        $census = @(Get-EpicStateFileSeamCensus -Path "$($script:HookFolder)/filter.ps1" -Text $Text)

        # Assert
        (($census | ForEach-Object { $_.Name }) -join ',') | Should -BeExactly $Expected
    }
}
