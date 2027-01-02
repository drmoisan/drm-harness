import { describe, expect, it } from "@jest/globals";

import {
  VIRTUAL_RESOURCE_DIRECTORIES,
  pushDownCustomizations,
} from "../../../src/lib/push-down/codex-agents-customizations";
import { buildInMemoryFileSystem, fixedClock } from "./push-down.test-helpers";

/**
 * Codex publication tests of the UX workflow library (issue #1326): stored
 * under `resources/lib/ux-workflow` and published at `.codex/lib/ux-workflow`.
 */

const CLOCK = fixedClock("2026-12-31T00:00:00.000Z");
const RESOURCES = "C:/extension/resources";

/** Stored files with distinct bytes, which prove that the mapping is per file. */
const STORED: Readonly<Record<string, string>> = {
  "lib/ux-workflow/UxWorkflow.psm1": "# fixture root module\n",
  "lib/ux-workflow/profiles/web-react.json":
    '{"profile_id": "web-react", "fixture": true}\n',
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

describe("ux-workflow virtual resource directory (issue #1326)", () => {
  it("lists the ux-workflow pairs as the last two entries of VIRTUAL_RESOURCE_DIRECTORIES", () => {
    expect(VIRTUAL_RESOURCE_DIRECTORIES.slice(-2)).toEqual([
      [".codex/lib/ux-workflow", "lib/ux-workflow"],
      [".codex/lib/ux-workflow/profiles", "lib/ux-workflow/profiles"],
    ]);
  });

  it("publishes each stored ux-workflow file once in full-tree mode", () => {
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

  it("publishes the handoff writer files under .codex/lib/ux-workflow", () => {
    // Arrange
    const writer = [
      "Invoke-UxImplementationHandoff.ps1",
      "UxHandoffDocument.psm1",
      "UxImplementationHandoff.psm1",
    ];
    const fs = buildInMemoryFileSystem(
      {
        ...Object.fromEntries(
          writer.map((name) => [
            `${RESOURCES}/lib/ux-workflow/${name}`,
            `# fixture ${name}\n`,
          ]),
        ),
        "/src/.codex/config.md": "body",
      },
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
    for (const name of writer) {
      const path = `.codex/lib/ux-workflow/${name}`;
      expect(published.filter((item) => item === path)).toHaveLength(1);
      expect(fs.readTextFile(`/dest/${path}`)).toBe(`# fixture ${name}\n`);
    }
  });

  it("publishes each stored ux-workflow file once in pack-selected mode", () => {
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
