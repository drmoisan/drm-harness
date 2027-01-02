/**
 * Activation entry of the legacy-identity support (issues #1256 and #1389).
 *
 * `activate` in `src/extension.ts` calls `activateLegacyIdentity` once, after
 * every command id is registered. The entry starts the settings migration and
 * returns its promise, which `activate` discards with `void` and tests await.
 *
 * The host is injected as a structural subset of the `vscode` namespace, so
 * tests pass in-memory doubles and this module imports nothing from `vscode`.
 */

import {
  runSettingsMigration,
  type MigrationMemento,
} from "./settings-migration";
import type { SettingInspection } from "./settings-migration-plan";

/** The subset of a `WorkspaceConfiguration` the migration uses. */
export interface LegacyIdentityConfiguration {
  inspect(key: string): SettingInspection | undefined;
  update(key: string, value: unknown, target: number): PromiseLike<void>;
}

/** The subset of the `vscode` namespace the legacy-identity support uses. */
export interface LegacyIdentityHost {
  readonly workspace: {
    getConfiguration(): LegacyIdentityConfiguration;
    readonly workspaceFile: unknown;
  };
  readonly ConfigurationTarget: {
    readonly Global: number;
    readonly Workspace: number;
  };
}

/** Injected dependencies of `activateLegacyIdentity`. */
export interface LegacyIdentityActivationDependencies {
  readonly host: LegacyIdentityHost;
  readonly globalState: MigrationMemento;
  readonly workspaceState: MigrationMemento;
  readonly output: { appendLine(line: string): void };
}

/**
 * Starts the settings migration. A failure to read the configuration is thrown
 * synchronously, so this function is not `async`.
 *
 * @param dependencies The injected host, mementos, and output channel.
 * @returns The migration promise.
 */
export function activateLegacyIdentity(
  dependencies: LegacyIdentityActivationDependencies,
): Promise<void> {
  const { host, output } = dependencies;
  const configuration = host.workspace.getConfiguration();
  return runSettingsMigration({
    inspect: (key) => configuration.inspect(key),
    update: (key, value, target: number) =>
      configuration.update(key, value, target),
    globalState: dependencies.globalState,
    workspaceState: dependencies.workspaceState,
    workspaceFile: host.workspace.workspaceFile,
    targets: {
      global: host.ConfigurationTarget.Global,
      workspace: host.ConfigurationTarget.Workspace,
    },
    appendLine: (line) => {
      output.appendLine(line);
    },
  });
}
