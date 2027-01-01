#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }
<#
.SYNOPSIS
    Running-child attribution of .claude/hooks/subagentstop-running-child.ps1, rows RC-1 to RC-13 (issue #1333).

.DESCRIPTION
    Every row except RC-12 passes an in-memory metadata reader through -ReadChildMetadata. The reader
    records each path it receives, so a row can assert which files the function asks for. RC-12 reads
    the committed fixtures under tests/fixtures/subagentstop-running-child. Agent ids are synthetic.
    No row creates a file, starts a process, reads a clock, or touches the network.
#>

BeforeDiscovery {
    $script:LongId = 'a' * 129
    $script:AgentIdRows = @(
        @{ Case = 'missing'; Remove = $true; Value = $null }
        @{ Case = 'a number'; Remove = $false; Value = 7 }
        @{ Case = 'a one-element array'; Remove = $false; Value = @('parent-1') }
        @{ Case = 'empty'; Remove = $false; Value = '' }
        @{ Case = '129 characters'; Remove = $false; Value = $script:LongId }
        @{ Case = 'a path segment'; Remove = $false; Value = '../x' }
        @{ Case = 'ending in a newline'; Remove = $false; Value = "parent-1`n" }
    )
    $script:TaskArrayRows = @(
        @{ Case = 'missing'; Json = '' }
        @{ Case = 'null'; Json = 'null' }
        @{ Case = 'empty'; Json = '[]' }
        @{ Case = 'a string'; Json = '"child-1"' }
        @{ Case = 'a single object'; Json = '{"id":"child-1","type":"subagent","status":"running"}' }
    )
    $script:NoCandidateRows = @(
        @{ Case = 'only the agent itself'; Json = '[{"id":"parent-1","type":"subagent","status":"running"}]' }
        @{ Case = 'only a shell entry'; Json = '[{"id":"child-1","type":"shell","status":"running"}]' }
        @{ Case = 'only a monitor entry'; Json = '[{"id":"child-1","type":"monitor","status":"running"}]' }
        @{ Case = 'type in another case'; Json = '[{"id":"child-1","type":"Subagent","status":"running"}]' }
        @{ Case = 'status completed'; Json = '[{"id":"child-1","type":"subagent","status":"completed"}]' }
        @{ Case = 'status failed'; Json = '[{"id":"child-1","type":"subagent","status":"failed"}]' }
        @{ Case = 'status pending'; Json = '[{"id":"child-1","type":"subagent","status":"pending"}]' }
        @{ Case = 'status in another case'; Json = '[{"id":"child-1","type":"subagent","status":"Running"}]' }
        @{ Case = 'id missing'; Json = '[{"type":"subagent","status":"running"}]' }
        @{ Case = 'id a number'; Json = '[{"id":1,"type":"subagent","status":"running"}]' }
        @{ Case = 'id empty'; Json = '[{"id":"","type":"subagent","status":"running"}]' }
        @{ Case = 'id of 129 characters'; Json = ('[{"id":"' + $script:LongId + '","type":"subagent","status":"running"}]') }
        @{ Case = 'id ending in a newline'; Json = '[{"id":"child-1\n","type":"subagent","status":"running"}]' }
        @{ Case = 'id with a path separator'; Json = '[{"id":"../child-1","type":"subagent","status":"running"}]' }
        @{ Case = 'a string entry'; Json = '["child-1"]' }
        @{ Case = 'a null entry'; Json = '[null]' }
        @{ Case = 'a nested array entry'; Json = '[[{"id":"child-1","type":"subagent","status":"running"}]]' }
    )
    $script:MalformedBesideRows = @(
        @{ Case = 'a non-object entry'; Json = '"child-9"' }
        @{ Case = 'a missing id'; Json = '{"type":"subagent","status":"running"}' }
        @{ Case = 'a missing type'; Json = '{"id":"child-9","status":"running"}' }
        @{ Case = 'a missing status'; Json = '{"id":"child-9","type":"subagent"}' }
        @{ Case = 'an id that fails the pattern'; Json = '{"id":"../child-9","type":"subagent","status":"running"}' }
    )
    $script:TranscriptPathRows = @(
        @{ Case = 'missing'; Remove = $true; Value = $null }
        @{ Case = 'blank'; Remove = $false; Value = '   ' }
        @{ Case = 'a number'; Remove = $false; Value = 7 }
        @{ Case = 'a one-element array'; Remove = $false; Value = @('/synthetic/subagents/agent-parent-1.jsonl') }
        @{ Case = 'with another leaf'; Remove = $false; Value = '/synthetic/subagents/agent-parent-2.jsonl' }
        @{ Case = 'with a leaf that differs in case'; Remove = $false; Value = '/synthetic/subagents/agent-PARENT-1.jsonl' }
    )
    $script:MetadataRows = @(
        @{ Case = 'null'; Text = $null }
        @{ Case = 'unparseable'; Text = '{"parentAgentId":' }
        @{ Case = 'with an array root'; Text = '[{"parentAgentId":"parent-1"}]' }
        @{ Case = 'without parentAgentId'; Text = '{"agentType":"atomic-executor"}' }
        @{ Case = 'with a non-string parentAgentId'; Text = '{"parentAgentId":["parent-1"]}' }
        @{ Case = 'with another parentAgentId'; Text = '{"parentAgentId":"parent-2"}' }
        @{ Case = 'with a parentAgentId that differs in case'; Text = '{"parentAgentId":"PARENT-1"}' }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    . (Join-Path $PSScriptRoot '../../../.claude/hooks/subagentstop-target-worktree.ps1')
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Register-EpicStateBaselineMock -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' -Surface 'Claude'
}

Describe 'epic-state baseline isolation (issue #1333 running child)' {
    It 'baseline mock interception probe' { Invoke-EpicStateInterceptionProbe -Surface 'Claude' -Seam 'Get-WorktreeItemCheckpointText', 'Get-WorktreeItemLiveRoot' }
}

Describe 'Get-SubagentStopRunningChildId (issue #1333)' {
    BeforeAll {
        . (Join-Path $PSScriptRoot '../../../.claude/hooks/subagentstop-running-child.ps1')
        $script:ParentText = '{"parentAgentId":"parent-1"}'
        $script:OneChild = '[{"id":"child-1","type":"subagent","status":"running"}]'

        function Get-RunningChildEnvelope {
            # Builds a parsed envelope from JSON text, as the envelope reader does; Set and Remove edit top-level keys.
            param([AllowEmptyString()] [string] $TaskJson = $script:OneChild, [hashtable] $Set = @{}, [string[]] $Remove = @())
            $table = [ordered]@{ agent_id = 'parent-1'; agent_transcript_path = '/synthetic/subagents/agent-parent-1.jsonl' }
            foreach ($key in $Set.Keys) { $table[$key] = $Set[$key] }
            foreach ($key in $Remove) { $table.Remove($key) }
            $text = $table | ConvertTo-Json -Compress -Depth 5
            if ($TaskJson -ne '') { $text = $text.TrimEnd('}') + ',"background_tasks":' + $TaskJson + '}' }
            return (ConvertFrom-Json -InputObject $text -NoEnumerate -DateKind String)
        }

        function Invoke-RunningChildCase {
            # Runs the function with a recording reader; Metadata maps a child id to its text, or to a script block that throws.
            param([AllowNull()] [object] $Envelope, [hashtable] $Metadata = @{ 'child-1' = $script:ParentText })
            $map = $Metadata
            $read = [System.Collections.Generic.List[string]]::new()
            $reader = {
                param([string] $Path)
                $read.Add($Path)
                foreach ($key in $map.Keys) {
                    if (-not $Path.EndsWith("agent-$key.meta.json", [System.StringComparison]::Ordinal)) { continue }
                    if ($map[$key] -is [scriptblock]) { return (& $map[$key]) }
                    return $map[$key]
                }
                return $null
            }.GetNewClosure()
            $id = @(Get-SubagentStopRunningChildId -Envelope $Envelope -ReadChildMetadata $reader)
            return [pscustomobject]@{ Id = $id; Read = @($read) }
        }
    }

    Context 'attributed running children' {
        It 'RC-1 returns the attributed running child when other entries are completed or failed' {
            $tasks = '[{"id":"child-8","type":"subagent","status":"completed"},{"id":"child-1","type":"subagent","status":"running"},{"id":"child-9","type":"subagent","status":"failed"}]'
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope -TaskJson $tasks)
            $outcome.Id | Should -Be @('child-1')
            $outcome.Read.Count | Should -Be 1 -Because 'only a running candidate is looked up'
        }

        It 'RC-1 returns the attributed running child of a one-element array' {
            (Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope)).Id | Should -Be @('child-1')
        }

        It 'RC-1 returns both ids of two attributed running children' {
            $tasks = '[{"id":"child-1","type":"subagent","status":"running"},{"id":"child-2","type":"subagent","status":"running"}]'
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope -TaskJson $tasks) -Metadata @{ 'child-1' = $script:ParentText; 'child-2' = $script:ParentText }
            $outcome.Id | Should -Be @('child-1', 'child-2')
        }

        It 'RC-2 keeps an attributed candidate when the metadata of another is <Case>' -ForEach @(
            @{ Case = 'absent'; Text = $null }
            @{ Case = 'unparseable'; Text = '{' }
            @{ Case = 'unreadable'; Text = { throw 'simulated read failure (issue #1333)' } }
        ) {
            $tasks = '[{"id":"child-2","type":"subagent","status":"running"},{"id":"child-1","type":"subagent","status":"running"}]'
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope -TaskJson $tasks) -Metadata @{ 'child-2' = $Text; 'child-1' = $script:ParentText }
            $outcome.Id | Should -Be @('child-1')
            $outcome.Read.Count | Should -Be 2
        }

        It 'RC-3 returns one id and reads once for duplicate entries' {
            $tasks = '[{"id":"child-1","type":"subagent","status":"running"},{"id":"child-1","type":"subagent","status":"running"}]'
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope -TaskJson $tasks)
            $outcome.Id | Should -Be @('child-1')
            $outcome.Read.Count | Should -Be 1
        }

        It 'RC-7 keeps the valid entry and reads only its metadata beside <Case>' -ForEach $script:MalformedBesideRows {
            $tasks = '[' + $Json + ',{"id":"child-1","type":"subagent","status":"running"}]'
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope -TaskJson $tasks) -Metadata @{ 'child-1' = $script:ParentText; 'child-9' = $script:ParentText }
            $outcome.Id | Should -Be @('child-1')
            $outcome.Read.Count | Should -Be 1
            $outcome.Read[0].EndsWith('agent-child-1.meta.json', [System.StringComparison]::Ordinal) | Should -BeTrue -Because $outcome.Read[0]
        }
    }

    Context 'payload fields that yield no ids and no read' {
        It 'RC-4 returns no ids and reads nothing when agent_id is <Case>' -ForEach $script:AgentIdRows {
            $arguments = if ($Remove) { @{ Remove = @('agent_id') } } else { @{ Set = @{ agent_id = $Value } } }
            if (-not $Remove) { $arguments.Set['agent_transcript_path'] = "/synthetic/subagents/agent-$Value.jsonl" }
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope @arguments)
            $outcome.Id.Count | Should -Be 0
            $outcome.Read.Count | Should -Be 0
        }

        It 'RC-4 accepts an agent_id of 128 characters' {
            $long = 'a' * 128
            $envelope = Get-RunningChildEnvelope -Set @{ agent_id = $long; agent_transcript_path = "/synthetic/subagents/agent-$long.jsonl" }
            $outcome = Invoke-RunningChildCase -Envelope $envelope -Metadata @{ 'child-1' = ('{"parentAgentId":"' + $long + '"}') }
            $outcome.Id | Should -Be @('child-1')
        }

        It 'RC-5 returns no ids and reads nothing when background_tasks is <Case>' -ForEach $script:TaskArrayRows {
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope -TaskJson $Json)
            $outcome.Id.Count | Should -Be 0
            $outcome.Read.Count | Should -Be 0
        }

        It 'RC-6 returns no ids and reads nothing for <Case>' -ForEach $script:NoCandidateRows {
            $reader = @{ 'child-1' = $script:ParentText; 'parent-1' = $script:ParentText }
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope -TaskJson $Json) -Metadata $reader
            $outcome.Id.Count | Should -Be 0
            $outcome.Read.Count | Should -Be 0
        }

        It 'RC-8 returns no ids and reads nothing when agent_transcript_path is <Case>' -ForEach $script:TranscriptPathRows {
            $arguments = if ($Remove) { @{ Remove = @('agent_transcript_path') } } else { @{ Set = @{ agent_transcript_path = $Value } } }
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope @arguments)
            $outcome.Id.Count | Should -Be 0
            $outcome.Read.Count | Should -Be 0
        }

        It 'RC-13 returns no ids for a null envelope' {
            $outcome = Invoke-RunningChildCase -Envelope $null
            $outcome.Id.Count | Should -Be 0
            $outcome.Read.Count | Should -Be 0
        }
    }

    Context 'metadata lookup' {
        It 'RC-8 expands a transcript path that starts with a tilde' {
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope -Set @{ agent_transcript_path = '~/synthetic/subagents/agent-parent-1.jsonl' })
            $outcome.Id | Should -Be @('child-1')
            $outcome.Read.Count | Should -Be 1
            ($outcome.Read[0] -replace '\\', '/') | Should -BeExactly (($HOME -replace '\\', '/') + '/synthetic/subagents/agent-child-1.meta.json')
        }

        It 'RC-9 returns no ids when the metadata is <Case>' -ForEach $script:MetadataRows {
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope) -Metadata @{ 'child-1' = $Text }
            $outcome.Id.Count | Should -Be 0
            $outcome.Read.Count | Should -Be 1 -Because 'the candidate was looked up'
        }

        It 'RC-10 returns no ids and throws nothing when the reader throws for the only candidate' {
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope) -Metadata @{ 'child-1' = { throw 'simulated read failure (issue #1333)' } }
            $outcome.Id.Count | Should -Be 0
            $outcome.Read.Count | Should -Be 1
        }

        It 'RC-11 reads only the metadata file beside the transcript' {
            $outcome = Invoke-RunningChildCase -Envelope (Get-RunningChildEnvelope)
            @($outcome.Read | ForEach-Object { $_ -replace '\\', '/' }) | Should -Be @('/synthetic/subagents/agent-child-1.meta.json')
        }
    }

    Context 'default metadata reader' {
        BeforeAll { $script:FixtureFolder = Join-Path $script:RepoRoot 'tests/fixtures/subagentstop-running-child' }

        It 'RC-12 returns the committed fixture text' {
            $text = Get-SubagentStopChildMetadataText -Path (Join-Path $script:FixtureFolder 'agent-child-1.meta.json')
            (ConvertFrom-Json -InputObject $text).parentAgentId | Should -BeExactly 'parent-1'
        }

        It 'RC-12 returns null for an absent file' {
            $null -eq (Get-SubagentStopChildMetadataText -Path (Join-Path $script:FixtureFolder 'agent-child-3.meta.json')) | Should -BeTrue
        }

        It 'RC-12 attributes child-1 and not child-2 when no reader is supplied' {
            $tasks = '[{"id":"child-1","type":"subagent","status":"running"},{"id":"child-2","type":"subagent","status":"running"}]'
            $envelope = Get-RunningChildEnvelope -TaskJson $tasks -Set @{ agent_transcript_path = (Join-Path $script:FixtureFolder 'agent-parent-1.jsonl') }
            @(Get-SubagentStopRunningChildId -Envelope $envelope) | Should -Be @('child-1')
        }
    }
}
