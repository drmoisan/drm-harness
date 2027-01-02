# Code Review: Remove old command aliases (#1389)

**Review Date:** 2027-01-02
**Reviewer:** feature-review
**Feature Folder:** `.dev/active/1389-remove-old-command-aliases`
**Base Branch:** `origin/main` (merge base `0a82ff97b439391dd4c2aa725b8866e88d01c9db`)
**Head Branch:** `feature/remove-old-command-aliases-1389` (`5f4eab83a67e6f16b4fc43e6318791c0c4d636db`)
**Review Type:** Initial review, full branch diff

---

## Executive Summary

The branch removes the deprecated command aliases and keeps the settings migration unchanged. The new test compares every registered id with the manifest, so it detects an old id and also any other difference.

No blocking, major, or minor finding is open. Four informational notes need no action before the merge.

**Top 3 risks:**
1. Keybindings, tasks, and scripts with an old id stop working. This is intended and documented.
2. The README names version 3.0.0, so the next release must have that number.
3. CI has not run on this branch.

**PR readiness recommendation:** **Go.** Merge after the CI gate passes on the final pushed head.

---

## Findings Table

| Severity | File | Location | Finding | Recommendation | Rationale | Evidence |
|---|---|---|---|---|---|---|
| Info | `extensions/drm-harness/README.md` | `## Removed command ids` | I1. The text names 3.0.0 while `package.json` has 2.0.6. A release with another number would ship an incorrect statement. | Make 3.0.0 the next release after the merge. | The spec requires this text and excludes the version bump. | README diff; `package.json` version |
| Info | `extensions/drm-harness/src/legacy-identity/legacy-identity-map.ts` | `LEGACY_COMMAND_PREFIX`, `CURRENT_COMMAND_PREFIX` | I2. Both constants now describe settings keys in `src/`, but their names still say `COMMAND`. | No action. A later change could rename them. | The spec keeps the names, and the comments state the current use. | File read |
| Info | `extensions/drm-harness/test/extension.legacy-identity-wiring.test.ts` | `calls activateLegacyIdentity once when the legacy extension is present` | I3. No production code asks for the previous extension now, so the setup in this test has no effect on the result. | No action. The name and setup could be simplified when the file is edited again. | The assertion is still valid. The same setup stays useful in `registered-command-ids.test.ts` as protection against a return of the aliases. | Test read; search of `src/` |
| Info | `.dev/active/1389-remove-old-command-aliases/evidence/baseline/test-cadence-tier.2027-01-02T15-06.md` | Line 5 | I4. The line ends with a space, which `git diff --check` reports. | No action. | It is tool output in an evidence file, and no gate checks it. | `git diff --check` |

No covered file reaches the 700-line tier.

---

## Implementation Audit

### `activateLegacyIdentity`

- It returns the promise of `runSettingsMigration` and is not `async`. A failure of `getConfiguration` is therefore still thrown synchronously, and a test covers this.
- The arguments of the migration are the same as before. `settings-migration.ts` and `settings-migration-plan.ts` are unchanged.

### `activate`

- The call is still after all command registrations. The disposables spread is removed, and nothing else in the subscriptions changed.

### Remaining old names

- The search finds 12 files outside `.dev/`. They are exactly the files that the plan lists, and the reason for each was checked against its content.
- The tags `v2.0.5` and `v2.0.6` contain the alias registrar and `v2.0.4` does not, so the release numbers in the changelog are correct.

---

## Test Quality Audit

- `registered-command-ids.test.ts` has the old prefix as its own literal, so a change in the source constant cannot hide a defect. It also rejects an empty manifest list.
- The fail-before record shows 40 old ids in the absent case and a pass in the installed case. This is the behavior of the base code.
- The deleted tests cover only removed behavior. The comparison of the manifest with the alias list is replaced by a stronger comparison with the registered ids.
- The push-down case builds the old id with `toLegacyName` and checks the old token, the new token, and the count.

---

## Security / Correctness Checks

| Check | Status | Evidence |
|---|---|---|
| No secrets in code | PASS | Diff read |
| No unsafe process or command construction | PASS | No process call changed |
| Input validation at boundaries | N/A | No input boundary changed |
| Migration marker unchanged | PASS | `drmHarnessExtension.settingsMigration.v1`; test `AC-25` |
| Breaking change announced | PASS | Commit marker, changelog, and README |

---

## Research Log

No external research was required.

---

## Verdict

No correction is required.
