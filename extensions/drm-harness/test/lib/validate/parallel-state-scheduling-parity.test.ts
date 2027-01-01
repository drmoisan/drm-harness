import { describe, expect, it } from "@jest/globals";
import * as fs from "node:fs";
import * as path from "node:path";

import { validateArtifact } from "../../../src/lib/validate/orchestration-artifacts";

/**
 * Shared corpus for the recorded scheduling decisions (issue #1164, spec B10.1).
 *
 * Each file of `tests/fixtures/parallel_state_scheduling/` holds an artifact
 * type, a complete planner or orchestrator checkpoint, and its ordered expected
 * errors. `tests/scripts/dev_tools/test_parallel_state_scheduling_parity.py`
 * runs the same files through the Python validators, so the two runtimes must
 * produce byte-identical error strings. The files are read in place; nothing
 * is written.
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
  "parallel_state_scheduling",
);

/** Floor on corpus size, so a broken read cannot make the table pass vacuously. */
const MINIMUM_CASE_COUNT = 20;

/**
 * The issue #1294 scheduling-mode cases (AC-17): each must stay in the corpus,
 * so both ports keep pinning the field checks and the speed_first hard-reason
 * rule.
 */
const SCHEDULING_MODE_CASES: readonly string[] = [
  "accept-planner-speed-first-fields-valid",
  "accept-speed-first-hard-reason-tolerated",
  "reject-overlap-hard-reason",
  "reject-overlap-hard-reason-safety-first",
  "reject-scheduling-mode-out-of-enum",
  "reject-duration-estimates-not-an-object",
  "reject-remediation-minutes-zero",
  "reject-remediation-minutes-boolean",
  "reject-remediation-minutes-not-integer",
  "reject-remediation-source-out-of-enum",
  "reject-item-estimated-minutes-zero",
  "reject-item-estimated-minutes-boolean",
  "reject-item-estimated-minutes-not-integer",
  "reject-edge-cost-class-out-of-enum",
  "reject-overlap-cost-class-out-of-enum",
];

/** One parsed corpus case. */
interface SchedulingCase {
  name: string;
  artifact_type: "parallel-planner-state" | "parallel-orchestrator-state";
  checkpoint: unknown;
  expected_errors: string[];
}

/** Read every corpus case in name order. */
function loadCases(): SchedulingCase[] {
  return fs
    .readdirSync(CORPUS_DIR)
    .filter((name) => name.endsWith(".json"))
    .sort()
    .map(
      (name) =>
        JSON.parse(
          fs.readFileSync(path.join(CORPUS_DIR, name), "utf8"),
        ) as SchedulingCase,
    );
}

const CASES = loadCases();

describe("parallel state scheduling corpus (issue #1164)", () => {
  it("holds every accepted and rejecting case", () => {
    // Arrange / Act / Assert
    expect(CASES.length).toBeGreaterThanOrEqual(MINIMUM_CASE_COUNT);
  });

  it.each(CASES.map((entry) => [entry.name, entry] as const))(
    "reproduces the expected errors of %s",
    (_name, entry) => {
      // Arrange
      const text = JSON.stringify(entry.checkpoint);

      // Act
      const errors = validateArtifact({
        artifactType: entry.artifact_type,
        text,
      });

      // Assert
      expect(errors).toEqual(entry.expected_errors);
    },
  );
});

describe("parallel state scheduling corpus (issue #1294)", () => {
  it("holds every scheduling-mode case", () => {
    // Arrange
    const names = new Set(CASES.map((entry) => entry.name));

    // Act
    const missing = SCHEDULING_MODE_CASES.filter((name) => !names.has(name));

    // Assert
    expect(missing).toEqual([]);
  });
});
