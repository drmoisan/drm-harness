import { describe, expect, it } from "@jest/globals";
import * as fs from "node:fs";
import * as path from "node:path";

import { validateOrchestratorStateText } from "../../../src/lib/validate/orchestrator-state-core";
import { FAST_MODE_CHILD_CI_ERROR } from "../../../src/lib/validate/orchestrator-state-fast-mode";
import {
  resolveRouteDecision,
  ROUTE_RISK_SIGNALS,
  validateRouteDecision,
} from "../../../src/lib/validate/orchestrator-state-route-decision";

/**
 * Pin the risk rule and the `route_decision` completion checks (issue #1336).
 *
 * The committed corpus binds this port to the Python and PowerShell validators.
 * The corpus and the routing matrix are read in place, and no file is written.
 */

const REPO_ROOT = path.resolve(__dirname, "..", "..", "..", "..", "..");

interface RouteCorpus {
  readonly known_signals: readonly string[];
  readonly resolver_cases: ReadonlyArray<{
    readonly id: string;
    readonly signals: unknown;
    readonly route: string;
    readonly reason: string;
  }>;
  readonly completion_cases: ReadonlyArray<{
    readonly id: string;
    readonly checkpoint: Record<string, unknown>;
    readonly errors: readonly string[];
  }>;
}

const CORPUS = JSON.parse(
  fs.readFileSync(
    path.join(
      REPO_ROOT,
      "tests/fixtures/orchestrator_state_route_decision/corpus.json",
    ),
    "utf8",
  ),
) as RouteCorpus;

const ROUTING_MATRIX: unknown = JSON.parse(
  fs.readFileSync(
    path.join(REPO_ROOT, "config", "orchestration-routing.json"),
    "utf8",
  ),
);

describe("route_decision (issue #1336)", () => {
  it("holds exactly the signal names of the corpus", () => {
    expect(ROUTE_RISK_SIGNALS).toEqual(CORPUS.known_signals);
  });

  it.each(CORPUS.resolver_cases.map((item) => [item.id, item] as const))(
    "route corpus case %s",
    (_id, item) => {
      expect(resolveRouteDecision(item.signals)).toEqual({
        route: item.route,
        reason: item.reason,
      });
    },
  );

  it.each(CORPUS.completion_cases.map((item) => [item.id, item] as const))(
    "route corpus case %s at completion",
    (_id, item) => {
      expect(validateRouteDecision(item.checkpoint)).toEqual(item.errors);
    },
  );

  it("checks the key only under the completion gate", () => {
    // Arrange
    const text = JSON.stringify({ route_id: "small", route_decision: [] });
    const message =
      "Checkpoint completion validation failed: route_decision must be an object.";

    // Act
    const plain = validateOrchestratorStateText(text);
    const complete = validateOrchestratorStateText(text, {
      requireComplete: true,
      routingMatrix: ROUTING_MATRIX,
    });

    // Assert
    expect(plain).not.toContain(message);
    expect(complete).toContain(message);
  });

  it("reports directly after the fast-mode child CI error", () => {
    // Arrange
    const state = {
      route_id: "small",
      epic_mode: true,
      fast_mode: true,
      completed_steps: [],
      route_decision: null,
    };

    // Act
    const errors = validateOrchestratorStateText(JSON.stringify(state), {
      requireComplete: true,
      routingMatrix: ROUTING_MATRIX,
    });

    // Assert
    const start = errors.indexOf(FAST_MODE_CHILD_CI_ERROR);
    expect(start).toBeGreaterThanOrEqual(0);
    expect(errors[start + 1]).toContain("route_decision must be an object.");
    expect(errors[start + 2]).toContain("missing mandatory phase S3_promotion");
  });
});
