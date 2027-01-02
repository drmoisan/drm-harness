# Release Bump Level Research (Issue #1387)

- Scope: `-BumpLevel patch|minor|major` on `Invoke-FullRelease.ps1` and `Invoke-FullReleaseFlow.ps1`; first uses 2.0.6 -> 3.0.0, then 3.0.0 -> 3.1.0.
- Method: file reads and searches in the issue worktree, plus three public documentation pages. No command was run. Facts that need `gh`, `npm`, or `git show` are marked "orchestrator to confirm".

## Result

1. No step after the bump computes, compares, or filters on the patch number. Every step reads the version from a manifest, a tag, or the pin, and handles 3.0.0 and 3.1.0.
2. The patch-only behavior is in the bump itself: the literal `'patch'` in the two `Invoke-NpmExe` calls of `Invoke-FullReleaseGuarded`.
3. One procedural assumption exists: a repeated run costs only a patch number. After a merged major bump, a re-run with `-BumpLevel major` produces 4.0.0. This needs a documentation change (A2).
4. `PUBLISHING.md` describes parameters that no longer exist (A3).

## Current State

- Both manifests are at `2.0.6`: `extensions/drm-harness/package.json` and `packages/mcp-server/package.json`. The same level therefore gives both 3.0.0, then 3.1.0.
- `Invoke-FullRelease.ps1` has one parameter, `-ConfirmToken`. The flow script has `-ConfirmToken` and `-RepoRoot`.
- `npm version` accepts `patch`, `minor`, and `major`; the keyword increments the named field (npm v11 `npm-version` page). The page does not state case sensitivity, so the scripts must send lower case.

## Step Table (Main Question)

### Release scripts

| Step: file and symbol | What it does with the version | Verdict | Evidence |
|---|---|---|---|
| `Invoke-FullRelease.ps1`, `Invoke-FullReleaseGuarded` step 3 | Passes literal `patch` to npm for both manifests | Assumption found (A1) | Lines 284 and 289 |
| `Get-NpmVersion` | Reads `version` after the bump | Safe | JSON read, no format rule |
| `Set-CodexMcpVersionPin` | Replaces the whole `@<version>` text in two configurations | Safe | `ValidatePattern '^\d+\.\d+\.\d+...'`; the match accepts any old value; `${prefix}` is a named group, so a leading digit in the version cannot alter the substitution |
| `Get-ReleaseBranchName` | No version; label and UTC time | Safe | Returns `release/full-<timestamp>` |
| Commit message, PR title, PR body | Insert both new versions | Safe; the level is not named | Lines 325, 340, 341 |
| `Invoke-FullReleaseFlow.ps1`, `Invoke-FullReleaseFlowGuarded` | Calls the child with `-ConfirmToken` only; finds the PR by branch name | Level must be passed (A1); rest safe | Lines 372 to 401 |
| `Invoke-FullReleaseFlow.CheckHelpers.ps1`, `.MergeWait.ps1` | Use check buckets and the PR number | Safe | No product version in either file |
| `Invoke-ReleaseTagPush.ps1` | Builds `v<ext>` and `mcp-server-v<mcp>` from merged manifests; exact ref lookup | Safe in code; retry text needs a doc note (A2) | `Get-ExtensionTagName`, `Get-McpServerTagName`; the `VERSION_CONSUMED_ELSEWHERE` message says to "bump the version again" |
| `Invoke-ReleaseVerification.ps1` | Exact `npm view <pkg>@<version>`; run matched by exact tag name | Safe | `Test-NpmVersionResolved`, `Wait-ForWorkflowRun` |
| `Invoke-ReleaseReconciliation.ps1` | Compares as `[System.Version]`, not text | Safe | `Select-TagVersionAboveFloor`; an existing test keeps `3.0.0` above floor `2.0.0` |
| `config/release-reconciliation-floor.json` | Exclusive floor `2.0.4` | Safe, no change | 3.0.0 and 3.1.0 are above it |

### Workflows

| Step | What it does with the version | Verdict | Evidence |
|---|---|---|---|
| `publish-extension.yml` | Tag filter `v*`; publish guard `refs/tags/v` | Safe | `mcp-server-v3.0.0` does not match; the publish command has no version argument |
| `Wait-PinnedMcpServerVersion.ps1` | Validates an exact version, polls that version | Safe | `Get-PinnedMcpServerVersion` pattern accepts any major |
| `publish-mcp-npm.yml` | Strips the prefix, requires equality with the manifest, publishes | Safe | `npm publish` has no `--tag`, so the version becomes `latest` |
| `verify-published-releases.yml` | Reads all `mcp-server-v*` tags and all published versions | Safe | No major filter |
| Marketplace | Accepts `major.minor.patch` | Safe; note for 3.1.0 | VS Code recommends even minors for releases and odd minors for pre-releases. It is a recommendation, not a rule; the workflow does not pass `--pre-release` |

### Hooks and gates

| Step | What it does with the version | Verdict | Evidence |
|---|---|---|---|
| Release files in `.claude/hooks` and `.codex/hooks` | Match branch patterns and paths from `.claude/release-commit-allowance.json` | Safe; inactive here | The file is absent from this repository. Sample `release/v*` patterns in tests are fixtures |
| PR and merge gates | Judge the command text, branch, and PR, not a version | Safe | The release scripts run git and gh in child processes, so behavior is the same for each level |

### Push-down and consumers

| Step | What it does with the version | Verdict | Evidence |
|---|---|---|---|
| `resolvePayloadVersion` (`push-down-harness.ts`) | Reads any non-empty version string | Safe | No parsing |
| `renderJob`, `jobInputs` (`push-down-ci-workflows.ts`) | Write `@v<payload_version>` and `harness_ref` | Safe; needs the `v3.0.0` tag, which the flow pushes | Exact tag, no `@v2` major tag |
| `parseSchemaVersion`, `SUPPORTED_SCHEMA_MAJOR = 1` | Restricts `schema_version` (1.0.0), not `payload_version` | Safe | Separate fields; `payload_version` only has to be a non-empty string |
| Refresh from an older major | Decides by file hash; no version comparison | Safe | Test "a payload_version change reports an unedited caller update and rewrites it" changes 9.8.7 to 9.9.0. A change of major takes the same path |
| `push-down-integration` | Records `payload_version`; compares tool versions such as `node-version` | Safe | `renderIntegrationNeeded`, `readHarnessReferenceVersions` |
| `extensions/drm-harness/README.md`, Push-Down CI Workflows | States the pin as `v<payload_version>` | Safe, no change | Lines 320 to 323 |
| `.mcp.json`, its bundle copy, README install text | Use the package without a version | Safe; consumer effect | `npx -y` without a version follows `latest`, so these consumers receive 3.0.0 without opting in. Codex consumers keep their exact pin until they refresh |
| `scripts/harness-generation` MCP source | Takes the Codex pin from `packages/mcp-server/package.json` | Safe | `Get-HarnessMcpPinnedVersion`; rendering equals the script's rewrite |

### Tests, manifests, and adjacent scripts

| Item | Finding | Verdict |
|---|---|---|
| Literal product version | `2.0.6` is in the two manifests, their lockfiles, and the two Codex configurations, all updated by the release script. No test contains it | Safe |
| `assert_full_drm_harness_transport` in `test_push_down_codex_and_agents_resource_contracts.py` | Requires the pin to equal the MCP manifest, read at run time | Safe |
| "keeps a floor data file that parses and does not exceed the mcp-server manifest version" in `VerifyPublishedReleasesWorkflow.Tests.ps1` | Requires floor <= manifest | Safe |
| Equality of the two manifests | No test was found. Root `README.md` line 454 requires them to be aligned | Safe with one shared level |
| Discovery runtime `package_version` const `2.0.0` | Version of `packages/discovery-runtime` (`pyproject.toml` `2.0.0`), not of the released packages | Safe; do not bump |
| Lockfiles and root `package.json` | npm updates the two package lockfiles and the script stages them. Root is `1.0.0` and is not in the flow | Safe |
| Ranges such as `^2` or `~2` on this package | None found; `^2.0.x` entries belong to third-party packages | Safe |
| `Publish-DrmHarnessExtension.ps1` | Has **no** `-VersionBump`, `-Publish`, or `-Tag`; only `-DryRun`, `-Package`, `-SkipBuild`. It gives no bump idiom to copy | `PUBLISHING.md` is out of date (A3) |
| `Invoke-MarketplacePublish.ps1` | Also bumps with literal `patch`, extension only | Out of scope: the issue names two scripts. A level there would also misalign the manifests |
| `CHANGELOG.md` | No release step reads or edits it. Headings are only `[Unreleased]` and `[0.0.1]` | Safe; manual content decision (A4) |

## Assumptions Found

- **A1, bump level.** Two literals in `Invoke-FullRelease.ps1` and the missing child argument in the flow. Fixed by this item.
- **A2, retry cost.** If the run stops after the PR merges (for example in tag push), another full run bumps again: 3.0.0 -> 4.0.0. The recovery is `Invoke-ReleaseTagPush.ps1`, which takes no level and resumes. If it stops before the merge, close the open release PR first. After `VERSION_CONSUMED_ELSEWHERE`, the next bump is normally `patch`. Document this in help and release docs; no guard is needed for the acceptance criteria.
- **A3, stale runbook.** `PUBLISHING.md` "Mode 3: Publish to Marketplace", its optional flags and example, and two "Important Notes" bullets describe removed parameters. Correct the version-bump text at least, because it documents a competing `minor`/`major` option.
- **A4, "next release" wording.** `CHANGELOG.md`, the extension README, and `command-aliases.ts` say that the deprecated command aliases are removed "in the next release"; they are still registered. This is not level-dependent and is out of scope, but the owner may want it settled before 3.0.0.

## Existing Tests and Documents (Second Question)

| File and test | Current assertion | Disposition |
|---|---|---|
| `Invoke-FullRelease.Tests.ps1`, "bumps both manifests and opens a PR against main" | Two npm calls, both directories, `--no-git-tag-version`; **does not assert `patch`** | Passes unchanged; add exact argument assertions for the default and each level |
| `Invoke-FullReleaseFlow.Tests.ps1`, "opens the release PR, waits for checks, merges, pulls main, and invokes tag push" | Child 0 arguments are exactly `-ConfirmToken yes`; child 1 the same | Child 0 changes to include `-BumpLevel patch`; child 1 must stay as is |
| `Invoke-FullReleaseFlow.MergeWait.Tests.ps1`, `.AdditionalFailurePaths.Tests.ps1` | Child arguments are captured or discarded, not asserted | Unchanged |
| `test_release_flow_waits_on_every_check_without_required_wording` (pytest) | The flow script contains neither `--required` nor "required check" | Unchanged; new help text must avoid both |
| `VsCodeQualityTasks.Tests.ps1` | Quality tasks only; no release task is asserted | Extend, or add a release task suite |
| `Invoke-MarketplacePublish.Tests.ps1` | Extension-only behavior | Unchanged |

Documents to edit:

- `.vscode/tasks.json`: details of "Release: Open Full Version-Bump PR" ("Patch-bumps both ...") and "Release: Automate Full Release Flow".
- Root `README.md`, `## CI and release workflows`: describes tags and publishing but not the bump scripts; add the level, an example, and the A2 note.
- `extensions/drm-harness/PUBLISHING.md`: A3, and the level for the routine flow.
- Comment-based help and the "patch-bump" comments in both scripts.
- No change: the #1254 release runbook (calls the script with the default), `docs/drm-harness-rename-runbook.md` (searches for the title prefix `release: bump`, which is kept).

## Recommended Implementation (Third Question)

1. Add to both script `param` blocks and both guarded functions:

   ```powershell
   [Parameter()]
   [ValidateSet('patch', 'minor', 'major', IgnoreCase = $false)]
   [string]$BumpLevel = 'patch'
   ```

2. In `Invoke-FullReleaseGuarded`, replace both `'patch'` literals with `$BumpLevel`. Pass it from the entry point.
3. In the flow, pass `@('-ConfirmToken', $ConfirmToken, '-BumpLevel', $BumpLevel)` to `Invoke-FullRelease.ps1` only. `Invoke-ReleaseTagPush.ps1` has no such parameter and would fail on it.
4. Add one `pickString` input, `ReleaseBumpLevel`, with options `patch`, `minor`, `major` and default `patch`. Use it in the two full-release tasks.
5. Update the documents listed above. Leave the title, body, and commit formats unchanged.

Settled points:

- **Case: refuse, do not normalize.** `IgnoreCase` defaults to true (Microsoft Learn), so a plain `ValidateSet` would send `Major` to npm. `IgnoreCase = $false` refuses it, matches the case-sensitive `ConfirmToken`, and keeps "passes the level unchanged" literally true.
- **Order of refusal.** Parameter binding fails before any function body runs, so no git, gh, or npm call occurs. In the flow, this also precedes the child process. Validation on the guarded function covers direct callers and tests. The refusal is a binding error, not return code 2; through `pwsh -File` the exit code is non-zero (execution to confirm this in a test).

Rejected alternatives: normalizing with `ToLowerInvariant()` (more code, accepts unlisted input); a manual check returning 2 (repeats what binding does); a shared constant file (more files for three fixed words).

## Testing Implications

- Full release: default, `minor`, and `major` each give both npm calls the exact argument list; `MAJOR`, `Major`, `premajor`, and an empty value throw with zero git, gh, and npm calls.
- Downstream: pin update from `2.0.6` to `3.0.0`, and title and commit text with `3.0.0`, using mocks.
- Flow: default and each level reach child 0 unchanged; child 1 has no level; an invalid value starts no wrapper.
- Tasks: both tasks pass `-BumpLevel` and the input default is `patch`.
- Put level cases in a new file such as `Invoke-FullRelease.BumpLevel.Tests.ps1`; the two existing suites are close to the 500-line guidance. A file without a shard weight uses the median weight.

## Automation Feasibility

The work is fully automatable: script, task, test, and documentation edits, verified by Pester, pytest, and CI. No credential, portal, or human step is needed. The real 3.0.0 and 3.1.0 releases are out of scope and must not be run as verification.

Orchestrator to confirm, read-only, before the first real use (none blocks this item):

- `v3.0.0`, `v3.1.0`, `mcp-server-v3.0.0`, and `mcp-server-v3.1.0` do not exist on origin, including tags from before the product rename.
- npm does not list `@dmoisan/drm-harness-mcp@3.0.0` or `3.1.0`, and `latest` is 2.0.6.

## Pre-Mortem

- Review checklists: a reviewer could report the unchanged `Invoke-MarketplacePublish.ps1` as a gap. The spec must state that it is out of scope, with the reason.
- Coverage: the two changed npm lines and the child call must run under Pester; the invalid-value tests alone do not cover them. The plan must include the positive cases for each level.
- Mirror parity: not applicable, because the two scripts, the tasks file, and the edited documents have no bundle copy. The Codex configurations are not edited by this item.
- File size: the flow script and both existing suites are below 500 lines but near it. Put new cases in a new test file.
- Test isolation: mocks must cover all three executable seams, and a test must not run an entry point with token `yes`. Use `no`, or expect a binding error.
- CI-only behavior: `.vscode/tasks.json` contains comments, so a test must strip them before parsing, as `VsCodeQualityTasks.Tests.ps1` does. Paths must use exact case for Linux.
- Evidence: the exact-argument tests fail before the change for `minor` and `major`; record that run under `evidence/regression-testing/`. Evidence must not include a real release.

## Sources

- npm CLI v11, `npm version`: https://docs.npmjs.com/cli/v11/commands/npm-version
- VS Code, Publishing Extensions: https://code.visualstudio.com/api/working-with-extensions/publishing-extension
- Microsoft Learn, `ValidateSetAttribute.IgnoreCase`: https://learn.microsoft.com/en-us/dotnet/api/system.management.automation.validatesetattribute.ignorecase
