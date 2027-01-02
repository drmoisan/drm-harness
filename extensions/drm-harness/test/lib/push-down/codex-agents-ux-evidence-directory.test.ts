import { describe, expect, it } from "@jest/globals";

import {
  VIRTUAL_RESOURCE_DIRECTORIES,
  pushDownCustomizations,
} from "../../../src/lib/push-down/codex-agents-customizations";
import { buildInMemoryFileSystem, fixedClock } from "./push-down.test-helpers";

/**
 * Codex publication tests of the UX evidence library (issue #1330): stored
 * under `resources/lib/ux-evidence` and published at `.codex/lib/ux-evidence`.
 */

const CLOCK = fixedClock("2026-12-31T00:00:00.000Z");
const RESOURCES = "C:/extension/resources";

/** Stored files with distinct bytes, which prove that the mapping is per file. */
const STORED: Readonly<Record<string, string>> = {
  "lib/ux-evidence/UxEvidenceCapture.psm1": "# fixture capture module\n",
  "lib/ux-evidence/templates/preview-guidance.md": "# Fixture guidance\n",
};

/** Return the stored files as seeds under a resource root. */
function storedSeeds(resourceRoot: string): Record<string, string> {
  return Object.fromEntries(
    Object.entries(STORED).map(([resource, content]) => [
      `${resourceRoot}/${resource}`,
      content,
    ]),
  );
}

/** Return how often each stored file appears in a summary's published paths. */
function publishedCounts(published: readonly string[]): number[] {
  return Object.keys(STORED).map(
    (resource) =>
      published.filter((path) => path === `.codex/${resource}`).length,
  );
}

describe("ux-evidence virtual resource directory (issue #1330)", () => {
  it("lists the ux-evidence pairs before the ux-workflow pairs", () => {
    const destinations = VIRTUAL_RESOURCE_DIRECTORIES.map(
      ([destination]) => destination,
    );
    const first = destinations.indexOf(".codex/lib/ux-evidence");

    expect(VIRTUAL_RESOURCE_DIRECTORIES.slice(first, first + 2)).toEqual([
      [".codex/lib/ux-evidence", "lib/ux-evidence"],
      [".codex/lib/ux-evidence/templates", "lib/ux-evidence/templates"],
    ]);
    expect(first).toBeGreaterThanOrEqual(0);
    expect(first + 1).toBeLessThan(
      destinations.indexOf(".codex/lib/ux-workflow"),
    );
    expect(new Set(destinations).size).toBe(destinations.length);
  });

  it("publishes each stored ux-evidence file once in full-tree mode", () => {
    // Arrange
    const fs = buildInMemoryFileSystem(
      { ...storedSeeds(RESOURCES), "/src/.codex/config.md": "body" },
      ["/dest"],
    );

    // Act
    const summary = pushDownCustomizations({
      repoRoot: "/src",
      destinationRoot: "/dest",
      fs,
      sourceRoot: "/src",
      artifactRoot: "/dest",
      bundleRoot: `${RESOURCES}/codex-and-agents-customizations`,
      clock: CLOCK,
    });

    // Assert
    const published = summary.files.map((file) => file.relativePath);
    expect(publishedCounts(published)).toEqual([1, 1]);
    for (const [resource, content] of Object.entries(STORED)) {
      expect(fs.readTextFile(`/dest/.codex/${resource}`)).toBe(content);
    }
  });

  it("publishes each stored ux-evidence file once in pack-selected mode", () => {
    // Arrange: the source root and the bundle root are both the bundle root.
    const manifest = (name: string): string =>
      JSON.stringify({ name, paths: [".codex/config.toml"] });
    const fs = buildInMemoryFileSystem(
      {
        ...storedSeeds("/repo"),
        "/repo/bundle/.codex/config.toml": "core",
        "/repo/bundle/pack-manifests/core.json": manifest("core"),
        "/repo/bundle/pack-manifests/typescript.json": manifest("typescript"),
      },
      ["/dest"],
    );

    // Act
    const summary = pushDownCustomizations({
      repoRoot: "/repo/bundle",
      destinationRoot: "/dest",
      fs,
      sourceRoot: "/repo/bundle",
      artifactRoot: "/dest",
      bundleRoot: "/repo/bundle",
      packs: new Set(["core", "typescript"]),
      clock: CLOCK,
    });

    // Assert
    const published = summary.files.map((file) => file.relativePath);
    expect(publishedCounts(published)).toEqual([1, 1]);
    for (const [resource, content] of Object.entries(STORED)) {
      expect(fs.readTextFile(`/dest/.codex/${resource}`)).toBe(content);
    }
  });
});
