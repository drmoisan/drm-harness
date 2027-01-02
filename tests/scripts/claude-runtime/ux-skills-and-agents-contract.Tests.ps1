#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Contract tests of the UX workflow skills and agents (issue #1328).

.DESCRIPTION
    Covers the skills ux-orchestrate, ux-brief, ux-design, and ux-review in the source, the Claude
    copy, and both bundle copies, and the agents ux-brief-facilitator, ux-designer, and ux-reviewer.

    The tests read structure and not wording. A section is taken by its heading, and a list item by
    its label, which is the text before the first colon. An item includes its nested items, and its
    whitespace is collapsed, so that a reflow breaks no assertion and a token under another heading
    or label fails. A label row gives the labels in their required order; a token row gives the names
    that an item must hold. No test creates a file.
#>

BeforeDiscovery {
    $claudeBundle = 'extensions/drm-harness/resources/claude-customizations'
    $codexBundle = 'extensions/drm-harness/resources/codex-and-agents-customizations'
    $copyRoot = @('.agents/skills', '.claude/skills', "$claudeBundle/.claude/skills", "$codexBundle/.agents/skills")

    function Get-SkillCopy {
        <# .SYNOPSIS Return one row per copy of a skill, with the surface that the copy belongs to. #>
        param([string] $Skill)
        foreach ($root in $copyRoot) { @{ Skill = $Skill; Root = $root; Path = "$root/$Skill/SKILL.md"; IsClaude = $root.EndsWith('.claude/skills') } }
    }
    function Get-LabelRow {
        <# .SYNOPSIS Return one test row: the labels in order, the tokens per label, and the tokens of the section. #>
        param([string] $Name, [string] $Heading, [string[]] $Label = @(), [hashtable] $Token = @{}, [string[]] $Text = @())
        @{ Name = $Name; Heading = $Heading; Label = $Label; Token = $Token; Text = $Text }
    }

    $script:OrchestrateCopy = @(Get-SkillCopy 'ux-orchestrate')
    $script:BriefCopy = @(Get-SkillCopy 'ux-brief')
    $script:DesignCopy = @(Get-SkillCopy 'ux-design')
    $script:ReviewCopy = @(Get-SkillCopy 'ux-review')
    $script:AnyCopy = @($script:OrchestrateCopy + $script:BriefCopy + $script:DesignCopy + $script:ReviewCopy)

    $condition = @('Gate match', 'Option match', 'Scope match', 'Unexpired', 'Manifest hash match')
    $order = @('Found only', 'Receipt reference only', 'Record path', 'Record check', 'Record fields')
    $presentation = @('Review material', 'Recommendation', 'Tradeoffs', 'Uncertainties', 'Next permitted scope')
    $handoff = @('G4 approved', 'Not stale', 'No unresolved blocking finding')
    $enforcement = @('Codex reviewer restriction', 'D11 backstop', 'Write(<path>) is not mechanical', 'Copilot CLI and cloud')
    $field = @(
        'schema_version', 'gate', 'scope.repository', 'scope.workflow_slug', 'option', 'candidate_lineage', 'manifest_sha256', 'receipt.receipt_sha256'
        'receipt.session', 'receipt.recorded_at', 'receipt.expires_at', 'approved_at', 'accepted_uncertainties', 'next_permitted_scope', 'none', 'preview'
        'production', 'depends_on', 'reuses', 'source', 'owner_receipt', 'fixture'
    )

    $script:OrchestrateRow = @(
        Get-LabelRow -Name 'states root-session invocation in Operations' -Heading '## Operations' -Label @('Root session') -Token @{ 'Root session' = 'user request' }
        Get-LabelRow -Name 'states the Gate Order presentation and recording rules as labeled items' -Heading '## Gate Order' -Label @('Presentation rule', 'Recording rule')
        Get-LabelRow -Name 'records the gate opening instant in Gate Order' -Heading '## Gate Order' -Label @('Gate opened') -Token @{ 'Gate opened' = 'gate_opened_at' }
        Get-LabelRow -Name 'lists the five Gate Presentation labels in order' -Heading '## Gate Presentation' $presentation
        Get-LabelRow -Name 'binds the Gate Presentation items to their sources' -Heading '## Gate Presentation' -Label @('Uncertainties', 'Fact', 'Assumption', 'Missing evidence') -Token @{
            'Review material' = 'SHA-256'; Recommendation = 'Not Consent'; Uncertainties = 'Fact:', 'Assumption:', 'Missing evidence:'; 'Next permitted scope' = 'Shared Design'
        }
        Get-LabelRow -Name 'names G1, G2, G3, and G4 review material in Gate Presentation after the five labels' -Heading '## Gate Presentation' -Label ($presentation + @('G1 material', 'G2 material', 'G3 material', 'G4 material', 'Resolved or dispositioned')) -Token @{
            'G1 material' = 'Brief Content'; 'G2 material' = 'Structural Alternatives', 'Visual Evidence'; 'G3 material' = 'Visual Alternatives', 'Visual Evidence'
            'G4 material' = 'State and Interaction Coverage', 'Resolved or dispositioned:'
        }
        Get-LabelRow -Name 'names ux-reviewer findings in the G4 review material' -Heading '## Gate Presentation' -Label @('G4 material') -Token @{ 'G4 material' = 'ux-reviewer'; 'Resolved or dispositioned' = 'ux-reviewer' }
        Get-LabelRow -Name 'names the readiness function in Readiness' -Heading '## Readiness' -Label @('Readiness check', 'Missing material') -Token @{ 'Readiness check' = 'Test-UxGateReadiness', '-Profile', 'ReasonCodes', 'NextAction' }
        Get-LabelRow -Name 'lists the three readiness blockers and the next required action in Readiness' -Heading '## Readiness' -Label @('Missing material', 'Hash mismatch', 'Unresolved blocking finding', 'Next required action')

        Get-LabelRow -Name 'names both application profiles, ux-brief-facilitator, and the run functions in Start' -Heading '### Start' -Text 'electron-react-sidecar', 'web-react', 'ux-brief-facilitator', 'UxWorkflow.psm1', 'New-UxApprovalManifest'
        Get-LabelRow -Name 'takes the repository value from Get-UxApprovalRepositoryKey in Start' -Heading '### Start' -Label @('Repository value') -Token @{ 'Repository value' = 'Get-UxApprovalRepositoryKey' }
        Get-LabelRow -Name 'reads the selected profile with no default in Start' -Heading '### Start' -Label @('Application profile') -Token @{
            'Application profile' = 'Get-UxApplicationProfile', '.dev/ux/application-profile.json', 'PROFILE_NOT_SELECTED', 'NextAction', 'no default'
        }
        Get-LabelRow -Name 'references a shared foundation by approval record path, manifest_sha256, and depends_on in Start' -Heading '### Start' -Label @('Shared foundation reference') -Token @{
            'Shared foundation reference' = 'reuses', 'workflow_slug', 'gate', 'approval_record_path', 'manifest_sha256', 'depends_on'
        }
        Get-LabelRow -Name 'orders the shared-foundation checks in Start' -Heading '### Start' -Label @('Shared foundation reference', 'Staleness check', 'Not copied') -Token @{ 'Staleness check' = 'Test-UxApprovalManifestCurrent' }
        Get-LabelRow -Name 'reads artifacts/orchestration/ux-state.json in Resume' -Heading '### Resume' -Text 'artifacts/orchestration/ux-state.json'
        Get-LabelRow -Name 'resumes through the resumption report in Resume' -Heading '### Resume' -Label @('Resumption report', 'Artifacts exist') -Token @{ 'Resumption report' = 'Get-UxResumptionReport', '-ReceiptLookup', 'Get-UxApprovalReceiptLookup' }
        Get-LabelRow -Name 'lists the Resume checks in order' -Heading '### Resume' -Label @('Artifacts exist', 'Manifest hash recomputed', 'Stale approvals reported', 'Owner decision wait', 'Execution failure') -Token @{
            'Manifest hash recomputed' = 'Get-UxApprovalManifestHash'; 'Stale approvals reported' = 'Test-UxApprovalManifestCurrent'
            'Owner decision wait' = 'waiting_for_human'; 'Execution failure' = 'technical_failure'
        }
        Get-LabelRow -Name 'lists the Status report items in order' -Heading '### Status' -Label @('Current gate', 'Gate states', 'Pending decision or blocker', 'Next required action', 'Uncovered write-boundary paths') -Token @{ 'Gate states' = 'G1', 'G2', 'G3', 'G4' }
        Get-LabelRow -Name 'reports uncovered write-boundary paths in Status' -Heading '### Status' -Label @('Uncovered write-boundary paths') -Token @{ 'Uncovered write-boundary paths' = 'D14', 'uncovered_write_boundary_events', 'UX_WRITE_BOUNDARY_UNCOVERED:' }
        Get-LabelRow -Name 'invalidates through Get-UxInvalidatedGates in Revise' -Heading '### Revise' -Text 'Get-UxInvalidatedGates', 'D15', 'ux-reviewer'
        Get-LabelRow -Name 'separates a tagged-input change from a correction in Revise' -Heading '### Revise' -Label @('Tagged input change', 'Other change') -Token @{
            'Tagged input change' = 'downstream'; 'Other change' = 'corrections.md', 'ux-reviewer', 'Correction Materiality'
        }
        Get-LabelRow -Name 'limits Select to G2 and G3' -Heading '### Select' -Text 'G2 and G3 only'
        Get-LabelRow -Name 'states that a selection is not an approval in Select' -Heading '### Select' -Label @('Candidate for approval', 'Selection is not approval')
        Get-LabelRow -Name 'routes Approve to Approval Recording' -Heading '### Approve' -Text '## Approval Recording'
        Get-LabelRow -Name 'lists the three Handoff Request preconditions in order' -Heading '### Handoff Request' $handoff
        Get-LabelRow -Name 'names ux-implementation-handoff and G4 in Handoff Request' -Heading '### Handoff Request' -Label ($handoff + @('Handoff skill', 'No engineering run')) -Token @{ 'Handoff skill' = 'ux-implementation-handoff'; 'G4 approved' = 'G4' }

        Get-LabelRow -Name 'lists the five Approval Recording condition labels in order' -Heading '## Approval Recording' $condition
        Get-LabelRow -Name 'states the replay condition after the five conditions in Approval Recording' -Heading '## Approval Recording' -Label ($condition + 'Not replayed') -Token @{ 'Not replayed' = 'gate_opened_at', '-NotBefore', '-UsedReceiptSha256' }
        Get-LabelRow -Name 'names the receipt lookup function and its one accepted status in Approval Recording' -Heading '## Approval Recording' -Label @('Found only') -Token @{
            'Found only' = 'Find-UxApprovalReceipt', '`Found`', '`Missing`', '`Expired`', '`UnrelatedScope`', '`Malformed`', '`Replayed`'
        }
        Get-LabelRow -Name 'lists the recording order in Approval Recording' -Heading '## Approval Recording' -Label (@('Not replayed') + $order)
        Get-LabelRow -Name 'states the receipt reference and failure path in Approval Recording' -Heading '## Approval Recording' -Label @('Receipt reference only', 'On failure', 'Defined by wave 1') -Token @{
            'Receipt reference only' = 'Get-UxApprovalReceiptByHash'; 'On failure' = '/ux-approve <gate> <option>'
        }
        Get-LabelRow -Name 'states the record path without overwrite in Approval Recording' -Heading '## Approval Recording' -Label @('Record path') -Token @{
            'Record path' = '.dev/ux/<workflow-slug>/approvals/<gate>-<sequence>.json', '<gate>-<sequence>.manifest.json', 'next sequence', 'Never overwrite'
        }
        Get-LabelRow -Name 'checks the record before the write in Approval Recording' -Heading '## Approval Recording' -Label @('Record check') -Token @{
            'Record check' = 'Test-UxApprovalRecord', '-AtRecordTime', '-ReceiptLookup', 'Get-UxApprovalReceiptLookup', '`Valid`'
        }
        Get-LabelRow -Name 'lists the approval-record fields in Approval Recording' -Heading '## Approval Recording' -Label @('Record fields') -Token @{ 'Record fields' = @($field | ForEach-Object { "``$_``" }) }
        Get-LabelRow -Name 'cites ux-approve as an owner-typed command in Approval Recording' -Heading '## Approval Recording' -Label @('On failure', 'Owner types it') -Token @{ 'Owner types it' = '/ux-approve <gate> <option>' }

        Get-LabelRow -Name 'lists the seven Not Consent labels' -Heading '## Not Consent' -Label @(
            'Agent recommendation', 'Planning directive', 'Owner-directive block', 'Validator success', 'Hash existence', 'Approval of a different candidate', 'Reviewer output')
        Get-LabelRow -Name 'lists the four Claude routing steps in order in Model Routing' -Heading '## Model Routing' -Label @('Assess band', 'Resolve model', 'Record receipt', 'Pass model', 'Codex profile') -Token @{ 'Codex profile' = '<agent>-c<n>'; 'Pass model' = '`model`' }
        Get-LabelRow -Name 'names the ux-state routing keys in Model Routing' -Heading '## Model Routing' -Text 'complexity_assessments', 'model_routing_receipts', 'ux-state.json'
        Get-LabelRow -Name 'names both write-scope controls in Enforcement Boundaries' -Heading '## Enforcement Boundaries' -Text '`enforce-ux-agent-write-scope.ps1`', '`enforce-ux-write-boundary.ps1`', 'D14'
        Get-LabelRow -Name 'states the receipt requirement in Enforcement Boundaries' -Heading '## Enforcement Boundaries' -Label @('Receipt requirement') -Token @{ 'Receipt requirement' = 'D11', 'not cryptographic authentication' }
        Get-LabelRow -Name 'states the staging limit in Enforcement Boundaries' -Heading '## Enforcement Boundaries' -Label @('Staging limit') -Token @{ 'Staging limit' = '.dev/ux/', 'git add', 'git commit', 'uncommitted records' }
        Get-LabelRow -Name 'states the preimplementation gate on preview and production code in Enforcement Boundaries' -Heading '## Enforcement Boundaries' -Label @('Preview and production code') -Token @{ 'Preview and production code' = '.dev/ux/', '.json' }
        # The names that [P0-T1] of the plan resolved on the merged tree, for the contracts that this skill consumes.
        Get-LabelRow -Name 'cites every consumed contract name in Upstream Contracts' -Heading '## Upstream Contracts' -Text @(
            'ux-state', 'artifacts/orchestration/ux-state.json', 'UxWorkflow.psm1', 'New-UxApprovalManifest', 'Get-UxApprovalManifestHash', 'Test-UxApprovalManifestCurrent'
            'Test-UxApprovalRecord', 'Get-UxInvalidatedGates', 'Get-UxGateState', 'Read-UxGateState', 'Test-UxGateReadiness', 'Get-UxResumptionReport', 'Get-UxApplicationProfile'
            'electron-react-sidecar', 'web-react', 'production_paths', 'preview_paths', '.dev/ux/<workflow-slug>/', 'UxApprovalReceipt.psm1', 'UxApprovalReceiptLookup.psm1'
            'Find-UxApprovalReceipt', 'Get-UxApprovalReceiptByHash', 'Get-UxApprovalReceiptLookup', 'Get-UxApprovalRepositoryKey', 'Get-UxApprovalReceiptStoreRoot'
            '/ux-approve <gate> <option>', 'enforce-ux-write-boundary.ps1', 'UX_WRITE_BOUNDARY_UNCOVERED:', 'Invoke-UxEvidenceCapture.ps1', 'Invoke-UxPenpotAdapter.ps1')
    )
    $script:BriefRow = @(
        Get-LabelRow -Name 'orders the audit before questions and records interfaces in Application Audit' -Heading '## Application Audit' -Label @('Before questions', 'Interfaces', 'Asynchronous operations', 'Failure and recovery') -Token @{
            Interfaces = 'electron-react-sidecar', 'HTTP', 'IPC', 'events'
        }
        Get-LabelRow -Name 'lists the five interview steps in order in Interview Batches' -Heading '## Interview Batches' -Label @('Known and uncertain', 'Question batch', 'Tradeoff consequence', 'Synthesis', 'Clarification')
        Get-LabelRow -Name 'names ux-brief-facilitator and the coordinator relay in Interview Batches' -Heading '## Interview Batches' -Label @('Relay') -Token @{ Relay = 'ux-orchestrate', 'ux-brief-facilitator' }
        Get-LabelRow -Name 'lists the fact and assumption labels' -Heading '## Fact and Assumption Labels' -Label @(
            'Observation', 'Owner statement', 'Preference', 'Assumption', 'Recommendation', 'Decision', 'Missing research', 'Unverified assumption', 'Heuristic review')
        Get-LabelRow -Name 'limits No Invented Findings to the synthetic profile names' -Heading '## No Invented Findings' -Label @('Source required') -Text 'electron-react-sidecar', 'web-react'
        Get-LabelRow -Name 'presents the brief through ux-orchestrate Gate Presentation in Readiness for G1' -Heading '## Readiness for G1' -Text '## Gate Presentation', 'ux-orchestrate'
    )
    $script:DesignRow = @(
        Get-LabelRow -Name 'lists the structural alternative rules in order in Structural Alternatives' -Heading '## Structural Alternatives' -Label @('Alternative count', 'Equivalent tasks and content', 'No count padding') -Token @{ 'Alternative count' = 'two or three' }
        Get-LabelRow -Name 'lists the visual alternative rules in order in Visual Alternatives' -Heading '## Visual Alternatives' -Label @('Built on selected structure', 'Comparable content')
        Get-LabelRow -Name 'states render before presentation and no approval transfer in Revised and Combined Candidates' -Heading '## Revised and Combined Candidates' -Label @('Candidate kinds', 'Render before presentation', 'No approval transfer') -Token @{
            'Candidate kinds' = 'revised', 'rejected-then-revised', 'combined'
        }
        Get-LabelRow -Name 'lists the eight state labels and the interaction labels' -Heading '## State and Interaction Coverage' -Label @(
            'Default', 'Loading', 'Empty', 'Success', 'Error', 'Cancellation', 'Recovery', 'Unavailable-service', 'Keyboard navigation', 'Focus', 'Transitions', 'Asynchronous sidecar behavior', 'Inapplicable state')
        Get-LabelRow -Name 'cites the capture command and Penpot adapter in Visual Evidence' -Heading '## Visual Evidence' -Label @('Rendered evidence', 'Manifest entries', 'Prose is not evidence', 'Penpot') -Token @{
            'Rendered evidence' = 'HTML/CSS', 'PNG', '.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1'; 'Manifest entries' = '`failures`'
            'Prose is not evidence' = 'D5'; Penpot = 'Invoke-UxPenpotAdapter.ps1'
        }
        Get-LabelRow -Name 'assigns the optional Penpot step to the coordinator in Visual Evidence' -Heading '## Visual Evidence' -Label @('Penpot step owner') -Token @{ 'Penpot step owner' = 'ux-orchestrate', 'ux-designer' }
        Get-LabelRow -Name 'keeps Penpot input files outside the repository in Visual Evidence' -Heading '## Visual Evidence' -Label @('Penpot step owner', 'Penpot input files') -Token @{ 'Penpot input files' = '-ObservationPath', '-PayloadPath', 'temporary folder' }
        Get-LabelRow -Name 'returns uncovered events to the coordinator in Visual Evidence' -Heading '## Visual Evidence' -Label @('Penpot input files', 'Uncovered event') -Token @{ 'Uncovered event' = 'UX_WRITE_BOUNDARY_UNCOVERED:', 'ux-orchestrate' }
        Get-LabelRow -Name 'states the Codex folder of the evidence library in Visual Evidence' -Heading '## Visual Evidence' -Label @('Codex availability') -Token @{ 'Codex availability' = '.codex/lib/ux-evidence/' }
        Get-LabelRow -Name 'references a reused foundation by manifest_sha256 and depends_on in Shared Visual Foundation Reuse' -Heading '## Shared Visual Foundation Reuse' -Label @('Reused decisions cited', 'New decisions gated') -Token @{ 'Reused decisions cited' = 'manifest_sha256', 'depends_on' }
    )
    $script:ReviewRow = @(
        Get-LabelRow -Name 'lists the seven review dimensions in order in Review Independence' -Heading '## Review Independence' -Label @(
            'Brief alignment', 'Task clarity', 'Consistency', 'Information density', 'Accessibility', 'State coverage', 'Feasibility', 'Own work excluded')
        Get-LabelRow -Name 'lists the four finding fields and the findings path' -Heading '## Findings' -Label @('Artifact', 'Severity', 'Evidence', 'Disposition') -Text '.dev/ux/<workflow-slug>/review/'
        Get-LabelRow -Name 'states the next required action and accepted uncertainty in Blocking Findings and Readiness' -Heading '## Blocking Findings and Readiness' -Label @('Blocking', 'Next required action', 'Accepted uncertainty')
        Get-LabelRow -Name 'states materiality and the affected gate in Correction Materiality' -Heading '## Correction Materiality' -Label @('Material', 'Affected gate') -Text 'D15'
        Get-LabelRow -Name 'states the approval prohibitions in No Approval Authority' -Heading '## No Approval Authority' -Label @('No approval recording', 'No Bash') -Token @{ 'No Bash' = 'Find-UxApprovalReceipt' }
    )
    $script:EnforcementRow = @(
        foreach ($copy in $script:OrchestrateCopy) { @{ Section = "Enforcement Boundaries of $($copy.Path)"; Path = $copy.Path; Heading = '## Enforcement Boundaries'; Label = $enforcement } }
        foreach ($copy in $script:ReviewCopy) { @{ Section = "No Approval Authority of $($copy.Path)"; Path = $copy.Path; Heading = '## No Approval Authority'; Label = $enforcement } }
    )
    $script:AgentRow = @(
        @{ Agent = 'ux-brief-facilitator'; Skill = 'ux-brief'; Model = 'sonnet' }
        @{ Agent = 'ux-designer'; Skill = 'ux-design'; Model = 'opus' }
        @{ Agent = 'ux-reviewer'; Skill = 'ux-review'; Model = 'opus' }
    )
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $script:PlannedName = @('ux-orchestrate', 'ux-brief', 'ux-design', 'ux-review', 'ux-implementation-handoff', 'ux-brief-facilitator', 'ux-designer', 'ux-reviewer', 'ux-state')
    $script:UncoveredClass = @(
        'variables', 'substitutions', 'globs outside modelled commands', 'script files', 'interpreters with inline programs', 'xargs', 'find -exec'
        'git checkout and git apply', 'package scripts', 'formatters with a write option', 'MCP tools', 'subprocesses', 'a human edit', 'Copilot'
    )

    function Get-RepositoryLine {
        <# .SYNOPSIS Return the lines of a repository file. #>
        param([string] $Path)
        return [System.IO.File]::ReadAllLines((Join-Path $script:RepoRoot $Path))
    }
    function Get-Frontmatter {
        <# .SYNOPSIS Return the frontmatter as an ordered table: a scalar string, or a string array for a list. #>
        param([string] $Path)
        $line = Get-RepositoryLine -Path $Path
        $result = [ordered]@{}
        $key = $null
        foreach ($text in $line[1..([array]::IndexOf($line, '---', 1) - 1)]) {
            if ($text -match '^([A-Za-z-]+):\s*(.*)$') { $key = $Matches[1]; $result[$key] = $Matches[2] }
            elseif ($text -match '^\s+-\s+(.*)$') { $result[$key] = @(@($result[$key]) + $Matches[1].Trim('"') | Where-Object { $_ }) }
        }
        return $result
    }
    function Get-SkillSection {
        <# .SYNOPSIS Return the lines below a heading up to the next heading of the same or a higher level; a fence holds no heading. #>
        param([string] $Path, [string] $Heading)
        $level = $Heading.IndexOf(' ')
        $inside = $false; $fenced = $false
        $found = foreach ($text in (Get-RepositoryLine -Path $Path)) {
            if ($text -match '^\s*```') { $fenced = -not $fenced }
            elseif (-not $fenced -and $text -match '^(#+) ') {
                if ($text -ceq $Heading) { $inside = $true; continue }
                if ($Matches[1].Length -le $level) { $inside = $false }
            }
            if ($inside) { $text }
        }
        return $found
    }
    function Join-Line {
        <# .SYNOPSIS Return lines as one text with collapsed whitespace. #>
        param([AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Line)
        return ($Line -join ' ') -replace '\s+', ' '
    }
    function Get-LabeledItem {
        <# .SYNOPSIS Return each list item with its label and its text, which includes the deeper-indented lines below it. #>
        param([AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Line)
        for ($index = 0; $index -lt $Line.Count; $index++) {
            if ($Line[$index] -notmatch '^(\s*)- ([^:]+):(?:\s|$)') { continue }
            $indent = $Matches[1].Length; $label = $Matches[2]
            $end = $index + 1
            while ($end -lt $Line.Count -and $Line[$end] -match '^(\s+)\S' -and $Matches[1].Length -gt $indent) { $end++ }
            [pscustomobject]@{ Label = $label; Text = (Join-Line -Line $Line[$index..($end - 1)]) }
        }
    }
    function Assert-LabelOrder {
        <# .SYNOPSIS Assert that each label occurs once in the section and that the labels are in the given order. #>
        param([string] $Path, [string] $Heading, [string[]] $Label)
        $present = @(Get-LabeledItem -Line (Get-SkillSection -Path $Path -Heading $Heading) | ForEach-Object Label)
        @($present | Where-Object { $Label -ccontains $_ }) | Should -BeExactly $Label -Because "$Heading of $Path lists these labels once and in this order"
    }
    function Assert-ItemToken {
        <# .SYNOPSIS Assert that the labeled item holds every token. #>
        param([string] $Path, [string] $Heading, [string] $Label, [string[]] $Token)
        $item = @(Get-LabeledItem -Line (Get-SkillSection -Path $Path -Heading $Heading) | Where-Object { $_.Label -ceq $Label })
        $item.Count | Should -Be 1 -Because "$Heading of $Path holds one item $Label"
        foreach ($value in $Token) { $item[0].Text.Contains($value) | Should -BeTrue -Because "the item $Label of $Path holds $value" }
    }
    function Assert-LabelRow {
        <# .SYNOPSIS Assert one data row: label order, item tokens, and section tokens. #>
        param([string] $Path, [hashtable] $Row)
        $section = Join-Line -Line (Get-SkillSection -Path $Path -Heading $Row.Heading)
        $section | Should -Not -BeNullOrEmpty -Because "$Path holds the section $($Row.Heading)"
        if ($Row.Label.Count -gt 0) { Assert-LabelOrder -Path $Path -Heading $Row.Heading -Label $Row.Label }
        foreach ($label in $Row.Token.Keys) { Assert-ItemToken -Path $Path -Heading $Row.Heading -Label $label -Token $Row.Token[$label] }
        foreach ($value in $Row.Text) { $section.Contains($value) | Should -BeTrue -Because "$($Row.Heading) of $Path holds $value" }
    }
    function Get-HeadingList {
        <# .SYNOPSIS Return the headings of one level, in file order; a fence holds no heading. #>
        param([AllowEmptyCollection()] [AllowEmptyString()] [string[]] $Line, [string] $Prefix)
        $fenced = $false
        foreach ($text in $Line) {
            if ($text -match '^\s*```') { $fenced = -not $fenced }
            elseif (-not $fenced -and $text.StartsWith("$Prefix ", [System.StringComparison]::Ordinal)) { $text }
        }
    }
    function Get-TableRow {
        <# .SYNOPSIS Return each table row of a section as an array of trimmed cells; the first row is the header. #>
        param([string] $Path, [string] $Heading)
        foreach ($text in (Get-SkillSection -Path $Path -Heading $Heading)) {
            if ($text -match '^\|' -and $text -notmatch '^\|[\s|:-]+$') { , [string[]] @($text.Trim('|').Split('|') | ForEach-Object { $_.Trim() }) }
        }
    }
    function Get-CodeToken {
        <# .SYNOPSIS Return the tokens inside code spans and fences, ended by whitespace, a backtick, or a quote. #>
        param([string] $Path)
        $text = [System.IO.File]::ReadAllText((Join-Path $script:RepoRoot $Path))
        $fence = [regex]::Matches($text, '(?s)```\w*\n(.*?)```') | ForEach-Object { $_.Groups[1].Value }
        $span = [regex]::Matches(($text -replace '(?s)```.*?```', ''), '`([^`\n]+)`') | ForEach-Object { $_.Groups[1].Value }
        # The worked block addresses the library from the repository root.
        @(@($fence) + @($span) | ForEach-Object { $_.Replace('$root/', '').Split([char[]] " `t`r`n``'`"", [System.StringSplitOptions]::RemoveEmptyEntries) } | Select-Object -Unique)
    }
}

Describe 'ux-orchestrate contract in <Path>' -ForEach $script:OrchestrateCopy {
    It 'lists the seven Operations subsections in order in <Path>' {
        $line = Get-SkillSection -Path $Path -Heading '## Operations'

        @(Get-HeadingList -Line $line -Prefix '###') | Should -BeExactly @('### Start', '### Resume', '### Status', '### Revise', '### Select', '### Approve', '### Handoff Request')
    }

    It 'carries the headings Readiness, Model Routing, Enforcement Boundaries, and Upstream Contracts' {
        $heading = @(Get-HeadingList -Line (Get-RepositoryLine -Path $Path) -Prefix '##')

        foreach ($name in '## Readiness', '## Model Routing', '## Enforcement Boundaries', '## Upstream Contracts') { @($heading -ceq $name).Count | Should -Be 1 -Because "$Path holds $name once" }
    }

    It '<Name>' -ForEach $script:OrchestrateRow {
        Assert-LabelRow -Path $Path -Row $_
    }

    It 'orders the Gate Order table rows G1, G2, G3, G4' {
        $row = @(Get-TableRow -Path $Path -Heading '## Gate Order')

        @($row | Select-Object -Skip 1 | ForEach-Object { $_[0] }) | Should -BeExactly @('G1', 'G2', 'G3', 'G4')
        @($row | Select-Object -Skip 1 | ForEach-Object { $_[-1] }) | Should -BeExactly @('`none`', '`none`', '`preview`', '`production`')
    }

    It 'cites the orchestrate Model Selection section and the codex-model-routing skill' {
        $section = Join-Line -Line (Get-SkillSection -Path $Path -Heading '## Model Routing')

        foreach ($token in '## Model Selection', '.claude/skills/orchestrate/SKILL.md', '.agents/skills/codex-model-routing/SKILL.md') { $section.Contains($token) | Should -BeTrue -Because "Model Routing cites $token" }
        @(Get-HeadingList -Line (Get-RepositoryLine -Path '.claude/skills/orchestrate/SKILL.md') -Prefix '##') | Should -Contain '## Model Selection'
        Test-Path -LiteralPath (Join-Path $script:RepoRoot '.agents/skills/codex-model-routing/SKILL.md') -PathType Leaf | Should -BeTrue
    }

    It 'gives one worked library call form in Library Use' {
        $line = Get-SkillSection -Path $Path -Heading '## Library Use'
        $block = [regex]::Matches(($line -join "`n"), '(?s)```powershell\n(.*?)\n```')

        $block.Count | Should -Be 1
        foreach ($token in 'Import-Module', 'UxWorkflow.psm1', 'UxApprovalReceipt.psm1', 'UxApprovalReceiptLookup.psm1', '-ByteReader', '-Clock', '-DirectoryLister') {
            $block[0].Groups[1].Value.Contains($token) | Should -BeTrue -Because "the worked block holds $token"
        }
        Assert-LabelOrder -Path $Path -Heading '## Library Use' -Label 'Call form', 'Bash form', 'Claude libraries', 'Codex libraries', 'No command-line entry', 'Uncovered write-boundary paths'
        Assert-ItemToken -Path $Path -Heading '## Library Use' -Label 'Bash form' -Token '-Command', 'single-quoted', 'no output redirection'
        Assert-ItemToken -Path $Path -Heading '## Library Use' -Label 'Claude libraries' -Token '.claude/lib/ux-workflow/', '.claude/lib/ux-approval/'
        Assert-ItemToken -Path $Path -Heading '## Library Use' -Label 'Codex libraries' -Token '.codex/lib/ux-workflow/', '.codex/lib/ux-approval/'
    }

    It 'keeps the worked library block free of single quotes in Library Use' {
        $text = (Get-SkillSection -Path $Path -Heading '## Library Use') -join "`n"
        $block = [regex]::Match($text, '(?s)```powershell\n(.*?)\n```').Groups[1].Value
        $defect = $null
        $null = [System.Management.Automation.Language.Parser]::ParseInput($block, [ref] $null, [ref] $defect)

        $block | Should -Not -BeNullOrEmpty
        $block.Contains("'") | Should -BeFalse -Because 'the block is passed as one single-quoted argument'
        @($defect).Count | Should -Be 0 -Because 'the block is valid PowerShell'
    }

    It 'carries the uncovered path classes of ux-approve in Enforcement Boundaries' {
        $source = (Join-Line -Line (Get-SkillSection -Path "$Root/ux-approve/SKILL.md" -Heading '## Uncovered Paths')).Replace('`', '')
        $item = @(Get-LabeledItem -Line (Get-SkillSection -Path $Path -Heading '## Enforcement Boundaries') | Where-Object { $_.Label -ceq 'Uncovered paths' })

        $item.Count | Should -Be 1
        foreach ($class in $script:UncoveredClass) {
            $source.Contains($class, [System.StringComparison]::OrdinalIgnoreCase) | Should -BeTrue -Because "ux-approve lists $class"
            $item[0].Text.Replace('`', '').Contains($class, [System.StringComparison]::OrdinalIgnoreCase) | Should -BeTrue -Because "$Path carries $class"
        }
    }
}

Describe 'ux-orchestrate frontmatter and invocation' {
    It 'parses the Claude ux-orchestrate frontmatter with the argument-hint value and no context or agent key' {
        foreach ($copy in '.claude/skills', 'extensions/drm-harness/resources/claude-customizations/.claude/skills') {
            $front = Get-Frontmatter -Path "$copy/ux-orchestrate/SKILL.md"

            $front['argument-hint'] | Should -BeExactly '"[start|resume|status|revise|select|approve|handoff] [workflow-slug] [args]"'
            @($front.Keys) | Should -Not -Contain 'context'
            @($front.Keys) | Should -Not -Contain 'agent'
        }
    }

    It 'places $ARGUMENTS in the Invocation Argument section of the Claude copy' {
        @(Get-SkillSection -Path '.claude/skills/ux-orchestrate/SKILL.md' -Heading '## Invocation Argument') | Should -Contain '$ARGUMENTS'
    }

    It 'keeps the .agents ux-orchestrate frontmatter to exactly name and description with no Invocation Argument section' {
        $path = '.agents/skills/ux-orchestrate/SKILL.md'

        @((Get-Frontmatter -Path $path).Keys) | Should -BeExactly @('name', 'description')
        @(Get-HeadingList -Line (Get-RepositoryLine -Path $path) -Prefix '##') | Should -Not -Contain '## Invocation Argument'
    }
}

Describe 'ux-brief contract in <Path>' -ForEach $script:BriefCopy {
    It 'carries the six ux-brief headings' {
        @(Get-HeadingList -Line (Get-RepositoryLine -Path $Path) -Prefix '##') | Should -BeExactly @(
            '## Application Audit', '## Interview Batches', '## Fact and Assumption Labels', '## Brief Content', '## No Invented Findings', '## Readiness for G1')
    }

    It '<Name>' -ForEach $script:BriefRow {
        Assert-LabelRow -Path $Path -Row $_
    }

    It 'lists the ten Brief Content rows in order' {
        $row = @(Get-TableRow -Path $Path -Heading '## Brief Content')

        @($row | Select-Object -Skip 1 | ForEach-Object { $_[0] }) | Should -BeExactly @(
            'Users and setting', 'Problem and outcomes', 'Priority tasks', 'Scope', 'Existing application', 'Information and content', 'Interaction constraints', 'Visual direction', 'Success and evidence', 'Delivery')
    }

    It 'carries the Area and Resolution columns in Brief Content' {
        $row = @(Get-TableRow -Path $Path -Heading '## Brief Content')
        $column = [array]::IndexOf($row[0], 'Resolution')

        $row[0] | Should -Contain 'Area'
        $column | Should -BeGreaterThan 0
        foreach ($entry in ($row | Select-Object -Skip 1)) { $entry[$column] | Should -MatchExactly '^(Resolved|Open)\b' -Because "the row $($entry[0]) is resolved or open" }
    }
}

Describe 'ux-design contract in <Path>' -ForEach $script:DesignCopy {
    It 'carries the six ux-design headings' {
        @(Get-HeadingList -Line (Get-RepositoryLine -Path $Path) -Prefix '##') | Should -BeExactly @(
            '## Structural Alternatives', '## Visual Alternatives', '## Revised and Combined Candidates', '## State and Interaction Coverage', '## Visual Evidence', '## Shared Visual Foundation Reuse')
    }

    It '<Name>' -ForEach $script:DesignRow {
        Assert-LabelRow -Path $Path -Row $_
    }
}

Describe 'ux-review contract in <Path>' -ForEach $script:ReviewCopy {
    It 'carries the five ux-review headings' {
        @(Get-HeadingList -Line (Get-RepositoryLine -Path $Path) -Prefix '##') | Should -BeExactly @(
            '## Review Independence', '## Findings', '## Blocking Findings and Readiness', '## Correction Materiality', '## No Approval Authority')
    }

    It '<Name>' -ForEach $script:ReviewRow {
        Assert-LabelRow -Path $Path -Row $_
    }
}

Describe 'UX skill contract shared by several skills' {
    It 'carries the four enforcement labels in <Section>' -ForEach $script:EnforcementRow {
        Assert-LabelOrder -Path $Path -Heading $Heading -Label $Label
    }

    It 'resolves every cited skill, agent, and repository path in <Skill> (<Root>)' -ForEach $script:AnyCopy {
        $token = @(Get-CodeToken -Path $Path)
        $missing = foreach ($value in $token) {
            if ($value -cmatch '^(\.agents|\.claude|\.codex|\.dev|\.github|artifacts|config|extensions|scripts|tests)/') {
                # Two kinds are skipped: a placeholder, and a file that a run creates.
                if ($value -match '[<*$]' -or $value -match '^(\.dev/ux|artifacts)/') { continue }
                # No physical .codex/lib folder exists; the publisher maps it to the shared resource folder.
                $target = $value -replace '^\.codex/lib/', 'extensions/drm-harness/resources/lib/'
                if (-not (Test-Path -LiteralPath (Join-Path $script:RepoRoot $target))) { $value }
            } elseif ($value -cmatch '^ux-[a-z-]+$' -and $script:PlannedName -cnotcontains $value -and -not (Test-Path -LiteralPath (Join-Path $script:RepoRoot ".agents/skills/$value"))) { $value }
        }

        @($missing) | Should -BeNullOrEmpty -Because "$Path cites only existing paths and planned names"
        @($token | Where-Object { $_ -cmatch '^ux-' }).Count | Should -BeGreaterThan 0
    }

    It 'names only functions of the merged UX libraries in <Skill> (<Root>)' -ForEach $script:AnyCopy {
        $defined = @(Get-ChildItem -LiteralPath (Join-Path $script:RepoRoot '.claude/lib/ux-workflow'), (Join-Path $script:RepoRoot '.claude/lib/ux-approval') -Filter '*.psm1' -File |
                Select-String -Pattern '^function ([A-Za-z]+-Ux[A-Za-z]+)' | ForEach-Object { $_.Matches[0].Groups[1].Value })

        @(Get-CodeToken -Path $Path | Where-Object { $_ -cmatch '^[A-Z][a-z]+-Ux[A-Za-z]+$' -and $defined -cnotcontains $_ }) | Should -BeNullOrEmpty
    }

    It 'directs no Skill tool call of ux-approve in <Skill> (<Root>)' -ForEach $script:AnyCopy {
        $line = Get-RepositoryLine -Path $Path
        $unit = (($line -join "`n") -split '\n\s*\n|\n(?=\s*- )') | Where-Object { $_.Contains('ux-approve') }

        @($unit | Where-Object { $_.Contains('Skill tool') -or $_.Contains('Skill(') }) | Should -BeNullOrEmpty
        @((Get-Frontmatter -Path $Path).Values | ForEach-Object { $_ } | Where-Object { $_.Contains('ux-approve') }) | Should -BeNullOrEmpty
    }
}

Describe 'UX agent contract' {
    It 'preloads exactly the phase skill for <Agent>' -ForEach $script:AgentRow {
        @((Get-Frontmatter -Path ".claude/agents/$Agent.md")['skills']) | Should -BeExactly @($Skill)
    }

    It 'preloads ux-approve in no UX agent' {
        foreach ($name in 'ux-brief-facilitator', 'ux-designer', 'ux-reviewer') {
            @((Get-Frontmatter -Path ".claude/agents/$name.md")['skills']) | Should -Not -Contain 'ux-approve'
            ((Get-RepositoryLine -Path ".codex/agents/$name.toml") -join "`n").Contains('.agents/skills/ux-approve/') | Should -BeFalse
        }
    }

    It 'declares memory project and no context or hooks key for <Agent>' -ForEach $script:AgentRow {
        $front = Get-Frontmatter -Path ".claude/agents/$Agent.md"

        $front['memory'] | Should -BeExactly 'project'
        @($front.Keys) | Should -BeExactly @('name', 'description', 'model', 'tools', 'skills', 'memory')
    }

    It 'declares the default model for <Agent>' -ForEach $script:AgentRow {
        (Get-Frontmatter -Path ".claude/agents/$Agent.md")['model'] | Should -BeExactly $Model
    }

    It 'holds exactly Read, Grep, Glob, Write, and Edit for ux-brief-facilitator' {
        @((Get-Frontmatter -Path '.claude/agents/ux-brief-facilitator.md')['tools']) | Should -BeExactly @('Read', 'Grep', 'Glob', 'Write', 'Edit')
    }

    It 'holds the five tools plus one capture-command Bash entry for ux-designer' {
        $tool = @((Get-Frontmatter -Path '.claude/agents/ux-designer.md')['tools'])

        $tool | Should -BeExactly @('Read', 'Grep', 'Glob', 'Write', 'Edit', 'Bash(pwsh -NoProfile -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 *)')
        @($tool | Where-Object { $_ -match 'penpot' }) | Should -BeNullOrEmpty
    }

    It 'holds exactly Read, Grep, Glob, and one .dev/ux Write entry for ux-reviewer' {
        @((Get-Frontmatter -Path '.claude/agents/ux-reviewer.md')['tools']) | Should -BeExactly @('Read', 'Grep', 'Glob', 'Write(/.dev/ux/**/review/**)')
    }

    It 'names the phase skill source in the Codex base file of <Agent>' -ForEach $script:AgentRow {
        $line = Get-RepositoryLine -Path ".codex/agents/$Agent.toml"

        @($line | Where-Object { $_.StartsWith('Use the following repo-local skill as the canonical workflow source') -and $_.Contains(".agents/skills/$Skill/SKILL.md") }).Count | Should -Be 1
        ($line -join "`n").Contains('.github/agents/') | Should -BeFalse
    }

    It 'ships the five Codex variants of <Agent>' -ForEach $script:AgentRow {
        foreach ($folder in '.codex/agents', 'extensions/drm-harness/resources/codex-and-agents-customizations/.codex/agents') {
            foreach ($suffix in '-c1', '-c2', '-c3', '-c3-elevated', '-c4') { Get-RepositoryLine -Path "$folder/$Agent$suffix.toml" | Should -Contain "name = `"$Agent$suffix`"" }
        }
    }

    It 'excludes the three UX agents from Get-ModelRoutingGatedAgent' {
        . (Join-Path $script:RepoRoot '.claude/hooks/enforce-model-routing-receipt.ps1')
        $gated = @(Get-ModelRoutingGatedAgent)

        $gated.Count | Should -BeGreaterThan 0
        foreach ($name in 'ux-brief-facilitator', 'ux-designer', 'ux-reviewer') { $gated | Should -Not -Contain $name }
    }
}

Describe 'UX Copilot surface' {
    It 'creates no .github skill, agent, or prompt file for the UX surfaces' {
        $found = foreach ($folder in '.github/skills', '.github/agents', '.github/prompts') {
            $full = Join-Path $script:RepoRoot $folder
            if (Test-Path -LiteralPath $full) { Get-ChildItem -LiteralPath $full -Filter 'ux-*' | ForEach-Object Name }
        }

        @($found) | Should -BeNullOrEmpty
    }

    It 'lists the Copilot consumers of the UX matrix entries' {
        $feature = (Get-RepositoryLine -Path 'config/harness-parity-matrix.json') -join "`n" | ConvertFrom-Json | ForEach-Object features
        $expected = [ordered]@{}
        foreach ($skill in 'ux-orchestrate', 'ux-brief', 'ux-design', 'ux-review') {
            $expected["claude:skill:$skill"] = @('claude-code', 'copilot-vscode', 'copilot-cli')
            $expected["codex:skill:$skill"] = @('codex', 'copilot-vscode', 'copilot-cli')
        }
        foreach ($agent in 'ux-brief-facilitator', 'ux-designer', 'ux-reviewer') { $expected["claude:agent:$agent"] = @('claude-code', 'copilot-vscode') }

        foreach ($id in $expected.Keys) { @($feature | Where-Object id -CEQ $id | ForEach-Object consumers) | Should -BeExactly $expected[$id] -Because "$id names its consumers" }
    }
}
