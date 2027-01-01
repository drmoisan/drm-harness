#Requires -Version 7.0

<#
.SYNOPSIS
    Invalid-ledger-line tests for validate-orchestrator-output-owner-pass-down.ps1 (issue #1291).

.DESCRIPTION
    A ledger line that fails B2-B8 or is not a JSON object is written as one non-blocking warning,
    is never selected, and does not block the stop; coverage gaps and conflicts still block. The
    sibling is dot-sourced after the modules it calls and its seams are mocked: the file read returns
    in-memory text keyed by /synthetic-worktrees/ paths and the clock returns a fixed value. No test
    touches git, the wall clock, or the real error stream; the help and default-value tests parse the
    committed hook file.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/HookTargetWorktree.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeItemResolution.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/worktree-resolution/WorktreeRunResolution.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectives.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:RepoRoot '.claude/lib/orchestrator-state/OrchestratorStateOwnerDirectiveSelection.psm1') -Force -ErrorAction Stop
    # STUB-1291: lets the writer be mocked before the hook defines it; removed with the fix.
    function Write-OrchestratorOutputOwnerPassDownWarning { param([string] $Message, [System.IO.TextWriter] $Writer) $null = $Message, $Writer }
    $script:HookPath = Join-Path $script:RepoRoot '.claude/hooks/validate-orchestrator-output-owner-pass-down.ps1'
    . $script:HookPath
    # The file seam lives in validate-orchestrator-output.ps1, which this suite does not load; the stub gives the mock parameter parity.
    function Get-CheckpointFileContent { param([string] $Path) $null = $Path }

    $script:Branch = 'bug/ledger-warning-1291'
    $script:Item = '/synthetic-worktrees/item-1291'
    $script:ItemCheckpoint = "$script:Item/artifacts/orchestration/orchestrator-state.json"
    $script:ItemLedger = "$script:Item/artifacts/orchestration/owner-directives.jsonl"
    $script:ParentRoot = '/synthetic-worktrees/parent'
    $script:ParentLedger = "$script:ParentRoot/artifacts/orchestration/owner-directives.jsonl"

    # One ledger line. Override replaces named fields and Remove drops them, so a row can violate exactly one rule.
    function Get-LedgerWarningEntry {
        param([string] $Id = 'OD-1', [string] $Text = 'Run the items in parallel where the merge cost is lower.', [hashtable] $Override = @{}, [string[]] $Remove = @())
        $digest = [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData([System.Text.UTF8Encoding]::new($false).GetBytes($Text))).ToLowerInvariant()
        $entry = [ordered]@{
            id = $Id; text = $Text; text_sha256 = $digest; class = 'scheduling'; recorded_at = '2026-12-01T00:00:00Z'; expires_at = '2026-12-31T00:00:00Z'
            scope = [ordered]@{ issue = 1291; branch = $script:Branch; step = 'any' }; issued_by_session = 'coordinator-session-1291'
        }
        foreach ($name in $Override.Keys) { $entry[$name] = $Override[$name] }
        foreach ($name in $Remove) { $entry.Remove($name) }
        return ($entry | ConvertTo-Json -Compress -Depth 4)
    }

    function Get-LedgerWarningItem {
        param([string[]] $Directive = @(), [ValidateSet('', 'epic', 'parallel')] [string] $Link = '')
        $text = '{"issue-num":"1291","next_step":"S5","route_id":"large"'
        if ($Link -eq 'epic') { $text += ',"epic_context":{"integration_branch":"epic/ledger-integration"}' }
        if ($Link -eq 'parallel') { $text += ',"parallel_slug":"ledger"' }
        if ($Directive.Count -gt 0) { $text += ',"owner_directives":[' + ($Directive -join ',') + ']' }
        return $text + '}'
    }

    function Get-LedgerWarningParent {
        param([ValidateSet('epic', 'parallel')] [string] $Kind, [string[]] $Directive = @())
        $child = '{"issue_num":1291,"branch_name":"' + $script:Branch + '","merge_status":"pr_open"}'
        $text = if ($Kind -eq 'epic') { '{"route_id":"epic","integration_branch":"epic/ledger-integration","epic_issue_num":900,"features":[' + $child + ']' }
        else { '{"route_id":"parallel","parallel_slug":"ledger","items":[' + $child + ']' }
        if ($Directive.Count -gt 0) { $text += ',"owner_directives":[' + ($Directive -join ',') + ']' }
        return $text + '}'
    }

    # Register the read, clock, and resolver mocks over a path-to-text map.
    function Register-LedgerWarningSeam {
        param([hashtable] $Files = @{})
        $script:Map = $Files
        Mock Get-CheckpointFileContent {
            $key = ([string] $Path).Replace([char] 92, [char] 47)
            if ($script:Map.ContainsKey($key)) { return @{ Exists = $true; Content = $script:Map[$key] } }
            return @{ Exists = $false; Content = $null }
        }
        Mock Get-OrchestratorOutputOwnerPassDownClock { [datetime]::new(2026, 12, 10, 12, 0, 0, [System.DateTimeKind]::Utc) }
        Mock Get-OrchestratorOutputOwnerPassDownItemBranch { $script:Branch }
        Mock Resolve-OrchestratorOutputOwnerPassDownChild { [pscustomobject]@{ Status = 'Resolved'; WorktreeRoot = $script:Item } }
        Mock Resolve-OrchestratorOutputOwnerPassDownParent {
            [pscustomobject]@{ Kind = 'epic'; Status = 'OtherWorktree'; WorktreeRoot = $script:ParentRoot; IntegrationBranch = 'epic/ledger-integration'; ParallelSlug = $null }
        }
    }

    function Invoke-LedgerWarningItemStop {
        param([string] $CheckpointText)
        return (Get-OrchestratorOutputOwnerPassDownDecision -ArtifactType 'orchestrator-state' -CheckpointText $CheckpointText -WorktreeRoot $script:Item -SessionRoot '/synthetic-worktrees/main')
    }

    function Invoke-LedgerWarningParentStop {
        param([string] $Kind, [string] $CheckpointText)
        return (Get-OrchestratorOutputOwnerPassDownDecision -ArtifactType "$Kind-orchestrator-state" -CheckpointText $CheckpointText -WorktreeRoot $script:ParentRoot -SessionRoot '/synthetic-worktrees/main')
    }
}

AfterAll {
    # The suite force-imports the run module; discard only the stale fixture-owned scope binding.
    . (Join-Path $PSScriptRoot 'EpicStateIsolation.Baseline.Helpers.ps1')
    Reset-EpicStateProbeModuleBinding
}

Describe 'invalid ledger lines are warned about and do not block (issue #1291)' {
    BeforeEach {
        $script:Warnings = [System.Collections.Generic.List[string]]::new()
        Mock Write-OrchestratorOutputOwnerPassDownWarning { $script:Warnings.Add($Message) }
    }

    It 'allows the issue repro item stop and warns about ledger lines #1 and #2' {
        # Arrange
        $first = Get-LedgerWarningEntry -Id 'OD-1'
        $second = Get-LedgerWarningEntry -Id 'OD-2' -Text 'Merge each item after its review and CI.'
        $ledger = @((Get-LedgerWarningEntry -Id 'OD-PDF-1'), (Get-LedgerWarningEntry -Id 'OD-PDF-2'), $first, $second) -join "`n"
        Register-LedgerWarningSeam -Files @{ $script:ItemLedger = $ledger }

        # Act
        $decision = Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem -Directive @($first, $second))

        # Assert
        $decision.Message | Should -BeNullOrEmpty -Because 'an invalid ledger line does not block the stop'
        $decision | Should -BeNullOrEmpty
        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike '*item-ledger: Ledger line #1 *item-ledger: Ledger line #2 *'
        $script:Warnings[0] | Should -Not -BeLike '*Ledger line #3*'
        Should -Invoke Get-CheckpointFileContent -Times 1 -Exactly -ParameterFilter { $Path.Replace([char] 92, [char] 47) -ceq $script:ItemLedger }
        Should -Invoke Get-OrchestratorOutputOwnerPassDownClock -Times 1 -Exactly
    }

    It 'blocks an item checkpoint lacking OD-1 with OWNER_DIRECTIVE_RELAY_MISSING after writing the warning' {
        $second = Get-LedgerWarningEntry -Id 'OD-2' -Text 'Merge each item after its review and CI.'
        $ledger = @((Get-LedgerWarningEntry -Id 'OD-PDF-1'), (Get-LedgerWarningEntry -Id 'OD-PDF-2'), (Get-LedgerWarningEntry -Id 'OD-1'), $second) -join "`n"
        Register-LedgerWarningSeam -Files @{ $script:ItemLedger = $ledger }

        $decision = Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem -Directive @($second))

        $decision.Ok | Should -BeFalse
        $decision.Message | Should -BeLike 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: *lacks OD-1*'
        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike '*item-ledger: Ledger line #1 *item-ledger: Ledger line #2 *'
    }

    It 'allows the <Kind> parent with an invalid ledger line when every running child holds the valid entry' -ForEach @(@{ Kind = 'epic' }, @{ Kind = 'parallel' }) {
        $entry = Get-LedgerWarningEntry
        Register-LedgerWarningSeam -Files @{ $script:ParentLedger = ((Get-LedgerWarningEntry -Id 'OD-PDF-1'), $entry -join "`n"); $script:ItemCheckpoint = (Get-LedgerWarningItem -Directive @($entry)) }

        $decision = Invoke-LedgerWarningParentStop -Kind $Kind -CheckpointText (Get-LedgerWarningParent -Kind $Kind)

        $decision | Should -BeNullOrEmpty
        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike '*parent-ledger: Ledger line #1 *'
    }

    It 'blocks the <Kind> parent with an invalid ledger line when a running child lacks the valid entry' -ForEach @(@{ Kind = 'epic' }, @{ Kind = 'parallel' }) {
        Register-LedgerWarningSeam -Files @{ $script:ParentLedger = ((Get-LedgerWarningEntry -Id 'OD-PDF-1'), (Get-LedgerWarningEntry) -join "`n"); $script:ItemCheckpoint = (Get-LedgerWarningItem) }

        $decision = Invoke-LedgerWarningParentStop -Kind $Kind -CheckpointText (Get-LedgerWarningParent -Kind $Kind)

        $decision.Message | Should -BeLike 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: *child #1291*OD-1*'
        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike '*parent-ledger: Ledger line #1 *'
    }

    It 'warns about a ledger line that is not a JSON object and allows the stop' {
        $entry = Get-LedgerWarningEntry
        Register-LedgerWarningSeam -Files @{ $script:ItemLedger = ("$entry`n[1]") }

        Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem -Directive @($entry)) | Should -BeNullOrEmpty

        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike '*item-ledger: Ledger line #2 is not a JSON object.*'
    }

    It 'warns about a corrected line that reuses an invalid line''s id as a B4 duplicate' {
        # Arrange: line 1 has the well-formed id OD-1 and no text; line 2 is otherwise valid and reuses the id.
        Register-LedgerWarningSeam -Files @{ $script:ItemLedger = ((Get-LedgerWarningEntry -Remove 'text'), (Get-LedgerWarningEntry) -join "`n") }

        # Act: the checkpoint holds no entry, so a selected line would block with OWNER_DIRECTIVE_RELAY_MISSING.
        $decision = Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem)

        # Assert
        $decision | Should -BeNullOrEmpty
        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike '*item-ledger: Ledger line #1 *item-ledger: Ledger line #2 id OD-1 is duplicated.*'
    }

    It 'warns about a ledger line that fails <Rule> and allows the stop' -ForEach @(
        @{ Rule = 'B2'; Entry = @{ Remove = @('issued_by_session') }; Fragment = 'field issued_by_session must be a non-empty string.' }
        @{ Rule = 'B3'; Entry = @{ Id = 'OD-PDF-1' }; Fragment = 'id must match OD-<positive integer>.' }
        @{ Rule = 'B5'; Entry = @{ Override = @{ text_sha256 = '0' * 64 } }; Fragment = 'text_sha256 does not match text.' }
        @{ Rule = 'B6'; Entry = @{ Override = @{ class = 'unlisted_class' } }; Fragment = 'class must be one of: ' }
        @{ Rule = 'B7'; Entry = @{ Override = @{ expires_at = '2026-11-01T00:00:00Z' } }; Fragment = 'expires_at must be a date-time later than recorded_at.' }
        @{ Rule = 'B8'; Entry = @{ Remove = @('scope') }; Fragment = 'scope must be an object with issue, branch, and step.' }
    ) {
        Register-LedgerWarningSeam -Files @{ $script:ItemLedger = (Get-LedgerWarningEntry @Entry) }

        Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem) | Should -BeNullOrEmpty

        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0].Contains("item-ledger: Ledger line #1 $Fragment", [System.StringComparison]::Ordinal) | Should -BeTrue -Because $script:Warnings[0]
    }

    It 'warns and allows when every <Source> line is invalid and no other source holds an entry' -ForEach @(@{ Source = 'item-ledger' }, @{ Source = 'parent-ledger' }) {
        $ledger = (Get-LedgerWarningEntry -Id 'OD-PDF-1') + "`nnot json"
        Register-LedgerWarningSeam -Files @{ $script:ItemLedger = $ledger; $script:ParentLedger = $ledger }

        $decision = if ($Source -eq 'item-ledger') { Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem) }
        else { Invoke-LedgerWarningParentStop -Kind epic -CheckpointText (Get-LedgerWarningParent -Kind epic) }

        $decision | Should -BeNullOrEmpty
        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike "*${Source}: Ledger line #1 *${Source}: Ledger line #2 *"
    }

    It 'reports an invalid parent ledger line of a linked item through the item decision' {
        Register-LedgerWarningSeam -Files @{ $script:ParentLedger = (Get-LedgerWarningEntry -Id 'OD-PDF-1') }

        Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem -Link epic) | Should -BeNullOrEmpty

        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike '*parent-ledger: Ledger line #1 *'
    }

    It 'keeps the item-ledger and parent-ledger prefixes in one warning' {
        Register-LedgerWarningSeam -Files @{ $script:ItemLedger = 'not json'; $script:ParentLedger = 'not json either' }

        Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem -Link epic) | Should -BeNullOrEmpty

        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeLike '*item-ledger: Ledger line #1 *; parent-ledger: Ledger line #1 *'
    }

    It 'still blocks a conflict between sources when the ledger also holds an invalid line' {
        $parentEntry = Get-LedgerWarningEntry -Text 'The parent text of the same id.'
        Register-LedgerWarningSeam -Files @{ $script:ParentLedger = ("not json`n$parentEntry") }

        $decision = Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem -Link epic -Directive @(Get-LedgerWarningEntry))

        $decision.Message | Should -BeLike 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: OD-1 in parent-ledger has a different text_sha256 than in item-checkpoint*'
        $script:Warnings.Count | Should -Be 1
    }

    It 'formats the warning as the pinned OWNER_DIRECTIVE_LEDGER_INVALID line' {
        Register-LedgerWarningSeam -Files @{ $script:ItemLedger = "not json`n[1]" }

        $null = Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem)

        $script:Warnings.Count | Should -Be 1
        $script:Warnings[0] | Should -BeExactly ('OWNER_DIRECTIVE_LEDGER_INVALID: item-ledger: Ledger line #1 is not a JSON object.; ' +
            'item-ledger: Ledger line #2 is not a JSON object.; the listed ledger lines are never selected and are ignored.')
        $script:Warnings[0] | Should -Not -BeLike '*OWNER_DIRECTIVE_BLOCKED:*'
    }

    It 'writes no warning for a valid-only ledger (<Case>)' -ForEach @(
        @{ Case = 'item allow'; Parent = $false; Held = $true }, @{ Case = 'item block'; Parent = $false; Held = $false }
        @{ Case = 'parent allow'; Parent = $true; Held = $true }, @{ Case = 'parent block'; Parent = $true; Held = $false }
    ) {
        $entry = Get-LedgerWarningEntry
        $item = if ($Held) { Get-LedgerWarningItem -Directive @($entry) } else { Get-LedgerWarningItem }
        $ledgerPath = if ($Parent) { $script:ParentLedger } else { $script:ItemLedger }
        Register-LedgerWarningSeam -Files @{ $ledgerPath = $entry; $script:ItemCheckpoint = $item }

        $decision = if ($Parent) { Invoke-LedgerWarningParentStop -Kind epic -CheckpointText (Get-LedgerWarningParent -Kind epic) }
        else { Invoke-LedgerWarningItemStop -CheckpointText $item }

        if ($Held) { $decision | Should -BeNullOrEmpty }
        else { $decision.Message | Should -BeLike 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: *OD-1*' }
        Should -Invoke Write-OrchestratorOutputOwnerPassDownWarning -Times 0 -Exactly
    }

    It 'does not route <Source> errors to the ledger warning' -ForEach @(@{ Source = 'item-checkpoint' }, @{ Source = 'parent-checkpoint' }) {
        $invalid = Get-LedgerWarningEntry -Id 'OD-PDF-1'
        Register-LedgerWarningSeam

        $decision = if ($Source -eq 'item-checkpoint') { Invoke-LedgerWarningItemStop -CheckpointText (Get-LedgerWarningItem -Directive @($invalid)) }
        else { Invoke-LedgerWarningParentStop -Kind epic -CheckpointText (Get-LedgerWarningParent -Kind epic -Directive @($invalid)) }

        $decision | Should -BeNullOrEmpty -Because 'the issue #1139 check, not this relay check, judges checkpoint entries'
        Should -Invoke Write-OrchestratorOutputOwnerPassDownWarning -Times 0 -Exactly
    }
}

Describe 'warning writer and hook help (issue #1291)' {
    BeforeAll {
        $tokens = $null
        $script:HookAst = [System.Management.Automation.Language.Parser]::ParseFile($script:HookPath, [ref] $tokens, [ref] $null)
        $script:HookTokens = $tokens
        function Get-LedgerWarningFunctionAst {
            param([string] $Name)
            $functions = $script:HookAst.FindAll({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)
            return ($functions | Where-Object { $_.Name -ceq $Name } | Select-Object -First 1)
        }
    }

    It 'writes the message as one line to a supplied StringWriter' {
        $writer = [System.IO.StringWriter]::new()
        Write-OrchestratorOutputOwnerPassDownWarning -Message 'OWNER_DIRECTIVE_LEDGER_INVALID: synthetic detail' -Writer $writer
        $writer.ToString() | Should -BeExactly ('OWNER_DIRECTIVE_LEDGER_INVALID: synthetic detail' + [System.Environment]::NewLine)
    }

    It 'declares [Console]::Error as the default Writer' {
        $function = Get-LedgerWarningFunctionAst -Name 'Write-OrchestratorOutputOwnerPassDownWarning'
        $function | Should -Not -BeNullOrEmpty -Because 'the hook sibling defines the writer'
        $writer = @($function.Body.ParamBlock.Parameters | Where-Object { $_.Name.VariablePath.UserPath -ceq 'Writer' })
        $writer.Count | Should -Be 1
        $writer[0].DefaultValue.Extent.Text | Should -BeExactly '[Console]::Error'
    }

    It 'describes an invalid ledger line as a non-blocking warning in the file help' {
        # The header is a plain comment block, so it is read as the first comment token of the file.
        $description = @($script:HookTokens | Where-Object { $_.Kind -eq 'Comment' })[0].Text -replace '\s+', ' '
        $description | Should -BeLike '*non-blocking*OWNER_DIRECTIVE_LEDGER_INVALID:*'
        $description | Should -Not -BeLike '*OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID*'
    }

    It 'names only OWNER_DIRECTIVE_RELAY_MISSING in the Code parameter help' {
        $codeHelp = (Get-LedgerWarningFunctionAst -Name 'New-OrchestratorOutputOwnerPassDownBlock').GetHelpContent().Parameters['CODE']
        $codeHelp.Trim() | Should -BeExactly 'OWNER_DIRECTIVE_RELAY_MISSING.'
    }

    It 'adds no Import-Module command to the hook sibling' {
        $imports = @($script:HookAst.FindAll({ param($node) $node -is [System.Management.Automation.Language.CommandAst] -and $node.GetCommandName() -eq 'Import-Module' }, $true))
        $imports.Count | Should -Be 0
    }
}
