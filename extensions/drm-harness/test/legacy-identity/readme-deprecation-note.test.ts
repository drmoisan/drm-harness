/**
 * Contract tests of the README note on the removed command ids (issues #1256
 * and #1389). The note lives under the heading `Removed command ids`; every
 * README line that names the legacy command prefix lies in that section and
 * contains the word `deprecated`, which the X-5(b) protected span of the
 * rename data requires.
 */

import * as fs from "node:fs";
import * as path from "node:path";

import { describe, expect, it } from "@jest/globals";

import {
  CURRENT_COMMAND_PREFIX,
  LEGACY_COMMAND_PREFIX,
} from "../../src/legacy-identity/legacy-identity-map";

const EXTENSION_ROOT = path.resolve(__dirname, "..", "..");
const REPOSITORY_ROOT = path.resolve(EXTENSION_ROOT, "..", "..");
const README_PATH = path.join(EXTENSION_ROOT, "README.md");
const RENAME_MAPPING_PATH = path.join(
  REPOSITORY_ROOT,
  "scripts",
  "product-rename",
  "rename-mapping.json",
);
const SECTION_HEADING = "Removed command ids";
const OLD_NAME_TOKENS = [
  "drm-copilot",
  "drmcopilot",
  "drm copilot",
  "drm_copilot",
];

interface ProtectedSpan {
  readonly value: string;
  readonly paths?: readonly string[];
  readonly line_contains?: string;
}

function readReadmeLines(): string[] {
  return fs.readFileSync(README_PATH, "utf8").split("\n");
}

function headingLevel(line: string): number {
  const match = /^(#{1,6}) /.exec(line);
  return match?.[1]?.length ?? 0;
}

/** Returns the [start, end) line range of the removal section. */
function sectionRange(lines: readonly string[]): [number, number] {
  const start = lines.findIndex(
    (line) =>
      headingLevel(line) > 0 && line.replace(/^#+ /, "") === SECTION_HEADING,
  );
  if (start < 0) {
    return [-1, -1];
  }
  const level = headingLevel(lines[start] ?? "");
  const next = lines.findIndex(
    (line, index) =>
      index > start && headingLevel(line) > 0 && headingLevel(line) <= level,
  );
  return [start, next < 0 ? lines.length : next];
}

function sectionText(lines: readonly string[]): string {
  const [start, end] = sectionRange(lines);
  return lines.slice(start, end).join("\n");
}

/**
 * Protected spans of the committed rename data that apply to every file
 * (no `paths` qualifier): frozen identifiers such as the repository slug,
 * which the rename never rewrites and which are therefore not old-name tokens.
 */
function frozenSpanValues(): string[] {
  const data = JSON.parse(fs.readFileSync(RENAME_MAPPING_PATH, "utf8")) as {
    protected_spans: readonly ProtectedSpan[];
  };
  return data.protected_spans
    .filter(
      (span) => span.paths === undefined && span.line_contains === undefined,
    )
    .map((span) => span.value);
}

describe("README removed command ids note", () => {
  it("readme has the removed command ids heading", () => {
    const headings = readReadmeLines().filter(
      (line) =>
        headingLevel(line) > 0 && line.replace(/^#+ /, "") === SECTION_HEADING,
    );
    expect(headings).toHaveLength(1);
  });

  it("readme names the legacy prefix at least once", () => {
    // Arrange
    const lines = readReadmeLines();
    const [start, end] = sectionRange(lines);

    // Act
    const prefixLines = lines
      .map((line, index) => ({ line, index }))
      .filter(({ line }) => line.includes(LEGACY_COMMAND_PREFIX));

    // Assert
    expect(prefixLines.length).toBeGreaterThan(0);
    for (const { index } of prefixLines) {
      expect(index).toBeGreaterThan(start);
      expect(index).toBeLessThan(end);
    }
  });

  it("every readme line naming the legacy prefix contains deprecated", () => {
    const prefixLines = readReadmeLines().filter((line) =>
      line.includes(LEGACY_COMMAND_PREFIX),
    );
    expect(prefixLines.length).toBeGreaterThan(0);
    for (const line of prefixLines) {
      expect(line.toLowerCase()).toContain("deprecated");
    }
  });

  it("readme states the removal in 3.0.0 and shows the old and new example ids", () => {
    const section = sectionText(readReadmeLines());
    expect(section).toContain("3.0.0 no longer registers");
    expect(section).toContain(`${LEGACY_COMMAND_PREFIX}runPoshQCSuite`);
    expect(section).toContain(`${CURRENT_COMMAND_PREFIX}runPoshQCSuite`);
  });

  it("readme tells users how to update keybindings, tasks, and scripts", () => {
    const section = sectionText(readReadmeLines());
    for (const text of [
      "Keybindings:",
      "Tasks:",
      "Scripts:",
      "Preferences: Open Keyboard Shortcuts (JSON)",
    ]) {
      expect(section).toContain(text);
    }
  });

  it("readme states the keybindings limit and the settings copy", () => {
    const section = sectionText(readReadmeLines());
    expect(section).toContain("keybindings file");
    expect(section).toContain("copied once");
  });

  it("readme holds no old-name token other than the legacy prefix", () => {
    // Arrange
    const frozen = frozenSpanValues();
    expect(frozen.length).toBeGreaterThan(0);

    // Act: remove the legacy prefix and the frozen identifiers from each line.
    const offending = readReadmeLines().filter((line) => {
      let rest = line.split(LEGACY_COMMAND_PREFIX).join("");
      for (const value of frozen) {
        rest = rest.split(value).join("");
      }
      const lower = rest.toLowerCase();
      return OLD_NAME_TOKENS.some((token) => lower.includes(token));
    });

    // Assert
    expect(offending).toEqual([]);
  });
});
