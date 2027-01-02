<#
    Shared case table for the preimplementation-gate behavioral parity test (issue #737,
    the remainder of issue #555). Data only: this file holds hashtable and array literals
    and no command. It is dot-sourced by enforce-orchestration-preimplementation-gate.Parity.Tests.ps1,
    once at discovery and once at run time.

    Every expected value was derived by reading the post-#732 gates, .claude/hooks and
    .codex/hooks, and each was confirmed by evaluating both gates. A row carries one Expected
    value that holds on both surfaces. A row whose expectation differs by surface also carries
    Surfaces (the per-surface expectation, keyed claude and codex) and Reason, and has a matching
    DeclaredDivergence entry.

    The string THROWS marks a call whose mandatory string parameter rejects an empty argument.
#>

$script:NotReadyCheckpoint = '{"issue-num":"","feature-folder":"","route_id":"","lifecycle_ready":false}'
$script:ReadyCheckpoint = '{"issue-num":"737","feature-folder":".dev/active/2026-09-27-x-737","route_id":"small","lifecycle_ready":true}'

$script:PathCases = @(
    @{ Name = 'a repository-relative implementation path'; Input = 'src/module/service.py'; Expected = $true }
    @{ Name = 'an absolute implementation path'; Input = '/home/user/repo/src/app.cs'; Expected = $true }
    @{ Name = 'a case-variant implementation path'; Input = 'SRC/Service.PY'; Expected = $true }
    @{ Name = 'a case-variant feature documentation path with a json extension'; Input = 'Docs/Features/Active/x/spec.json'; Expected = $true }
    @{ Name = 'a checkpoint file name'; Input = 'artifacts/orchestration/orchestrator-state.json'; Expected = $false }
    @{ Name = 'an absolute checkpoint file name'; Input = '/synthetic-worktrees/item-a/artifacts/orchestration/orchestrator-state.json'; Expected = $false }
    @{ Name = 'the UX run-state file name'; Input = 'artifacts/orchestration/ux-state.json'; Expected = $false }
    @{ Name = 'a feature documentation path'; Input = '.dev/active/2026-10-01-x-1/plan.md'; Expected = $false }
    @{ Name = 'an evidence path with a json extension'; Input = '.dev/active/x/evidence/qa-gates/result.json'; Expected = $false }
    @{ Name = 'a non-implementation extension'; Input = 'README.md'; Expected = $false }
    # Issue #1327, DD-15: the UX record path leg (AC-77 exempt forms, AC-78 paths that stay implementation paths).
    @{ Name = 'AC-77 the UX profile selection record'; Input = '.dev/ux/application-profile.json'; Expected = $false }
    @{ Name = 'AC-77 a UX approval record'; Input = '.dev/ux/fixture-flow/approvals/G1-1.json'; Expected = $false }
    @{ Name = 'AC-77 a UX approval manifest'; Input = '.dev/ux/fixture-flow/approvals/G4-12.manifest.json'; Expected = $false }
    @{ Name = 'AC-77 the UX profile selection record under an absolute prefix'; Input = '/synthetic-worktrees/fixture-item/.dev/ux/application-profile.json'; Expected = $false }
    @{ Name = 'AC-77 a UX approval record under an absolute prefix'; Input = '/synthetic-worktrees/fixture-item/.dev/ux/fixture-flow/approvals/G1-1.json'; Expected = $false }
    @{ Name = 'AC-77 a UX approval manifest under an absolute prefix'; Input = '/synthetic-worktrees/fixture-item/.dev/ux/fixture-flow/approvals/G4-12.manifest.json'; Expected = $false }
    @{ Name = 'AC-78 a code file directly under .dev/ux'; Input = '.dev/ux/fixture-tool.ps1'; Expected = $true }
    @{ Name = 'AC-78 a code file in an approvals folder'; Input = '.dev/ux/fixture-flow/approvals/G1-1.ps1'; Expected = $true }
    @{ Name = 'AC-78 a code file in a UX evidence folder'; Input = '.dev/ux/fixture-flow/evidence/fixture-capture.js'; Expected = $true }
    @{ Name = 'AC-78 an unknown JSON name directly under .dev/ux'; Input = '.dev/ux/fixture-other.json'; Expected = $true }
    @{ Name = 'AC-78 an unknown JSON name in a workflow folder'; Input = '.dev/ux/fixture-flow/fixture-notes.json'; Expected = $true }
    @{ Name = 'AC-78 an unknown JSON name in an approvals folder'; Input = '.dev/ux/fixture-flow/approvals/fixture-notes.json'; Expected = $true }
    @{ Name = 'AC-78 an unknown JSON name in a UX evidence folder'; Input = '.dev/ux/fixture-flow/evidence/fixture-data.json'; Expected = $true }
    @{ Name = 'AC-78 the look-alike folder .dev/uxx'; Input = '.dev/uxx/application-profile.json'; Expected = $true }
    @{ Name = 'AC-78 the look-alike folder .dev/ux-old'; Input = '.dev/ux-old/application-profile.json'; Expected = $true }
    @{ Name = 'AC-78 the look-alike folder x.dev/ux'; Input = 'x.dev/ux/application-profile.json'; Expected = $true }
    @{ Name = 'AC-78 the look-alike folder dev/ux'; Input = 'dev/ux/application-profile.json'; Expected = $true }
    @{ Name = 'AC-78 a .. segment before the .dev/ux segments'; Input = 'fixture/../.dev/ux/application-profile.json'; Expected = $true }
    @{ Name = 'AC-78 a .. segment inside the .dev/ux segments'; Input = '.dev/ux/../ux/application-profile.json'; Expected = $true }
    @{ Name = 'AC-78 a .. segment after the .dev/ux segments'; Input = '.dev/ux/fixture-flow/approvals/../approvals/G1-1.json'; Expected = $true }
    @{ Name = 'AC-78 the slug Fixture-Flow'; Input = '.dev/ux/Fixture-Flow/approvals/G1-1.json'; Expected = $true }
    @{ Name = 'AC-78 the slug fixture_flow'; Input = '.dev/ux/fixture_flow/approvals/G1-1.json'; Expected = $true }
    @{ Name = 'AC-78 the slug fixture--flow'; Input = '.dev/ux/fixture--flow/approvals/G1-1.json'; Expected = $true }
    @{ Name = 'AC-78 the slug -fixture'; Input = '.dev/ux/-fixture/approvals/G1-1.json'; Expected = $true }
    @{ Name = 'AC-78 the record file name G5-1.json'; Input = '.dev/ux/fixture-flow/approvals/G5-1.json'; Expected = $true }
    @{ Name = 'AC-78 the record file name G1-0.json'; Input = '.dev/ux/fixture-flow/approvals/G1-0.json'; Expected = $true }
    @{ Name = 'AC-78 the record file name G1-01.json'; Input = '.dev/ux/fixture-flow/approvals/G1-01.json'; Expected = $true }
    @{ Name = 'AC-78 the record file name G1.json'; Input = '.dev/ux/fixture-flow/approvals/G1.json'; Expected = $true }
    @{ Name = 'AC-78 an extra folder level before approvals'; Input = '.dev/ux/fixture-flow/fixture-sub/approvals/G1-1.json'; Expected = $true }
    @{ Name = 'AC-78 the case variant .dev/UX'; Input = '.dev/UX/application-profile.json'; Expected = $true }
    @{ Name = 'AC-78 the case variant Application-Profile.json'; Input = '.dev/ux/Application-Profile.json'; Expected = $true }
    @{ Name = 'AC-78 a doubled manifest suffix'; Input = '.dev/ux/fixture-flow/approvals/G1-1.manifest.manifest.json'; Expected = $true }
    # Issue #1391: the handoff input of a workflow is the only admitted file of its folder.
    @{ Name = '#1391 the UX handoff input'; Input = '.dev/ux/fixture-flow/handoff/handoff-input.json'; Expected = $false }
    @{ Name = '#1391 the UX handoff input under an absolute prefix'; Input = '/synthetic-worktrees/fixture-item/.dev/ux/fixture-flow/handoff/handoff-input.json'; Expected = $false }
    @{ Name = '#1391 the handoff citations file'; Input = '.dev/ux/fixture-flow/handoff/handoff-citations.json'; Expected = $true }
    @{ Name = '#1391 another file name in the handoff folder'; Input = '.dev/ux/fixture-flow/handoff/fixture-notes.json'; Expected = $true }
    @{ Name = '#1391 the handoff input with another extension'; Input = '.dev/ux/fixture-flow/handoff/handoff-input.yaml'; Expected = $true }
    @{ Name = '#1391 a case variant of the handoff input name'; Input = '.dev/ux/fixture-flow/handoff/Handoff-Input.json'; Expected = $true }
    @{ Name = '#1391 a case variant of the handoff folder'; Input = '.dev/ux/fixture-flow/Handoff/handoff-input.json'; Expected = $true }
    @{ Name = '#1391 a handoff input under a slug that is not kebab-case'; Input = '.dev/ux/fixture_flow/handoff/handoff-input.json'; Expected = $true }
    @{ Name = '#1391 a handoff input with an extra folder level'; Input = '.dev/ux/fixture-flow/handoff/fixture-sub/handoff-input.json'; Expected = $true }
    @{ Name = '#1391 a handoff input with a .. segment'; Input = '.dev/ux/fixture-flow/handoff/../handoff/handoff-input.json'; Expected = $true }
    @{ Name = 'an empty string'; Input = ''; Expected = 'THROWS' }
)

$script:CommandCases = @(
    @{ Name = 'a write redirect'; Input = 'echo hi > src/x.py'; Expected = $false }
    @{ Name = 'a git add of an implementation path'; Input = 'git add src/app.ps1'; Expected = $true }
    @{ Name = 'a read-only git log'; Input = 'git log --oneline -5'; Expected = $false }
    @{ Name = 'git status'; Input = 'git status'; Expected = $false }
    @{ Name = 'a formatter invocation through poetry'; Input = 'poetry run black src/'; Expected = $true }
    @{ Name = 'a formatter invocation through npx'; Input = 'npx prettier --check .'; Expected = $true }
    @{ Name = 'a documentation-only git commit'; Input = 'git commit -m x -- .dev/active/x/plan.md'; Expected = $false }
    @{ Name = 'a read-only file listing'; Input = 'Get-Content README.md'; Expected = $false }
    @{ Name = 'an empty string'; Input = ''; Expected = 'THROWS' }
    # Issue #1327, DD-15 (AC-80): staging and committing a UX record stay implementation commands.
    @{ Name = 'AC-80 git add of the UX profile selection record'; Input = 'git add .dev/ux/application-profile.json'; Expected = $true }
    @{ Name = 'AC-80 git add of a UX approval record'; Input = 'git add .dev/ux/fixture-flow/approvals/G1-1.json'; Expected = $true }
    @{ Name = 'AC-80 git commit of a UX approval record'; Input = 'git commit -m fixture -- .dev/ux/fixture-flow/approvals/G1-1.json'; Expected = $true }
    @{ Name = '#1391 git add of the UX handoff input'; Input = 'git add .dev/ux/fixture-flow/handoff/handoff-input.json'; Expected = $true }
    @{ Name = '#1391 git commit of the UX handoff input'; Input = 'git commit -m fixture -- .dev/ux/fixture-flow/handoff/handoff-input.json'; Expected = $true }
)

$script:DelegationCases = @(
    @{
        Name     = 'a delegation to an implementation agent'
        Input    = @{ subagent_type = 'atomic-executor'; prompt = 'Implement the change.' }
        Expected = @{ Preparation = $false; Implementation = $true }
    }
    @{
        Name     = 'a delegation to a preparation orchestrator'
        Input    = @{ subagent_type = 'orchestrator'; prompt = 'Preparation mode: true. route_id: preparation.' }
        Expected = @{ Preparation = $true; Implementation = $false }
    }
    @{
        Name     = 'a delegation to an orchestrator that is not in preparation mode'
        Input    = @{ subagent_type = 'orchestrator'; prompt = 'Run the item.' }
        Expected = @{ Preparation = $false; Implementation = $true }
    }
    @{
        Name     = 'a delegation to a non-implementation agent'
        Input    = @{ subagent_type = 'atomic-planner'; prompt = 'Plan it.' }
        Expected = @{ Preparation = $false; Implementation = $false }
    }
    @{
        Name     = 'a non-delegation tool input'
        Input    = @{ command = 'git status' }
        Expected = @{ Preparation = $false; Implementation = $false }
    }
    @{
        Name     = 'an empty input'
        Input    = $null
        Expected = @{ Preparation = $false; Implementation = $false }
    }
    @{
        Name     = 'an orchestrator subagent type padded with whitespace'
        Input    = @{ subagent_type = ' orchestrator '; prompt = 'Run the item.' }
        Expected = @{ Preparation = $false; Implementation = $false }
        Surfaces = @{
            claude = @{ Preparation = $false; Implementation = $false }
            codex  = @{ Preparation = $false; Implementation = $true }
        }
        Reason   = 'The Codex reader trims field values and the Claude reader does not, so a padded subagent type is an orchestrator only on the Codex surface (documented above Test-ImplementationDelegation in the Codex gate).'
    }
)

$script:ReadinessCases = @(
    @{ Name = 'a ready checkpoint'; Raw = '{"issue-num":"737","feature-folder":".dev/active/x","route_id":"small","lifecycle_ready":true}'; Expected = $true }
    @{ Name = 'a ready checkpoint that names its route as path_selected'; Raw = '{"issue-num":"737","feature-folder":".dev/active/x","path_selected":"small","lifecycle_ready":true}'; Expected = $true }
    @{ Name = 'a not-ready checkpoint'; Raw = '{"issue-num":"737","feature-folder":".dev/active/x","route_id":"small","lifecycle_ready":false}'; Expected = $false }
    @{ Name = 'an empty checkpoint object'; Raw = '{}'; Expected = $false }
    @{ Name = 'an empty checkpoint text'; Raw = ''; Expected = $false }
    @{ Name = 'a checkpoint whose feature folder is outside the active tree'; Raw = '{"issue-num":"737","feature-folder":"elsewhere/x","route_id":"small","lifecycle_ready":true}'; Expected = $false }
    @{ Name = 'an unparseable checkpoint'; Raw = '{not-json'; Expected = $false }
    # Issue #1010: lifecycle_ready counts as ready only when it is the JSON boolean true.
    @{ Name = 'a checkpoint whose lifecycle_ready is the string false'; Raw = '{"issue-num":"737","feature-folder":".dev/active/x","route_id":"small","lifecycle_ready":"false"}'; Expected = $false }
    @{ Name = 'a checkpoint whose lifecycle_ready is the string true'; Raw = '{"issue-num":"737","feature-folder":".dev/active/x","route_id":"small","lifecycle_ready":"true"}'; Expected = $false }
    @{ Name = 'a checkpoint whose lifecycle_ready is the number 1'; Raw = '{"issue-num":"737","feature-folder":".dev/active/x","route_id":"small","lifecycle_ready":1}'; Expected = $false }
    @{ Name = 'a checkpoint whose lifecycle_ready is null'; Raw = '{"issue-num":"737","feature-folder":".dev/active/x","route_id":"small","lifecycle_ready":null}'; Expected = $false }
)

$script:DecisionCases = @(
    @{
        Name       = 'allow for a documentation path'
        Kind       = 'file_path'
        Fields     = @{ file_path = '.dev/active/x/plan.md' }
        Checkpoint = $script:NotReadyCheckpoint
        Expected   = 'allow'
    }
    @{
        Name       = 'block for an implementation path with a not-ready checkpoint'
        Kind       = 'file_path'
        Fields     = @{ file_path = 'src/service.py' }
        Checkpoint = $script:NotReadyCheckpoint
        Expected   = 'deny'
    }
    @{
        Name       = 'allow for an implementation path with a ready checkpoint'
        Kind       = 'file_path'
        Fields     = @{ file_path = 'src/service.py' }
        Checkpoint = $script:ReadyCheckpoint
        Expected   = 'allow'
    }
    @{
        Name       = 'allow for an empty input'
        Kind       = 'empty'
        Fields     = @{}
        Checkpoint = $script:NotReadyCheckpoint
        Expected   = 'allow'
        Surfaces   = @{ claude = 'deny'; codex = 'allow' }
        Reason     = 'The Claude gate fails closed on an envelope it cannot read, and the Codex gate allows an empty mapped tool input.'
    }
    @{
        Name       = 'allow for a preparation orchestrator delegation'
        Kind       = 'agent'
        Fields     = @{ subagent_type = 'orchestrator'; prompt = 'Preparation mode: true. route_id: preparation.' }
        Checkpoint = $script:NotReadyCheckpoint
        Expected   = 'allow'
    }
    @{
        Name       = 'block for an implementation agent delegation with a not-ready checkpoint'
        Kind       = 'agent'
        Fields     = @{ subagent_type = 'atomic-executor'; prompt = 'Implement the change.' }
        Checkpoint = $script:NotReadyCheckpoint
        Expected   = 'deny'
    }
)

$script:DeclaredDivergence = @(
    @{
        Table  = 'DelegationCases'
        Name   = 'an orchestrator subagent type padded with whitespace'
        Reason = 'The Codex reader trims field values and the Claude reader does not.'
    }
    @{
        Table  = 'DecisionCases'
        Name   = 'allow for an empty input'
        Reason = 'The Claude gate fails closed on an unreadable envelope; the Codex gate allows an empty mapped tool input.'
    }
)

# Function names defined in the two canonical gate files (the P7-T1 inventory). A function in
# a gate file that is in neither the shared set nor that gate's own set is an undeclared addition.
$script:SharedGateFunction = @(
    'ConvertFrom-CheckpointJson'
    'Get-OrchestrationPreimplementationGateAllowDecision'
    'Get-OrchestrationPreimplementationGateBlockDecision'
    'Get-StringProperty'
    'Invoke-OrchestrationPreimplementationGateDecision'
    'Test-FeatureDocumentationOrEvidencePath'
    'Test-ImplementationCommand'
    'Test-ImplementationDelegation'
    'Test-ImplementationPath'
    'Test-OrchestrationReady'
    'Test-PreparationModeDelegation'
)
$script:ClaudeOnlyGateFunction = @(
    'Invoke-OrchestrationPreimplementationGateEntryPoint'
)
$script:CodexOnlyGateFunction = @(
    # Get-CheckpointContent moved to the Codex -epic-scope file under issue #1010.
    # Get-OrchestrationModeDenyReason moved to the Codex -epic-scope file under issue #1188.
)
