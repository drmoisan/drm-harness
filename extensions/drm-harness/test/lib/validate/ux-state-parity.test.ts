import { describe, expect, it } from "@jest/globals";
import * as fs from "node:fs";
import * as path from "node:path";

import { validateUxStateText } from "../../../src/lib/validate/ux-state-core";

/**
 * Shared corpus for the `ux-state` validators (issue #1326).
 *
 * `tests/scripts/dev_tools/test_ux_state_parity.py` runs the same files of
 * `tests/fixtures/ux_state/` through the Python validator, so the two runtimes
 * must produce byte-identical error strings. The files are read in place;
 * nothing is written.
 */

/**
 * The corpus directory, resolved from this file: `validate` -> `lib` -> `test`
 * -> `drm-harness` -> `extensions` -> repository root.
 */
const CORPUS_DIR = path.resolve(
  __dirname,
  "..",
  "..",
  "..",
  "..",
  "..",
  "tests",
  "fixtures",
  "ux_state",
);

/** Floor on corpus size, so a broken read cannot make the check pass vacuously. */
const MINIMUM_CASE_COUNT = 20;

/** The values on which the two runtimes could differ; each must stay in the corpus. */
const EDGE_VALUE_CASES: readonly string[] = [
  "accept-next-action-no-break-space",
  "accept-schema-version-one-point-zero",
  "reject-root-empty-text",
  "reject-root-invalid-json",
  "reject-root-nan-literal",
  "reject-root-null",
  "reject-rendering-non-ascii-value",
  "reject-rule-last-updated-impossible-date",
  "reject-rule-next-action-empty",
  "reject-rule-next-action-whitespace",
  "reject-rule-stage-case-variant",
  "reject-rule-workflow-slug-non-ascii",
  "reject-type-mismatch-blocked-reason-null",
  "reject-type-mismatch-repository-null",
];

/** One parsed corpus case; a string checkpoint is raw artifact text. */
interface UxStateCase {
  name: string;
  checkpoint: unknown;
  expected_errors: string[];
}

const CASES: readonly UxStateCase[] = fs
  .readdirSync(CORPUS_DIR)
  .filter((name) => name.endsWith(".json"))
  .sort()
  .map(
    (name) =>
      JSON.parse(
        fs.readFileSync(path.join(CORPUS_DIR, name), "utf8"),
      ) as UxStateCase,
  );

describe("ux-state corpus (issue #1326)", () => {
  it("meets the floor", () => {
    expect(CASES.length).toBeGreaterThanOrEqual(MINIMUM_CASE_COUNT);
  });

  it("holds every edge-value case", () => {
    // Arrange
    const names = new Set(CASES.map(({ name }) => name));

    // Act
    const missing = EDGE_VALUE_CASES.filter((name) => !names.has(name));

    // Assert
    expect(missing).toEqual([]);
  });

  it("reproduces the expected errors for every corpus case", () => {
    // Arrange
    const expected = CASES.map(({ name, expected_errors }) => ({
      name,
      errors: expected_errors,
    }));

    // Act
    const actual = CASES.map(({ name, checkpoint }) => ({
      name,
      errors: validateUxStateText(
        typeof checkpoint === "string"
          ? checkpoint
          : JSON.stringify(checkpoint),
      ),
    }));

    // Assert
    expect(actual).toEqual(expected);
  });
});
