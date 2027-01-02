/**
 * Contract tests for the legacy identity map (issues #1256 and #1389): the
 * settings pairs must match the extension manifest, no legacy command id may be
 * contributed, and the validator must reject the legacy MCP transport ids.
 */

import * as fs from "node:fs";
import * as path from "node:path";

import { describe, expect, it } from "@jest/globals";

import {
  CURRENT_COMMAND_PREFIX,
  LEGACY_COMMAND_PREFIX,
  LEGACY_SETTINGS_KEYS,
} from "../../src/legacy-identity/legacy-identity-map";
import {
  REGISTERED_HANDOFF_OPERATIONS,
  parseSemanticMcpIdentity,
} from "../../src/lib/validate/semantic-mcp-identity";

interface ExtensionManifest {
  readonly activationEvents: readonly string[];
  readonly contributes: {
    readonly commands: ReadonlyArray<{ readonly command: string }>;
    readonly configuration: {
      readonly properties: Record<string, unknown>;
    };
  };
}

const MANIFEST_PATH = path.resolve(__dirname, "..", "..", "package.json");

function loadManifest(): ExtensionManifest {
  return JSON.parse(
    fs.readFileSync(MANIFEST_PATH, "utf8"),
  ) as ExtensionManifest;
}

function suffixOf(id: string, prefix: string): string {
  expect(id.startsWith(prefix)).toBe(true);
  return id.slice(prefix.length);
}

describe("legacy identity map", () => {
  it("settings key suffix set equals the contributes.configuration.properties suffix set", () => {
    // Arrange
    const keys = Object.keys(
      loadManifest().contributes.configuration.properties,
    );

    // Act
    const manifestSuffixes = keys
      .map((key) => suffixOf(key, CURRENT_COMMAND_PREFIX))
      .sort();
    const settingsSuffixes = LEGACY_SETTINGS_KEYS.map((pair) =>
      suffixOf(pair.newId, CURRENT_COMMAND_PREFIX),
    ).sort();

    // Assert
    expect(LEGACY_SETTINGS_KEYS).toHaveLength(3);
    expect(settingsSuffixes).toEqual(manifestSuffixes);
  });

  it("every pair maps the same suffix", () => {
    expect(LEGACY_SETTINGS_KEYS.length).toBeGreaterThan(0);
    for (const pair of LEGACY_SETTINGS_KEYS) {
      expect(suffixOf(pair.oldId, LEGACY_COMMAND_PREFIX)).toBe(
        suffixOf(pair.newId, CURRENT_COMMAND_PREFIX),
      );
    }
  });

  it("legacy transport ids are rejected", () => {
    // Arrange: the legacy server names, built locally from the old prefix.
    const legacyServers = ["drm-copilot", "drm_copilot"];
    const legacyIds = legacyServers.flatMap((server) =>
      REGISTERED_HANDOFF_OPERATIONS.map(
        (operation) => `mcp__${server}__${operation}`,
      ),
    );

    // Assert
    expect(legacyIds.length).toBeGreaterThan(0);
    for (const transportId of legacyIds) {
      expect(parseSemanticMcpIdentity(transportId)).toBeNull();
    }
  });

  it("activation events stay onStartupFinished", () => {
    expect(loadManifest().activationEvents).toEqual(["onStartupFinished"]);
  });

  it("contributes.commands holds no legacy id", () => {
    // Arrange
    const ids = loadManifest().contributes.commands.map(
      (entry) => entry.command,
    );

    // Assert
    expect(ids.length).toBeGreaterThan(0);
    for (const id of ids) {
      expect(id.startsWith(LEGACY_COMMAND_PREFIX)).toBe(false);
    }
  });

  it("legacy identifiers equal the pre-rename values", () => {
    expect(LEGACY_COMMAND_PREFIX).toBe("drmCopilotExtension.");
  });
});
