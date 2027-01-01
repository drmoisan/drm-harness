import { describe, expect, it } from "@jest/globals";
import * as fs from "node:fs";
import * as path from "node:path";

import { validateOrchestratorStateText } from "../../../src/lib/validate/orchestrator-state-core";

/**
 * Pin the tolerated, unvalidated `task_trials` checkpoint key (issue #1337).
 *
 * No validator reads the key, so each shape must leave the error list equal to
 * the list for the same checkpoint without the key. A control removes a required
 * key, which proves the validator ran. The committed back-compat checkpoint
 * `none.json` is read in place, and the key is added in memory.
 */
const BASE_CHECKPOINT_PATH = path.resolve(
  __dirname,
  "../../../../../tests/fixtures/orchestrator_state_blocked_reason_backcompat/none.json",
);

/** The tolerated checkpoint key under test. */
const KEY = "task_trials";

/** The values that no validator may start to reject silently. */
const SHAPES: readonly (readonly [string, unknown])[] = [
  [
    "valid object",
    {
      parallel_tasks: true,
      routine_model: false,
      trial_branches: ["feature/x-7-trial-P1-T1"],
      task_signals: {},
    },
  ],
  ["null", null],
  ["string", "on"],
  ["non-boolean flags", { parallel_tasks: "true", routine_model: 1 }],
];

/** Routing matrix injected under `requireComplete`. */
const ROUTE = {
  required_agents: [],
  required_skills: [],
  required_mcp_tools: [],
};
const ROUTING_MATRIX = {
  routes: { large: { ...ROUTE, requires_pr_gate: true }, small: ROUTE },
};

/**
 * Serialize the base checkpoint with the given keys added and removed.
 *
 * @param added The keys to add.
 * @param removed A key to remove.
 * @returns The checkpoint as JSON text.
 */
function checkpointText(
  added: Record<string, unknown> = {},
  removed = "",
): string {
  const base = JSON.parse(
    fs.readFileSync(BASE_CHECKPOINT_PATH, "utf-8"),
  ) as Record<string, unknown>;
  const entries = Object.entries({ ...base, ...added });
  return JSON.stringify(
    Object.fromEntries(entries.filter(([key]) => key !== removed)),
  );
}

describe("orchestrator-state task_trials tolerated key", () => {
  it("ignores task_trials in plain mode and under requireComplete", () => {
    const modes = [
      {},
      { requireComplete: true, routingMatrix: ROUTING_MATRIX },
    ] as const;
    for (const options of modes) {
      const expected = validateOrchestratorStateText(checkpointText(), options);
      for (const [shape, value] of SHAPES) {
        const errors = validateOrchestratorStateText(
          checkpointText({ [KEY]: value }),
          options,
        );
        expect({ shape, errors }).toEqual({ shape, errors: expected });
        expect(errors.join("\n")).not.toContain(KEY);
      }
    }
  });

  it("still reports a missing required key as a control", () => {
    const errors = validateOrchestratorStateText(
      checkpointText({ [KEY]: "on" }, "last_updated"),
    );
    expect(errors).toContain("Checkpoint missing required key: last_updated");
    expect(errors.join("\n")).not.toContain(KEY);
  });
});
