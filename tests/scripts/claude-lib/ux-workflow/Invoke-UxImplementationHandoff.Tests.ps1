#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the command line of the UX implementation handoff writer (issue #1330).

.DESCRIPTION
    The command runs in process over in-memory fixtures of the workflow sample; no row starts a
    process or writes a file. Every approval and receipt is a fixture. The clock is fixed at 2026-12-31.
#>

BeforeDiscovery {
    $script:LibraryPath = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/ux-workflow").Path
    $script:AdapterRow = @(
        @{ Case = 'Read-UxStateDocument'; Adapter = 'Get-UxHandoffGateState' }
        @{ Case = 'Get-UxGateState'; Adapter = 'Get-UxHandoffGateState' }
        @{ Case = 'Test-UxApprovalManifestCurrent'; Adapter = 'Invoke-UxHandoffManifestRecompute' }
        @{ Case = 'Read-UxApprovalManifest'; Adapter = 'Invoke-UxHandoffManifestRecompute' }
        @{ Case = 'Test-UxApprovalRecord'; Adapter = 'Test-UxHandoffApprovalRecord' }
        @{ Case = 'Get-UxInvalidatedGates'; Adapter = 'Get-UxHandoffInvalidation' }
        @{ Case = 'Get-UxApprovalReceiptLookup'; Adapter = 'Get-UxHandoffReceiptLookup' }
        @{ Case = 'Resolve-DevelopmentDocsRoot'; Adapter = 'Get-UxHandoffDocsRoot' }
    )
}

BeforeAll {
    $script:LibraryRoot = (Resolve-Path "$PSScriptRoot/../../../../.claude/lib/ux-workflow").Path
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:Script = Join-Path $script:LibraryRoot 'Invoke-UxImplementationHandoff.ps1'
    $script:WriterFile = @('UxImplementationHandoff.psm1', 'UxHandoffDocument.psm1', 'Invoke-UxImplementationHandoff.ps1' | ForEach-Object { Join-Path $script:LibraryRoot $_ })
    Import-Module (Join-Path $script:LibraryRoot 'UxWorkflow.psm1') -Force -ErrorAction Stop
    . $script:Script
    . (Join-Path $PSScriptRoot 'UxWorkflow.Fixtures.ps1')
    . (Join-Path $PSScriptRoot 'UxImplementationHandoff.Fixtures.ps1')

    function Invoke-HandoffCommand {
        # Runs the command in process; -Io reuses the files of an earlier call.
        param([hashtable] $Io, [string] $Slug = 'sample', [string] $Slice = '1', [object[]] $Unknown = @(), [switch] $NoFixtureApproval)
        $seam = $Io.Seam.Clone()
        $seam.RepositoryRoot = '/fixture/repo'
        $output, $failure = [System.IO.StringWriter]::new(), [System.IO.StringWriter]::new()
        # The platform newline of a writer must not reach the output.
        $output.NewLine = $failure.NewLine = "`r`n"
        $code = Invoke-UxHandoffCommand -WorkflowSlug $Slug -SliceNumber $Slice -Unknown $Unknown -StandardOutput $output -StandardError $failure -Seam $seam -AllowFixture:(-not $NoFixtureApproval)
        return [pscustomobject]@{ Code = $code; Stdout = $output.ToString(); Stderr = $failure.ToString(); Log = $Io.Log }
    }
    function Get-WriterAst {
        param([string] $Path)
        $null = $token = $parseError = $null
        return [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref] $token, [ref] $parseError)
    }
}

AfterAll {
    Remove-Module -Name UxImplementationHandoff, UxWorkflow -Force -ErrorAction SilentlyContinue
}

Describe 'Invoke-UxImplementationHandoff.ps1' {
    Context 'refusal' {
        It 'refusal <Case> exits 1 with one stderr line and no write (fixture)' -ForEach @(
            'STATE_MISSING', 'G4_NOT_APPROVED', 'APPROVAL_RECORD_INVALID', 'UPSTREAM_GATE_NOT_CURRENT', 'MANIFEST_HASH_MISMATCH', 'BLOCKING_FINDING_OPEN',
            'HANDOFF_INPUT_INCOMPLETE', 'TARGET_EXISTS_DIFFERENT' | ForEach-Object { @{ Case = $_ } }
        ) {
            $fixture = Get-UxHandoffFixture
            Set-UxHandoffFixtureDefect -Fixture $fixture -Code $Case

            $result = Invoke-HandoffCommand -Io (Get-UxHandoffFixtureSeam -Fixture $fixture)

            $result.Code | Should -Be 1
            $result.Stderr.StartsWith("UX_HANDOFF_REFUSED: ${Case}: ", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Stderr
            @($result.Stderr.TrimEnd("`n") -split "`n").Count | Should -Be 1
            $result.Stdout | Should -BeExactly ''
            $result.Log.WriteText.Count | Should -Be 0
        }

        It 'refusal of <Case> beside a filled member exits 1 with the named line and no write (fixture)' -ForEach @(
            @{ Case = 'a list that holds an empty list'; Value = @{ screen = 'Editor'; transitions = @(, @()) } }
            @{ Case = 'a list that holds an empty object'; Value = @{ screen = 'Editor'; transitions = @('open', @{}) } }
            @{ Case = 'an empty object in a nested list'; Value = @{ screen = 'Editor'; detail = @{ steps = @('open', @(, @{})) } } }
        ) {
            $fixture = Get-UxHandoffFixture
            $fixture.HandoffInput.screen_state_transition_mapping = $Value

            $result = Invoke-HandoffCommand -Io (Get-UxHandoffFixtureSeam -Fixture $fixture)

            $result.Code | Should -Be 1
            $result.Stderr.StartsWith('UX_HANDOFF_REFUSED: HANDOFF_INPUT_INCOMPLETE: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Stderr
            $result.Stderr.Contains('screen_state_transition_mapping') | Should -BeTrue -Because $result.Stderr
            $result.Stdout | Should -BeExactly ''
            $result.Log.WriteText.Count | Should -Be 0
        }

        It 'default path refuses a fixture record with no write' {
            $result = Invoke-HandoffCommand -Io (Get-UxHandoffFixtureSeam -Fixture (Get-UxHandoffFixture)) -NoFixtureApproval

            $result.Code | Should -Be 1
            $result.Stderr.StartsWith('UX_HANDOFF_REFUSED: APPROVAL_RECORD_INVALID: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $result.Stderr
            $result.Log.WriteText.Count | Should -Be 0
        }

        It 'AllowFixture without injected seams is an error' {
            { Invoke-UxHandoffCommand -WorkflowSlug 'sample' -SliceNumber '1' -StandardOutput ([System.IO.StringWriter]::new()) -StandardError ([System.IO.StringWriter]::new()) -AllowFixture } | Should -Throw '*only together with injected seams*'
        }
    }

    Context 'success' {
        It 'success exits 0 and prints Created (fixture)' {
            $result = Invoke-HandoffCommand -Io (Get-UxHandoffFixtureSeam -Fixture (Get-UxHandoffFixture))

            $result.Code | Should -Be 0
            $result.Stdout | Should -BeExactly "Created: .dev/potential/2026-12-31-ux-sample-slice-1.md`n"
            $result.Stderr | Should -BeExactly ''
        }

        It 'success read and write sets are exact (fixture)' {
            $result = Invoke-HandoffCommand -Io (Get-UxHandoffFixtureSeam -Fixture (Get-UxHandoffFixture))

            @($result.Log.ReadText | Sort-Object -Unique) | Should -BeExactly @('.dev/ux/sample/handoff/handoff-input.json')
            $result.Log.WriteText.Count | Should -Be 2
            @($result.Log.WriteText | Sort-Object) | Should -BeExactly @(@('.dev/potential/2026-12-31-ux-sample-slice-1.md', '.dev/ux/sample/handoff/handoff-citations.json') | Sort-Object)
        }

        It 'rerun exits 0 with Unchanged and no write (fixture)' {
            $io = Get-UxHandoffFixtureSeam -Fixture (Get-UxHandoffFixture)
            $null = Invoke-HandoffCommand -Io $io
            $io.Log.WriteText.Clear()

            $result = Invoke-HandoffCommand -Io $io

            $result.Code | Should -Be 0
            $result.Stdout | Should -BeExactly "Unchanged: .dev/potential/2026-12-31-ux-sample-slice-1.md`n"
            $result.Log.WriteText.Count | Should -Be 0
        }
    }

    Context 'arguments' {
        It 'exits 2 for <Case> with no write' -ForEach @(
            @{ Case = 'a missing -WorkflowSlug'; Argument = @{ Slug = '' }; Detail = '-WorkflowSlug is missing' }
            @{ Case = 'a missing -SliceNumber'; Argument = @{ Slice = '' }; Detail = '-SliceNumber is missing' }
            @{ Case = 'the slice number 0'; Argument = @{ Slice = '0' }; Detail = '-SliceNumber is not a positive integer' }
            @{ Case = 'the slice number abc'; Argument = @{ Slice = 'abc' }; Detail = '-SliceNumber is not a positive integer' }
            @{ Case = 'the unknown argument -AllowFixture'; Argument = @{ Unknown = @('-AllowFixture') }; Detail = "unknown argument '-AllowFixture'" }
        ) {
            $result = Invoke-HandoffCommand -Io (Get-UxHandoffFixtureSeam -Fixture (Get-UxHandoffFixture)) @Argument

            $result.Code | Should -Be 2
            $result.Stderr.Contains($Detail) | Should -BeTrue -Because $result.Stderr
            $result.Stdout | Should -BeExactly ''
            $result.Log.WriteText.Count | Should -Be 0
        }

        It 'the script ends with exit code 2 for an unknown argument' {
            $priorError = [System.Console]::Error
            $writer = [System.IO.StringWriter]::new()
            try {
                [System.Console]::SetError($writer)
                $stdout = @(& $script:Script -WorkflowSlug 'sample' -SliceNumber '1' -AllowFixture)
                $exitCode = $LASTEXITCODE
            } finally {
                [System.Console]::SetError($priorError)
                $global:LASTEXITCODE = 0
            }

            $exitCode | Should -Be 2
            $stdout | Should -BeNullOrEmpty
            $writer.ToString().Contains("unknown argument '-AllowFixture'") | Should -BeTrue
        }
    }

    Context 'output form' {
        It '<Case> output ends with one LF and holds no CR (fixture)' -ForEach @(@{ Case = 'success'; Code = '' }, @{ Case = 'refusal'; Code = 'G4_NOT_APPROVED' }) {
            $fixture = Get-UxHandoffFixture
            if ($Code) { Set-UxHandoffFixtureDefect -Fixture $fixture -Code $Code }

            $result = Invoke-HandoffCommand -Io (Get-UxHandoffFixtureSeam -Fixture $fixture)

            $text = $result.Stdout + $result.Stderr
            $text | Should -MatchExactly '\A[^\r\n]+\n\z'
        }
    }

    Context 'default seams' {
        BeforeAll { $script:Default = Get-UxHandoffCommandSeam -RepositoryRoot $script:RepoRoot.Replace('\', '/') }

        It 'reads files and folders of the repository root' {
            $relative = '.claude/lib/ux-workflow/profiles/web-react.json'
            $expected = [System.IO.File]::ReadAllBytes((Join-Path $script:RepoRoot $relative))

            [System.Convert]::ToHexString([byte[]] (& $script:Default.ReadBytes $relative)) | Should -BeExactly ([System.Convert]::ToHexString($expected))
            & $script:Default.ReadText $relative | Should -BeExactly ([System.Text.Encoding]::UTF8.GetString($expected))
            & $script:Default.TestPath $relative | Should -BeTrue
            & $script:Default.DocsRootTestDirectory '.claude' | Should -BeTrue
            & $script:Default.DocsRootTestDirectory $relative | Should -BeFalse
        }

        It 'returns null for an absent file and takes a rooted path as it is' {
            & $script:Default.ReadBytes 'fixture/absent.json' | Should -BeNullOrEmpty
            & $script:Default.ReadText 'fixture/absent.json' | Should -BeNullOrEmpty
            & $script:Default.TestPath 'fixture/absent.json' | Should -BeFalse
            & $script:Default.TestPath $script:Script | Should -BeTrue
        }

        It 'returns a UTC time' {
            (& $script:Default.Clock).Kind | Should -Be ([System.DateTimeKind]::Utc)
        }

        It 'creates the folder and writes the text without a platform newline' {
            Mock New-Item { }
            Mock Set-Content { }

            & $script:Default.WriteText 'fixture/a/b.md' "x`n"

            $root = $script:RepoRoot.Replace('\', '/')
            Should -Invoke New-Item -Times 1 -Exactly -ParameterFilter { $ItemType -eq 'Directory' -and "$Path".Replace('\', '/') -ceq "$root/fixture/a" -and $Force }
            Should -Invoke Set-Content -Times 1 -Exactly -ParameterFilter { "$LiteralPath".Replace('\', '/') -ceq "$root/fixture/a/b.md" -and "$Value" -ceq "x`n" -and $NoNewline -and "$Encoding" -like '*UTF8*' }
        }

        It 'refuses without a write when the run state of the workflow is absent' {
            $output, $failure = [System.IO.StringWriter]::new(), [System.IO.StringWriter]::new()

            $code = Invoke-UxHandoffCommand -WorkflowSlug 'fixture-absent-workflow' -SliceNumber '1' -StandardOutput $output -StandardError $failure

            $code | Should -Be 1
            $failure.ToString().StartsWith('UX_HANDOFF_REFUSED: STATE_MISSING: ', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $failure.ToString()
            $output.ToString() | Should -BeExactly ''
        }
    }

    Context 'content of the writer files' {
        It 'writer files contain no gh, git, or mcp__ invocation' {
            $command = foreach ($path in $script:WriterFile) {
                (Get-WriterAst -Path $path).FindAll({ $args[0] -is [System.Management.Automation.Language.CommandAst] }, $true) | ForEach-Object { $_.GetCommandName() } | Where-Object { $_ }
            }

            @($command).Count | Should -BeGreaterThan 20
            # The process cmdlet name is joined, because the acceptance rules forbid its text in this folder.
            $forbidden = '^(?:gh|git|pwsh|{0}|Invoke-Expression)(?:\.exe)?$' -f ('Start', 'Process' -join '-')
            @($command | Where-Object { $_ -match $forbidden -or $_ -like 'mcp__*' }) | Should -BeNullOrEmpty
        }

        It 'writer files read no environment variable' {
            foreach ($path in $script:WriterFile) {
                (Get-Content -LiteralPath $path -Raw) | Should -Not -Match '\$\{?env:|GetEnvironmentVariable' -Because $path
            }
        }

        It 'writer file and parameter names avoid denied tokens' {
            # The tokens are read from the hook, so a token that is added there is covered.
            $hook = Get-Content -LiteralPath (Join-Path $script:RepoRoot '.claude/hooks/enforce-promotion-mcp-only.ps1') -Raw
            $token = @('new-potential-entry', 'new_potential_bug_entry', 'potential_to_issue', 'new_active_feature_folder')
            foreach ($item in $token) { $hook.Contains($item) | Should -BeTrue -Because "the hook denies $item" }
            $name = foreach ($path in $script:WriterFile) {
                Split-Path $path -Leaf
                (Get-WriterAst -Path $path).FindAll({ $args[0] -is [System.Management.Automation.Language.ParameterAst] }, $true) | ForEach-Object { $_.Name.VariablePath.UserPath }
            }

            foreach ($item in $token) { @($name | Where-Object { $_ -like "*$item*" -or $_ -like "*$($item -replace '[-_]', '')*" }) | Should -BeNullOrEmpty }
        }

        It 'upstream function <Case> occurs only inside its adapter' -ForEach $script:AdapterRow {
            $pattern = "(?<![\w-])$([regex]::Escape($Case))(?![\w-])"
            $inside = 0
            foreach ($path in $script:WriterFile) {
                $ast = Get-WriterAst -Path $path
                $adapterText = @($ast.FindAll({ $args[0] -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $args[0].Name -ceq $Adapter }, $true) | ForEach-Object { $_.Extent.Text })
                $insideHere = @($adapterText | ForEach-Object { [regex]::Matches($_, $pattern).Count } | Measure-Object -Sum).Sum
                [regex]::Matches($ast.Extent.Text, $pattern).Count | Should -Be ([int] $insideHere) -Because "$Case is called only through $Adapter in $path"
                $inside += [int] $insideHere
            }
            $inside | Should -BeGreaterThan 0
        }
    }
}
