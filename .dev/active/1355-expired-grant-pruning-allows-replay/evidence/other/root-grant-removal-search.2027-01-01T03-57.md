# Search for other code that removes a root grant or its latch (P0-T3, AC-6)

Timestamp: 2027-01-01T03-57
Command: grep -rlIE with the first patterns over the scope, then grep -nEi with the removal patterns in every match
EXIT_CODE: 0
Output Summary: 38 files match the first patterns. Only `pruneExpiredRootGrants` removes a grant or its latch. No contrary match.

SearchScope: `extensions/drm-harness/src/`, `packages/`, `scripts/`, `.claude/hooks/`, `.claude/lib/`, `.codex/hooks/`, `extensions/drm-harness/resources/` (`node_modules` excluded)
SearchPatterns: first `root-grants`, `RootGrant`, `.consumed`, `drm-copilot/discovery`; then, in each match, `remove(`, `unlink`, `rename`, `rmSync`, `rmdir`, `rmtree`, `Remove-Item`, `Directory]::Delete`, `File]::Delete`, `File]::Move`, `WriteAllText`
SearchResult: the removal and replacement calls below

| File | Call | What it removes or replaces |
|---|---|---|
| `extensions/drm-harness/src/discovery-root-grant.ts` | `io.remove` in `pruneExpiredRootGrants` | An expired grant, then its latch. This is the only remover. |
| `extensions/drm-harness/src/discovery-authorization.ts` | `io.remove(staged)`, twice, in `consume` | The `.staged` file beside a `tool-authorization` under `authorizations/` |
| `packages/discovery-runtime/src/drm_harness_discovery/activation_filesystem.py` | `directory.remove("mutation.lock")` | The activation lock. Its second removal, a callback that the pattern does not match, removes its own `.activation-<nonce>` staging file. |
| `.claude/lib/discovery-validation/DiscoveryRootGrant.psm1` and its two copies under `resources/` | `File.Move` without replacement and `File.Delete` in `Write-DiscoveryStoreFileAtomic` | The move publishes a new file and fails when the target exists. The delete removes only the staging file `<path>.staging-<nonce>`. |
| `.claude/lib/discovery-validation/DiscoveryAuthorization.psm1` and its two copies under `resources/` | `WriteAllText` in the `ReplaceText` seam | Callers of the seam are `DiscoveryCapability.psm1` (the session attestation) and `DiscoveryStart.psm1` (`invocation.json`). Neither names `root-grants/`. |
| `repo-automation-service-contract.ts`, `lib/push-down/legacy-name-mapping.ts` | none | The word `rename` in comments, a type field (`featureName`), and names of the product rename |

Every other match of the first patterns contains no removal or replacement call.

The node adapter in `extensions/drm-harness/src/discovery-authority.ts` does not match the first patterns. Its callers of `remove` and `publish` were read as well: `discovery-authority.ts` (activation lock and staging file) and `discovery-finalization.ts` (its staging file). None names `root-grants/`.

No matched file removes the `root-grants/` directory or a parent directory of it.
