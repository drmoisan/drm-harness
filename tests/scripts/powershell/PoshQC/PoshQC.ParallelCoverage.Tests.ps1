Set-StrictMode -Version Latest

# Unit tests for the preparation and the traced Pester call of scripts/powershell/PoshQC/PoshQC.ParallelCoverage.psm1
# (issue #1364). A dynamic module stands for Pester, so no test parses the population or replaces the tracer of the run
# that executes it. No test starts a process or writes a file.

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

    # Returns a module with the internal Pester functions of the preparation and the tracer, except the omitted one.
    $script:NewPester = {
        param([hashtable] $State, [object[]] $Point = @(), [string] $Omit = '')
        # The functions need the names of Pester and the scope of their own module, so they are created from text.
        $module = New-Module -ArgumentList $State, $Point -ScriptBlock ([scriptblock]::Create(@'
            param($State, $Point)
            function Get-CoverageInfoFromUserInput { param($InputObject) $State.Request = $InputObject; $State.Extension = $PesterPreference.Run.TestExtension.Value; 'info' }
            function Get-CoverageBreakpoints { param($CoverageInfo) $State.Info = $CoverageInfo; 'breakpoints' }
            function Get-TracerPoint { param($Breakpoints) $State.Breakpoints = $Breakpoints; , $Point }
            function Start-TraceScript { param($Breakpoints, $Points) $null = $Breakpoints; $State.Traced = $Points; $true, $State.Tracer }
            function Stop-TraceScript { param([bool] $Patched) $State.StoppedPatched = $Patched }
            Export-ModuleMember -Function @()
'@))
        if ($Omit) { & $module { param($Name) Remove-Item -LiteralPath "Function:\$Name" } $Omit }
        $module
    }

    $script:Manifest = '{"shardIndex":1,"shardCount":1,"all":["tests/a.Tests.ps1","tests/b.Tests.ps1"],"selected":["tests/a.Tests.ps1","tests/b.Tests.ps1"]}'

    $script:NewPoint = {
        param([string] $Path, [int] $Line, [int] $Column, [int] $BpLine, [int] $BpColumn)
        [pscustomobject]@{ Path = $Path; Line = $Line; Column = $Column; BpLine = $BpLine; BpColumn = $BpColumn }
    }

    # Runs the preparation with fakes. The fake Invoke-PoshQCTest hands over one configuration and two test files.
    $script:Prepare = {
        param([hashtable] $State, [hashtable] $Argument = @{}, [object[]] $Point, [string] $Omit = '', [bool] $Enabled = $true, [bool] $TestFile = $true, [string] $Manifest = $script:Manifest)
        if ($null -eq $Point) { $Point = @((& $script:NewPoint '/r/scripts/a.ps1' 3 5 3 9), (& $script:NewPoint '/r/scripts/a.ps1' 3 5 4 1)) }
        $pester = & $script:NewPester $State $Point $Omit
        $fake = @{ HasTestFile = $TestFile; Manifest = $Manifest; Configuration = New-PesterConfiguration -Hashtable @{ CodeCoverage = @{ Enabled = $Enabled; Path = @('/r/scripts/a.ps1') } } }
        $parameters = @{
            Root             = '/r'
            PointPath        = '/r/artifacts/pester/parallel/coverage-points.tsv'
            InvokePoshQCTest = {
                param([hashtable] $Parameter)
                $State.Parameter = $Parameter
                if (-not $fake.HasTestFile) { return }
                & $Parameter.WriteShardFileList 'ignored' $fake.Manifest
                & $Parameter.InvokePester $fake.Configuration
            }.GetNewClosure()
            GetPesterModule  = { $pester }.GetNewClosure()
            WriteLine        = { param([string] $Path, [string[]] $Line) $State.Written = @{ Path = $Path; Line = $Line } }.GetNewClosure()
            Logger           = { param([string] $Message) $null = $Message }
        }
        foreach ($name in $Argument.Keys) { $parameters[$name] = $Argument[$name] }
        InModuleScope PoshQC -Parameters @{ Splat = $parameters } { param($Splat) Initialize-PoshQCParallelCoverage @Splat }
    }
}

Describe 'Initialize-PoshQCParallelCoverage (issue #1364)' {
    It 'CP01-PREPARE-ARGUMENTS asks for one shard over all files, no Koverage copy, and the merged report path' {
        $state = @{}
        $null = & $script:Prepare $state

        $parameter = $state.Parameter
        $parameter.Root | Should -BeExactly '/r'
        $parameter.ShardIndex | Should -Be 1
        $parameter.ShardCount | Should -Be 1
        $parameter.DisableKoverageCopy | Should -BeTrue
        $parameter.CoverageOutputPath | Should -BeExactly 'artifacts/pester/powershell-coverage.xml'
        foreach ($name in 'ScanFolders', 'ExcludeTag', 'ExcludeTestFileSuffix') { $parameter.ContainsKey($name) | Should -BeFalse }
    }

    It 'CP02-POINTS-FILE writes one row per point and returns the test files and the measured commands' {
        $state = @{}
        $result = & $script:Prepare $state

        $state.Written.Path | Should -BeExactly '/r/artifacts/pester/parallel/coverage-points.tsv'
        ($state.Written.Line -join '|') | Should -BeExactly "/r/scripts/a.ps1`t3`t5`t3`t9|/r/scripts/a.ps1`t3`t5`t4`t1"
        ($result.TestFile -join ',') | Should -BeExactly 'tests/a.Tests.ps1,tests/b.Tests.ps1'
        (@($result.Command | ForEach-Object { "$($_.File):$($_.StartLine):$($_.StartColumn)" }) -join ',') | Should -BeExactly '/r/scripts/a.ps1:3:9,/r/scripts/a.ps1:4:1'
        ($state.Request.Path -join ',') | Should -BeExactly '/r/scripts/a.ps1'
        $state.Request.RecursePaths | Should -BeTrue
        $state.Extension | Should -BeExactly '.Tests.ps1' -Because 'the Pester functions read the settings of the run'
    }

    It 'CP03-MISSING-FUNCTION names <_> when Pester does not have it' -ForEach @(
        'Get-CoverageInfoFromUserInput', 'Get-CoverageBreakpoints', 'Get-TracerPoint', 'Start-TraceScript', 'Stop-TraceScript'
    ) {
        $state = @{}
        { & $script:Prepare $state -Omit $_ } | Should -Throw "*no internal function '$_'*"
        $state.ContainsKey('Written') | Should -BeFalse
    }

    It 'CP04-PATH-REJECTED rejects a path with a <Case>' -ForEach @(
        @{ Case = 'tab'; Path = "/r/a`tb.ps1" }
        @{ Case = 'line feed'; Path = "/r/a`nb.ps1" }
        @{ Case = 'carriage return'; Path = "/r/a`rb.ps1" }
    ) {
        $state = @{}
        { & $script:Prepare $state -Point @(& $script:NewPoint $Path 1 1 1 1) } | Should -Throw '*tab or a line break*'
        $state.ContainsKey('Written') | Should -BeFalse
    }

    It 'CP05-NO-TEST-FILE fails when the run has no test file' {
        { & $script:Prepare @{} -TestFile $false } | Should -Throw '*No Pester test file was found*'
    }

    It 'CP06-EMPTY-POPULATION fails when <Case>' -ForEach @(
        @{ Case = 'no production file is measured'; Argument = @{ Enabled = $false } }
        @{ Case = 'the files have no command'; Argument = @{ Point = @() } }
    ) {
        { & $script:Prepare @{} @Argument } | Should -Throw '*coverage population is empty*'
    }

    It 'CP07-DIRECTORY-CREATED creates the directory of the points file before the default seam writes it' {
        $state = @{ Parameter = $null }
        $pester = & $script:NewPester $state @(& $script:NewPoint '/r/a.ps1' 1 1 1 1)
        InModuleScope PoshQC -Parameters @{ Fake = @{ Pester = $pester } } {
            param($Fake)
            $fakePester = $Fake.Pester
            $script:FileCalls = @()
            try {
                Mock -CommandName New-Item -MockWith { $script:FileCalls += "$ItemType $($Path -replace '\\', '/')" }
                Mock -CommandName Set-Content -MockWith { $script:FileCalls += "write $($LiteralPath -replace '\\', '/')" }
                # The default seams call Invoke-PoshQCTest and take the loaded Pester module.
                Mock -CommandName Invoke-PoshQCTest -MockWith {
                    & $WriteShardFileList 'ignored' '{"all":["tests/a.Tests.ps1"],"selected":["tests/a.Tests.ps1"]}'
                    & $InvokePester (New-PesterConfiguration -Hashtable @{ CodeCoverage = @{ Enabled = $true; Path = @('/r/a.ps1') } })
                }
                Mock -CommandName Get-Module -MockWith { $fakePester } -ParameterFilter { $Name -eq 'Pester' }
                $null = Initialize-PoshQCParallelCoverage -Root '/r' -PointPath '/r/parallel/points.tsv' -Logger { }
                $script:FileCalls -join ','
            } finally {
                Remove-Variable -Name FileCalls -Scope Script
            }
        } | Should -BeExactly 'Directory /r/parallel,write /r/parallel/points.tsv'
    }

    It 'CP08-SELECTION-PASSED passes the test files, tags, and suffixes of the run' {
        $state = @{}
        $null = & $script:Prepare $state -Argument @{ TestPath = @('tests/a.Tests.ps1'); ExcludeTag = @('Golden', 'Integration'); ExcludeTestFileSuffix = @('.golden.tests.ps1') }
        ($state.Parameter.ScanFolders -join ',') | Should -BeExactly 'tests/a.Tests.ps1'
        ($state.Parameter.ExcludeTag -join ',') | Should -BeExactly 'Golden,Integration'
        ($state.Parameter.ExcludeTestFileSuffix -join ',') | Should -BeExactly '.golden.tests.ps1'
    }

    It 'CP09-OUTER-SHARD-PASSED passes the index and the count of an outer shard (issue #1370)' {
        $state = @{}
        $null = & $script:Prepare $state -Argument @{ ShardIndex = 2; ShardCount = 6 }
        $state.Parameter.ShardIndex | Should -Be 2
        $state.Parameter.ShardCount | Should -Be 6
    }

    It 'CP10-SELECTED-AND-MANIFEST returns the selected files of the shard and the unchanged manifest text (issue #1370)' {
        $manifest = "{ `"shardIndex`": 2, `"shardCount`": 2,`n  `"all`": [`"tests/a.Tests.ps1`", `"tests/b.Tests.ps1`"], `"selected`": [`"tests/b.Tests.ps1`"] }"
        $result = & $script:Prepare @{} -Argument @{ ShardIndex = 2; ShardCount = 2 } -Manifest $manifest
        ($result.TestFile -join ',') | Should -BeExactly 'tests/b.Tests.ps1'
        $result.Manifest | Should -BeExactly $manifest
        (($result.Manifest | ConvertFrom-Json).PSObject.Properties.Name -join ',') | Should -BeExactly 'shardIndex,shardCount,all,selected'
    }
}

Describe 'Invoke-PoshQCTracedPester (issue #1364)' {
    BeforeAll {
        # Two of the three points were executed.
        $script:Tracer = [pscustomobject]@{
            Hits = @{ '/r/a.ps1' = @{ '3:5' = @([pscustomobject]@{ BpLine = 3; BpColumn = 9; Hit = $true }, [pscustomobject]@{ BpLine = 4; BpColumn = 1; Hit = $false }); '7:1' = @([pscustomobject]@{ BpLine = 7; BpColumn = 1; Hit = $true }) } }
        }
        # Returns the seams of one traced call. Each seam adds its name to Order, a list that another runspace can share.
        $script:NewTrace = {
            param([scriptblock] $Run)
            $fake = @{ Run = $Run }
            $order = New-Object 'System.Collections.Generic.List[string]'
            $written = New-Object 'System.Collections.Generic.List[string]'
            $tracer = $script:Tracer
            @{
                Order   = $order
                Written = $written
                Seams   = @{
                    Config          = 'configuration'
                    PointPath       = 'points.tsv'
                    HitPath         = 'hits.tsv'
                    InvokePester    = { param($Config) $order.Add("pester $Config"); & $fake.Run }.GetNewClosure()
                    ReadPoint       = { param([string] $Path) $order.Add("read $Path"); , @('point') }.GetNewClosure()
                    GetPesterModule = { 'module' }
                    StartTracer     = { param($Module, $Point) $order.Add("start $Module $Point"); $true, $tracer }.GetNewClosure()
                    StopTracer      = { param($Module, [bool] $Patched) $order.Add("stop $Module $Patched") }.GetNewClosure()
                    WriteLine       = { param([string] $Path, [string[]] $Line) $order.Add("write $Path"); foreach ($row in $Line) { $written.Add($row) } }.GetNewClosure()
                }
            }
        }
        $script:ExpectedOrder = 'read points.tsv|start module point|pester configuration|stop module True|write hits.tsv'
        $script:ExpectedHits = "/r/a.ps1`t3`t9|/r/a.ps1`t7`t1"
    }

    It 'CT01-START-BEFORE-PESTER starts the tracer directly before Pester, then writes only the executed commands' {
        $trace = & $script:NewTrace { 'result' }
        $seams = $trace.Seams
        $result = InModuleScope PoshQC -Parameters @{ Splat = $seams } { param($Splat) Invoke-PoshQCTracedPester @Splat }

        $result | Should -BeExactly 'result'
        ($trace.Order -join '|') | Should -BeExactly $script:ExpectedOrder
        (@($trace.Written | Sort-Object) -join '|') | Should -BeExactly $script:ExpectedHits
    }

    It 'CT02-THROW-STOPS stops the tracer and writes the hits when Pester throws' {
        $trace = & $script:NewTrace { throw 'pester failure' }
        $seams = $trace.Seams
        { InModuleScope PoshQC -Parameters @{ Splat = $seams } { param($Splat) Invoke-PoshQCTracedPester @Splat } } | Should -Throw '*pester failure*'
        ($trace.Order -join '|') | Should -BeExactly $script:ExpectedOrder
        $trace.Written.Count | Should -Be 2
    }

    It 'CT03-EXIT-STOPS stops the tracer and writes the hits when Pester exits' {
        # exit ends its whole pipeline, so the function runs in a runspace of its own. Scriptblocks are bound to the
        # runspace that created them, so their text is passed.
        $definition = InModuleScope PoshQC { (Get-Command -Name Invoke-PoshQCTracedPester).Definition }
        $order = New-Object 'System.Collections.Generic.List[string]'
        $shell = [powershell]::Create()
        try {
            $null = $shell.AddScript(@"
param(`$Order, `$Tracer)
function Invoke-PoshQCTracedPester { $definition }
Invoke-PoshQCTracedPester -Config 'c' -PointPath 'p' -HitPath 'hits.tsv' -InvokePester { `$Order.Add('pester'); exit 3 } -ReadPoint { } -GetPesterModule { } -StartTracer { `$true, `$Tracer } -StopTracer { `$Order.Add('stop') } -WriteLine { param(`$Path, `$Line) `$Order.Add("write `$(`$Line.Count)") }
`$Order.Add('not reached')
"@).AddArgument($order).AddArgument($script:Tracer)
            $null = $shell.Invoke()
        } finally {
            $shell.Dispose()
        }
        ($order -join '|') | Should -BeExactly 'pester|stop|write 2'
    }

    It 'CT04-DEFAULT-SEAMS loads the points file, traces through the Pester module, and writes the hits file' {
        $state = @{ Tracer = $script:Tracer }
        $pester = & $script:NewPester $state
        $written = InModuleScope PoshQC -Parameters @{ Fake = @{ Pester = $pester } } {
            param($Fake)
            $fakePester = $Fake.Pester
            $script:HitRows = @()
            try {
                Mock -CommandName Get-Module -MockWith { $fakePester } -ParameterFilter { $Name -eq 'Pester' }
                Mock -CommandName Get-Content -MockWith { , @("/r/a.ps1`t3`t5`t3`t9", "/r/a.ps1`t7`t1`t7`t1") } -ParameterFilter { $LiteralPath -eq 'points.tsv' }
                Mock -CommandName Set-Content -MockWith { $script:HitRows = @("$LiteralPath") + $Value }
                $null = Invoke-PoshQCTracedPester -Config 'c' -PointPath 'points.tsv' -HitPath 'hits.tsv' -InvokePester { }
                , $script:HitRows
            } finally {
                Remove-Variable -Name HitRows -Scope Script
            }
        }
        $state.Traced.Count | Should -Be 2
        $state.Traced[0].Path | Should -BeExactly '/r/a.ps1'
        "$($state.Traced[0].Line) $($state.Traced[0].Column) $($state.Traced[0].BpLine) $($state.Traced[0].BpColumn)" | Should -BeExactly '3 5 3 9'
        $state.StoppedPatched | Should -BeTrue
        $written[0] | Should -BeExactly 'hits.tsv'
        $written.Count | Should -Be 3
    }
}
