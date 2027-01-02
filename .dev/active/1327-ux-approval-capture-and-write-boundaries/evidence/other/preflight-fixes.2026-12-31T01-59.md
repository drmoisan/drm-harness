# Preflight Fixes

Timestamp: 2026-12-31T01-59
Plan: .dev/active/1327-ux-approval-capture-and-write-boundaries/plan.2026-12-30T20-18.md

Every entry is a trivial in-place fix to task text or plan preamble. No task was added, removed, or reordered. The plan was validated after the fixes: the installed MCP validator (`artifact_type: "plan"`) returned ok, and the branch-current Python CLI printed `plan validation passed`.

## Fixes

1. P2-T3 | citation correction | The task cited `development-docs-import-order.Tests.ps1` as a suite that accepts the import order of the new Codex capture hook. That suite selects only files whose text names `DevelopmentDocsRoot.psm1`, so it does not read the new hook. The text now cites the two-branch form of the existing Codex importers and `test_every_psscriptroot_occurrence_is_recognized`, and states that P2-T4 carries the check for this file.
2. P4-T1 | missing symbol with unambiguous intent | Added `Read-ClaudeHookRawPayload` as the payload reader, because `tests/scripts/claude-hooks/PreToolUsePayload.Contract.Tests.ps1` requires an `Import-Module` reference to `HookPayload.psm1` and a call of that function in every hook registered in `.claude/hooks/pretooluse-dispatch.json`.
3. Settled Facts item 5 | citation completion | Added three suites that derive their hook set from the registrations and therefore apply to the new registered hooks without an edit: `tests/scripts/claude-hooks/PreToolUsePayload.Contract.Tests.ps1`, `tests/scripts/codex-hooks/codex-bundle-hook-probe.Tests.ps1`, and `tests/scripts/dev_tools/test_codex_core_manifest_closure.py`.
4. P6-T4 | tool route restated | Replaced the literal command `python scripts/dev_tools/generate_codex_agent_variants.py --check` with "the Codex generator `--check`", the wording P7-T8 uses. The route is owned by the execution-environment brief (module form through Poetry).
5. P6-T11 | phase-gate union completion | Added `PreToolUsePayload.Contract.Tests.ps1`, `codex-bundle-hook-probe.Tests.ps1`, and `test_codex_core_manifest_closure.py` to the union. Each reads a registry or manifest path that Phase 6 changes, so the test-selection rule of `## Test Cadence (Mandatory)` places it in the union.
6. P7-T4, P7-T5, P7-T6 | evidence field names | Added the final-QA evidence fields that `### Runtime Tiers` requires of each final-QA test artifact: `Restart reason:`, `Trigger files:`, and `Duration seconds:` on all three, and `Pass type: full` and `Tier: CURRENT` on P7-T6, which named none.
7. P5-T3, P6-T9 | tag formatting | Added the `[expect-fail]` tag after the task ID of the two tasks whose acceptance permits named failing rows, and named the task-check evidence file that lists those rows as confirmed failing. The acceptance meaning is unchanged.
8. Open Questions / Notes, first bullet | factual correction | The bullet stated that silence on a dependency-load failure would fail suites S1 to S6 and B1 to B3. The guard suites also admit a `Design` exemption (entry `D2` of `HookImportFailureExemptions.Helpers.ps1`), pinned by test `S8: names every exemption with its justification`. The bullet now states that the alternative needs such an entry and an edit to that test.

## Side effect

The branch-current validator was run as `env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan <plan-path>` before `poetry install` had been run in the worktree. Poetry created a `.venv` directory at the worktree root. The directory is gitignored and no tracked file changed. The execution run still needs `env -u VIRTUAL_ENV poetry install` before its first Poetry command.
