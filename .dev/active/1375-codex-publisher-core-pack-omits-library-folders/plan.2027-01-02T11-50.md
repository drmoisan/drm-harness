# 2027-01-01-codex-publisher-core-pack-omits-library-folders (Plan)

- **Issue:** #1375
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 1.0
- **Work Mode:** full-bug
- **Requirements source:** `spec.md` (acceptance criteria are cited as AC-1 to AC-11, in spec order)
- **Runtime tiers:** pytest=CURRENT

## Scope and Conventions

- `<FEATURE>` is `.dev/active/1375-codex-publisher-core-pack-omits-library-folders`.
- `SCRATCH` is `<session scratchpad>/issue-1375/`.
- Languages in scope: Python only. Tool routes, launchers, and command restrictions are in the `execution-environment` skill; test cadence is in the `atomic-plan-contract` skill.
- The "main module" is `scripts/dev_tools/push_down_codex_and_agents_customizations.py`; the "new module" is `scripts/dev_tools/push_down_codex_virtual_resources.py`; the "new test file" is `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py`.
- The implementation base may be a later `main` that adds a version bump. No condition here depends on a version string, and every scope comparison uses the merge base of `origin/main` and `HEAD`.
- Evidence files are named with the UTC write time in place of `<timestamp>`.

## Design

1. The new module holds the mapping constants, the virtual filesystem class, and the completeness check. The main module imports them in both its `scripts.dev_tools` and its `dev_tools` fallback import branch.
2. The virtual filesystem receives two filesystems: the unfiltered one, used only to list mapped resource directories, and the existing filtering one, used for everything else. Each stored file is mapped to its destination-relative path and kept when `published_paths` is `None` or contains that path.
3. The `VIRTUAL_RESOURCE_PAIRS` files stay unconditional in every mode.
4. In pack mode, before the copy engine runs, the check enumerates `PUBLISHED_ROOT_FOLDERS` through the composed filesystem and raises the existing `ManifestError` if a listed path is absent. With the legacy C# variant, a canonical C# path whose legacy read source does not exist also counts as absent, because otherwise the copy fails after partial writes.
5. Full-tree mode does not run the check.

## Existing Tests and Dispositions

All are under `tests/scripts/dev_tools/`. None is edited.

| Test | Disposition |
|---|---|
| `test_push_down_codex_and_agents_virtual_paths.py`: `test_module_pairs_publish_renamed_resources_in_pack_mode` | Unchanged. Both synthetic manifests list only `.codex/config.toml`, which is seeded; the pairs stay unconditional |
| Same file: the full-tree and mirror-identity tests | Unchanged. Full-tree mode runs no check; root constants keep their values |
| `test_push_down_codex_and_agents_variant_packs.py`: `test_selected_typescript_pack_writes_only_core_and_typescript_paths` | Unchanged. Both listed paths are seeded |
| Same file: `test_selected_legacy_csharp_writes_variant_content_to_canonical_paths`, `test_push_down_codex_repeated_generation_is_deterministic` | Unchanged. `_seed_legacy_variant_tree` seeds every canonical path and every legacy source |
| Same file: `test_invalid_csharp_variant_pack_combination_fails_before_writes` | Unchanged. The pack-name error is raised before the check |
| `test_push_down_codex_and_agents_customizations.py`: `test_every_selected_pack_generates_identical_handoff_runtime_files` | Unchanged. All five handoff paths and the marker path are seeded; its `legacy` case lists no canonical C# path |
| Same file: the remaining publisher tests | Unchanged. They use full-tree mode or read files only |
| `test_push_down_codex_ux_workflow_virtual_directory.py`, `test_push_down_codex_ux_evidence_virtual_directory.py` | Unchanged. They read `VIRTUAL_RESOURCE_DIRECTORIES` from the main module, which still exports it in the same order |
| `test_push_down_pack_manifest_dependency_closure.py`, `test_codex_core_manifest_closure.py` | Unchanged. The first imports both mapping constants from the main module, the second only `VIRTUAL_RESOURCE_PAIRS`; neither runs the publisher |
| `test_push_down_codex_pack_selection.py` | Unchanged. The pack-selection module is not edited |

No test or configuration was found that enumerates individual `scripts/dev_tools` modules. `quality-tiers.yml` classifies the directory, and the coverage `source` in `pyproject.toml` includes it, so the new module is measured without a configuration edit.

## Write Set

- `scripts/dev_tools/push_down_codex_virtual_resources.py` (create)
- `scripts/dev_tools/push_down_codex_and_agents_customizations.py` (modify)
- `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` (create)
- `docs/ux-gated-workflow.md` (modify)
- `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1` (modify)
- `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/**` (modify)

## Pre-Mortem

- Review checklists: a reviewer could report that unlisted `VIRTUAL_RESOURCE_PAIRS` files still publish. The spec states this as retained behavior, and [P1-T1] asserts that the excess is limited to those destinations.
- Coverage: the new module is in the denominator. [P1-T2] covers the success, missing-path, legacy-source, and full-tree branches; [P3-T3] reads per-file line and branch figures. The fallback import branch carries the existing `# pragma: no cover` form.
- Mirror parity: a search of `extensions/drm-harness/resources/` found no copy of any `push_down_*.py` file, so there is no mirror or bundle copy to update. The TypeScript port mirrors the two mapping constants, whose values and order do not change. No fact in the execution-environment brief changes, so no brief-update task is needed.
- File size: the main module is near the 500-line guidance and shrinks because the mapping moves out. The new module and the new test file stay below 500 lines.
- Test isolation: the real-tree test keeps all writes in memory, creates no temporary file, and compares only with the manifests, so untracked local files cannot change the result. The gate is one `pytest -n auto` run, re-run only after a fix; `Invoke-PoshQCParallelTest` and Jest are not applicable because no PowerShell or TypeScript file changes.
- CI-only behavior: a listed file that exists only in a local tree would fail on a clean checkout. The per-pack test runs in CI on a clean checkout, and its failure message names the path. Real-tree listings and reads are cached for the module so that CI time is not materially changed.
- Evidence: fail-before and pass-after runs, the CLI comparison, and the gates each have a named artifact; a missing artifact leaves its task unchecked.

### Phase 0 — Baseline Capture

- [x] [P0-T1] Prepare the worktree Poetry environment once, as `## Worktree Python Environment` of the `execution-environment` skill states, and record the Black, Ruff, and Pyright baselines with command, exit code, and finding count in `<FEATURE>/evidence/baseline/python-static.<timestamp>.md`. Acceptance: the artifact holds all three results.
- [x] [P0-T2] Record the `Phase 0 baseline` of the `pytest` suite: the CI merge-base evidence when `Invoke-TestCadence` `baseline` reports it as usable, otherwise one local parallel run with coverage and the fallback reason code. Acceptance: the `ci-baseline.pytest` file or `<FEATURE>/evidence/baseline/pytest.<timestamp>.md` records pass and fail counts, repo-wide coverage, line and branch coverage of the main module, and `Duration seconds:`.

### Phase 1 — Regression Tests (fail before the fix)

- [x] [P1-T1] [expect-fail] Create `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` with the per-pack real-tree test, parametrized over the six selections `core`, `python`, `powershell`, `typescript`, C# modern, and C# legacy. It runs the public publisher function with the repository as source root and a synthetic destination. An overlay filesystem reads the repository through `RealPushDownFileSystem`, caches listings and text at module scope, and holds every write in memory. The expected set is the union of the `paths` of the real `core.json` and the selected manifest, parsed from JSON in the test without `compute_published_paths`. Acceptance: the test asserts, with the offending paths in the message, that expected minus published is empty and that published minus expected is a subset of the `VIRTUAL_RESOURCE_PAIRS` destinations; all six cases fail on the first assertion because of `.codex/lib/` paths, and each case takes less than 10 seconds.
  - Context:
    - Edit: `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` | `RepositoryOverlayFileSystem`
    - Edit: `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` | `test_pack_selection_publishes_every_manifest_path`
    - Match: `scripts/dev_tools/push_down_copilot_customizations_filesystem.py` | `PushDownFileSystem`
    - Test: `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` | `test_pack_selection_publishes_every_manifest_path`
- [x] [P1-T2] [expect-fail] Add the synthetic tests to `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py`, using `RecordingFileSystem` and `write_manifest`, with the source root containing the bundle. The no-write assertions compare the files and directories of the recording filesystem before and after the call. Acceptance: these five tests fail because of the defect: `test_listed_library_file_is_published_in_pack_mode`, `test_unpublishable_listed_path_raises_before_any_write` (cases: absent physical source, absent library source, library folder without a mapping), `test_error_names_every_missing_path_in_sorted_order`, `test_missing_legacy_variant_source_raises_before_any_write`, and `test_main_propagates_manifest_error_for_missing_path`; and these two pass: `test_unlisted_library_file_is_not_published_in_pack_mode` and `test_full_tree_mode_ignores_unpublishable_manifest_path`.
  - Context:
    - Edit: `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` | `test_unpublishable_listed_path_raises_before_any_write`
    - Match: `tests/scripts/dev_tools/push_down_customizations_test_support.py` | `RecordingFileSystem`
    - Match: `scripts/dev_tools/push_down_codex_pack_selection.py` | `ManifestError`
    - Test: `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` | `test_error_names_every_missing_path_in_sorted_order`
- [x] [P1-T3] Record the fail-before run of the new test file in `<FEATURE>/evidence/regression-testing/fail-before.<timestamp>.md`, with a non-zero `EXIT_CODE:` and a matching `ExpectedExitCode:`. Acceptance: the artifact lists the six per-pack failures, the missing library folders named in their messages, the five synthetic failures, and the two passing tests.
- [x] [P1-T4] [phase-gate] Run the phase gate over the union of the test selections of [P1-T1] and [P1-T2] and record `<FEATURE>/evidence/qa-gates/phase-gate.P1.<timestamp>.md`. Acceptance: the static stages pass, and the only unit failures are the `[expect-fail]` tests named in [P1-T1] and [P1-T2], each confirmed failing and listed by name.

### Phase 2 — Fix

- [x] [P2-T1] Create `scripts/dev_tools/push_down_codex_virtual_resources.py` with the library directory constants, `VIRTUAL_RESOURCE_PAIRS`, `VIRTUAL_RESOURCE_DIRECTORIES`, and `VIRTUAL_ROOT_FOLDERS` (values and order unchanged), the virtual filesystem class, and the completeness check, as items 2 to 4 of `## Design` state. The check raises `ManifestError` with every missing path in sorted order and performs no write. Acceptance: the module has full type hints and the docstrings that the commenting rule requires, imports nothing from the main module, and passes Black, Ruff, and Pyright without a new suppression.
  - Context:
    - Edit: `scripts/dev_tools/push_down_codex_virtual_resources.py` | `VirtualResourceFileSystem`
    - Edit: `scripts/dev_tools/push_down_codex_virtual_resources.py` | `assert_listed_paths_published`
    - Match: `scripts/dev_tools/push_down_codex_pack_selection.py` | `resolve_variant_source_path`
    - Match: `scripts/dev_tools/push_down_codex_filesystem.py` | `ExcludingFileSystem`
    - Test: `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` | `test_unpublishable_listed_path_raises_before_any_write`
- [x] [P2-T2] Update `scripts/dev_tools/push_down_codex_and_agents_customizations.py` to remove the moved constants and `_RoutingConfigFileSystem`, import them from the new module in both import branches, pass the unfiltered filesystem and the published paths, and call the check in pack mode before the copy engine. `VIRTUAL_RESOURCE_PAIRS`, `VIRTUAL_RESOURCE_DIRECTORIES`, and `PUBLISHED_ROOT_FOLDERS` stay importable from it and are listed in `__all__`. Acceptance: every test of the new test file passes, and every test listed in `## Existing Tests and Dispositions` passes without an edit.
  - Context:
    - Edit: `scripts/dev_tools/push_down_codex_and_agents_customizations.py` | `push_down_customizations`
    - Edit: `scripts/dev_tools/push_down_codex_and_agents_customizations.py` | `PUBLISHED_ROOT_FOLDERS`
    - Match: `scripts/dev_tools/push_down_codex_virtual_resources.py` | `VirtualResourceFileSystem`
    - Test: `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` | `test_pack_selection_publishes_every_manifest_path`
    - Test: `tests/scripts/dev_tools/test_push_down_codex_and_agents_virtual_paths.py` | `test_module_pairs_publish_renamed_resources_in_pack_mode`
- [x] [P2-T3] Record the pass-after run of the new test file in `<FEATURE>/evidence/regression-testing/pass-after.<timestamp>.md`. Acceptance: exit code 0, all six per-pack cases and all seven synthetic tests pass, and no test was edited after [P1-T3] except for formatting.
- [x] [P2-T4] [phase-gate] Run the phase gate over the union of the test selections of [P2-T1] and [P2-T2], which includes every test file listed in `## Existing Tests and Dispositions`, and record `<FEATURE>/evidence/qa-gates/phase-gate.P2.<timestamp>.md`. Acceptance: one clean pass of every stage with zero failing tests.

### Phase 3 — Final QA

- [x] [P3-T1] Run Black, Ruff, and Pyright across the repository and record the final-QC static artifact `<FEATURE>/evidence/qa-gates/python-static.<timestamp>.md` with each command, exit code, and finding count. Acceptance: zero findings and no file rewritten in the recorded pass; after a failure or a rewrite, the loop restarts from this task.
- [x] [P3-T2] Run the full `pytest` suite once through the launcher with line and branch coverage and record `<FEATURE>/evidence/qa-gates/pytest.<timestamp>.md`, including the pass type, tier, restart reason, trigger files, and `Duration seconds:` fields. Acceptance: zero failing tests, and numeric repo-wide line and branch coverage from the JSON report.
- [x] [P3-T3] Record the coverage comparison in `<FEATURE>/evidence/qa-gates/coverage-delta.<timestamp>.md` from the [P3-T2] run. Acceptance: the new module and the main module each have at least 85% line and 75% branch coverage, all changed executable lines are covered or listed, and the main module and repo-wide figures show no drop when the [P0-T2] baseline is local; a CI baseline is recorded for the CI-to-CI comparison at S9.
- [x] [P3-T4] Run the publisher CLI with `--packs core` into an existing, empty folder under `SCRATCH`, compare the folder with the real `core.json` through a helper script under `SCRATCH`, and record `<FEATURE>/evidence/other/cli-core-publication.<timestamp>.md`. Acceptance: exit code 0, the listed-minus-present set is empty, and the present-minus-listed set holds only `VIRTUAL_RESOURCE_PAIRS` destinations.
- [x] [P3-T5] Compare the branch with the merge base of `origin/main` and `HEAD`, including untracked files, and record `<FEATURE>/evidence/other/diff-scope.<timestamp>.md`. Acceptance: apart from agent notes under `.claude/agent-memory/`, every changed path equals or is matched by an entry of `## Write Set`, so no other publisher and no existing test file changed.
- [x] [P3-T6] Check off the satisfied acceptance criteria in `<FEATURE>/spec.md` and record the criterion-to-evidence list in `<FEATURE>/evidence/other/acceptance-status.<timestamp>.md`. Acceptance: each checked criterion cites an existing artifact; the CI part of AC-11 is recorded as pending until the pull-request run is green.
- [x] [P3-T7] Resolve the three review templates through `resolve_policy_audit_template_asset` with the selectors `template`, `code-review-template`, and `feature-audit-template`, walk them against the merge-base diff, and write `<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`. Acceptance: one PASS, FAIL, or N/A row per checklist item plus the superseded-statements and multi-runtime rows, and no FAIL row; a FAIL is fixed and the loop is re-run from [P3-T1].

## Requirement Test Inventory

- R-001 | Every path listed by core and the selected manifest is published, for each of six selections (AC-1) | P1-T1, P2-T2 | TEST: test_pack_selection_publishes_every_manifest_path
- R-002 | The published excess is a subset of the pair destinations (AC-2) | P1-T1, P2-T1 | TEST: test_pack_selection_publishes_every_manifest_path
- R-003 | The per-pack test fails before and passes after the fix (AC-3) | P1-T3, P2-T3 | NO-TEST: ordering of recorded runs, shown by the fail-before and pass-after artifacts
- R-004 | CLI run with the core pack publishes every listed path (AC-4) | P3-T4 | NO-TEST: recorded CLI run on the real filesystem; the in-memory equivalent is R-001
- R-005 | A listed library file is published when the source root contains the bundle | P1-T2, P2-T1 | TEST: test_listed_library_file_is_published_in_pack_mode
- R-006 | An unlisted stored library file is not published in pack mode (AC-5) | P1-T2, P2-T1 | TEST: test_unlisted_library_file_is_not_published_in_pack_mode
- R-007 | A listed path with an absent source or an unmapped library folder raises ManifestError with no write (AC-6) | P1-T2, P2-T1 | TEST: test_unpublishable_listed_path_raises_before_any_write
- R-008 | The error names every missing path in sorted order (AC-6) | P1-T2, P2-T1 | TEST: test_error_names_every_missing_path_in_sorted_order
- R-009 | A missing legacy C# read source raises before any write (AC-6) | P1-T2, P2-T1 | TEST: test_missing_legacy_variant_source_raises_before_any_write
- R-010 | The CLI entry point propagates the error (AC-7) | P1-T2, P2-T2 | TEST: test_main_propagates_manifest_error_for_missing_path
- R-011 | The pairs are published in pack mode when unlisted (AC-8) | P2-T2 | TEST: test_module_pairs_publish_renamed_resources_in_pack_mode
- R-012 | Full-tree mode runs no completeness check (AC-9) | P1-T2, P2-T2 | TEST: test_full_tree_mode_ignores_unpublishable_manifest_path
- R-013 | Full-tree output is unchanged (AC-9) | P2-T2 | TEST: test_push_down_customizations_copies_codex_and_agents_paths
- R-014 | Mapping constants keep their order and stay importable from the main module | P2-T1, P2-T2 | TEST: test_ux_workflow_pairs_are_last_two_virtual_directories
- R-015 | No other publisher changes (AC-10) | P3-T5 | NO-TEST: property of the branch diff, shown by the diff-scope artifact
- R-016 | The normal gates pass (AC-11) | P3-T1, P3-T2, P3-T3 | NO-TEST: gate results, shown by the final-QC artifacts and CI
