/**
 * Regression test of the registered command ids (issue #1389). Activation
 * registers exactly the ids that `package.json` contributes, and none with the
 * deprecated prefix, whether or not the previous extension is installed.
 */

import * as path from "node:path";

import {
  afterEach,
  beforeEach,
  describe,
  expect,
  it,
  jest,
} from "@jest/globals";

import {
  activateExtension,
  commandHandlers,
  createExtensionContext,
  resetExtensionHarnessState,
  setLegacyExtensionInstalled,
} from "../extension-test-harness";

interface CommandManifest {
  readonly contributes: {
    readonly commands: ReadonlyArray<{ readonly command: string }>;
  };
}

/** The deprecated prefix, as a literal so that this test needs no source. */
const DEPRECATED_PREFIX = "drmCopilotExtension.";
const MANIFEST_PATH = path.resolve(__dirname, "..", "..", "package.json");

/** Reads the contributed ids through the real `node:fs`, which the harness mocks. */
function contributedCommandIds(): string[] {
  const realFs = jest.requireActual<typeof import("node:fs")>("node:fs");
  const manifest = JSON.parse(
    realFs.readFileSync(MANIFEST_PATH, "utf8"),
  ) as CommandManifest;
  return manifest.contributes.commands.map((entry) => entry.command).sort();
}

describe("registered command ids", () => {
  beforeEach(() => {
    resetExtensionHarnessState();
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it.each([
    ["absent", false],
    ["installed", true],
  ] as const)(
    "registers exactly the contributed command ids with the previous extension %s",
    (_state, installed) => {
      // Arrange
      const contributedIds = contributedCommandIds();
      setLegacyExtensionInstalled(installed);

      // Act
      activateExtension(createExtensionContext());
      const registeredIds = [...commandHandlers.keys()].sort();

      // Assert
      expect(
        registeredIds.filter((id) => id.startsWith(DEPRECATED_PREFIX)),
      ).toEqual([]);
      expect(contributedIds.length).toBeGreaterThan(0);
      expect(registeredIds).toEqual(contributedIds);
    },
  );
});
