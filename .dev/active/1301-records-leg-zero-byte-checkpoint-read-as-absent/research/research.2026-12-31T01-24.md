# Research: records-only model-routing leg reads a zero-byte checkpoint as absent (Issue #1301)

Timestamp: 2026-12-31T01-24
Mode: preparation, full-bug
Method: static reading only (no commands run). Every claim below cites a file and symbol read in this session, or is marked UNVERIFIED.

## Critical Finding Up Front: the stated mechanism is UNVERIFIED and may be wrong

1. The defect text is present on the current tree. `Get-ModelRoutingRecordsOnlyFileText` in `.claude/hooks/enforce-model-routing-receipt-records.ps1` still ends with `return [string](Get-Content -LiteralPath $Path -Raw -ErrorAction Stop)`, and the bundle copy under `extensions/drm-harness/resources/claude-customizations/.claude/hooks/` shows the same function at the same position. Nothing on this tree fixes it.
2. The claim that `[string]` of an empty read yields `$null` is not established by anything I could read. My understanding of PowerShell is that a `[string]` cast of `$null` or of an empty pipeline result yields `''`, not `$null` (for example `[string]$null -eq ''`). If that holds, the shipped reader already returns `''` for a zero-byte file, `$null -ne ''` is true, and the root checkpoint gives `CHECKPOINT_PRESENT` today, which would make finding D1 of `remediation-inputs.2026-12-10T21-47.md` a false positive.
   - Evidence available: upstream PowerShell issue #3911 (title: "Get-Content -Raw should always return a string, and should therefore return the empty string for zero-byte (empty) files"; reported on v6.0.0-beta.1 that `-Raw` yields no output; closed 2024-03-03 by the stale bot, no fix version stated). That supports only "bare `Get-Content -Raw` emits nothing", not the cast behavior.
   - In-repo evidence of the bare form being the hazard: `Get-OrchestrationRecordsOnlyCheckpointText` (preimplementation leg) documents separating "absent ($null)" from "an existing empty file or a $null seam result (both '')"; the epic-scope `Get-CheckpointContent` is a bare `return Get-Content -Raw`. Neither wraps the call in `[string]`.
   - Repo idiom for the correct form: `Get-CheckpointFileContent` in `.claude/hooks/enforce-completion-consistency.ps1` does `$text = Get-Content ... -Raw -ErrorAction Stop; if ($null -eq $text) { return '' }; return [string]$text`, and states "An existing empty file yields an empty string, never $null".
3. Required action for the orchestrator (it has Bash; the researcher does not): before planning the fail-before proof, run one scratch `.sh` launcher that invokes `pwsh` to print the result of `$r = & { return [string](& {}) }; $null -eq $r` and of the real function against a zero-byte path under SCRATCH (a scratch file outside the repo is not a test temp file). Record the outcome in `evidence/baseline/`.
   - If the reader returns `$null` today: the defect is real and the reader row of the new tests is the fail-before proof.
   - If it already returns `''`: the issue's mechanism is false; the fix becomes a defensive explicit-null form plus regression rows, the reader row cannot fail before the fix, and a `fail-before-exception.<timestamp>.md` under `evidence/regression-testing/` is required (`WhyFailingRunImpossible` plus an absence-of-defect proof). The issue's remaining deliverables (AC re-verification, mirror, CR-5) are unaffected.
4. The fix recommended below is correct under both outcomes because it does not rely on the cast: it tests for `$null` explicitly after the read.

## 1. Callers and `$null` decisions

`Get-ModelRoutingRecordsOnlyFileText -Path` has exactly one reference besides its definition: the default value of the `-CheckpointTextReader` scriptblock parameter of `Get-ModelRoutingRecordsOnlyDecision` (`{ param([string] $Path) Get-ModelRoutingRecordsOnlyFileText -Path $Path }`). Grep of the tree (excluding `.dev/`) finds the symbol only in the branch file, its bundle copy, and `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1`. That reader reaches two decisions:

- Root checkpoint check: `Get-ModelRoutingRecordsOnlyDecision` calls `& $CheckpointTextReader "$root/$([string]@($script:RecordsOnlyCheckpointRelativePath)[0])"` (the `orchestrator-state.json` path from `hook-records-only-context.ps1`). `if ($null -ne $checkpointText)` returns `CHECKPOINT_PRESENT`. A `$null` result continues to the diff checks, so a zero-byte root checkpoint read as `$null` lets `Agent(pr-author)` through. A reader exception returns `FOLDER_UNRESOLVED`. Only the single `orchestrator-state.json` file is read here, not the epic and parallel files.
- Other-live-worktree scan: `Get-RecordsOnlyFolderDecision` (shared classifier `hook-records-only-context.ps1`) passes the same reader through. For each live non-prunable root from `ConvertFrom-RecordsOnlyWorktreeList` and for each of the three `$script:RecordsOnlyCheckpointRelativePath` files it runs `$text = & $CheckpointTextReader ...; if ($null -eq $text) { continue }`, then `Test-RecordsOnlyFolderOpen`. A `$null` skips the file; a string (including `''`) reaches `Test-RecordsOnlyFolderOpen`, where `ConvertFrom-Json` of empty text either throws (caught, returns open) or yields a non-object (`-isnot [PSCustomObject]`, returns open). Either way `''` holds every candidate folder open, giving `FOLDER_OPEN`. The scan runs only when a follow-up folder candidate exists (folder on `origin/main` or under `completed/`).

## 2. Other readers added by #1296

- `hook-records-only-context.ps1`: pure, no I/O (header: "Pure: the file performs no I/O"). `Test-RecordsOnlyFolderOpen` treats empty or non-JSON text as open. No misread.
- `enforce-orchestration-preimplementation-gate-records.ps1` (same text in `.claude/hooks/`, `.codex/hooks/`, two bundles): no `[string](Get-Content ...)`. Its default reader `Get-OrchestrationRecordsOnlyCheckpointText` calls `Get-CheckpointContent` (returns `''` for an absent path, bare `Get-Content -Raw` otherwise) and then: non-empty text returned; `$null -ne $text -and -not (Test-Path -LiteralPath $Path -PathType Leaf)` returns `$null`; otherwise `''`. So a zero-byte file gives `''` (present) and an absent file gives `$null`. `Test-OrchestrationRecordsOnlyCheckpointPresent` is `$null -ne (& $Reader $Path)`, so a zero-byte root checkpoint declines the leg. `Get-RecordsOnlyFolderDecision` then holds the folder open (section 1). No misread; this is why the issue says the preimplementation receipt leg gives `FOLDER_OPEN` for the same state: its adapter was written to separate "absent" from "empty or `$null` seam result", while the model-routing reader collapses both onto `$null` only if the cast yields `$null` (see Critical Finding).
- No other `Get-Content ... -Raw` in the three records files. Repo-wide `[string](Get-Content ... -Raw)` hits relevant to records: only the model-routing leg (test parity helpers read files for byte comparison, unrelated).
- `Get-ModelRoutingCheckpoint` in `.claude/hooks/enforce-model-routing-receipt.ps1` (the gate's own reader) returns `$null` for a missing or unparseable file, so a zero-byte checkpoint makes the gate treat the delegation as checkpoint-free and call the records leg (`Get-ModelRoutingRecordsOnlyDecision`). This is the entry path of the defect; it needs no change (AC-10 relies on the leg itself declining).
- Codex has no model-routing records leg and no `enforce-model-routing-receipt-records.ps1` copy (glob finds only Claude and Claude bundle paths).

## 3. Mirrors and pinning tests

Affected production file `.claude/hooks/enforce-model-routing-receipt-records.ps1`:
- Bundle copy: `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1`. Listed in `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` (`.claude/hooks/enforce-model-routing-receipt-records.ps1`). No `.codex/hooks` copy and no codex bundle copy exist.
- Pins: `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1` (row `Leaf = 'enforce-model-routing-receipt-records.ps1'` for byte identity of the bundle copy; a `core.json` listing count check; a guarded-load and line-count check that reads the file's text). The Python resource contracts `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `test_push_down_claude_pack_manifest_completeness.py`, and `test_push_down_pack_manifest_dependency_closure.py` pin existence, equal text, manifest listing, and `$PSScriptRoot` dependency closure (named in the `execution-environment` brief, `## Contract Tests That Pin Mirrored Files`). No new file or dependency is added, so manifests do not change.
- Unaffected: `hook-records-only-context.ps1` and `enforce-orchestration-preimplementation-gate-records.ps1` (no edit), their parity tests.
- Not verified: the exact content of the parity test's header-text assertions on the delegation file (it reads `.claude/hooks/enforce-model-routing-receipt-records.ps1` for guarded-load tokens and a line count). An edit that adds roughly 5 lines will not matter unless a hard line bound is asserted; the executor must run the parity suite.

## 4. Existing tests and seams

`tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` (Pester 5+, no files, synthetic root `/synthetic-worktrees/records-item`):
- Describe 1 (`model-routing gate records-only delegation leg (#1296)`), `BeforeEach` runs `Set-RecordsRoutingFixture`, which registers `Mock Get-ModelRoutingRecordsOnlyFileText { $null }` and mocks `Invoke-DocsOnlyGitExe` by `$GitArgs[0]` (`symbolic-ref`, `diff`, `ls-tree`, `worktree`). The FOLDER_OPEN row re-mocks the function to return a JSON string for the other worktree's `.../other-item/artifacts/orchestration/orchestrator-state.json` only. Function-row tests inject `-GitInvoker` and `-CheckpointTextReader` scriptblocks directly (`Checkpoint` = absent/throws/present).
- Describe 2 (`model-routing records-only file-text seam (#1296)`) calls the real function on a committed file (the leg file itself) and on a non-existent sibling; it asserts text matches `Get-ModelRoutingRecordsOnlyDecision` and the missing result `-BeNullOrEmpty`. It creates no file. It keeps passing after the fix (non-empty read and absent path are unchanged). Its `-BeNullOrEmpty` on the missing path does not distinguish `$null` from `''`; tighten it to `($null -eq $missing)`.
- No existing test asserts reader behavior for an empty read, so no existing assertion needs to change. Mocks of the function in Describe 1 stay (remediation input, item 3).

How a new test exercises the real function on "present file whose read emits nothing", no temp file:
- Put the new rows in a Describe that does not register the function mock (Describe 2 or a new Describe), because Pester cannot un-mock the function inside Describe 1.
- `Mock Test-Path { $true } -ParameterFilter { $LiteralPath -ceq '/synthetic-worktrees/zero-byte/artifacts/orchestration/orchestrator-state.json' -and $PathType -eq 'Leaf' }` and `Mock Get-Content { } -ParameterFilter { $LiteralPath -ceq '<same path>' }`. A no-output mock reproduces what a zero-byte read emits. Unmatched calls fall through to the real cmdlets.
- Reader row: `$result = Get-ModelRoutingRecordsOnlyFileText -Path <synthetic>`; assert `($null -eq $result) | Should -BeFalse`, `($result -is [string]) | Should -BeTrue`, `$result.Length | Should -Be 0`. Do not use `-BeNullOrEmpty` (passes for both outcomes).
- Companion rows: absent (`Test-Path` mock `$false`) gives `$null`; non-empty read returns the text; a throwing `Get-Content` mock still throws (`-ErrorAction Stop` preserved).
- Root row: call `Get-ModelRoutingRecordsOnlyDecision -PromptText $script:Prompt -WorktreeRoot '/synthetic-worktrees/zero-byte'` with an injected `-GitInvoker` (head/diff scriptblock as in the function rows) and no `-CheckpointTextReader`, so the default reader runs against the mocked cmdlets; assert `DenySuffix -BeLike '* RECORDS_ONLY_DELEGATION_CHECKPOINT_PRESENT: *'`.
- Other-worktree row: same call with a `-WorktreeListReader` returning the `$script:Listing` text, a `-GitInvoker` whose `ls-tree` result lists `$script:Folder` and whose diff is an `A` entry under `$script:Folder/notes.md`, `Test-Path` true and `Get-Content` empty only for `/synthetic-worktrees/other-item/artifacts/orchestration/orchestrator-state.json` (other candidate paths absent); assert `FOLDER_OPEN`.
- Cmdlet-mock hazards: mock signatures come from the real cmdlet (no hand-written param block), so parity holds; `Mock Test-Path` and `Mock Get-Content` need `-ParameterFilter` so Pester and the helper `EpicStateIsolation.Baseline.Helpers.ps1` calls are unaffected; the file must stay Linux-safe (forward slashes, no drive letters, `Join-Path`), as the Linux hook-suite job requires (`## CI-Only Failure Classes`).
- Alternative rejected: a committed zero-byte fixture file read for real, as in `tests/scripts/claude-hooks/enforce-completion-consistency.DefaultReader.Tests.ps1` (`shared/item-own-empty/artifacts/orchestration/orchestrator-state.json`). It is policy-compatible (committed, not created at test time) but adds a fixture and git can normalize empty files poorly across tooling; mocks are lighter and consistent with the issue text.

## 5. #1296 acceptance criteria (`.dev/active/1296-records-only-changes-blocked-by-gates/spec.md`)

- AC-7: "A folder held by a live non-prunable item, epic, or parallel checkpoint that is not terminal, or by an unparseable live checkpoint, is denied with `RECORDS_ONLY_FOLDER_OPEN` by the preimplementation and model-routing legs." A zero-byte checkpoint is an unparseable live checkpoint; the new other-worktree row proves the model-routing leg denies it.
- AC-10: "When a checkpoint file exists at the resolved root, the records legs do not decide, and the existing allow or deny outcome and text are unchanged." A zero-byte root checkpoint is an existing file; the new root row proves `CHECKPOINT_PRESENT`.
- Both are `[x]` in the spec and `remediation-inputs.2026-12-10T21-47.md` requires them to return to unmarked until verified and be marked again afterward. Re-verification: the new rows plus the full existing records suites (`enforce-model-routing-receipt.RecordsLeg.Tests.ps1`, `enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1`, the Claude and Codex gate records-leg suites). The remediation input says the 1296 spec marks are touched; whether that edit belongs to this feature is a planner decision (see Scope).

## 6. CR-5 documentation correction

Text omitting R5 (research notes `.dev/research/`, `docs/research/` `.md` notes, admitted as R5 in `hook-records-only-context.ps1`):
- Orchestrator-state rule: source `scripts/harness-generation/sources/rules/orchestrator-state.md`, section marker `<!-- harness-section: records-only-legs-issue-1296 -->`, heading `## Records-Only Legs (issue #1296)`, first paragraph (the list of admitted records). Generated targets: `.claude/rules/orchestrator-state.md`, its claude bundle copy, `.agents/skills/orchestrator-state/SKILL.md`, its codex-and-agents bundle copy (the four paths `records-only-route-skill-contract.Tests.ps1` pins as `RuleRows`).
- Brief: `.agents/skills/execution-environment/SKILL.md` is the source (parity matrix `generated_from` for `.claude/skills/execution-environment/SKILL.md`); copies are `.claude/skills/...` (generated), and the two bundle copies. Bullet `Records-only legs (#1296)` under `## Hook Execution Context`.
- pr-author: source `.agents/skills/pr-author/SKILL.md` (matrix `generated_from`); `.claude/skills/pr-author/SKILL.md` generated; two bundle copies. Section `## Checkpoint-Free Records Delegation (issue #1296)`, precondition 2.
- `feature-promotion-lifecycle` already states R5 (its pinned token list includes `.dev/research/`, `docs/research/`, `(R5)`), so it needs no edit.
- Ledger entry 0017: `.dev/engineering/process-reductions/0017-epic-fast-mode.md` (Issue #1246). Its `### Revert Block` regions for `scripts/harness-generation/sources/rules/orchestrator-state.md` are the `<!-- harness-section: epic-fast-mode-issue-1246 -->` section, the `enforcement` list bullets for #1233 and #1246 (before `<!-- harness-section: head-2 -->`), and the `orchestrator-state.json` section list; for `execution-environment` they are the child-CI opt-out, fast-mode MCP, fast-mode CI, regeneration/additive-index, and contract-test bullets. A grep of the entry for `records-only`, `Records-only`, `pr-author/SKILL`, and `R5` returns nothing, so the records-only paragraph, the `Records-only legs (#1296)` bullet, and the pr-author section are outside every recorded region. Chain tests: `tests/scripts/dev-tools/ProcessReductionLedger.Tests.ps1`, `ProcessReductionChain.Tests.ps1`, `scripts/dev-tools/ProcessReductionLedger.psm1` read ledger entries; run them if any ledger-listed file is edited.
- Pinned by: `tests/scripts/claude-runtime/records-only-route-skill-contract.Tests.ps1` (token lists `BriefTokens`, `RuleTokens`, and the pr-author tokens by heading; `LifecycleTokens` already includes the R5 markers) and `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` (generated targets equal the rendering of their sources). Also the four-copy byte-identity of the brief (`## Purpose and Maintenance`).
- Recommendation: defer CR-5 to a separate follow-up, not part of this bug's minimum fix. Reasons: it is Markdown-only and optional per both the issue and the remediation input; it touches about 13 generated or mirrored files across three generator-owned surfaces; it needs the generator and its repo gate; it brings in the 0017 ledger and chain tests and the `Mirror parity` risk for the four-copy brief; and it adds no behavior. If the planner includes it, keep it a separate, last phase after the hook fix passes, add only a clause naming the R5 research notes inside the three records-only passages, and re-run `Invoke-HarnessGeneration.ps1` and the three suites above.

## 7. Is the defect still present?

The code is unchanged from the #1296 merge (`[string](Get-Content ... -Raw ...)` is still the last line of the function), so the fix has not been applied. Whether the defect is observable depends on the cast behavior described in Critical Finding; I could not run the function. Not fixed: the unproven mechanism is the open question.

## 8. Batch budget

- Production PowerShell files touched: 2 (`.claude/hooks/enforce-model-routing-receipt-records.ps1` and its claude bundle copy). Bundle copies count (`## Batch Budget` of the brief). Below the direct-mode cap of 3 distinct files, so no `POWERSHELL_LARGE_PATH_REQUIRED`.
- Test files do not count: `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` (one file; about 250 lines now, well under the file-size tiers).
- Markdown edits (CR-5, spec AC marks) do not count.

### Numeric Derivation Evidence

This count is a planning budget, not an approved `spec.md` acceptance criterion, but is derived with two independent methods for completeness.
- Complete Family: production PowerShell files that must change to alter the function `Get-ModelRoutingRecordsOnlyFileText`.
- Exhaustive Search Scope: whole worktree excluding `.dev/`.
- Inclusion Rules: any `.ps1` that defines the function or is a byte-identical mirror pinned by the parity or resource contract tests.
- Exclusion Rules: test files, Markdown, files that only call the function through a seam.
- Primary Search Strategy or Query Expression: Grep for `Get-ModelRoutingRecordsOnlyFileText` across the worktree excluding `.dev/`.
- Primary Member Set: `.claude/hooks/enforce-model-routing-receipt-records.ps1`, `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1` (definition and default-reader sites), plus the test file (excluded).
- Primary Count: 2.
- Cross-check Search Strategy or Query Expression: Grep for the file name `enforce-model-routing-receipt-records` across the worktree excluding `.dev/`, then keep `.ps1` paths that are the file itself.
- Cross-check Member Set: the same two `.ps1` paths (other hits are `core.json`, the brief copies, the parity test, `enforce-model-routing-receipt.ps1` which dot-sources it and is not edited, and `hook-records-only-context.ps1` header text; none is edited).
- Cross-check Count: 2.
- Member-set Comparison: equal after normalizing to repository-relative paths.

## Behavior Semantics (target)

- Reader contract: absent leaf gives `$null`; present empty leaf gives `''`; present non-empty gives its text; a read error throws (`-ErrorAction Stop` kept).
- Decisions: any non-`$null` reader result at the root gives `CHECKPOINT_PRESENT`; any non-`$null` result for another live worktree is evaluated by `Test-RecordsOnlyFolderOpen`, where `''` holds the folder open. Both callers' `$null` checks stay as they are.
- Ordering: unchanged (root check precedes the diff checks; the other-worktree scan only runs for follow-up candidates).

## Candidate Approaches

1. Explicit null check in the reader (recommended): `$text = Get-Content -LiteralPath $Path -Raw -ErrorAction Stop; if ($null -eq $text) { return '' }; return [string]$text`. Matches the repo idiom of `Get-CheckpointFileContent`; correct whether or not the cast yields `$null`; no caller change; two files.
2. Change both callers to use `Test-Path` themselves. Rejected: spreads the file-existence decision into the shared classifier (Claude, Codex, and bundle copies), widening the batch budget and parity surface.
3. Read through `[System.IO.File]::ReadAllText`. Rejected: leaves the repository idiom and changes encoding and error behavior for no gain.

## Testing Implications

- New rows in `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1` as in section 4: reader (empty, absent, non-empty, throwing), root `CHECKPOINT_PRESENT`, other-worktree `FOLDER_OPEN`; tighten the existing `$missing` assertion to `$null -eq`.
- Run the parity suite and the records suites listed in section 5, then the standard toolchain loop (format, analyze, tests). Per `## Test Cadence (Mandatory)` the full suite runs only at the Phase 0 baseline and the final QA loop.
- Fail-before: the reader row fails before the fix only if the cast yields `$null`; confirm per Critical Finding step 3 before writing the plan's fail-before task.

## Automation Feasibility

No human interaction is required. The fix, tests, mirror copy, parity checks, and the optional documentation edit are all automatable. The single unknown (cast behavior) is settled by one `pwsh` run through a `sh` launcher script under SCRATCH, which the orchestrator can run; the executor has no PowerShell tool and must use the PoshQC MCP tools or a launcher script for it.

## Recommended Fix Design

1. In `Get-ModelRoutingRecordsOnlyFileText`, keep the `Test-Path -PathType Leaf` guard returning `$null`; replace the last line with an explicit read into `$text`, return `''` when `$null -eq $text`, else `[string]$text`; update the function help text ("`$null` only when the file does not exist; an existing empty file gives an empty string"). Copy the file byte-identically to the claude bundle path.
2. Add the test rows of section 4 in a Describe without the function mock; tighten the absent-path assertion.
3. Confirm the cast behavior first and record the result; if the defect never reproduced, add the `fail-before-exception` dossier.
4. Re-run the parity, contract, and records suites and the toolchain loop. Mark AC-7 and AC-10 in the 1296 spec only after verification, if the planner puts that edit in scope.
5. Defer CR-5.

Production files in scope (2): `.claude/hooks/enforce-model-routing-receipt-records.ps1`; `extensions/drm-harness/resources/claude-customizations/.claude/hooks/enforce-model-routing-receipt-records.ps1`.
Test files in scope (1): `tests/scripts/claude-hooks/enforce-model-routing-receipt.RecordsLeg.Tests.ps1`.
Documentation (optional): `.dev/active/1296-records-only-changes-blocked-by-gates/spec.md` AC-7 and AC-10 marks; CR-5 files deferred.

## Rejected Alternatives

See Candidate Approaches items 2 and 3.

## Pre-Mortem

- Review checklists: a reviewer could object that the fix is a no-op if the cast already returned `''`, or that the fail-before proof is missing. Mitigation: the plan carries the cast confirmation task and, if needed, a `fail-before-exception` dossier under `evidence/regression-testing/`; the reader help text states the contract.
- Coverage: the new branch (`$null -eq $text`) is a PowerShell line, so the line threshold of 85% applies with no branch gate; if the read mock is not hit the added lines go uncovered. Mitigation: the empty-read, non-empty-read, absent, and throwing rows each execute a distinct line of the function, and the plan reads per-file coverage from `artifacts/pester/powershell-coverage.xml`.
- Mirror parity: the bundle copy must be byte-identical; `enforce-orchestration-preimplementation-gate-records.Parity.Tests.ps1` and the push-down resource contract tests fail on drift. CR-5, if included, adds the four-copy brief and generated targets. Mitigation: edit the source, copy to the bundle in the same task, run the parity and contract tests; no brief change is needed because this fix alters no fact the brief states (the records-only bullet already says legs apply only when no checkpoint exists), and the plan names the brief-update decision as "none" in its Mirror parity bullet.
- File size: the hook file is about 140 lines and the test file about 250 lines, both far below 500. Mitigation: none beyond staying inside the tiers.
- Test isolation: `Mock Test-Path` and `Mock Get-Content` could leak across tests or intercept Pester helper calls. Mitigation: `-ParameterFilter` on the synthetic path, mocks registered inside the `It` or its Describe `BeforeEach`, no global state, no temp files, and `Invoke-PoshQCLeakScan` run in the static job.
- CI-only behavior: the Linux hook-suite job runs this test on a case-sensitive file system with no drive letters. Mitigation: synthetic forward-slash paths and no reliance on real files except the existing committed-file seam test (`Join-Path`, exact case); CI integration lanes are evidence, not run locally.
- Evidence: PoshQC MCP results carry no output, and the executor cannot run PowerShell directly. Mitigation: take counts from `artifacts/pester/pester-junit.xml` and coverage from `powershell-coverage.xml`, record the cast probe and gate runs under `evidence/baseline/` and `evidence/qa-gates/` with `Timestamp`, `Command`, `EXIT_CODE`, and `Output Summary`; the `Phase 0 baseline` exists at `evidence/baseline/test-cadence-tier.2026-12-31T01-24.md`.
