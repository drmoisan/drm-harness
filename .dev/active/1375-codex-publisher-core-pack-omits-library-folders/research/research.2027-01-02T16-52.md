# Research: Codex publisher omits library folders in pack mode (#1375)

- Issue: 1375
- Date: 2027-01-02T16-52
- Method: static reading (Read, Grep, Glob). No publisher, test, or toolchain command was run for this research. The reproduction figures come from the orchestrator and are marked as such.

## 1. Cause

File: `scripts/dev_tools/push_down_codex_and_agents_customizations.py`.

1. The shared `.codex/lib` files are stored under `extensions/drm-harness/resources/lib/<dir>/` and published at `.codex/lib/<dir>/`. Two hand-kept constants hold the mapping:
   - `VIRTUAL_RESOURCE_PAIRS` (lines 72-94): three `config/` files and three `codex-routing` modules, file by file.
   - `VIRTUAL_RESOURCE_DIRECTORIES` (lines 105-114): eight directory pairs (`discovery-validation`, `epic-wave`, `development-docs`, `ux-evidence`, `ux-evidence/templates`, `ux-approval`, `ux-workflow`, `ux-workflow/profiles`).
2. `push_down_customizations` (lines 345-356) passes the pack-filtering `ExcludingFileSystem` to `_RoutingConfigFileSystem` as `inner`.
3. `_RoutingConfigFileSystem.__init__` (lines 202-208) expands the directory pairs with `inner.list_files(resource_root)`, so the pack filter sees the **stored** path.
4. `ExcludingFileSystem._is_pack_included` (`scripts/dev_tools/push_down_codex_filesystem.py`) tests the source-relative path for membership in `published_paths`. With the repository CLI, `source_root` is the repository root, so the tested path is `extensions/drm-harness/resources/lib/<dir>/<file>`. The manifest holds `.codex/lib/<dir>/<file>`. No stored path matches, and every directory-mapped file is dropped before it is mapped.

Why only some folders, and only with `--packs`:

- `codex-routing` is mapped by `VIRTUAL_RESOURCE_PAIRS`, which is checked with `is_file`. That call is not pack-filtered, so those files publish whatever the manifest says.
- Without `--packs`, `published_paths` is `None` and the filter admits every file.
- No step compares the published set with the manifest, so the run exits 0.

The orchestrator's reproduction agrees: with `--packs core`, the published `.codex/lib` files are the `codex-routing` ones, and the missing files all belong to the six directory-mapped libraries.

Other hand-kept copies of the mapping: `extensions/drm-harness/src/lib/push-down/codex-agents-customizations.ts` holds the same two lists, documented as mirrors of the Python constants. No PowerShell copy of the lists was found.

## 2. Fix design

### Published set

- List the resource directories through the **unfiltered** filesystem, map each file to its destination path, then keep it only if `published_paths` is `None` or contains the destination-relative path.
- The manifest then decides which directory-mapped files publish. `VIRTUAL_RESOURCE_DIRECTORIES` remains only as a storage-location map.
- Keep `VIRTUAL_RESOURCE_PAIRS` unconditional. `config/orchestration-routing.json` is not listed in the Codex `core.json` (it is listed in `shared.json`, which the Python publisher does not load), and `test_module_pairs_publish_renamed_resources_in_pack_mode` pins this behavior.

### Listed path that is not published

- In pack mode, before the copy engine runs, enumerate `PUBLISHED_ROOT_FOLDERS` through the composed filesystem and compare the destination-relative paths with `published_paths`.
- If a listed path is absent, raise the existing `ManifestError` naming every missing path in sorted order. Nothing is written. `main` has no handler for `ManifestError`, so the CLI ends with a traceback and a non-zero exit, as for its other manifest errors.
- Full-tree mode is unchanged.

A new library folder that is listed in a manifest but has no location mapping then fails explicitly.

### Files legitimately not published (Codex)

| Category | Result |
|---|---|
| `.codex/state/` | Excluded by `_is_publishable_source_path`. No Codex manifest lists such a path, so no exemption is needed. |
| Destination-owned files | This publisher has no destination exclusion manifest. No exemption. |
| Legacy C# overlay | Listed at the canonical path; only the read source is redirected. No exemption, provided the canonical file exists. |
| Listed path with no source | Manifest defect. Error. |
| Pack dependencies | `core` is always loaded; the comparison uses the union of the selected manifests. No exemption. |
| `shared.json` | Not a pack of this publisher (`MANIFEST_PACK_NAMES` omits it). Out of scope. |
| Bundled file in an unselected pack | Not in `published_paths`, so not reported. |

The reverse difference is intentional: files from `VIRTUAL_RESOURCE_PAIRS` publish even when no selected manifest lists them.

### Existing tests that assert current behavior

All paths are under `tests/scripts/dev_tools/`.

| Test | Effect |
|---|---|
| `test_push_down_codex_and_agents_virtual_paths.py::test_module_pairs_publish_renamed_resources_in_pack_mode` | Pins unconditional publication of the pairs. Passes only if the pairs stay unconditional. |
| Same file: `test_unmapped_config_file_is_not_published`, `test_codex_routing_lib_is_walked_as_published_root`, the per-library directory tests | Full-tree behavior and root constants. Expected unchanged. |
| `test_push_down_codex_ux_workflow_virtual_directory.py::test_ux_workflow_pairs_are_last_two_virtual_directories`, `test_push_down_codex_ux_evidence_virtual_directory.py::test_ux_evidence_pairs_precede_ux_workflow_pairs` | Pin the existence and order of `VIRTUAL_RESOURCE_DIRECTORIES`. The name must stay importable from the main module. |
| `test_push_down_codex_and_agents_customizations.py::test_every_selected_pack_generates_identical_handoff_runtime_files`, `test_push_down_codex_and_agents_variant_packs.py` | Pack mode; listed paths are seeded, so the new error should not trigger. |
| `test_push_down_pack_manifest_dependency_closure.py`, `test_codex_core_manifest_closure.py` | Import the constants and assume virtual destinations publish under every selection. |

`test_codex_core_manifest_closure.py::test_codex_core_selection_publishes_issue_984_path` checks `compute_published_paths` only. No test that was read runs the Python publisher in pack mode on the real tree and compares the result with the manifest, which is why the defect was not detected. No test was found that requires a listed file to be dropped. Both statements come from reading, not from a test run.

## 3. Siblings

| Publisher | Verdict for this defect | Evidence | Confirming measurement |
|---|---|---|---|
| Python Codex | Defective | Section 1 | Done by the orchestrator |
| Python Claude (`push_down_claude_customizations.py`) | Correct for the path-mapping defect; **has a separate silent omission** (below) | `ExcludingFileSystem` wraps `BundleConfigFileSystem`, so `config/` is mapped to destination paths before the pack filter | Run the CLI with `--packs core` and compare with Claude `core.json` |
| TypeScript Codex (`codex-agents-customizations.ts`) | Correct on the production route; latent defect | Same composition as Python, but `push-down-ecosystem-registry.ts` lines 92-102 pass `sourceRoot = bundleRoot`. The resources are then outside `sourceRoot`, where `isPackIncluded` returns true. It would fail only for a `sourceRoot` that contains the bundle | Per-pack comparison through `pushDownHarness`. `codex-only-ux-install.test.ts` already expects the UX library files |
| TypeScript Claude (`claude-customizations.ts`, `claude-layer.ts`) | Correct for the path-mapping defect | Registry lines 78-91 pass the bundle as source; `.claude` and `config` are listed directly | Per-pack comparison, with the memory-scope exemption |
| TypeScript shared layer (`push-down-shared-layer.ts`) | Correct | `PublishedPathFilterFileSystem` is outermost and filters destination paths | Compare with `shared.json` |
| TypeScript Copilot (`copilot-customizations.ts`) | Correct | The filter applies to direct listings; no remapping inside it | Per-pack comparison |
| Python Copilot (`push_down_copilot_customizations.py`) | Not applicable | The CLI has no `--packs` option | None |

None of the publishers reports a listed path that it does not publish.

### Separate finding: Python Claude publisher and agent memory

- Claude `core.json` (lines 589-601) lists files under `.claude/agent-memory/epic-orchestrator/` and `.claude/agent-memory/orchestrator/`.
- The CLI reads `.claude` from the repository root. `.gitignore` line 68 ignores `.claude/agent-memory`, and the listed files are absent from this worktree. They exist only in the Claude bundle. Statically, `--packs core` therefore omits them without a message. This was not measured.
- The two listed `MEMORY.md` files carry `scope: repo` in the bundle, so the general-scope filter also drops them where the source is present.

The cause and the required exemptions differ from #1375. Record it as a follow-up issue rather than widening this fix.

### Other callers

- No workflow in `.github/workflows` and no file in `packages/mcp-server` names the Python publishers. Workflow matches are comments about push-down in general; two long matching lines in the workflows `README.md` were not displayed.
- `scripts/harness-generation/sources/mcp-servers.json` and `.codex/config.toml` name the MCP tools, which use the TypeScript route.

## 4. Regression test

New file: `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py`.

- Filesystem: a fake that reads the real repository tree read-only and keeps every write in memory, or `RecordingFileSystem` from `push_down_customizations_test_support.py` seeded from the real tree. No temporary files.
- Per-pack test, parametrized over `core`, `python`, `powershell`, `typescript`, `csharp-modern`, `csharp-legacy`. Expected set: the union of the real `core.json` and the selected manifest, read from the JSON independently of `compute_published_paths`. Assert:
  - expected minus published is empty;
  - published minus expected is a subset of the `VIRTUAL_RESOURCE_PAIRS` destinations.
- Synthetic tests:
  - a listed file in a mapped directory publishes with `source_root` containing the bundle;
  - a stored but unlisted library file does not publish in pack mode;
  - a listed path with no source raises `ManifestError` naming the path, with no write to the destination;
  - full-tree mode raises no such error.

The per-pack test should fail before the fix, because every selection includes `core`.

Manifests present:

| Directory under `extensions/drm-harness/resources/` | Manifests |
|---|---|
| `codex-and-agents-customizations/pack-manifests` | core, python, powershell, typescript, csharp-modern, csharp-legacy, shared |
| `claude-customizations/pack-manifests` | core, python, powershell, typescript, csharp-modern, csharp-legacy |
| `customizations/pack-manifests` | core, csharp, powershell, python, typescript |

## 5. Write set candidates

| File | Action | Size note |
|---|---|---|
| `scripts/dev_tools/push_down_codex_and_agents_customizations.py` | Modify | 462 lines; shrinks when the mapping moves out |
| `scripts/dev_tools/push_down_codex_virtual_resources.py` | Create (production) | Receives the mapping constants, the virtual filesystem class, and the completeness check; expected well below 500 |
| `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` | Create (test) | New |

- Production files: 2. No deletions.
- `push_down_codex_filesystem.py` needs no change.
- No bundle copy of the Python publishers was found under `extensions/drm-harness/resources/`, so no mirror update is expected.
- `quality-tiers.yml` classifies `scripts/dev_tools` as T4 by directory, so the new module needs no entry.
- The main module must re-export `VIRTUAL_RESOURCE_PAIRS`, `VIRTUAL_RESOURCE_DIRECTORIES`, and `PUBLISHED_ROOT_FOLDERS` for existing tests. The new import must be in both the `scripts.dev_tools` and the `dev_tools` fallback branches.

## 6. Recommendation

Fix the Python Codex publisher only:

1. Move the virtual-resource mapping to the new module and list resource directories through the unfiltered filesystem.
2. Filter directory-mapped files by destination path.
3. Add the pack-mode completeness check before any write.
4. Add the per-pack and synthetic tests.

This fits a plan of at most 20 tasks. State the acceptance criteria as set comparisons, not as file counts. Track the Claude agent-memory omission, and optionally the latent TypeScript case, as follow-ups.

Rejected alternatives:

- **Reverse the wrapper order only:** filters the pairs too, drops `config/orchestration-routing.json` from `core`, and breaks the pinned pack-mode test.
- **Add the stored paths to the filter or to another list:** keeps a second list that can diverge from the manifest.
- **Warn after copying:** the destination is already incomplete and the exit code stays 0.

## Pre-Mortem

- Review checklists: a reviewer could report that the pairs still publish when unlisted. Mitigation: the plan states this as retained behavior, cites the pinning test, and asserts the allowed difference in the new test.
- Coverage: the new module is in the coverage denominator, and the error and full-tree branches could be missed. Mitigation: the synthetic tests cover both; the fallback import carries the existing `# pragma: no cover` form used by sibling modules.
- Mirror parity: the TypeScript file is documented as a mirror of the Python constants. Mitigation: leave the constant values and order unchanged so no TypeScript edit is needed. No bundle copy of the Python publisher was found.
- File size: adding the check to the 462-line main module could pass the 500-line guidance. Mitigation: place the mapping and the check in the new module.
- Test isolation: a test on the real tree could write to disk or vary with local files. Mitigation: keep all writes in memory, use no temporary files, and compare only with the manifests so that untracked `.codex` or `.agents` files cannot change the expected set.
- CI-only behavior: the strict check could fail on a clean checkout if a listed Codex file is present only locally. Mitigation: confirm that every listed path has a tracked source, and run the per-pack test in CI.
- Evidence: the verdicts for siblings and for packs other than `core` are static. Mitigation: record a failing run of the per-pack test before the fix and a passing run after it under `evidence/`, and do not report the sibling verdicts as measured.
