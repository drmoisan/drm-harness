import { describe, expect, it } from "@jest/globals";

import { validateSchedulingDecisions } from "../../../src/lib/validate/parallel-state-records";
import {
  hardReasonRuleApplies,
  validateSchedulingFields,
} from "../../../src/lib/validate/parallel-state-scheduling-fields";

/**
 * Unit tests for the scheduling-mode field validators (issue #1294, AC-17).
 *
 * The functions under test are pure, so each case builds a checkpoint object in
 * memory. The error strings match the Python tests in
 * `tests/scripts/dev_tools/test_parallel_state_scheduling_fields.py`, and the
 * shared corpus in `tests/fixtures/parallel_state_scheduling/` pins the same
 * rules end to end in both ports.
 */

const CONTEXT = "Parallel checkpoint";

const HARD_REASON_ERROR =
  "Parallel checkpoint tolerated_overlaps[0] reasons must not contain a hard reason; found: ['shared_surface_overlap'].";

/** Return a checkpoint with one tolerated overlap that carries a hard reason. */
function hardOverlapState(
  extra: Record<string, unknown> = {},
): Record<string, unknown> {
  return {
    items: [{ issue_num: 1 }, { issue_num: 2 }],
    conflict_edges: [],
    tolerated_overlaps: [{ a: 1, b: 2, reasons: ["shared_surface_overlap"] }],
    ...extra,
  };
}

describe("hardReasonRuleApplies", () => {
  it.each([
    ["absent", {}, true],
    ["null", { scheduling_mode: null }, true],
    ["safety_first", { scheduling_mode: "safety_first" }, true],
    ["speed_first", { scheduling_mode: "speed_first" }, false],
    ["out of enum", { scheduling_mode: "fastest" }, false],
  ] as const)("returns the rule for a %s mode", (_name, state, expected) => {
    // Act / Assert
    expect(hardReasonRuleApplies(state)).toBe(expected);
  });
});

describe("validateSchedulingFields", () => {
  it("reports nothing for a checkpoint without the fields", () => {
    // Arrange
    const state = { items: [{ issue_num: 1 }], conflict_edges: [] };

    // Act / Assert
    expect(validateSchedulingFields(state, CONTEXT)).toEqual([]);
  });

  it("accepts every well-formed field", () => {
    // Arrange
    const state = {
      scheduling_mode: "speed_first",
      duration_estimates: {
        remediation_minutes: 1,
        remediation_source: "default",
      },
      items: [{ estimated_minutes: 1 }, { estimated_minutes: 134 }, {}],
      conflict_edges: [
        { cost_class: "read_only" },
        { cost_class: "mergeable" },
        { cost_class: "remediation" },
      ],
      tolerated_overlaps: [{ cost_class: "read_only" }, {}],
    };

    // Act / Assert
    expect(validateSchedulingFields(state, CONTEXT)).toEqual([]);
  });

  it.each(["safety_first", "speed_first"])("accepts the mode %s", (mode) => {
    expect(
      validateSchedulingFields({ scheduling_mode: mode }, CONTEXT),
    ).toEqual([]);
  });

  it.each([
    ["fastest", "'fastest'"],
    [null, "None"],
    [1, "1"],
    [true, "True"],
  ] as const)("rejects the mode %p", (value, rendered) => {
    // Act
    const errors = validateSchedulingFields(
      { scheduling_mode: value },
      CONTEXT,
    );

    // Assert
    expect(errors).toEqual([
      `Parallel checkpoint scheduling_mode must be one of safety_first, speed_first; found: ${rendered}.`,
    ]);
  });

  it.each([[[60]], ["60"], [null], [60]])(
    "rejects a duration_estimates value of %p",
    (value) => {
      // Act
      const errors = validateSchedulingFields(
        { duration_estimates: value },
        CONTEXT,
      );

      // Assert
      expect(errors).toEqual([
        "Parallel checkpoint duration_estimates must be an object.",
      ]);
    },
  );

  it("accepts an empty duration_estimates object", () => {
    expect(
      validateSchedulingFields({ duration_estimates: {} }, CONTEXT),
    ).toEqual([]);
  });

  it.each([
    [0, "0"],
    [-5, "-5"],
    [true, "True"],
    [false, "False"],
    ["60", "'60'"],
    [2.5, "2.5"],
    [null, "None"],
  ] as const)("rejects remediation_minutes %p", (value, rendered) => {
    // Act
    const errors = validateSchedulingFields(
      { duration_estimates: { remediation_minutes: value } },
      CONTEXT,
    );

    // Assert
    expect(errors).toEqual([
      `Parallel checkpoint duration_estimates.remediation_minutes must be a positive integer; found: ${rendered}.`,
    ]);
  });

  it("reports both duration errors, minutes first", () => {
    // Act
    const errors = validateSchedulingFields(
      {
        duration_estimates: {
          remediation_source: "guess",
          remediation_minutes: 0,
        },
      },
      CONTEXT,
    );

    // Assert
    expect(errors).toEqual([
      "Parallel checkpoint duration_estimates.remediation_minutes must be a positive integer; found: 0.",
      "Parallel checkpoint duration_estimates.remediation_source must be one of measured, default; found: 'guess'.",
    ]);
  });

  it.each([
    [0, "0"],
    [true, "True"],
    [12.5, "12.5"],
    ["30", "'30'"],
  ] as const)("rejects an item estimate of %p", (value, rendered) => {
    // Arrange
    const state = {
      items: [{ estimated_minutes: 5 }, { estimated_minutes: value }],
    };

    // Act
    const errors = validateSchedulingFields(state, CONTEXT);

    // Assert
    expect(errors).toEqual([
      `Parallel checkpoint items[1] estimated_minutes must be a positive integer; found: ${rendered}.`,
    ]);
  });

  it("skips malformed lists and entries", () => {
    // Arrange
    const state = {
      items: [7, "x", null],
      conflict_edges: "not-a-list",
      tolerated_overlaps: [3, ["cost_class"]],
    };

    // Act / Assert
    expect(validateSchedulingFields(state, CONTEXT)).toEqual([]);
  });

  it("reports cost_class errors, edges first", () => {
    // Arrange
    const state = {
      conflict_edges: [{ cost_class: "mergeable" }, { cost_class: null }],
      tolerated_overlaps: [{ cost_class: "free" }],
    };

    // Act
    const errors = validateSchedulingFields(state, CONTEXT);

    // Assert
    expect(errors).toEqual([
      "Parallel checkpoint conflict_edges[1] cost_class must be one of read_only, mergeable, remediation; found: None.",
      "Parallel checkpoint tolerated_overlaps[0] cost_class must be one of read_only, mergeable, remediation; found: 'free'.",
    ]);
  });

  it("reports the field errors in field order", () => {
    // Arrange
    const state = {
      conflict_edges: [{ cost_class: "x" }],
      items: [{ estimated_minutes: 0 }],
      duration_estimates: [],
      scheduling_mode: "x",
    };

    // Act
    const errors = validateSchedulingFields(state, CONTEXT);

    // Assert
    expect(errors.map((error) => error.split(" ")[2])).toEqual([
      "scheduling_mode",
      "duration_estimates",
      "items[0]",
      "conflict_edges[0]",
    ]);
  });
});

describe("validateSchedulingDecisions hard-reason dispatch (issue #1294)", () => {
  it.each([
    ["absent", {}],
    ["safety_first", { scheduling_mode: "safety_first" }],
  ] as const)("rejects a hard reason when the mode is %s", (_name, extra) => {
    // Act
    const errors = validateSchedulingDecisions(
      hardOverlapState(extra),
      new Set([1, 2]),
      CONTEXT,
    );

    // Assert
    expect(errors).toEqual([HARD_REASON_ERROR]);
  });

  it("accepts a hard reason under speed_first", () => {
    // Act
    const errors = validateSchedulingDecisions(
      hardOverlapState({ scheduling_mode: "speed_first" }),
      new Set([1, 2]),
      CONTEXT,
    );

    // Assert
    expect(errors).toEqual([]);
  });

  it("still rejects an unknown reason under speed_first", () => {
    // Arrange
    const state = hardOverlapState({
      scheduling_mode: "speed_first",
      tolerated_overlaps: [{ a: 1, b: 2, reasons: ["guess"] }],
    });

    // Act
    const errors = validateSchedulingDecisions(state, new Set([1, 2]), CONTEXT);

    // Assert
    expect(errors).toHaveLength(1);
    expect(errors[0]).toMatch(
      /^Parallel checkpoint tolerated_overlaps\[0\] reasons must be a non-empty list/,
    );
  });

  it("appends the field errors after the existing errors", () => {
    // Arrange
    const state = hardOverlapState({
      scheduling_mode: "safety_first",
      tolerated_overlaps: [
        { a: 1, b: 2, reasons: ["shared_surface_overlap"], cost_class: "x" },
      ],
    });

    // Act
    const errors = validateSchedulingDecisions(state, new Set([1, 2]), CONTEXT);

    // Assert
    expect(errors).toEqual([
      HARD_REASON_ERROR,
      "Parallel checkpoint tolerated_overlaps[0] cost_class must be one of read_only, mergeable, remediation; found: 'x'.",
    ]);
  });
});
