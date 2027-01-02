/**
 * Tests of the legacy-identity activation entry (issues #1256 and #1389): it
 * runs the settings migration, sets the marker of each scope, and reports a
 * failure to read the configuration synchronously.
 */

import { afterEach, describe, expect, it, jest } from "@jest/globals";

import {
  activateLegacyIdentity,
  type LegacyIdentityHost,
} from "../../src/legacy-identity/legacy-identity-activation";
import {
  LEGACY_SETTINGS_KEYS,
  SETTINGS_MIGRATION_MARKER_KEY,
} from "../../src/legacy-identity/legacy-identity-map";
import {
  TEST_CONFIGURATION_TARGET,
  createContextMementos,
  createInspectableConfiguration,
  type InspectableConfiguration,
} from "./activation-test-doubles";

interface Fixture {
  readonly host: LegacyIdentityHost;
  readonly configuration: InspectableConfiguration;
  readonly lines: string[];
}

function firstSettingsPair(): { oldId: string; newId: string } {
  const pair = LEGACY_SETTINGS_KEYS[0];
  if (pair === undefined) {
    throw new Error("LEGACY_SETTINGS_KEYS is empty.");
  }
  return pair;
}

function createFixture(): Fixture {
  const pair = firstSettingsPair();
  const configuration = createInspectableConfiguration({
    [pair.oldId]: { globalValue: "C:/scripts/pre.ps1" },
  });
  const lines: string[] = [];
  const host: LegacyIdentityHost = {
    workspace: {
      getConfiguration: () => configuration,
      workspaceFile: undefined,
    },
    ConfigurationTarget: TEST_CONFIGURATION_TARGET,
  };
  return { host, configuration, lines };
}

function activate(fixture: Fixture) {
  const mementos = createContextMementos();
  const migration = activateLegacyIdentity({
    host: fixture.host,
    globalState: mementos.globalState,
    workspaceState: mementos.workspaceState,
    output: {
      appendLine: (line) => {
        fixture.lines.push(line);
      },
    },
  });
  return { migration, mementos };
}

describe("activateLegacyIdentity", () => {
  afterEach(() => {
    jest.resetAllMocks();
  });

  it("runs the settings migration and sets the global marker", async () => {
    // Arrange
    const fixture = createFixture();
    const pair = firstSettingsPair();

    // Act
    const { migration, mementos } = activate(fixture);
    await migration;

    // Assert
    expect(fixture.configuration.updates).toEqual([
      {
        key: pair.newId,
        value: "C:/scripts/pre.ps1",
        target: TEST_CONFIGURATION_TARGET.Global,
      },
    ]);
    expect(mementos.globalState.get(SETTINGS_MIGRATION_MARKER_KEY)).toBe(true);
  });

  it("runs the settings migration and sets the workspace marker", async () => {
    // Arrange
    const fixture = createFixture();
    const pair = firstSettingsPair();

    // Act
    const { migration, mementos } = activate(fixture);
    await migration;

    // Assert
    expect(fixture.configuration.updates).toEqual([
      {
        key: pair.newId,
        value: "C:/scripts/pre.ps1",
        target: TEST_CONFIGURATION_TARGET.Global,
      },
    ]);
    expect(mementos.workspaceState.get(SETTINGS_MIGRATION_MARKER_KEY)).toBe(
      true,
    );
  });

  it("throws synchronously when getConfiguration throws", () => {
    // Arrange
    const fixture = createFixture();
    const failing: Fixture = {
      ...fixture,
      host: {
        ...fixture.host,
        workspace: {
          getConfiguration: () => {
            throw new Error("configuration unavailable");
          },
          workspaceFile: undefined,
        },
      },
    };

    // Act and assert: an async entry would return a rejected promise instead.
    expect(() => activate(failing)).toThrow("configuration unavailable");
  });
});
