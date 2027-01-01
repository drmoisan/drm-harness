import { describe, expect, it } from "@jest/globals";

import { validateArtifact } from "../../../src/lib/validate/orchestration-artifacts";
import { stateText } from "./ux-state-test-support";

/** Dispatch tests for the `ux-state` artifact type (issue #1326). */
describe("routing", () => {
  it("valid-fixture-returns-empty", () => {
    // Arrange / Act
    const errors = validateArtifact({
      artifactType: "ux-state",
      text: stateText(),
    });

    // Assert
    expect(errors).toEqual([]);
  });

  it("invalid-fixture-returns-validator-errors", () => {
    // Arrange / Act
    const errors = validateArtifact({
      artifactType: "ux-state",
      text: stateText({ next_action: "" }),
    });

    // Assert
    expect(errors).toEqual([
      'UX state next_action must be a non-empty string; found: "".',
    ]);
  });
});
