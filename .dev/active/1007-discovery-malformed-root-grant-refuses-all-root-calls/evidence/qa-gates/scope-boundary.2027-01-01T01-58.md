# Scope and contract text (P4-T5, #1007)

Timestamp: 2027-01-01T01-57
Command: sh SCRATCH/issue-1007-scope.sh (the git commands below, run in the worktree at `ce220b0a8`)
EXIT_CODE: 0
Output Summary: no out-of-scope file is changed, the removed test title is absent, and the three contract tokens are present.

`<base>` is `41ca98c19af3b6f52705d4edb71502be41c58204` (`git merge-base origin/main HEAD`, exit 0).

| Command | Exit code | Output |
|---|---|---|
| `git status --porcelain` | 0 | empty |
| `git diff --name-only <base>...HEAD` | 0 | the 43 files listed below |
| `git diff --name-only <base>...HEAD -- extensions/drm-harness/src/repo-automation-service-discovery.ts extensions/drm-harness/src/discovery-authorization.ts '*DiscoveryStartRecord.psm1' '*DiscoveryAuthority.psd1'` | 0 | empty |
| `git grep -c -e "rejects a malformed grant" -- extensions/drm-harness/test/` | 1 | no match (expected) |
| `git grep -c -e "selected grant is decoded strictly" -- extensions/drm-harness/src/discovery-root-grant.ts` | 0 | 1 |
| `git grep -c -e "prune expired grants" -- extensions/drm-harness/src/discovery-root-grant.ts` | 0 | 1 |
| `git grep -c -e "stages then publishes without replacement" -- .claude/lib/discovery-validation/DiscoveryAuthorization.psm1` | 0 | 1 |
| `git grep -nE "mkdtemp\|tmpdir\|TestDrive\|TEMP\|GetTempPath\|New-TemporaryFile\|node:fs" -- <the six changed test and test-support files>` | 1 | no match (expected) |

After these commands ran, seven evidence files were renamed, because their filename stamps were one minute later than their write times; their content is unchanged.

Changed files outside the feature folder (15):

- `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1`, `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1`
- `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryAuthorization.psm1`, `extensions/drm-harness/resources/lib/discovery-validation/DiscoveryRootGrant.psm1`
- `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryAuthorization.psm1`, `extensions/drm-harness/resources/claude-customizations/.claude/lib/discovery-validation/DiscoveryRootGrant.psm1`
- `extensions/drm-harness/src/discovery-root-grant.ts`, `extensions/drm-harness/src/repo-automation-service-discovery-agent.ts`
- `extensions/drm-harness/test/discovery-root-grant.scan.test.ts`, `extensions/drm-harness/test/discovery-root-grant.test.ts`, `extensions/drm-harness/test/discovery-store-test-helpers.ts`, `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts`
- `tests/scripts/claude-lib/discovery-validation/DiscoveryAuthorization.Tests.ps1`, `tests/scripts/claude-lib/discovery-validation/DiscoveryRootGrant.Tests.ps1`
- `.dev/engineering/legacy-discovery-and-parity/enforcement.md`

Every other listed file is in the feature folder (issue, spec, plan, research, and evidence).
