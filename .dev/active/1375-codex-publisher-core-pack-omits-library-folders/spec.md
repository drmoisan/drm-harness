# 2027-01-01-codex-publisher-core-pack-omits-library-folders (Spec)

- **Issue:** #1375
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-02
- **Status:** Draft
- **Version:** 0.2
- **Work Mode:** full-bug
- **Research:** `research/research.2027-01-02T16-52.md`

## Context
When a pack is selected, the Python Codex publisher omits every library file that is published through a directory mapping, although the pack manifest lists those files. It exits 0 and reports nothing missing. A run without `--packs` is not affected.

Environment:
- OS/version: Debian, Linux 6.12
- Python version: the repository's Poetry environment
- Command/flags used: `poetry run python -m scripts.dev_tools.push_down_codex_and_agents_customizations --destination <folder> --packs core`
- Data source or fixture: the Codex resources of the repository

Impact / Severity:
- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Repro & Evidence
Steps to Reproduce:
1. Publish to an empty folder with `--packs core`.
2. Read the `paths` of `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json`.
3. Compare the listed paths with the paths present in the folder.

Expected:
Every path that the selected manifests list is published. If a listed path cannot be published, the run fails and names it.

Actual:
The run exits 0 and the listed library files of the directory-mapped folders are absent.

Current facts (reproduction by the orchestrator on `main`, 2027-01-02). These figures describe the observed state; they are not acceptance thresholds.

| Measurement | Result |
|---|---|
| `.codex/lib/` files listed in `core.json` | 50 |
| Of these, published with `--packs core` | 3 (all in `codex-routing`) |
| Of these, missing | 47 |
| Other listed paths missing | none |

`issue.md` reports 19 missing of 22. That was measured before the UX epic (#1325) added its library folders to the manifest. The cause is the same, and the current figures supersede those in the issue.

## Scope & Non-Goals
- In scope:
  - The Python Codex publisher, `scripts/dev_tools/push_down_codex_and_agents_customizations.py`.
  - A regression test that compares the published set with the manifests for each Codex pack.
- Out of scope / non-goals:
  - Other publishers (table below).
  - The Codex `shared.json` manifest, which is not a pack of this publisher.
  - The Python/TypeScript parity test proposed in the issue. Each route is measured against its manifest, and this fix changes only one route.
  - Changes to manifest content or to the location of stored resources.
- Explicitly excluded systems, integrations, or datasets: none beyond the above.

Evidence for each publisher. Only the first row was measured; the other verdicts come from reading the code.

| Publisher | Verdict | Evidence | Disposition |
|---|---|---|---|
| Python Codex | Defective | Reproduction above; Root Cause Analysis | Fixed here |
| Python Claude (`push_down_claude_customizations.py`) | Not affected by this cause; separate omission of agent memory | `ExcludingFileSystem` wraps `BundleConfigFileSystem`, so paths are mapped before the pack filter. Separately, `core.json` lists `.claude/agent-memory/` files that are git-ignored and absent from the source tree the CLI reads | Out of scope; follow-up |
| TypeScript Codex (`codex-agents-customizations.ts`) | Correct on its only production route; latent defect | Same composition as Python, but `push-down-ecosystem-registry.ts` passes the bundle root as `sourceRoot`, so the stored resources lie outside it and the pack filter admits them. It would fail only for a `sourceRoot` that contains the bundle | Out of scope; recorded here |
| TypeScript Claude (`claude-customizations.ts`, `claude-layer.ts`) | Correct | The bundle is the source; paths are listed directly | No change |
| TypeScript shared layer (`push-down-shared-layer.ts`) | Correct | The filter is outermost and tests destination paths | No change |
| TypeScript Copilot (`copilot-customizations.ts`) | Correct | The filter applies to direct listings; there is no remapping | No change |
| Python Copilot (`push_down_copilot_customizations.py`) | Not applicable | No `--packs` option | No change |

## Root Cause Analysis
- Shared library files are stored under `extensions/drm-harness/resources/lib/<dir>/` and published at `.codex/lib/<dir>/`. `VIRTUAL_RESOURCE_DIRECTORIES` maps the directories; `VIRTUAL_RESOURCE_PAIRS` maps single files.
- `_RoutingConfigFileSystem.__init__` lists each mapped directory through the pack-filtering `ExcludingFileSystem`. The filter therefore tests the stored path, while the manifest holds the destination path. Nothing matches, and every directory-mapped file is dropped before it is mapped.
- The `VIRTUAL_RESOURCE_PAIRS` files are checked with `is_file`, which is not pack-filtered, so they are published.
- Without `--packs` the filter admits every path, so full-tree mode is correct.
- No step compares the published set with the manifest, so the omission is silent.

## Proposed Fix

### Design summary (what changes where):
1. List mapped resource directories through the unfiltered filesystem, map each file to its destination path, and apply pack selection to the destination path.
2. In pack mode, compare the set to be published with the manifest set before any write, and fail if a listed path is absent.

### Boundaries and invariants to preserve:
- In pack mode, the published set is derived from the selected pack manifests. `VIRTUAL_RESOURCE_DIRECTORIES` remains only as a map of storage locations and does not decide what is published.
- The `VIRTUAL_RESOURCE_PAIRS` files are published in every mode, whether or not a selected manifest lists them. This retained behavior is pinned by `test_module_pairs_publish_renamed_resources_in_pack_mode` and is the only permitted excess over the manifest set.
- Full-tree mode is unchanged: same published set, and no completeness check.
- The values, order, and importability from the main module of `VIRTUAL_RESOURCE_PAIRS`, `VIRTUAL_RESOURCE_DIRECTORIES`, and `PUBLISHED_ROOT_FOLDERS` are unchanged.

### Dependencies or blocked work:
None.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
- `scripts/dev_tools/push_down_codex_and_agents_customizations.py` (modify): import the moved code, pass the unfiltered filesystem and the published paths, and call the completeness check.
- `scripts/dev_tools/push_down_codex_virtual_resources.py` (create): the mapping constants, the virtual filesystem class, and the completeness check. This keeps the main module below the 500-line guidance.
- `tests/scripts/dev_tools/test_push_down_codex_pack_publication.py` (create).

#### Functions/classes/CLI commands impacted:
`_RoutingConfigFileSystem`, `push_down_customizations`, and the CLI when `--packs` is given.

#### Data flow and validation changes:
Selected packs (always including `core`) resolve to the union of manifest paths. Mapped and physical files are enumerated at destination-relative paths and filtered by that union. The check computes the manifest set minus the enumerated set, and the copy starts only if the result is empty.

#### Error handling and logging updates:
A non-empty difference raises the existing `ManifestError`, with every missing path named in sorted order. `main` does not catch it, so the process exits non-zero, as for other manifest errors. Nothing is written to the destination, and no summary artifact is written.

#### Rollback/feature-flag considerations (if applicable):
No flag. Revert the change to roll back.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
CLI arguments, the manifest format, and the summary artifact format are unchanged.

#### Required configuration keys and defaults:
None.

#### Backward-compatibility expectations:
Pack-mode runs publish the listed files that were omitted. A run whose manifest lists an unpublishable path now fails instead of exiting 0.

#### Performance constraints (latency/throughput/memory):
One additional enumeration of the published roots in pack mode. No threshold applies.

## Assumptions, Constraints, Dependencies
- Assumptions (environment, data, access): every path in the Codex pack manifests has a tracked source, so the check passes on a clean checkout. The per-pack test verifies this in CI.
- Constraints (budget, performance, compatibility): no new dependency, no TypeScript change, no temporary files in tests.
- External dependencies (services, libraries, releases): none.

## Data / API / Config Impact
- User-facing or API changes: the pack-mode output is complete, or the run fails explicitly.
- Data or migration considerations: a destination published earlier with `--packs` receives the missing files when the publisher is run again.
- Logging/telemetry updates (if any): none.
- Compatibility notes (CLI flags, config schemas, versioning): none.

## Test Strategy
- Regression tests to add or update: a per-pack test in `test_push_down_codex_pack_publication.py`, parametrized over every Codex pack the publisher accepts, including both C# variants. It reads the real repository tree and keeps all writes in memory. The expected set is read from the manifest JSON independently of `compute_published_paths`.
- Unit tests (pytest) for the fixed behavior and boundaries: a listed file in a mapped directory is published when the source root contains the bundle.
- Edge cases and negative scenarios (invalid inputs, missing data, boundary values):
  - a stored library file that no selected manifest lists is not published in pack mode;
  - a listed path with no source fails;
  - a listed path in a library folder that has no location mapping fails;
  - full-tree mode does not run the check.
- Error handling and logging verification: with more than one missing path, the error names all of them and the recording filesystem shows no write.
- Coverage impact and targets for changed lines/modules: the new module meets the repository thresholds, with no regression on changed lines.
- Toolchain commands to run (format → lint → type-check → test): Black, Ruff, Pyright, and Pytest at the cadence in the repository rules. Integration lanes are CI evidence.
- Manual validation steps (if required): repeat the reproduction after the fix and record the set comparison under `evidence/`.

## Acceptance Criteria
- [ ] For each Codex pack the publisher accepts, including both C# variants, a regression test shows that the union of paths listed in `core.json` and the selected pack's manifest, minus the published set, is empty.
- [ ] The same test shows that the published set minus that manifest union is a subset of the `VIRTUAL_RESOURCE_PAIRS` destinations.
- [ ] A recorded run of the per-pack regression test fails before the fix because of the missing library paths, and a recorded run passes after it.
- [ ] A recorded CLI run with `--packs core` into an empty folder exits 0, and every path listed in `core.json` is present in that folder.
- [ ] A test shows that, in pack mode, a stored library file that no selected manifest lists is not published.
- [ ] Tests show that, in pack mode, a manifest-listed path that would not be published, either because its source is absent or because its library folder has no location mapping, raises `ManifestError` naming every such path, and that nothing is written to the destination or the artifact folder.
- [ ] A test shows that the CLI entry point does not return success for such a manifest; the error propagates, so the process exits non-zero.
- [ ] The existing test `test_module_pairs_publish_renamed_resources_in_pack_mode` passes unmodified.
- [ ] The existing full-tree tests of the publisher pass unmodified, and a test shows that full-tree mode does not raise the completeness error when a manifest lists an unpublishable path.
- [ ] The branch diff changes no production file of any publisher other than the Python Codex publisher.
- [ ] The repository's normal gates pass: format, lint, type check, and tests with coverage thresholds met and no regression on changed lines; integration lanes are evidenced by CI.

## Risks & Mitigations
- Technical or operational risks:
  - The check could fail on a clean checkout if a listed file exists only in a local working tree.
  - The unconditional `VIRTUAL_RESOURCE_PAIRS` files could be read as a second publication list.
  - The mapping constants could diverge from their documented TypeScript mirror.
- Mitigations and rollbacks:
  - The per-pack test runs in CI on a clean checkout.
  - The behavior is stated above as retained, and the test limits the excess to those destinations.
  - The constants' values and order do not change. Rollback is a revert.

## Rollout & Follow-up
- Release/rollout steps: merge through the normal pull request flow.
- Post-fix monitoring or clean-up tasks:
  - Open a follow-up issue for the Python Claude publisher: `--packs core` appears to omit the listed `.claude/agent-memory/` files without a message. This was found by reading and has not been measured. The cause differs (git-ignored sources and the general-scope memory filter).
  - The latent TypeScript Codex case is recorded under Scope & Non-Goals and needs action only if a caller passes a `sourceRoot` that contains the bundle.
- Links: issue https://github.com/drmoisan/drm-harness/issues/1375; `issue.md`; `research/research.2027-01-02T16-52.md`
