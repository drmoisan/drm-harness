# Preflight Fixes

Timestamp: 2027-01-01T09-11
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md (Version 0.7)

Repeat single-pass preflight after issue #1326 merged into `epic/ux-gated-workflow-integration` and the integration branch was synchronized with `main`. Every fix below edits task text, plan preamble, or `## Settled Facts` only. No task was added, removed, or reordered. Three substantive defects were found and are not fixed here; they are listed at the end and returned to the planner.

## Fix 1

- Location: `Upstream names` paragraph (preamble)
- Defect class: stale anchor (role names for symbols that now exist)
- Change made: the paragraph now records the names read from the tree: `Read-UxGateState` and `Get-UxGateState` (gate-state query), `Get-UxApplicationProfile` with its selection file `.dev/ux/application-profile.json` and the `profiles` folder as the profile root, the literal state path (the library defines no constant), the field `workflow_slug`, the status literal `approved` and `PermittedScope`, and the pattern form of `production_paths` and `preview_paths`. P0-T7 still verifies them.
- Basis: `.claude/lib/ux-workflow/UxWorkflow.psm1` (export list), `UxGateState.psm1` (`Read-UxGateState`, `Get-UxGateState`), `UxProfile.psm1` (`Get-UxApplicationProfile`), `profiles/electron-react-sidecar.json`.

## Fix 2

- Location: P0-T7, item 3
- Defect class: acceptance wording that would record `BLOCKED` for a fact that is not a blocker
- Change made: the item accepts the statement that the library defines no state path constant and that the literal path is used; an absent constant is not `BLOCKED`.
- Basis: no constant for `artifacts/orchestration/ux-state.json` exists under `.claude/lib/ux-workflow/`; the path appears only in help text as the normal value of `-StatePath`.

## Fix 3

- Location: `Test names` paragraph (preamble) and P4-T6
- Defect class: literal formatting of test rows (the asserted values are unchanged)
- Change made: rows of one literal `-ForEach` table whose values differ only by letter case carry a distinct label key. P4-T6 names the rule for its `ux-approve`, `UX-APPROVE`, and `Ux-Approve` rows.
- Basis: `Get-BlockDiscriminator` of `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1` substitutes each row value into the name, appends every key and value, and folds the result to upper case; two sibling rows that then match are reported as a collision.

## Fix 4

- Location: P1-T1
- Defect class: stale statement
- Change made: the sentence that described the `.claude/lib/ux-workflow` entry as possibly missing now states that the entry issue #1326 added is kept unchanged and that the new `.claude/lib/ux-approval` entry is placed directly after it. The acceptance condition is unchanged.
- Basis: `quality-tiers.yml` holds the `.claude/lib/ux-workflow` entry with tier `T3`.

## Fix 5

- Location: P4-T2
- Defect class: wording (no upstream path-class function exists)
- Change made: "the mocked gate state and path class" now reads "the mocked gate state and the mocked profile path lists".
- Basis: the library exports no path-matching function; path classes derive from `production_paths` and `preview_paths` of `Get-UxApplicationProfile`.

## Fix 6

- Location: P1-T5, P2-T5, P3-T5, P4-T7, P5-T4, P6-T11
- Defect class: phase-gate union missing two repository-wide suites that read every new file
- Change made: each gate union names `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` and `tests/scripts/claude-runtime/test-name-uniqueness.Tests.ps1`. P6-T11 already named the first and gains the second.

## Fix 7

- Location: P6-T2, P6-T3, P6-T11, `## Settled Facts` item 5
- Defect class: changed existing behavior whose asserting tests were not named
- Change made: the `ux-approval` pair is inserted directly before the `ux-workflow` pairs in both publishers and is not appended. The two tests that pin the last two entries are named with the disposition unchanged, both acceptance conditions require them to pass, and the P6-T11 union names both test files. `## Settled Facts` item 5 records them, records that the flat `ux-approval` folder needs one pair only, and records the uniqueness suite.
- Basis: test `lists the ux-workflow pairs as the last two entries of VIRTUAL_RESOURCE_DIRECTORIES` of `extensions/drm-harness/test/lib/push-down/codex-agents-ux-workflow-directory.test.ts` and test `test_ux_workflow_pairs_are_last_two_virtual_directories` of `tests/scripts/dev_tools/test_push_down_codex_ux_workflow_virtual_directory.py`, both added by issue #1326.

## Fix 8

- Location: P6-T4
- Defect class: note (shared file edited concurrently)
- Change made: the task states that the edit adds lines only and reorders or reformats no existing line of either `core.json`, because issue #1329 edits the Claude `core.json` concurrently.

## Facts re-derived and found unchanged

- Codex registry: 24 hooks, timeout 30 each, sum 720; `.codex/config.toml` dispatcher timeout 720; both bundle copies equal.
- Claude dispatcher matcher names no `Skill`; the group with matcher `Write|Edit|MultiEdit|NotebookEdit|Bash` holds `enforce-docs-role-write-scope.ps1` alone.
- Codex group matcher `^(Bash|shell_command|apply_patch|Edit|Write|mcp__.*)$` exists.
- Every test name and symbol cited in `## Settled Facts` and in the inventory `X` rows was found in the file the plan names.
- No skill uses `disable-model-invocation` today.
- `tests/scripts/dev_tools/test_check_quality_tiers.py` gained two tests that use synthetic manifests; its disposition is unchanged.
- `.claude/agent-memory` is ignored by `.gitignore`, so no memory path can enter the branch diff and the scope condition of P7-T8 is unaffected. P7-T8 was not edited.
- P7-T11 records the live `/ux-approve` check as `Result: UNVERIFIED`; no task, gate, or criterion reads its result.
- `.codex/lib/ux-workflow` and its `profiles` pair are published in both publishers, stored under `extensions/drm-harness/resources/lib/ux-workflow/`, and listed in the Codex `core.json`. `artifacts/orchestration/ux-state.json` is in `$script:CheckpointPaths` of the preimplementation gate.
- `<FEATURE>/spec.md` and `user-story.md` are unchanged since the earlier clearance.

## Substantive defects returned (not fixed)

1. Receipt lookup seam. Schema S3 of the issue #1326 spec and `Get-UxReceiptMismatch` of `UxApprovalRecord.psm1` require the `-ReceiptLookup` seam to take `receipt_sha256` and `session` and to return an object with the fields `gate`, `option`, `repository`, `workflow_slug`, `receipt_sha256`, `session`, `recorded_at`, and `expires_at`, and the upstream spec states that this child supplies the real lookup. DD-5 names the fields `repository_root`, `repository_sha256`, `workflow`, `session_id`, and `created_at`, and holds no `receipt_sha256` field; DD-7 looks up by gate, option, and scope and defines `Receipt` only for `Found`, so an expired or used receipt cannot be returned for `Get-UxResumptionReport`.
2. `.dev/ux/` write classification. Orchestrator decision 1 and `## Cross-Child Dependencies` of the issue #1326 spec defer the preimplementation-gate classification of `.dev/ux/**/*.json` writes to this child. This spec and plan hold no requirement, task, or out-of-scope statement for it.
3. Upstream accessors. The root module exports no function that returns `workflow_slug`; only `Read-UxStateDocument` of `UxGateState.psm1` returns the state content, and its help marks it private to the library. The library exports no path-matching function and the upstream spec defines no matching semantics for `**` and `*`, so the plan must state them and test them.

## Validation after the fixes

Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md
EXIT_CODE: 0
Output Summary: plan validation passed.

## Self-check

The fixes cite no line number and no commit identifier, quote only asserted literals and names, and use neutral wording.
