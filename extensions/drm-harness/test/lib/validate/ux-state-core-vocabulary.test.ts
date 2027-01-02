import { describe, expect, it, jest } from "@jest/globals";

/**
 * Proof that the `ux-state` port reads the shared `blocked_reason` vocabulary
 * module and holds no copied list (issue #1326). The mock is hoisted for the
 * whole file, so these rows are separate from `ux-state-core.test.ts`.
 */
jest.mock(
  "../../../src/lib/validate/orchestrator-state-blocked-reason",
  () => ({
    VALID_BLOCKED_REASONS: new Set(["none", "fixture_mock_reason"]),
    classifyBlockedReason: (value: unknown) =>
      value === "fixture_mock_reason" ? "mechanical" : "not_blocked",
  }),
);

import { validateUxStateText } from "../../../src/lib/validate/ux-state-core";
import { stateText } from "./ux-state-test-support";

describe("mocked-vocabulary", () => {
  it("accepts-mocked-member", () => {
    // Arrange
    const text = stateText({
      blocked_reason: "fixture_mock_reason",
      blocker_detail: "fixture-detail",
    });

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual([]);
  });

  it("rejects-policy-hold", () => {
    // Arrange: a real member that the mocked vocabulary does not hold.
    const text = stateText({ blocked_reason: "policy_hold" });

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual([
      'UX state blocked_reason must be a member of the shared blocked_reason vocabulary; found: "policy_hold".',
    ]);
  });

  it("applies-I3-through-mocked-classifier", () => {
    // Arrange
    const text = stateText({ blocked_reason: "fixture_mock_reason" });

    // Act
    const errors = validateUxStateText(text);

    // Assert
    expect(errors).toEqual([
      "UX state blocker_detail is required when blocked_reason is the technical failure fixture_mock_reason.",
    ]);
  });
});
