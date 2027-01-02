#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the DD-16 path matching rule of the UX write-boundary policy, over both copies (issue #1327).

.DESCRIPTION
    One case per cell of the DD-16 boundary-case table. Every path and pattern is a synthetic
    fixture. The function under test is pure, so no file is created or read apart from the policy
    file, which is parsed for the comparison-operator check.
#>

Describe 'Test-UxWriteBoundaryPathMatch in <Copy>' -ForEach @(
    @{ Copy = '.claude/hooks' }
    @{ Copy = '.codex/hooks' }
) {
    BeforeAll {
        $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
        $script:PolicyPath = Join-Path $script:RepoRoot "$Copy/ux-write-boundary-policy.ps1"
        . $script:PolicyPath
    }

    It 'matches <Path> against <Pattern>' -ForEach @(
        @{ Label = 'double-star-tail-zero'; Pattern = 'src/**'; Path = 'src' }
        @{ Label = 'double-star-tail-one'; Pattern = 'src/**'; Path = 'src/a.ts' }
        @{ Label = 'double-star-tail-three'; Pattern = 'src/**'; Path = 'src/a/b/c.ts' }
        @{ Label = 'star-segment-file'; Pattern = 'src/*'; Path = 'src/a.ts' }
        @{ Label = 'star-segment-dot-file'; Pattern = 'src/*'; Path = 'src/.env' }
        @{ Label = 'literal-equal'; Pattern = 'src'; Path = 'src' }
        @{ Label = 'double-star-lead-zero'; Pattern = '**/fixture.ts'; Path = 'fixture.ts' }
        @{ Label = 'double-star-lead-one'; Pattern = '**/fixture.ts'; Path = 'a/fixture.ts' }
        @{ Label = 'double-star-lead-two'; Pattern = '**/fixture.ts'; Path = 'a/b/fixture.ts' }
        @{ Label = 'double-star-middle-zero'; Pattern = 'a/**/b'; Path = 'a/b' }
        @{ Label = 'double-star-middle-one'; Pattern = 'a/**/b'; Path = 'a/x/b' }
        @{ Label = 'double-star-middle-two'; Pattern = 'a/**/b'; Path = 'a/x/y/b' }
        @{ Label = 'double-star-alone-one'; Pattern = '**'; Path = 'fixture' }
        @{ Label = 'double-star-alone-three'; Pattern = '**'; Path = 'fixture/a/b.ts' }
        @{ Label = 'star-suffix'; Pattern = 'src/*.ts'; Path = 'src/a.ts' }
        @{ Label = 'star-suffix-empty-stem'; Pattern = 'src/*.ts'; Path = 'src/.ts' }
        @{ Label = 'two-stars-empty'; Pattern = 'src/a*b*.ts'; Path = 'src/ab.ts' }
        @{ Label = 'two-stars-filled'; Pattern = 'src/a*b*.ts'; Path = 'src/axbx.ts' }
        @{ Label = 'leading-dot-segment'; Pattern = '.storybook/**'; Path = '.storybook/main.js' }
        @{ Label = 'trailing-slash-folder'; Pattern = 'previews/'; Path = 'previews' }
        @{ Label = 'trailing-slash-file'; Pattern = 'previews/'; Path = 'previews/a.html' }
        @{ Label = 'bracket-literal'; Pattern = 'src/[ab].ts'; Path = 'src/[ab].ts' }
    ) {
        Test-UxWriteBoundaryPathMatch -Path $Path -Pattern $Pattern | Should -BeTrue -Because "row $Label"
    }

    It 'does not match <Path> against <Pattern>' -ForEach @(
        @{ Label = 'longer-first-segment'; Pattern = 'src/**'; Path = 'srcx/a.ts' }
        @{ Label = 'unanchored-start'; Pattern = 'src/**'; Path = 'lib/src/a.ts' }
        @{ Label = 'other-case'; Pattern = 'src/**'; Path = 'SRC/a.ts' }
        @{ Label = 'star-needs-a-segment'; Pattern = 'src/*'; Path = 'src' }
        @{ Label = 'star-stays-in-segment'; Pattern = 'src/*'; Path = 'src/a/b.ts' }
        @{ Label = 'literal-is-anchored'; Pattern = 'src'; Path = 'src/a.ts' }
        @{ Label = 'longer-file-name'; Pattern = '**/fixture.ts'; Path = 'a/fixture.tsx' }
        @{ Label = 'double-star-is-a-whole-segment'; Pattern = 'a/**/b'; Path = 'a/xb' }
        @{ Label = 'anchored-end'; Pattern = 'a/**/b'; Path = 'a/b/c' }
        @{ Label = 'empty-path'; Pattern = '**'; Path = '' }
        @{ Label = 'longer-suffix'; Pattern = 'src/*.ts'; Path = 'src/a.tsx' }
        @{ Label = 'suffix-star-stays-in-segment'; Pattern = 'src/*.ts'; Path = 'src/a/b.ts' }
        @{ Label = 'two-stars-stay-in-segment'; Pattern = 'src/a*b*.ts'; Path = 'src/a/b.ts' }
        @{ Label = 'dot-is-literal'; Pattern = '.storybook/**'; Path = 'storybook/main.js' }
        @{ Label = 'trailing-slash-sibling'; Pattern = 'previews/'; Path = 'previews-old/a.html' }
        @{ Label = 'bracket-is-no-class'; Pattern = 'src/[ab].ts'; Path = 'src/a.ts' }
        @{ Label = 'uncollapsed-dot-dot'; Pattern = 'src/**'; Path = 'src/../lib/a.ts' }
        @{ Label = 'uncollapsed-dot'; Pattern = 'src/**'; Path = 'src/./a.ts' }
        @{ Label = 'uncollapsed-empty-segment'; Pattern = 'src/**'; Path = 'src//a.ts' }
    ) {
        Test-UxWriteBoundaryPathMatch -Path $Path -Pattern $Pattern | Should -BeFalse -Because "row $Label"
    }

    It 'treats adjacent stars inside a segment as one star' {
        Test-UxWriteBoundaryPathMatch -Path 'src/ab.ts' -Pattern 'src/a**b.ts' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'src/axb.ts' -Pattern 'src/a**b.ts' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'src/a/b.ts' -Pattern 'src/a**b.ts' | Should -BeFalse
        Test-UxWriteBoundaryPathMatch -Path 'src/fixture.ts' -Pattern 'src/***' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'src/a/fixture.ts' -Pattern 'src/***' | Should -BeFalse -Because 'three stars are not the whole-segment double star'
    }

    It 'treats the question mark and braces as literals' {
        Test-UxWriteBoundaryPathMatch -Path 'src/a?.ts' -Pattern 'src/a?.ts' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'src/ab.ts' -Pattern 'src/a?.ts' | Should -BeFalse
        Test-UxWriteBoundaryPathMatch -Path 'src/{a,b}.ts' -Pattern 'src/{a,b}.ts' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'src/a.ts' -Pattern 'src/{a,b}.ts' | Should -BeFalse
        Test-UxWriteBoundaryPathMatch -Path 'src/a.ts' -Pattern 'src/a.t[s]' | Should -BeFalse
    }

    It 'matches a backslash path and a backslash pattern as their forward-slash forms' {
        Test-UxWriteBoundaryPathMatch -Path 'src\fixture\a.ts' -Pattern 'src/**' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'src/fixture/a.ts' -Pattern 'src\**' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'src\fixture\a.ts' -Pattern 'src\fixture\*.ts' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'lib\fixture\a.ts' -Pattern 'src\**' | Should -BeFalse
    }

    It 'matches a star in the middle of a segment only in order' {
        Test-UxWriteBoundaryPathMatch -Path 'src/fixture-a-b-c.ts' -Pattern 'src/fixture*a*c.ts' | Should -BeTrue
        Test-UxWriteBoundaryPathMatch -Path 'src/fixture-c-a.ts' -Pattern 'src/fixture*a*c.ts' | Should -BeFalse
        Test-UxWriteBoundaryPathMatch -Path 'src/ab' -Pattern 'src/ab*b' | Should -BeFalse -Because 'the suffix may not overlap the prefix'
    }

    It 'reports <Pattern> as malformed' -ForEach @(
        @{ Pattern = ''; Case = 'an empty pattern' }
        @{ Pattern = '/src/**'; Case = 'a leading slash' }
        @{ Pattern = 'C:/src/**'; Case = 'a drive prefix' }
        @{ Pattern = 'src//a.ts'; Case = 'an empty segment' }
        @{ Pattern = 'src/./a.ts'; Case = 'a dot segment' }
        @{ Pattern = 'src/../a.ts'; Case = 'a dot-dot segment' }
    ) {
        Test-UxWriteBoundaryPatternMalformed -Pattern $Pattern | Should -BeTrue -Because "$Case is malformed"
        Test-UxWriteBoundaryPathMatch -Path 'src/a.ts' -Pattern $Pattern | Should -BeFalse -Because 'a malformed pattern matches nothing'
    }

    It 'reports a well-formed pattern as not malformed' {
        foreach ($pattern in 'src/**', 'previews/', '**', 'src/*.ts', '.storybook/**', 'src\fixture\**') {
            Test-UxWriteBoundaryPatternMalformed -Pattern $pattern | Should -BeFalse -Because "'$pattern' is well formed"
        }
    }

    It 'compares by ordinal case on every platform' {
        $ast = [System.Management.Automation.Language.Parser]::ParseFile($script:PolicyPath, [ref] $null, [ref] $null)
        $kind = [System.Management.Automation.Language.TokenKind]
        # The case-insensitive comparison operators: -eq, -ne, -match, -notmatch, -like, -notlike, and the related forms.
        $insensitive = @(
            $kind::Ieq, $kind::Ine, $kind::Imatch, $kind::Inotmatch, $kind::Ilike, $kind::Inotlike, $kind::Ireplace
            $kind::Icontains, $kind::Inotcontains, $kind::Iin, $kind::Inotin, $kind::Isplit
        )
        foreach ($name in 'Test-UxWriteBoundaryPathMatch', 'Test-UxWriteBoundarySegmentMatch', 'Get-UxWriteBoundaryPatternSegment') {
            $function = @($ast.FindAll({
                        param($node)
                        $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -ceq $name
                    }, $true))
            $function.Count | Should -Be 1 -Because "$name is defined once"
            $operator = @($function[0].Body.FindAll({
                        param($node)
                        $node -is [System.Management.Automation.Language.BinaryExpressionAst] -and $insensitive -contains $node.Operator
                    }, $true))

            $operator.Count | Should -Be 0 -Because "$name compares with case-sensitive operators only: $(@($operator | ForEach-Object { $_.Extent.Text }) -join '; ')"
        }
        Test-UxWriteBoundaryPathMatch -Path 'SRC/a.ts' -Pattern 'src/**' | Should -BeFalse
        Test-UxWriteBoundaryPathMatch -Path 'src/A.TS' -Pattern 'src/*.ts' | Should -BeFalse
    }
}
