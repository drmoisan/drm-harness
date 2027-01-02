Set-StrictMode -Version Latest

# Unit tests for the scoped entry of scripts/powershell/PoshQC/PoshQC.Parallel.psm1 (issue #1158, C1): the TestPath
# parameter of Invoke-PoshQCParallelTest, the TestListPath parameter of Get-PoshQCParallelShardArgument with the list
# file of a run (issue #1370), and the default ResolveTestFile seam.
# Process start, wait, file access, the coverage preparation, the clock, and the logger are injected seams; the
# default seam's Test-Path and Get-ChildItem calls are mocked in module scope, so no process is started and no file
# is read or written.

BeforeAll {
    # Module-collision guard: keep exactly one PoshQC instance, loaded from the repo-root module.
    $modulePath = Join-Path $PSScriptRoot '../../../../scripts/powershell/PoshQC/PoshQC.psm1'
    $resolvedModulePath = (Resolve-Path -Path $modulePath).Path
    foreach ($module in Get-Module -Name PoshQC) {
        $loadedPath = if ($module.Path) { (Resolve-Path -Path $module.Path).Path } else { $null }
        if ($loadedPath -ne $resolvedModulePath) {
            Remove-Module -ModuleInfo $module -Force
        }
    }

    Import-Module -Name $resolvedModulePath -Force

    $script:Root = Join-Path ([System.IO.Path]::GetPathRoot($PSScriptRoot)) 'parallel-scoped-root'
    $script:ShardArguments = @{
        ModuleManifestPath = (Join-Path $script:Root 'PoshQC.psd1')
        Root               = $script:Root
        ShardIndex         = 1
        ShardCount         = 2
        ShardDirectory     = (Join-Path $script:Root 'artifacts/pester/parallel/shard-1')
    }

    # Returns the AST binding of the Invoke-PoshQCTest command in a shard argument list, and the parse errors.
    $script:BindShardCommand = {
        param([string[]] $ArgumentList)
        $tokens = $null
        $errors = $null
        $ast = [System.Management.Automation.Language.Parser]::ParseInput($ArgumentList[-1], [ref]$tokens, [ref]$errors)
        $invocation = @($ast.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -eq 'Invoke-PoshQCTest' }, $true))[0]
        [pscustomobject]@{
            Errors = @($errors)
            Bound  = [System.Management.Automation.Language.StaticParameterBinder]::BindCommand($invocation, $false)
        }
    }

    # Returns the path of the list file that a shard argument list reads for ScanFolders. The expression must be one
    # call of [IO.File]::ReadAllLines with one constant text.
    $script:GetListPath = {
        param([string[]] $ArgumentList)
        $binding = & $script:BindShardCommand $ArgumentList
        $call = @($binding.Bound.BoundParameters['ScanFolders'].Value.FindAll({ param($node) $node -is [System.Management.Automation.Language.InvokeMemberExpressionAst] }, $true))
        $call.Count | Should -Be 1
        $call[0].Static | Should -BeTrue
        "$($call[0].Expression.TypeName.FullName)::$($call[0].Member.Value)" | Should -BeExactly 'IO.File::ReadAllLines'
        $call[0].Arguments.Count | Should -Be 1
        $call[0].Arguments[0] | Should -BeOfType ([System.Management.Automation.Language.StringConstantExpressionAst])
        $call[0].Arguments[0].Value
    }

    # Returns the files that a started shard of a run reads from the list file, in order.
    $script:GetScanFolder = {
        param($State, [string[]] $ArgumentList)
        $path = & $script:GetListPath $ArgumentList
        $State.Written.Keys | Should -Contain $path
        @($State.Written[$path] -split "`n")
    }

    # Returns a recording state and the Invoke-PoshQCParallelTest seam splat bound to it. Every shard succeeds and
    # writes no output, so the merge returns 1; the tests read the recorded shard starts and seam calls.
    $script:NewRun = {
        param([object[]] $ResolvedFile = @())
        $state = @{
            Started  = New-Object 'System.Collections.Generic.List[object]'
            Resolved = New-Object 'System.Collections.Generic.List[object]'
            Log      = New-Object 'System.Collections.Generic.List[string]'
            Files    = $ResolvedFile
            Written  = [ordered]@{}
            Events   = New-Object 'System.Collections.Generic.List[string]'
        }
        $runState = $state
        $seams = @{
            Root                = $script:Root
            RemoveFile          = { param([string] $Path) $null = $Path }
            InitializeCoverage  = { param([hashtable] $Parameter) $null = $Parameter; [pscustomobject]@{ TestFile = [string[]] @(1..8); Command = @([pscustomobject]@{ File = 'a.ps1'; StartLine = 1; StartColumn = 1 }) } }
            ResetShardDirectory = { param([string] $Path) $runState.Events.Add("reset $(Split-Path -Leaf $Path)") }.GetNewClosure()
            StartShardProcess   = {
                param([string[]] $ArgumentList, [string] $LogPath)
                $runState.Events.Add('start')
                $runState.Started.Add([pscustomobject]@{ Arguments = $ArgumentList; LogPath = $LogPath })
                [pscustomobject]@{ Index = $runState.Started.Count }
            }.GetNewClosure()
            WaitShardProcess    = { param($Process) $null = $Process; 0 }
            TestShardExited     = { param($Process) $null = $Process; $true }
            StopShardProcess    = { param($Process) $null = $Process }
            GetLogLength        = { param([string] $Path) $null = $Path; 0 }
            GetAvailableMemory  = { $null }
            GetElapsedSeconds   = { 0 }
            Sleep               = { }
            ReadText            = { param([string] $Path) $null = $Path; $null }
            WriteText           = { param([string] $Path, [string] $Text) $runState.Events.Add("write $(Split-Path -Leaf $Path)"); $runState.Written[$Path] = $Text }.GetNewClosure()
            Clock               = { [datetime]::new(2026, 11, 14, 12, 0, 0, [System.DateTimeKind]::Utc) }
            Logger              = { param([string] $Message) $runState.Log.Add($Message) }.GetNewClosure()
            ResolveTestFile     = {
                param([string] $RootPath, [string[]] $Paths, [string[]] $Suffixes)
                $runState.Resolved.Add([pscustomobject]@{ Root = $RootPath; Paths = $Paths; Suffixes = $Suffixes })
                $runState.Files
            }.GetNewClosure()
        }
        [pscustomobject]@{ State = $state; Seams = $seams }
    }
}

Describe 'Get-PoshQCParallelShardArgument scoped entry (issue #1158)' {
    It 'PS01-SHARD-TEXT-BINDS-SCANFOLDERS reads the list file for ScanFolders and quotes an apostrophe in its path' {
        # Arrange
        $path = "/r/it's dir/test-files.txt"

        # Act
        $arguments = InModuleScope PoshQC -Parameters @{ Splat = $script:ShardArguments; Path = $path } {
            param($Splat, $Path)
            Get-PoshQCParallelShardArgument @Splat -TestListPath $Path
        }
        $binding = & $script:BindShardCommand $arguments

        # Assert
        $binding.Errors.Count | Should -Be 0
        $arguments[-1].EndsWith(" -ScanFolders ([IO.File]::ReadAllLines('/r/it''s dir/test-files.txt'))", [StringComparison]::Ordinal) | Should -BeTrue
        (& $script:GetListPath $arguments) | Should -BeExactly $path
    }

    It 'PS02-SHARD-TEXT-UNCHANGED-WITHOUT-TESTPATH leaves the command text unchanged when TestListPath is empty' {
        # Act
        $default = InModuleScope PoshQC -Parameters @{ Splat = $script:ShardArguments } { param($Splat) Get-PoshQCParallelShardArgument @Splat }
        $empty = InModuleScope PoshQC -Parameters @{ Splat = $script:ShardArguments } { param($Splat) Get-PoshQCParallelShardArgument @Splat -TestListPath '' }

        # Assert
        ($empty -join "`n") | Should -BeExactly ($default -join "`n")
        $default[-1] | Should -Not -Match 'ScanFolders'
    }
}

Describe 'Invoke-PoshQCParallelTest scoped entry (issue #1158)' {
    It 'PS03-WORKERS-CAPPED-BY-FILES starts one shard per resolved file when WorkerCount is larger' {
        # Arrange
        $run = & $script:NewRun @('tests/x/a.Tests.ps1', 'tests/x/b.Tests.ps1')
        $seams = $run.Seams

        # Act
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 8 -TestPath @('tests/x')

        # Assert
        $result.WorkerCount | Should -Be 2
        $run.State.Started.Count | Should -Be 2
        foreach ($start in $run.State.Started) {
            (& $script:GetScanFolder $run.State $start.Arguments) -join '|' | Should -BeExactly 'tests/x/a.Tests.ps1|tests/x/b.Tests.ps1' -Because 'every shard receives the resolved files, not the raw TestPath'
        }
    }

    It 'PS04-WORKERS-ONE-KEPT starts one shard when WorkerCount is 1' {
        # Arrange
        $run = & $script:NewRun @('tests/x/a.Tests.ps1', 'tests/x/b.Tests.ps1')
        $seams = $run.Seams

        # Act
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 1 -TestPath @('tests/x')

        # Assert
        $result.WorkerCount | Should -Be 1
        $run.State.Started.Count | Should -Be 1
        (& $script:GetScanFolder $run.State $run.State.Started[0].Arguments) -join '|' | Should -BeExactly 'tests/x/a.Tests.ps1|tests/x/b.Tests.ps1'
    }

    It 'PS05-SEAM-RECEIVES-ROOT-PATHS-SUFFIXES calls the seam once with the root, the paths, and the lane suffixes' {
        # Arrange
        $run = & $script:NewRun @('tests/x/a.Tests.ps1')
        $seams = $run.Seams

        # Act
        $null = Invoke-PoshQCParallelTest @seams -WorkerCount 2 -TestPath @('tests/x', 'tests/y.Tests.ps1') -ExcludeTestFileSuffix @('.integration.tests.ps1')

        # Assert
        $run.State.Resolved.Count | Should -Be 1
        $run.State.Resolved[0].Root | Should -BeExactly $script:Root
        ($run.State.Resolved[0].Paths -join '|') | Should -BeExactly 'tests/x|tests/y.Tests.ps1'
        ($run.State.Resolved[0].Suffixes -join '|') | Should -BeExactly '.integration.tests.ps1'
    }

    It 'PS06-NO-FILES-EXITS-ONE returns exit code 1, starts no shard, and names each given path' {
        # Arrange
        $run = & $script:NewRun @()
        $seams = $run.Seams

        # Act
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 4 -TestPath @('tests/none', 'tests/also-none.Tests.ps1')

        # Assert
        $result.ExitCode | Should -Be 1
        $run.State.Started.Count | Should -Be 0
        $message = $run.State.Log -join "`n"
        $message | Should -Match ([regex]::Escape('tests/none'))
        $message | Should -Match ([regex]::Escape('tests/also-none.Tests.ps1'))
    }

    It 'PS07-NO-TESTPATH-NEVER-CALLS-SEAM leaves the run unscoped when TestPath is omitted' {
        # Arrange
        $run = & $script:NewRun @('tests/x/a.Tests.ps1')
        $seams = $run.Seams

        # Act
        $result = Invoke-PoshQCParallelTest @seams -WorkerCount 3

        # Assert
        $run.State.Resolved.Count | Should -Be 0
        $result.WorkerCount | Should -Be 3
        $run.State.Started.Count | Should -Be 3
        $run.State.Started[0].Arguments[-1] | Should -Not -Match 'ScanFolders'
        $run.State.Written.Count | Should -Be 0
    }

    It 'PS14-LIST-FILE-BEFORE-START writes exactly the selected files once, before the first shard starts (issue #1370)' {
        # Arrange
        $run = & $script:NewRun @('tests/x/a.Tests.ps1', "tests/x/it's.Tests.ps1", 'tests/x/c d.Tests.ps1')
        $seams = $run.Seams

        # Act
        $null = Invoke-PoshQCParallelTest @seams -WorkerCount 2 -TestPath @('tests/x')

        # Assert
        ($run.State.Events -join ',') | Should -BeExactly 'reset shard-1,write test-files.txt,start,reset shard-2,start' -Because 'the folder of batch 1 makes the folder of the list exist'
        ($run.State.Written.Keys -join ',') | Should -BeExactly (Join-Path $script:Root 'artifacts/pester/parallel/test-files.txt')
        $run.State.Written[0] | Should -BeExactly "tests/x/a.Tests.ps1`ntests/x/it's.Tests.ps1`ntests/x/c d.Tests.ps1"
    }

    It 'PS15-COMMAND-LENGTH-CONSTANT starts a shard with a command of equal length for 3 and for 400 files (issue #1370)' {
        # Arrange and act
        $commands = @(foreach ($count in 3, 400) {
                $run = & $script:NewRun @(1..$count | ForEach-Object { "tests/x/listed-$_.Tests.ps1" })
                $seams = $run.Seams
                $null = Invoke-PoshQCParallelTest @seams -WorkerCount 1 -FilesPerBatch 500 -TestPath @('tests/x')
                $run.State.Started.Count | Should -Be 1
                @(& $script:GetScanFolder $run.State $run.State.Started[0].Arguments).Count | Should -Be $count
                $run.State.Started[0].Arguments[-1]
            })

        # Assert
        $commands[1].Length | Should -Be $commands[0].Length
        foreach ($command in $commands) { $command | Should -Not -Match 'listed-|tests/x' }
    }

    It 'PS13-FILES-PER-BATCH-PASSED starts <Expected> shards for 120 files and 2 workers with <Case> (issue #1370)' -ForEach @(
        @{ Case = 'the default batch size'; Batch = @{}; Expected = 4 }
        @{ Case = '500 files per batch'; Batch = @{ FilesPerBatch = 500 }; Expected = 2 }
    ) {
        # Arrange
        $run = & $script:NewRun @(1..120 | ForEach-Object { "tests/x/f$_.Tests.ps1" })
        $seams = $run.Seams

        # Act
        $result = Invoke-PoshQCParallelTest @seams @Batch -WorkerCount 2 -TestPath @('tests/x')

        # Assert
        $result.WorkerCount | Should -Be 2
        $run.State.Started.Count | Should -Be $Expected
        $run.State.Started[0].Arguments[-1] | Should -Match "-ShardCount $Expected "
    }

    It 'PS08-DEFAULT-SEAM-DEDUPLICATES binds the unique file list when a folder and a file inside it are given' {
        # Arrange: the mocks are registered inside the module scope, so they hold when the suite runs in a PoshQC shard.
        $run = & $script:NewRun @()
        $seams = $run.Seams
        $seams.Remove('ResolveTestFile')

        # Act
        $result = InModuleScope PoshQC -Parameters @{ Seams = $seams } {
            param($Seams)
            Mock Test-Path { $PathType -eq 'Container' } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?dir' }
            Mock Test-Path { $PathType -eq 'Leaf' } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?dir?a.Tests.ps1' }
            Mock Get-ChildItem { @([pscustomobject]@{ FullName = (Join-Path $LiteralPath[0] 'a.Tests.ps1') }, [pscustomobject]@{ FullName = (Join-Path $LiteralPath[0] 'b.Tests.ps1') }) } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?dir' }
            Invoke-PoshQCParallelTest @Seams -WorkerCount 8 -TestPath @('tests/dir', 'tests/dir/a.Tests.ps1')
        }

        # Assert
        $result.WorkerCount | Should -Be 2
        $run.State.Started.Count | Should -Be 2
        foreach ($start in $run.State.Started) {
            (& $script:GetScanFolder $run.State $start.Arguments) -join '|' | Should -BeExactly 'tests/dir/a.Tests.ps1|tests/dir/b.Tests.ps1'
        }
    }
}

Describe 'Resolve-PoshQCParallelTestFile default seam (issue #1158)' {
    It 'PS09-FILE-RETURNS-ITSELF returns a test file as itself in root-relative form' {
        # Act
        $files = InModuleScope PoshQC -Parameters @{ Root = $script:Root } {
            param($Root)
            Mock Test-Path { $PathType -eq 'Leaf' } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?one.Tests.ps1' }
            Resolve-PoshQCParallelTestFile -Root $Root -TestPath @('tests/one.Tests.ps1')
        }

        # Assert
        @($files) -join '|' | Should -BeExactly 'tests/one.Tests.ps1'
    }

    It 'PS10-FOLDER-EXPANDS expands a folder to its test files, sorted, and keeps a file inside it once' {
        # Act
        $files = InModuleScope PoshQC -Parameters @{ Root = $script:Root } {
            param($Root)
            Mock Test-Path { $PathType -eq 'Container' } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?dir' }
            Mock Test-Path { $PathType -eq 'Leaf' } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?dir?a.Tests.ps1' }
            Mock Get-ChildItem { @([pscustomobject]@{ FullName = (Join-Path $LiteralPath[0] 'b.Tests.ps1') }, [pscustomobject]@{ FullName = (Join-Path $LiteralPath[0] 'a.Tests.ps1') }) } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?dir' }
            Resolve-PoshQCParallelTestFile -Root $Root -TestPath @('tests/dir/a.Tests.ps1', 'tests/dir')
        }

        # Assert
        @($files) -join '|' | Should -BeExactly 'tests/dir/a.Tests.ps1|tests/dir/b.Tests.ps1'
    }

    It 'PS11-ABSENT-AND-NON-TEST-DROPPED drops an absent path and a file that is not a test file' {
        # Act
        $outcome = InModuleScope PoshQC -Parameters @{ Root = $script:Root } {
            param($Root)
            Mock Test-Path { $false }
            Mock Test-Path { $PathType -eq 'Leaf' } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?helper.ps1' }
            $files = @(Resolve-PoshQCParallelTestFile -Root $Root -TestPath @('tests/missing', 'tests/helper.ps1'))
            Should -Invoke Test-Path -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?helper.ps1' -and $PathType -eq 'Leaf' } -Times 1 -Exactly
            [pscustomobject]@{ Count = $files.Count }
        }

        # Assert
        $outcome.Count | Should -Be 0
    }

    It 'PS12-LANE-SUFFIX-DROPPED drops a file whose name ends with a supplied lane suffix, ignoring case' {
        # Act
        $files = InModuleScope PoshQC -Parameters @{ Root = $script:Root } {
            param($Root)
            Mock Test-Path { $PathType -eq 'Container' } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?dir' }
            Mock Get-ChildItem { @([pscustomobject]@{ FullName = (Join-Path $LiteralPath[0] 'a.Tests.ps1') }, [pscustomobject]@{ FullName = (Join-Path $LiteralPath[0] 'c.integration.tests.ps1') }) } -ParameterFilter { $LiteralPath -like '*parallel-scoped-root?tests?dir' }
            Resolve-PoshQCParallelTestFile -Root $Root -TestPath @('tests/dir') -ExcludeTestFileSuffix @('.INTEGRATION.tests.ps1')
        }

        # Assert
        @($files) -join '|' | Should -BeExactly 'tests/dir/a.Tests.ps1'
    }
}
