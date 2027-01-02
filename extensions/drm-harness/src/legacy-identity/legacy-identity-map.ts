/**
 * Legacy identity map for the drm-harness rename (issues #1256 and #1389).
 *
 * The extension was previously published with settings keys under the prefix
 * `drmCopilotExtension.`. This module holds the single source of the old
 * settings keys and derives every old-to-new pair from one suffix list, so a
 * migrated key can never drift from its new counterpart. The folder is a
 * permanent exclusion of the product-rename tool, so the old literal here is
 * kept on purpose.
 */

/** Prefix of the previous settings keys. */
export const LEGACY_COMMAND_PREFIX = "drmCopilotExtension.";

/** Prefix of the current settings keys. */
export const CURRENT_COMMAND_PREFIX = "drmHarnessExtension.";

/** Run-once marker key of the settings migration in both mementos. */
export const SETTINGS_MIGRATION_MARKER_KEY =
  "drmHarnessExtension.settingsMigration.v1";

/** One old settings key and the current key it maps to. */
export interface LegacyIdentityPair {
  readonly oldId: string;
  readonly newId: string;
}

/** Suffixes of every settings key the extension declares. */
export const LEGACY_SETTINGS_SUFFIXES: readonly string[] = [
  "newClaudeWorktreeSession.preClaudeScriptPath",
  "newCodexWorktreeSession.postCodexScriptPath",
  "newCodexWorktreeSession.codexExecutablePath",
];

/**
 * Builds the old-to-new pairs for a suffix list.
 *
 * @param suffixes The shared suffixes.
 * @returns One pair per suffix, old prefix to current prefix.
 */
export function buildLegacyIdentityPairs(
  suffixes: readonly string[],
): readonly LegacyIdentityPair[] {
  return suffixes.map((suffix) => ({
    oldId: `${LEGACY_COMMAND_PREFIX}${suffix}`,
    newId: `${CURRENT_COMMAND_PREFIX}${suffix}`,
  }));
}

/** Old and new key of every declared setting. */
export const LEGACY_SETTINGS_KEYS: readonly LegacyIdentityPair[] =
  buildLegacyIdentityPairs(LEGACY_SETTINGS_SUFFIXES);
