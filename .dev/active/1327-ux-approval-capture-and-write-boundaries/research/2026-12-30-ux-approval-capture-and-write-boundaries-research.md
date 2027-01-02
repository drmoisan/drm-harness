# ux-approval-capture-and-write-boundaries (Issue #1327) — Research

- Issue: #1327 (wave-1 child of epic `ux-gated-workflow`, epic issue #1325)
- Date: 2026-12-30
- Scope of this artifact: preparation only (spec and plan inputs). No implementation.
- Method: Read, Grep, and Glob over the feature worktree, plus one read of the official Claude Code hooks reference. No `git` or `gh` command was run; facts that need either are marked "for the orchestrator to confirm".
- Environment facts (hook execution context, dispatcher, mirrored-file contract tests, batch budget, CI shape) are in `.claude/skills/execution-environment/SKILL.md`. This artifact cites that brief by heading and does not restate it.

## Summary

1. The Codex model for approval capture exists and is small: `.codex/hooks/authorize-root-epic-invocation.ps1` is a `UserPromptSubmit` hook that reads `prompt`, `session_id`, and `turn_id`, and writes one receipt per turn under `CODEX_HOME` (or `<user profile>/.codex`) through `.codex/hooks/codex-authority-store.ps1`. The smallest extension for `/ux-approve` is a sibling hook, not an edit to that file.
2. Claude has no `UserPromptSubmit` hook today. `.claude/settings.json` holds `SessionStart`, `PreToolUse`, `SubagentStart`, and `SubagentStop` only.
3. The issue's statement that the Claude registration is "generated from the harness sources" does not match the repository. `scripts/harness-generation/Invoke-HarnessGeneration.ps1` accepts the surfaces `skills`, `rules`, `mcp`, `agents`, and `instructions`; none of them renders hook registrations. Every hook registration in `config/harness-parity-matrix.json` has `disposition: "native"`. A new registration is a hand edit of `.claude/settings.json` and `.codex/config.toml`, their bundle copies, and the parity matrix. The acceptance criterion needs rewording (Open Question OQ-1, blocking for the spec).
4. The official hooks reference states that Claude `UserPromptSubmit` also runs for a scheduled task, for a background subagent reporting back, and for a message sent from another session. The part of the reference that was read documents no field that separates those from a typed prompt. "The hook saw the prompt" is therefore not yet proof of "the owner typed it" on Claude (OQ-2, blocking for the spec).
5. Both runtimes run with unrestricted file access (`defaultPermissionMode: "bypassPermissions"` in `.claude/settings.json`; `default_permissions = ":danger-full-access"` in `.codex/config.toml`). An agent's Bash can write any directory the user can, including a receipt directory outside the workspace. Location outside the workspace is not a write barrier under these settings. The feasible mitigation is partial: the write-boundary hook denies visible agent writes to the receipt store, and the documentation states the limit.
6. The write-boundary hook can be built from existing parts: `ConvertTo-CodexFileEditInput` (Codex `apply_patch`, `Edit`, `Write`), `.claude/lib/hook-payload/HookPayload.psm1` (Claude envelope), `Get-OrchestrationGateCommandTargetOperand` (Bash operands, byte-identical in both hook trees), and `Resolve-HookTargetWorktree` (target worktree). Registration is one entry in each dispatcher registry.
7. The upstream wave-0 contracts are absent from this tree, as expected. No file under `.claude/lib/ux-workflow/`, no `ux-state` reference outside the epic and feature records, and no upstream feature folder under `.dev/active/` exist here.
8. The change alters facts in the execution-environment brief (a new `UserPromptSubmit` registration on Claude, a second one on Codex, a new PreToolUse registry entry on each runtime, the Codex dispatcher timeout). A brief-update task in all four copies is required.

## Findings

### A. Codex pattern: `authorize-root-epic-invocation.ps1`

Source: `.codex/hooks/authorize-root-epic-invocation.ps1`, `.codex/hooks/codex-authority-store.ps1`, `.codex/hooks/record-subagent-routing-attestation.ps1`, `.codex/hooks/enforce-epic-root-invocation.ps1`, `.codex/config.toml`.

- Event: `UserPromptSubmit`. Registered in `.codex/config.toml` as one `[[hooks.UserPromptSubmit]]` table with one `[[hooks.UserPromptSubmit.hooks]]` entry: `type = "command"`, `command` and `command_windows` of the form `pwsh -NoProfile -File "$(git rev-parse --show-toplevel)/.codex/hooks/authorize-root-epic-invocation.ps1"`, `timeout = 15`, and a `statusMessage`. The table has no matcher.
- Envelope fields read: `prompt`, `session_id`, `turn_id` (function `Get-RootEpicInvocationReceipt`). Stdin is read whole by the entry line and parsed by `ConvertFrom-RootEpicHookPayload`.
- Proof that the text is the user's prompt: none beyond the event. The hook trusts that the runtime delivers `UserPromptSubmit` only for the root-session prompt. The file header states "root-session authorization receipt". There is no signature, no transcript cross-check, and no agent-identity field check in this file.
- Recognition: `Get-RootEpicRequestedPersona` matches at the start of any line (multi-line, case-insensitive) an optional `/` or `$` prefix and the command word, and also matches natural-language requests such as "invoke the epic-planner". This is looser than the fixed form D11 requires.
- Record shape (`Get-RootEpicInvocationReceipt`): `schema_version`, `repository_root`, `repository_sha256`, `repository_head_sha`, `session_id`, `turn_id`, `prompt_sha256` (lowercase hex SHA-256 of the UTF-8 prompt, `Get-LowerSha256`), `requested_persona`, `entry_kind`, `epic_reference`, `kickoff_path`, `created_at`, `expires_at` (created plus `$script:ReceiptLifetimeMinutes`, 60), `consumed`, `consumed_by`, `consumed_at`.
- Record location (`Get-CodexAuthorityStateRoot`, `Get-CodexAuthorityReceiptPath`): `<CODEX_HOME or <user profile>/.codex>/authority/epic-entry/<SHA-256 of the canonical repository root>/<sanitized session id>/epic-root-invocation.<sanitized turn id>.json`. `Assert-CodexAuthorityOutsideRepository` throws when the resolved store lies inside the repository. This is the existing "state outside the workspace" precedent.
- Write (`Write-RootEpicInvocationReceipt`): directory creation and file open are scriptblock seams (`-EnsureDirectory`, `-OpenFile`); the default open uses `FileMode.CreateNew`, so an existing receipt is never overwritten.
- Outcome (`Invoke-RootEpicInvocationHook`): exit 0 with no output for a non-matching prompt; exit 0 with `hookSpecificOutput.hookEventName = "UserPromptSubmit"` and an `additionalContext` string that includes the receipt path after a write; exit 2 with the error text on stderr for any failure, including an unparseable payload.
- Consumption: the `SubagentStart` hook `.codex/hooks/record-subagent-routing-attestation.ps1` reads the receipt through `Get-CodexAuthorityReceiptPath`, validates its property set, `prompt_sha256` shape, `consumed` flag, and `expires_at`, and marks it consumed (`consumed`, `consumed_by`, `consumed_at`). It writes an attestation; the PreToolUse hook `.codex/hooks/enforce-epic-root-invocation.ps1` denies an epic persona whose attestation lacks `provenance_valid` true. The receipt is single-use.
- Tests that assert the current behavior:
  - `tests/scripts/codex-hooks/authorize-root-epic-invocation.Tests.ps1` (payload parsing, persona, reference, entry kind, slug, receipt construction, the write seams, the three hook outcomes, the stdout and stderr writers).
  - `tests/scripts/codex-hooks/epic-provenance.Tests.ps1` and `tests/scripts/codex-hooks/subagent-attestation-persistence.Tests.ps1` (both dot-source the hook).
  - `tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1` (the `[[hooks.UserPromptSubmit.hooks]]` table exists in `.codex/config.toml`; `authorize-root-epic-invocation.ps1` is registered; the development-docs module import form).
  - `tests/scripts/harness/HarnessHookParity.RepoGate.Tests.ps1` (row "assigns exactly the listed member stems" pins `hook:epic-invocation-origin` to the Codex stems `authorize-root-epic-invocation` and `enforce-epic-root-invocation`).
  - `tests/scripts/dev-tools/HookProcessCost.Tests.ps1` uses an inline `[[hooks.UserPromptSubmit]]` fixture.
- Smallest extension: a sibling hook. Reasons: the existing file's tests pin its exit-2-on-failure behavior and its prompt grammar; the epic receipt is single-use and keyed by turn, while a UX approval receipt is looked up by gate and scope; and `codex-authority-store.ps1` hard-codes the `authority/epic-entry` segment and the `EPIC_INVOCATION_ORIGIN_BLOCKED` reason prefix in `Get-CodexAuthorityStateRoot`. The sibling follows the same structure (pure receipt builder, seam-driven writer, result object, dot-source guard) and is added as a second `[[hooks.UserPromptSubmit.hooks]]` entry or a second `[[hooks.UserPromptSubmit]]` table. `HarnessInventory.psm1` (`Get-HarnessTomlFeature`) inventories each table; which form the inventory handles for two hooks under one event is for the planner to confirm by reading that function.

### B. Claude side

- No `UserPromptSubmit` hook exists. A repository-wide search for `UserPromptSubmit` outside `.dev/` returns only Codex files, the parity matrix, and tests of Codex behavior. `.claude/settings.json` `hooks` has the keys `SessionStart`, `PreToolUse`, `SubagentStart`, `SubagentStop`.
- Registration: `.claude/settings.json`, `hooks.<Event>[]`, each group `{ matcher?, hooks: [ { type: "command", command: "pwsh -NoProfile -File .claude/hooks/<leaf>.ps1" } ] }`. The `SessionStart` group has no matcher and is the form to copy for an event without matcher support.
- Generator and sources: `scripts/harness-generation/Invoke-HarnessGeneration.ps1` (`ValidateSet('skills', 'rules', 'mcp', 'agents', 'instructions', 'all')`) and its modules `HarnessSkillMirror.psm1`, `HarnessRuleGeneration.psm1`, `HarnessMcpConfig.psm1`, `HarnessAgentGeneration.psm1`, `HarnessInstructions.psm1`. `HarnessMcpConfig.psm1` rewrites only the `[mcp_servers.*]` region of `.codex/config.toml`. No source under `scripts/harness-generation/sources/` describes a hook registration.
- Parity matrix: `config/harness-parity-matrix.json` records each registration as `kind: "hook-registration"`, `disposition: "native"`, `source_path` `.claude/settings.json`, `.claude/hooks/pretooluse-dispatch.json`, `.codex/config.toml`, or `.codex/hooks/pretooluse-dispatch.json`, with a `source_pointer`, a `parity_group`, and a `decision_ref`. `.claude/settings.json` is therefore native, not generated and not shared. The two dispatcher registries carry a `notes` entry saying "regenerate rather than hand-edit", but no generator for them was found under `scripts/harness-generation/`; how they are regenerated is for the planner to confirm (OQ-7).
- Files to edit to register a Claude `UserPromptSubmit` hook:
  1. `.claude/settings.json` (add `hooks.UserPromptSubmit`).
  2. `extensions/drm-harness/resources/claude-customizations/.claude/settings.json` (bundle copy, equal text).
  3. `config/harness-parity-matrix.json` (one `claude:hook-registration:UserPromptSubmit//<stem>` entry and one Codex entry for the sibling hook, sharing one `parity_group`, so rules H1 and H2 of `scripts/harness/HarnessHookParity.psm1` hold).
  4. The hook script, its bundle copy, and `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`.
  Nothing is regenerated for this registration. `Invoke-HarnessGeneration.ps1 -Check` should still be run, because the feature also adds skill or rule text if documentation is placed there.
- Claude `UserPromptSubmit` envelope. Repository evidence is insufficient (no hook reads it). From the official hooks reference (`code.claude.com/docs/en/hooks`, read 2026-12-30): the event-specific field is `prompt`; the example input carries `session_id`, `transcript_path`, `cwd`, `permission_mode`, `hook_event_name`, and `prompt`; the common fields list also names `prompt_id`. The event has no matcher support. Exit 2 blocks the prompt; `decision: "block"` with `reason` blocks; `additionalContext` and plain stdout on exit 0 are added to context. The default timeout is 30 seconds.
- Points the reference raises that need confirmation before the spec is final (OQ-2, OQ-3):
  - The event also runs for a session-scoped scheduled task, a background subagent reporting back to the session that started it, and a message another session sends to the main conversation. No origin field was found in the part of the reference that was read.
  - For a known skill or custom command the hook receives the line as typed (for example `/deploy staging`). The reference does not say whether a line that starts with `/` and names no known command reaches the hook. A separate event, `UserPromptExpansion`, runs when a typed command expands and carries `command_name` and `command_args`.
  - The pinned Claude Code version is 2.1.318 (`## Development Toolchain Baseline` of the brief). Field availability at that version is assumed equal to the current reference and is unverified.
- Assumption used in the design below: the envelope carries `prompt`, `session_id`, and `cwd` at the pinned version.

### C. PreToolUse registration

- Each runtime has one PreToolUse registration, the dispatcher (`## Hook Execution Context` of the brief, item "PreToolUse dispatcher (#1159)"). A new hook is one entry in the registry beside it.
- Claude registry `.claude/hooks/pretooluse-dispatch.json`: `isolation: "in-process"`, `notes`, `hooks.PreToolUse[]` groups in the settings shape. The group whose matcher is `Write|Edit|MultiEdit|NotebookEdit|Bash` (it holds `enforce-docs-role-write-scope.ps1`) admits exactly the tool set this feature needs. A matcher made of letters, digits, `_`, `-`, space, `,`, and `|` is an exact name list (`Test-HookDispatchMatcher` in `.claude/lib/hook-dispatch/HookDispatch.psm1`). The dispatcher matcher in `.claude/settings.json` already admits these tools.
- Codex registry `.codex/hooks/pretooluse-dispatch.json`: same shape with `command`, `command_windows`, and `timeout` per hook. The group `^(Bash|shell_command|apply_patch|Edit|Write|mcp__.*)$` admits Bash and the three edit tools. The registry `notes` state that the dispatcher timeout in `.codex/config.toml` is the sum of the registry hook timeouts; it is 720 today, and one added hook with `timeout: 30` makes it 750.
- In-process contract (`Invoke-HookDispatchRunner` in `.claude/lib/hook-dispatch/HookDispatchRunner.psm1`; Codex twin `Invoke-CodexHookDispatchRunner` in `.codex/hooks/hook-dispatch.ps1`):
  - The script leaf matches `^[a-z0-9][a-z0-9.-]*\.ps1$` and exists in the hooks folder (`Read-HookDispatchRegistry`); otherwise every tool call is denied with `HOOK_DISPATCH_BLOCKED:`.
  - The payload is read from `[Console]::In`. Output goes to `[Console]::Out` or the success stream; stderr to `[Console]::Error`.
  - The script runs with `&` in its own script scope with StrictMode off and `$ErrorActionPreference = 'Continue'`. An `exit <n>` sets the exit code; no `exit` maps to 0. Exit 2 is a deny; exit 0 with JSON `hookSpecificOutput.permissionDecision` is that decision; exit 0 with empty stdout is no decision; a terminating error or another exit code is no decision (fail-open for that hook).
  - The script must restore nothing the runner does not restore: the runner restores stdin, stdout, stderr, and the location only. Modules a hook imports stay loaded in the dispatcher process, so module-scope state must not carry between hooks.
  - The script carries the dot-source guard (`if ($MyInvocation.InvocationName -eq '.') { return }`) and the `hook-dependency-guard.ps1` pattern (`tests/scripts/claude-runtime/hook-dependency-guard-completeness.Tests.ps1`).
- Tests that pin the registries:
  - `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1` with `PreToolUseDispatch.ParityCorpus.Claude.ps1` and `PreToolUseDispatch.ParityCorpus.Codex.ps1`: one registration per runtime, dispatcher matcher admits every registry tool name, Codex timeout equals the registry sum, hook files exist, and each registry hook needs an allow envelope and a deny envelope in the corpus or a recorded `NoEnvelope` reason.
  - `tests/scripts/claude-hooks/test-execution-policy.Registration.Tests.ps1` (registry and config copies, timeout rows).
  - `tests/scripts/claude-hooks/invoke-pretooluse-dispatch.Tests.ps1`, `tests/scripts/codex-hooks/invoke-pretooluse-dispatch.Tests.ps1`, `tests/scripts/codex-hooks/hook-dispatch.Tests.ps1`, `tests/scripts/claude-lib/hook-dispatch/HookDispatch.Tests.ps1`, `tests/scripts/claude-lib/hook-dispatch/HookDispatchRunner.Tests.ps1`.
  - `tests/scripts/codex-hooks/codex-epic-runtime-contracts.Tests.ps1` (named Codex hooks stay in the registry).
  - `tests/scripts/harness/HarnessHookParity.RepoGate.Tests.ps1` and `tests/scripts/harness/HarnessParityMatrix.RepoGate.Tests.ps1` (matrix entries; the `source_pointer` of each entry is an index path, so the new hook is appended as the last hook of its group to keep existing pointers valid).
  - `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py` (`test_claude_command_text_closure`, `test_codex_command_text_closure`): every hook named by settings, config, or a registry is in a pack manifest.

### D. Existing reusable code

- Claude envelope: `.claude/lib/hook-payload/HookPayload.psm1` (`Read-ClaudeHookRawPayload`, `Resolve-ClaudeHookToolInput`, `Get-ClaudeHookToolInputString`, `Get-ClaudeHookEnvelopeValue`). Its strict `tool_input` rule applies to PreToolUse; a `UserPromptSubmit` envelope has no `tool_input`, so the approval hook uses `Read-ClaudeHookRawPayload`, `ConvertFrom-ClaudeHookEnvelope`, and `Get-ClaudeHookEnvelopeValue` only.
- Codex edit mapping: `ConvertFrom-CodexPreToolUsePayload` and `ConvertTo-CodexFileEditInput` in `.codex/hooks/codex-pretooluse-file-mapping.ps1`. One record per touched file with `file_path` (rename destination), `source_path`, and `operation`; an `apply_patch` rename yields both sides, which the boundary hook must evaluate (as `enforce-evidence-locations.ps1` does).
- Bash operands: `Get-OrchestrationGateCommandTargetOperand` in `enforce-orchestration-preimplementation-gate-operands.ps1` returns `Paths`, `Unresolved`, and `Detail`. It is byte-identical in `.claude/hooks`, `.codex/hooks`, and both bundles (`tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1`). Limit: it harvests only records that carry a governed word (`$script:OrchestrationGateGovernedWords`: git, the Python and TypeScript tools, `Invoke-Pester`) plus git staging operands. It is a target-worktree resolver, not a write-target extractor: `cp a src/main.tsx`, `tee`, `sed -i`, `mv`, and a `>` redirection are not harvested. The lower-level scanner is reusable: `Read-CommandLineSegment` and `ConvertTo-CommandLineToken` in `hook-command-scanner.ps1`, `Test-CommandLineTokenLiteral` and `Get-CommandLineInvocation` in `hook-command-invocation.ps1`, `Get-CommandLineOperand` and `Get-CommandLineFlagValue` in `hook-command-invocation-operands.ps1` (all present in both hook trees). A write-target extractor for this feature is new code on top of that scanner.
- A second path-extraction precedent exists in `.claude/lib/blast-radius/` (`BlastRadiusExtraction.psm1`, `BlastRadiusWriteIntent.psm1`, `BlastRadiusGlob.psm1`). It was not read end to end; the planner should check whether its glob matcher fits profile path patterns before writing a new one. It has no Codex publication.
- File-size hooks: `.claude/hooks/enforce-file-size-limit.ps1` and `.codex/hooks/enforce-file-size-limit.ps1` show the two-surface pattern for one policy: shared pure policy (`.claude/lib/file-size-policy/FileSizePolicy.psm1`, Codex text twin `.codex/hooks/file-size-policy.ps1`), per-runtime entry file, `-ReadFileContent` seam, per-record decision.
- Worktree resolution: `Resolve-HookTargetWorktree` in `.claude/lib/worktree-resolution/HookTargetWorktree.psm1` (Codex twin `.codex/hooks/hook-target-worktree.ps1`) and `Resolve-AgentTargetWorktree` (`AgentTargetWorktree.psm1`, Codex twin `.codex/hooks/agent-target-worktree.ps1`). The boundary hook resolves the worktree that encloses the target path and reads that worktree's `artifacts/orchestration/ux-state.json`, in the same way the batch-budget hooks do (`## Batch Budget` of the brief).
- pr-body receipt (the D12 model): `Test-PrAuthorReceiptVerification` in `.claude/hooks/enforce-pr-author-skill-helpers.ps1`. It recomputes the SHA-256 of the body bytes and compares it with `receipt.sha256`, checks `created_at` against a reference time, and reads through four injectable seams. Its help text states: "a policy-level integrity check, not a cryptographic control". D12 is owned by the wave-0 child; this feature reuses the wording and the seam style only.
- State outside the workspace: only the Codex authority store (Finding A). Claude keeps hook state inside the session root (`.claude/state/`, written by `.claude/hooks/persist-session-id.ps1` and the batch-budget hooks). There is no Claude precedent for a store outside the workspace.
- Recommended receipt location: `<user profile>/.drm-harness/ux-approval/<repository key>/<workflow key>/<gate>.<receipt sha256>.json`, where the repository key is the SHA-256 of the canonical repository root (the `Get-CodexAuthorityRepositoryKey` rule). One store serves both runtimes, so the coordinator's lookup does not depend on which runtime captured the approval. An outside-repository assertion equal to `Assert-CodexAuthorityOutsideRepository` applies. Reusing `CODEX_HOME` is rejected because the Claude hook would then write into another tool's home.
- Environment override: not recommended for the production path. A variable that redirects the store would let any process that launches the lookup point it at a directory it wrote. Tests do not need it: the store root is a function parameter with the profile-derived default, and directory creation, file open, file read, directory listing, and the clock are scriptblock or parameter seams (`-EnsureDirectory`, `-OpenFile`, `-ReadText`, `-ListFile`, `-Now`), as in `Write-RootEpicInvocationReceipt`. Tests pass `MemoryStream` and in-memory text, and create no file.

### E. Distribution

- Claude bundle: `extensions/drm-harness/resources/claude-customizations/` mirrors `.claude/` with equal text (`tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`). Pack manifests: `core.json`, `python.json`, `powershell.json`, `typescript.json`, `csharp-modern.json`, `csharp-legacy.json`. Every bundled file must be in a manifest (`test_push_down_claude_pack_manifest_completeness.py`).
- Codex bundle: `extensions/drm-harness/resources/codex-and-agents-customizations/` mirrors `.codex/` and `.agents/`; pack manifests `core.json`, `shared.json`, and the language packs (`test_push_down_codex_and_agents_resource_contracts.py`, `test_push_down_codex_and_agents_pack_manifest_completeness.py`). The Codex `core.json` is generated by `scripts/dev_tools/generate_codex_agent_variants.py` (brief, "The Codex generator check"); whether that generator discovers a new `.codex/hooks/*.ps1` file or needs an input edit is for the planner to confirm (OQ-7).
- Codex libraries: Codex hooks import shared modules from `.codex/lib/<library>/` when published and from `.claude/lib/<library>/` when the repository hosts itself (the import block at the top of `authorize-root-epic-invocation.ps1`; `Get-CodexDiscoveryStartModulePath` in `.codex/hooks/discovery-start-attestation.ps1`). Publication is declared in `VIRTUAL_RESOURCE_DIRECTORIES` of `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` (mirrored by a Python `VIRTUAL_RESOURCE_DIRECTORIES`), with the files stored once under `extensions/drm-harness/resources/lib/<library>/` and listed as `.codex/lib/...` paths in the Codex `core.json`. A Codex hook that imports `UxWorkflow.psm1` therefore needs `.codex/lib/ux-workflow` published. That publication belongs to the wave-0 child or to the wave-3 distribution child; it is not stated in the Planned Contract Names table (OQ-5, blocking for the plan).
- Dependency closure: `test_push_down_pack_manifest_dependency_closure.py` requires every `$PSScriptRoot` dependency of a manifested PowerShell file to be in core plus the owning pack, and every `$PSScriptRoot` occurrence to match a recognized form (`test_every_psscriptroot_occurrence_is_recognized`). New hooks must use an existing import form.
- Byte-identical twins: files that are pure string logic and identical on both runtimes are kept byte-identical in `.claude/hooks`, `.codex/hooks`, and both bundles and pinned by a `*.Parity.Tests.ps1` suite (examples: `hook-records-only-context.Parity.Tests.ps1`, `enforce-orchestration-preimplementation-gate-operands.Parity.Tests.ps1`). For this feature the pure decision file and the pure Bash write-target file are twin candidates. The two entry files differ (Claude envelope module versus Codex mapping file; Codex exit-2 convention) and are not twins.
- Pack ownership: no optional capability pack exists. Every pack other than `core` and `shared` is a language pack, and `.claude/settings.json`, `.codex/config.toml`, and both dispatcher registries are in `core`. A hook named by those files must be in core plus the owning pack, and the dispatcher denies every tool call when a registry hook file is missing (`Read-HookDispatchRegistry`). A separate `ux` pack would therefore break a core-only install unless registration became pack-conditional, which no existing mechanism supports. Recommendation: `core.json` owns the three hooks and the receipt library. The hooks are inert without `ux-state.json` and without a `/ux-approve` prompt.
- New `.claude/lib/**` modules must meet `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1` (StrictMode line followed by the error-preference guard, `-ErrorAction Stop` on load-time imports, the convention sentence in the help block, 800-line limit). Several libraries also have a `*.Manifest.Tests.ps1` suite that pins their manifest listing.

### F. Upstream contracts

Search result for an upstream spec: `SearchScope:` `.dev/active/` in the feature worktree; `SearchPatterns:` folder names and `issue.md` content matching `ux-`, and repository-wide `ux-workflow|UxWorkflow|ux-state|ux-approve`; `SearchResult:` only `.dev/active/1327-ux-approval-capture-and-write-boundaries/` and the epic and promoted records. No upstream feature folder, spec, or code is in this tree. The upstream issue number is unknown here; for the orchestrator to confirm.

Planned names this feature consumes (epic manifest, `## Planned Contract Names`):

| Contract | Planned name | Use in this feature |
| --- | --- | --- |
| Run-state artifact | `artifact_type: "ux-state"`, `artifacts/orchestration/ux-state.json` | Presence switches both hooks on; holds the gate state and, by assumption, the workflow slug and profile reference. |
| Shared library | `.claude/lib/ux-workflow/UxWorkflow.psm1`: gate-state query, application-profile read | Called by the boundary hook and by the approval hook (scope lookup). |
| Application profile | `production_paths`, `preview_paths`; shipped profiles `electron-react-sidecar`, `web-react` | Path classification; the synthetic fixture for UX-05 and UX-06. |
| Approval record | `receipt_sha256`, session, time, gate, repository and workflow scope, option | The receipt this feature writes must supply exactly these values; the lookup result is what the coordinator copies into the record. |
| Durable record layout | `.dev/ux/<workflow-slug>/` | The workflow slug is the workflow scope of a receipt. |

Phase 0 of the plan verifies on the integration branch `epic/ux-gated-workflow-integration`, and records BLOCKED when any item fails:

1. `.claude/lib/ux-workflow/UxWorkflow.psm1` exists, and the exported function names for the gate-state query and the application-profile read are recorded with their parameters and return shapes.
2. The functions are pure or seam-driven (a state-text or reader parameter), so hook tests need no file.
3. The `ux-state` path constant and the state fields that carry the workflow slug, the per-gate status values (the literal that means "approved"), and the profile reference.
4. The profile property names `production_paths` and `preview_paths`, the pattern syntax (glob or prefix), and whether paths are repository-relative with forward slashes.
5. The approval record field names, including `receipt_sha256`, and whether the record or the state exposes the pending approval-manifest hash for a gate.
6. Whether `.codex/lib/ux-workflow` is published (the `VIRTUAL_RESOURCE_DIRECTORIES` entry, `resources/lib/ux-workflow/`, Codex `core.json`).
7. Any `## Contract Changes` section in the upstream spec, reconciled name by name.
8. Whether upstream added `artifacts/orchestration/ux-state.json` to `$script:CheckpointPaths` of the preimplementation gate (D13), because that changes which gate legs run beside the boundary hook.

### G. Test design

- Locations: Claude hook suites in `tests/scripts/claude-hooks/`, Codex hook suites in `tests/scripts/codex-hooks/`, library suites in `tests/scripts/claude-lib/<library>/`. All three are under the scan folder `tests/scripts` of `config/poshqc-scan.json` and are assigned to a shard automatically.
- Coverage population: `config/poshqc-coverage.json` roots include `.claude/hooks`, `.claude/lib`, and `.codex/hooks`. Bundle copies under `extensions/drm-harness/resources/` are not in the roots. Each new file needs at least 85% line coverage; there is no branch gate for PowerShell (`## Coverage and File-Size Gates` of the brief). Entry lines after the dot-source guard are uncovered by dot-sourced tests, so each entry file keeps its entry section to a few lines and puts the logic in functions.
- Linux hook-suite job: `poshqc / PowerShell hook suites (Linux)` runs both hook folders on a case-sensitive file system. Use `Join-Path`, forward-slash relative paths, exact file-name case, and no drive letters or backslash literals (`## CI-Only Failure Classes`). Receipt-store paths in fixtures are synthetic relative strings such as `memory-store/...`, never a drive-rooted path.
- Isolation: no temporary files; reads and writes through seams; the clock is a `-Now` parameter; no environment variable, global, or location change without a paired restore (`Invoke-PoshQCLeakScan`, `## Test Isolation Checks`). The user-profile lookup is a seam so no test reads the real profile.
- Fixture labeling: every simulated approval prompt, receipt, state, and profile in a test carries the word "fixture" in its data (for example `session_id = 'fixture-session-1'`, option `fixture-option-b`) and in the test name or a comment.
- File-size tiers: guidance at 500 lines, advisory at 700, hard block above 800, for production and test files.
- Fast mode and CI: this child opens no pull request, so the Linux hook-suite job and the six Windows shards do not run for its head; the criteria that depend on them are pending integration CI. Local final QA runs the launcher `pester` suite (`## Test Execution Policy`). The baseline evidence `evidence/baseline/test-cadence-tier.2026-12-31T01-20.md` records effective cadence CURRENT for `pester` and `pytest`.
- Proposed inventories are in `## Proposed File Inventory`.

### H. Risks and limits to disclose

1. Same-session receipt forgery. Verified from configuration: Claude runs with `defaultPermissionMode: "bypassPermissions"` and `Bash(pwsh *)` allowed; Codex runs with `default_permissions = ":danger-full-access"`. An agent's Bash, and on Claude its Write tool with an absolute path, can create a file in the receipt store. The store location does not prevent this. An agent can also compute the SHA-256 of any text. What the design does prevent: an agent that follows its tools' normal path cannot produce a receipt by stating an approval, by writing inside the workspace, or by editing `ux-state.json` alone. Feasible mitigations, all partial:
   - The write-boundary hook denies Write, Edit, and `apply_patch` whose target resolves under the receipt store, and Bash whose visible operands name it. This leg is active even when no `ux-state.json` exists. A Bash command that builds the path at run time is not seen.
   - The receipt records `transcript_path` or `prompt_id` where the envelope has it, so an audit can compare the receipt with the session transcript. The lookup does not read transcripts.
   - The documentation states: prevents fabrication by assertion; not cryptographic authentication; not a control against a process that writes the store directly.
2. Prompt origin on Claude. `UserPromptSubmit` also runs for scheduled tasks, background subagent reports, and cross-session messages (Finding B). A report whose whole text is the fixed form would mint a receipt unless the envelope separates the cases. Mitigations: exact whole-prompt match; a live probe of the envelope before the spec is final (OQ-2); if no origin field exists, the limit is documented and the coordinator skill forbids background subagents during a pending gate.
3. Bash targets not visible in command text: variables, substitutions, globs expanded by the shell, script files (`sh x.sh`, `node build.js`), interpreters with inline programs, `xargs`, `find -exec`, `git checkout` and `git apply` writing tracked files, package scripts, and formatters with `--write`. The hook can deny only literal operands of modelled write commands. An unresolvable operand on a modelled write command should deny while a gate is pending ("target not derivable"), following the `TARGET_WORKTREE_NOT_DERIVABLE` precedent; everything else is uncovered and documented.
4. Tools outside the hook surface: Claude `MultiEdit` and `NotebookEdit` are in the group matcher and must be handled or listed as covered by path only; MCP tools that write files (including the Penpot adapter and `mcp__drm-harness__*` tools) are not path-inspected; subprocesses of allowed commands; a human editing outside the agent; Copilot, which has no PreToolUse twin in this design (D14 names Claude and Codex only).
5. Isolated subagents run the default branch's hook copies (`## Hook Execution Context`). Branch behavior is proven by Pester suites, not by a live subagent run.
6. Receipt replay. A receipt for `G3 option-b` could be presented again after the gate is reopened by invalidation. Mitigations: the lookup takes a not-before instant (the time the gate was last opened) and rejects older receipts; the coordinator records `receipt_sha256` in the approval record and the lookup accepts a list of already-used hashes to reject; the receipt file name includes the hash so each approval is a distinct file. Marking the receipt consumed in place (the Codex epic pattern) is not recommended, because it requires the agent-run lookup to write the store that the boundary hook denies agents from writing.
7. Expiry default. The Codex epic receipt uses 60 minutes for a single-use launch. A gate approval is consumed in the same turn or the next, so 60 minutes is a sufficient default and keeps stale receipts short-lived; a longer value is an owner decision (OQ-6). `expires_at` is written into the receipt and also recomputed by the lookup from `created_at`, so editing one field is not enough to extend it.
8. Fail-open paths. A dispatcher hook that throws is "no decision" (Finding C). The boundary hook must catch and convert internal errors to a deny while a UX run is active, and to no output when no `ux-state.json` exists. An unreadable or invalid `ux-state.json` is treated as an active run with no gate approved (deny preview and production paths), with the reason naming the file.
9. Lookup trust. The lookup function is called by the coordinator, which is an agent. A lookup result is not itself enforcement. Enforcement that does not depend on the coordinator exists only if a hook re-checks the receipt (Design Option B below).
10. Hash input. "SHA-256 of the exact text" must define the bytes: the `prompt` string as delivered, encoded as UTF-8, with no trimming. The match rule may tolerate trailing whitespace; the hash does not normalize it.

### I. Effect on the execution-environment brief

The change alters facts the brief states, so a brief-update task is required in all four byte-identical copies (`.claude/skills/execution-environment/SKILL.md`, `.agents/skills/execution-environment/SKILL.md`, and the two bundle copies), per `## Purpose and Maintenance` and the last item of `## Preflight Defect Classes the Validator Cannot See`:

- `## Hook Execution Context`: a new item for the approval-capture hooks (Claude `UserPromptSubmit` registration in `.claude/settings.json`, the sibling Codex registration in `.codex/config.toml`, the store location, the policy-level statement) and a new item for the write-boundary hook (registry groups, inert without `ux-state.json`, target worktree resolution, uncovered paths, policy-level statement).
- The item "PreToolUse dispatcher (#1159)" stays true (still one PreToolUse registration per runtime). The brief states no registry hook count, so no count changes.
- `## Contract Tests That Pin Mirrored Files`: one line for each new parity suite.
- The `.agents/skills/execution-environment/SKILL.md` copy is a generated skill mirror or a hand-kept twin; `tests/scripts/harness-generation/HarnessGeneration.RepoGate.Tests.ps1` decides. For the planner to confirm which file is the source before editing.
- Existing wording suites read sections of the brief (for example `runtime-tier-wording.Tests.ps1`, the two operands and classify parity suites, `release-merge.Parity.Tests.ps1`). The new items are added as separate bullets so no pinned sentence changes.

## Proposed Design Options

### Approval capture

Option 1 (recommended): two thin hooks over one shared receipt library.

- `.claude/lib/ux-approval/UxApprovalReceipt.psm1` holds the pure and seam-driven logic: `ConvertFrom-UxApprovalPrompt` (fixed-form parser), `New-UxApprovalReceipt` (record builder), `Get-UxApprovalReceiptStoreRoot`, `Write-UxApprovalReceipt` (seams), and `Find-UxApprovalReceipt` (the lookup the coordinator consumes).
- `.claude/hooks/record-ux-approval.ps1` (Claude `UserPromptSubmit`) and `.codex/hooks/record-ux-approval.ps1` (Codex `UserPromptSubmit`, sibling of `authorize-root-epic-invocation.ps1`) parse their envelope, call the library, and emit `additionalContext`.
- Fixed form: the whole prompt, after removing trailing whitespace, matches `^/ux-approve (G[1-4]) ([a-z0-9][a-z0-9-]{0,63})$` case-sensitively, single line. No natural-language variant. Whether the Codex hook also accepts the `$ux-approve` prefix that Codex skills use is OQ-4.
- Receipt fields: `schema_version`, `gate`, `option`, `repository_root`, `repository_sha256`, `workflow` (slug read from `ux-state.json` through `UxWorkflow.psm1`), `prompt_sha256`, `receipt_sha256` (the value the approval record stores; definition in OQ-8), `session_id`, `runtime` (`claude` or `codex`), `turn_id` or `prompt_id` when present, `created_at`, `expires_at`.
- Hook outcome: never blocks the prompt. No match: exit 0, no output. Match with no active UX run for the repository: exit 0, `additionalContext` stating that no receipt was written and why. Match with a write: exit 0, `additionalContext` naming gate, option, and `receipt_sha256` (not the store path). Internal failure: exit 0 with `additionalContext` stating that no receipt was written; the Codex twin follows the same rule rather than the exit-2 rule of the epic hook, because blocking the owner's prompt serves no purpose here.
- Lookup result: an object with `Status` (`Found`, `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, `Replayed`), `Receipt`, and `Reason`; inputs are gate, option, repository root, workflow, `-Now`, optional `-NotBefore`, optional `-UsedReceiptSha256`, and the read and list seams.

Option 2: edit `authorize-root-epic-invocation.ps1` and `codex-authority-store.ps1` to handle both prompt families. Rejected: it changes a file whose tests pin epic behavior, couples two receipt lifecycles, and leaves the Claude hook without a shared implementation.

Option 3: Claude hook on `UserPromptExpansion` with a shipped `ux-approve` command. Not selected now: it may give a cleaner origin signal for typed commands, but there is no Codex equivalent and no repository precedent. It is the fallback if OQ-2 shows that `UserPromptSubmit` cannot separate typed prompts from injected ones.

### Write boundaries

Option A (recommended baseline): shared pure decision, two thin entries.

- `ux-write-boundary-policy.ps1` (byte-identical in `.claude/hooks`, `.codex/hooks`, and both bundles): `Get-UxWriteBoundaryPathClass` (preview, production, receipt-store, other) and `Get-UxWriteBoundaryDecision` (gate state and path class to allow or deny with a reason code such as `UX_WRITE_BOUNDARY_BLOCKED: UX_BOUNDARY_PREVIEW_BEFORE_G3`).
- `ux-write-boundary-command.ps1` (byte-identical twin): modelled Bash write commands to literal target operands, built on the shared scanner; returns targets, an unresolved flag, and an uncovered-form note.
- `enforce-ux-write-boundary.ps1` in each hooks folder: reads the envelope (Claude through `HookPayload.psm1`; Codex through `codex-pretooluse-file-mapping.ps1`), resolves the target worktree, reads `ux-state.json` and the profile through `UxWorkflow.psm1`, and applies the decision to every target including both sides of a rename.
- Rules: no `ux-state.json` in the resolved worktree and no receipt-store target: no output. Before G3 approved: deny preview and production. G3 approved, G4 not: allow preview, deny production. G4 approved: allow both. A path in both classes is production. A multi-target call is denied when any target is denied, and the reason lists the denied paths (UX-06: a preview edit that also touches a production path).
- Record per run: the hook adds `additionalContext` for an uncovered Bash form while a UX run is active, and the documentation lists the uncovered classes. Persisting uncovered events into the run record is the coordinator's duty (wave 2); the hook writes no state. Whether the hook should append to a log is OQ-9.

Option B (recommended addition if upstream exposes the data): receipt-backed gate state. The boundary hook treats a gate as approved only when `ux-state.json` says so and a receipt whose hash equals the approval record's `receipt_sha256` exists in the store. Editing `ux-state.json` alone then opens no boundary. Cost: one directory read per governed write while a UX run is active, and a dependency on the approval record being reachable from the state. Decision depends on Phase 0 item 5.

Option C: one hook file shared by both runtimes with runtime detection. Rejected: the envelope readers, the exit conventions, and the import forms differ, and the dependency-closure test requires recognized `$PSScriptRoot` forms per surface.

Recommendation: Option 1 with Option A, and Option B when Phase 0 confirms the approval record is reachable. "One PreToolUse hook for Claude and Codex" (D14) is met as one policy with one registered hook name per runtime.

## Proposed File Inventory

Sizes are estimates in logical lines.

Production (source tree):

| File | Est. lines | Notes |
| --- | --- | --- |
| `.claude/lib/ux-approval/UxApprovalReceipt.psm1` | 380 | Parser, builder, store root, writer, lookup. Split the lookup into `UxApprovalReceiptLookup.psm1` if it passes 500. |
| `.claude/hooks/record-ux-approval.ps1` | 150 | Claude `UserPromptSubmit` entry. |
| `.codex/hooks/record-ux-approval.ps1` | 170 | Codex `UserPromptSubmit` entry; published-or-self-hosted import form. |
| `.claude/hooks/ux-write-boundary-policy.ps1` and `.codex/hooks/ux-write-boundary-policy.ps1` | 220 each | Byte-identical twins. |
| `.claude/hooks/ux-write-boundary-command.ps1` and `.codex/hooks/ux-write-boundary-command.ps1` | 300 each | Byte-identical twins. |
| `.claude/hooks/enforce-ux-write-boundary.ps1` | 220 | Claude PreToolUse entry. |
| `.codex/hooks/enforce-ux-write-boundary.ps1` | 240 | Codex PreToolUse entry. |

Registration and distribution edits: `.claude/settings.json`; `.claude/hooks/pretooluse-dispatch.json`; `.codex/config.toml` (second `UserPromptSubmit` hook; dispatcher timeout 750); `.codex/hooks/pretooluse-dispatch.json`; the bundle copy of each; bundle copies of every new hook file; `extensions/drm-harness/resources/lib/ux-approval/UxApprovalReceipt.psm1`; `VIRTUAL_RESOURCE_DIRECTORIES` in `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` and its Python mirror (TypeScript and Python tests of those lists then apply); both `core.json` manifests; `config/harness-parity-matrix.json`; the two parity corpus files; the four copies of the execution-environment brief; the documentation of the non-cryptographic limit and the uncovered paths (location in OQ-10).

Batch budget: nine PowerShell production files in the source tree plus bundle copies exceed the direct-mode cap of three (`## Batch Budget`). The item checkpoint must select the `large` route before the first production edit, and copies made by a script are not counted.

Tests (mirrored):

| Test file | Covers |
| --- | --- |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Tests.ps1` | Parser table (fixed form, near misses, multi-line, case), builder fields, hash bytes, store root and outside-repository assertion, writer seams, create-new refusal. |
| `tests/scripts/claude-lib/ux-approval/UxApprovalReceipt.Lookup.Tests.ps1` | `Found`, `Missing`, `Expired`, `UnrelatedScope`, `Malformed`, `Replayed`; boundary instants; UX-07 receipt side. |
| `tests/scripts/claude-hooks/record-ux-approval.Tests.ps1` | Claude envelope fixtures; no match; no active run; write; internal failure; never blocks. |
| `tests/scripts/codex-hooks/record-ux-approval.Tests.ps1` | Codex envelope fixtures; same outcomes; import form. |
| `tests/scripts/claude-hooks/ux-write-boundary-policy.Tests.ps1` | Gate state by path class truth table; overlap rule; receipt-store class. |
| `tests/scripts/claude-hooks/ux-write-boundary-command.Tests.ps1` | Modelled write commands, redirections, unresolved operands, uncovered forms. |
| `tests/scripts/claude-hooks/ux-write-boundary.Parity.Tests.ps1` | Byte identity of the two twin files in four locations, `core.json` listings, line bounds, brief wording in four copies. |
| `tests/scripts/claude-hooks/enforce-ux-write-boundary.Tests.ps1` | Claude Write, Edit, MultiEdit, NotebookEdit, Bash; no `ux-state.json`; invalid state; sibling worktree target; UX-05 and UX-06 against the synthetic `electron-react-sidecar` fixture. |
| `tests/scripts/codex-hooks/enforce-ux-write-boundary.Tests.ps1` | Codex `apply_patch` add, update, delete, rename, multi-file; Edit; Write; Bash; exit conventions. |
| `tests/scripts/claude-hooks/ux-hooks.Registration.Tests.ps1` | Registration of the three hooks in settings, config, registries, and bundle copies; Codex timeout sum. |

Existing suites updated or re-run: `PreToolUseDispatch.ParityCorpus.Claude.ps1`, `PreToolUseDispatch.ParityCorpus.Codex.ps1`, `HarnessHookParity.RepoGate.Tests.ps1` (when the new parity groups are pinned), `codex-epic-runtime-contracts.Tests.ps1` (its config assertions must still hold), the push-down contract tests named in Finding E, and the Codex generator check.

## Open Questions

- OQ-1 (blocking for the spec). The criterion "the registration is generated from the harness sources" cannot be met as written: hook registrations are native (Finding B). Proposed rewording: "Hooks ship through the pack manifests; registrations are hand-edited in `.claude/settings.json`, `.codex/config.toml`, and the dispatcher registries with equal bundle copies and parity-matrix entries; no generated file is hand-edited and `Invoke-HarnessGeneration.ps1 -Check` reports no drift." Owner or epic planner to accept.
- OQ-2 (blocking for the spec). Does the Claude `UserPromptSubmit` envelope at the pinned version distinguish an owner-typed prompt from a scheduled task, a background subagent report, or a cross-session message? Needs the common-input-fields section of the reference and a live probe by the orchestrator from the main session. If no field exists, the spec states the limit and the fallback (Option 3).
- OQ-3 (blocking for the spec). Does a typed `/ux-approve G2 option-b` reach `UserPromptSubmit` on Claude when no command of that name exists, or is it rejected as an unknown command first? If a command must exist, which child ships the `ux-approve` skill or command (this feature or `ux-skills-and-agents`)?
- OQ-4 (non-blocking). Does the Codex hook accept `$ux-approve` in addition to `/ux-approve`? D11 fixes the `/` form; default is `/` only.
- OQ-5 (blocking for the plan). Which child publishes `.codex/lib/ux-workflow` for Codex consumers? If wave 0 does not, the Codex boundary and approval hooks cannot import the gate-state query in a destination repository.
- OQ-6 (non-blocking). Receipt expiry default; 60 minutes proposed.
- OQ-7 (non-blocking; for the planner to confirm by reading). How the dispatcher registries are regenerated (their `notes` say "regenerate rather than hand-edit"), and whether the Codex `core.json` generator picks up new hook files without an input edit.
- OQ-8 (blocking for the plan). Definition of `receipt_sha256` in the approval record: the SHA-256 of the receipt file bytes, or the `prompt_sha256` value. Phase 0 item 5 settles it from the upstream spec; this feature proposes the hash of the canonical receipt JSON bytes.
- OQ-9 (non-blocking). "Recorded per run" for uncovered paths: `additionalContext` from the hook plus a coordinator-written run record (proposed), or a hook-written log under `artifacts/orchestration/`.
- OQ-10 (non-blocking). Location of the limit documentation: a section in the `ux-orchestrate` skill (wave 2, not yet present), a rule source under `scripts/harness-generation/sources/rules/`, or `.claude/rules/orchestrator-state.md`. This feature can ship the text in the hook help blocks and the brief now and hand the skill text to wave 2.
- OQ-11 (non-blocking). Treatment of `MultiEdit` and `NotebookEdit` on Claude: both carry a `file_path` by assumption; confirm from the reference before listing them as covered.
- OQ-12 (non-blocking). Whether the approval hook should also bind the pending approval-manifest hash into the receipt when the state exposes it (strengthens "approved what was shown"); depends on Phase 0 item 5.

## Pre-Mortem

- Review checklists: the review could fail on a criterion that cites generated registration (OQ-1) or on documentation that overstates the control. Mitigation: the spec rewords the criterion, and the plan carries a task whose acceptance is the literal limit statement (prevents fabrication by assertion; not cryptographic authentication; direct store writes not prevented) in the hook help and the brief.
- Coverage: an entry file could fall below 85% line coverage because its entry section runs only as a process, and the twin files are measured once per source-tree copy (`.claude/hooks` and `.codex/hooks` are both coverage roots). Mitigation: logic in functions, entry sections of a few lines, and tests that dot-source both copies of each twin, as the test-execution-policy suites do.
- Mirror parity: a missed bundle copy, manifest line, parity-matrix entry, corpus envelope, or Codex timeout sum fails a contract suite; the brief changes in four copies. Mitigation: one plan task per mirror set with the suites of Finding C and Finding E as its check, and the brief-update task of Finding I named in the plan's Mirror parity bullet.
- File size: the Bash write-target file and the receipt library are the files most likely to pass 500 lines. Mitigation: the planned split points in the inventory, and a line bound asserted in the parity suite.
- Test isolation: a test could read the real user profile, write a receipt, or leave an environment variable set. Mitigation: store root, clock, and all file access are seams; no environment override exists in production code; the leak scan runs in the final QA loop through the launcher route.
- CI-only behavior: the Linux hook-suite job and the Windows shards do not run for a fast-mode child head, and path fixtures can pass on one platform only. Mitigation: synthetic forward-slash relative fixture paths, `Join-Path`, exact file-name case, and the CI-dependent criteria marked pending integration CI.
- Evidence: Phase 0 could record a pass against names that later change upstream, and a branch hook cannot be exercised by an isolated subagent. Mitigation: Phase 0 writes a contract-verification artifact under `evidence/other/` listing each verified name with the file and symbol it was read from, records BLOCKED when any is absent, and behavior evidence comes from Pester suites only.

## Automation Feasibility

- Spec, plan, implementation, tests, and local QA need no human step. The owner-typed approval is represented in tests by labeled fixture envelopes.
- Items that need the orchestrator (not this agent): confirming the upstream child's issue number and integration-branch state (`git`, `gh`); a live probe of the Claude `UserPromptSubmit` envelope from the main session for OQ-2 and OQ-3.
- Items that need the owner: acceptance of the OQ-1 rewording, and the OQ-2 fallback choice if the probe finds no origin field. A live end-to-end check that a typed `/ux-approve` writes a receipt can only be done by the owner in a non-isolated session after the hooks reach the default branch; until then it is reported as unverified and is not a completion condition for this child.

## Sources

Repository (feature worktree):

- `.dev/active/1327-ux-approval-capture-and-write-boundaries/issue.md`, `spec.md` (draft), `evidence/baseline/test-cadence-tier.2026-12-31T01-20.md`
- `.dev/epics/ux-gated-workflow/epic.md` (`## Shared Design`, `## Planned Contract Names`, `## Acceptance Scenario Ownership`)
- `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D11 to D14), `intake/drm-harness-ux-handoff.md` (sections 4, 6, 7, 8)
- `.claude/skills/execution-environment/SKILL.md`
- `.codex/hooks/authorize-root-epic-invocation.ps1`, `codex-authority-store.ps1`, `record-subagent-routing-attestation.ps1`, `enforce-epic-root-invocation.ps1`, `codex-pretooluse-file-mapping.ps1`, `enforce-file-size-limit.ps1`, `hook-dispatch.ps1`, `hook-target-worktree.ps1`, `pretooluse-dispatch.json`; `.codex/config.toml`
- `.claude/settings.json`; `.claude/hooks/pretooluse-dispatch.json`, `persist-session-id.ps1`, `enforce-orchestration-preimplementation-gate-operands.ps1`, `enforce-pr-author-skill-helpers.ps1`, `hook-command-scanner.ps1`, `hook-command-invocation.ps1`, `hook-command-invocation-operands.ps1`, `enforce-docs-role-write-scope.ps1`, `enforce-owner-directive-pass-down.ps1`, `validate-task-researcher-output.ps1`
- `.claude/lib/hook-payload/HookPayload.psm1`, `.claude/lib/hook-dispatch/HookDispatch.psm1`, `HookDispatchRunner.psm1`, `.claude/lib/worktree-resolution/HookTargetWorktree.psm1`
- `scripts/harness-generation/Invoke-HarnessGeneration.ps1`, `HarnessMcpConfig.psm1`; `scripts/harness/HarnessInventory.psm1`, `HarnessHookParity.psm1`, `HarnessParityMatrix.psm1`; `config/harness-parity-matrix.json`, `config/poshqc-coverage.json`, `config/poshqc-scan.json`
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`, `powershell.json`; `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json`, `shared.json`; `extensions/drm-harness/resources/lib/`; `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts`
- Tests: `tests/scripts/codex-hooks/authorize-root-epic-invocation.Tests.ps1`, `codex-epic-runtime-contracts.Tests.ps1`, `epic-provenance.Tests.ps1`, `subagent-attestation-persistence.Tests.ps1`; `tests/scripts/claude-hooks/PreToolUseDispatch.Parity.Tests.ps1`, `test-execution-policy.Registration.Tests.ps1`; `tests/scripts/harness/HarnessHookParity.RepoGate.Tests.ps1`; `tests/scripts/claude-lib/ClaudeLibModuleConvention.Tests.ps1`; `tests/scripts/dev_tools/test_push_down_pack_manifest_dependency_closure.py`, `test_push_down_claude_pack_manifest_completeness.py`

External:

- Claude Code hooks reference, `https://code.claude.com/docs/en/hooks`, read 2026-12-30 (sections on matcher support, `UserPromptSubmit`, `UserPromptExpansion`, and exit-code behavior). The common-input-fields section was read only in summary; OQ-2 records what remains to confirm.
