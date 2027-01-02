# Code Review: Codex publisher pack mode omits library files (#1375)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1375-codex-publisher-core-pack-omits-library-folders`
**Base Branch:** `origin/main` (merge base `9d5094026173c950e95c466cda154b52f3f3aa17`)
**Head Branch:** `bug/codex-publisher-core-pack-omits-library-folders-1375` (`4841797a006ae09a2068b41094f543fdd35dfcc6`)
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The fix addresses the stated cause: the pack filter tested stored resource paths while manifests hold destination paths. The mapped directories are now listed through the unfiltered file system, and selection is applied to the destination path. The completeness check enumerates the same roots through the same composed file system as the copy engine, and it runs before the engine, so a failure writes nothing.

The change also edits `docs/ux-gated-workflow.md` (the superseded limit on `--packs core` is removed) and `tests/scripts/ux-workflow/acceptance/UxAcceptance.Traceability.Tests.ps1` (the one case that asserted that sentence is removed).

No blocking, major, or minor finding is open. Four informational notes need no action on this branch.

**Top 3 risks:**
1. A manifest that lists an unpublishable path now fails the run instead of exiting 0. This is intended.
2. Item 1382 edits an adjacent bullet of the same documentation section on another branch, so a text conflict is possible for whichever merges second.
3. The final pushed head differs from the reviewed head, so the CI gate must pass again. CI on the reviewed head passed.

**PR readiness recommendation:** **Go.** Merge after the CI gate passes on the final pushed head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `scripts/dev_tools/push_down_codex_virtual_resources.py` | `VIRTUAL_RESOURCE_DIRECTORIES` | I1. Full-tree mode still omits, without a message, a stored library folder that has no mapping entry. Pack mode now reports it. | No action here. A later change could add a full-tree guard. | The spec keeps full-tree mode unchanged. Every current library folder has a mapping or pair entries. | Listing of `resources/lib`; diff read |
| Info | `scripts/dev_tools/push_down_codex_virtual_resources.py` | `assert_listed_paths_published` | I2. The check repeats the enumeration of the copy engine. A later filter added inside the engine would not be seen by the check. | No action. Keep filtering in the file system layers. | The engine currently enumerates with `list_files` only, so the two sets agree. | `push_down_copilot_customizations.py`, `enumerate_source_files` |
| Info | `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/issue.md` | `## Summary` | I3. The issue states 19 missing files; the spec records 47 of 50 after later manifest growth. | Use the spec figures in the pull request text. | The spec states that its figures supersede the issue. | `spec.md`, Repro and Evidence |
| Info | `.dev/active/1375-codex-publisher-core-pack-omits-library-folders/spec.md` | `## Rollout & Follow-up` | I4. The spec asks for a follow-up issue for the Python Claude publisher. This review did not verify that it exists. | Open it before the item closes. | The omission was found by reading and is not measured. | `spec.md` |

No covered file reaches the 700-line tier.

---

## Implementation Audit

### `VirtualResourceFileSystem`

- The only filter that the former listing lost by using the unfiltered file system, besides pack selection, is the exclusion of `.codex/state/`. Stored resource paths are outside that prefix, so full-tree output is unchanged.
- The `VIRTUAL_RESOURCE_PAIRS` paths stay mapped in every mode, as the spec states.
- `is_file` and `read_text` keep the earlier behavior in a shorter form.

### `assert_listed_paths_published`

- The legacy C# branch removes a canonical path whose legacy read source is absent. This prevents a failure after partial writes, and a test covers it.
- The error names every missing path in sorted order.

### `push_down_customizations`

- The check is guarded by `published_paths is not None`, so full-tree mode does not run it.
- The three constants stay importable and are listed in `__all__`.

---

## Test Quality Audit

- The per-pack test reads the expected set from the manifest JSON and not from `compute_published_paths`, so a defect in that function cannot hide itself.
- The no-write assertions compare all files and directories before and after the call.
- The fail-before record shows 13 failures and 2 passes; the pass-after record shows 15 passes, with no later edit of the test file.
- The removed Pester case asserted a statement that is no longer true. The other four cases of the same block are unchanged.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read |
| No unsafe process or command construction | N/A | No process call changed |
| Input validation at boundaries | PASS | Manifest parser unchanged; unpublishable paths are rejected |
| Error handling remains explicit | PASS | Raises before any write |
| Path handling | PASS | Destinations derive from the mapping and manifest strings are only compared |

---

## Research Log

No external research was required.

---

## Verdict

No correction is required.
