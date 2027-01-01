import { describe, expect, it } from "@jest/globals";
import * as fs from "node:fs";
import * as path from "node:path";

import {
  evaluateContextGates,
  PLAN_CONTEXT_CUTOFF,
} from "../../../src/lib/validate/plan-gate-context";
import { evaluatePlanGates } from "../../../src/lib/validate/plan-gate-discrimination";
import { emptyPlanGateReport } from "../../../src/lib/validate/plan-gate-rules";

/**
 * Pin the G15 context-block rule (issue #1336).
 *
 * The committed corpus binds this port to
 * `tests/scripts/dev_tools/test_plan_gate_context.py`, which reads the same
 * file. The corpus is read in place, and no file is written.
 */

interface ContextCase {
  readonly id: string;
  readonly plan_path: string | null;
  readonly plan_lines: readonly string[];
  readonly findings: readonly string[];
}

const CASES = (
  JSON.parse(
    fs.readFileSync(
      path.resolve(
        __dirname,
        "../../../../../tests/fixtures/plan_gate_context/corpus.json",
      ),
      "utf8",
    ),
  ) as { readonly cases: readonly ContextCase[] }
).cases;

const NEW_PLAN = "plan.2027-01-02T00-00.md";
const BARE_PLAN =
  "### Phase 1 — Work\n- [ ] [P1-T1] Add the rule in `src/rule.py`.\n";
const MISSING =
  "Line 2: code task `P1-T1` carries no `Context:` block; add one with at " +
  "least one `Edit` row under the task line.";

describe("G15 context blocks", () => {
  it.each(CASES.map((item) => [item.id, item] as const))(
    "context corpus case %s",
    (_id, item) => {
      // Arrange
      const report = emptyPlanGateReport();

      // Act
      evaluateContextGates(
        report,
        item.plan_lines.join("\n"),
        item.plan_path ?? undefined,
      );

      // Assert
      expect(report.blocking).toEqual(item.findings);
      expect(report.warnings).toEqual([]);
    },
  );

  it("holds one cutoff instant per stamp zone", () => {
    expect(PLAN_CONTEXT_CUTOFF).toEqual({
      "America/New_York": "2027-01-02T00-00",
      UTC: "2027-01-02T05-00",
    });
  });

  it("gives no finding for a zone without a cutoff entry", () => {
    // Arrange
    const report = emptyPlanGateReport();

    // Act
    evaluateContextGates(report, BARE_PLAN, NEW_PLAN, {
      UTC: "2000-01-01T00-00",
    });

    // Assert
    expect(report).toEqual(emptyPlanGateReport());
  });

  it("reports findings as blocking on the plan route", () => {
    // Act
    const report = evaluatePlanGates(BARE_PLAN, undefined, NEW_PLAN);

    // Assert
    expect(report.blocking).toEqual([MISSING]);
    expect(report.warnings).toEqual([]);
  });

  it("receives the plan path and runs after G14", () => {
    // Arrange
    const text = `${BARE_PLAN}## Requirement Test Inventory\n`;

    // Act
    const current = evaluatePlanGates(text, undefined, NEW_PLAN);
    const earlier = evaluatePlanGates(
      text,
      undefined,
      "plan.2027-01-01T23-59.md",
    );

    // Assert
    expect(current.blocking.map((line) => line.split(";")[0])).toEqual([
      "Line 3: section `## Requirement Test Inventory` carries no row",
      "Line 2: code task `P1-T1` carries no `Context:` block",
    ]);
    expect(earlier.blocking).toEqual(current.blocking.slice(0, 1));
  });

  it("keeps G11 and G12 active inside the block", () => {
    // Arrange
    const text =
      `${BARE_PLAN}  - Context:\n` +
      "    - Edit: `src/rule.py:12` | `run`\n" +
      "    - Match: `src/base.py` | `3f2c9ab41d`\n";

    // Act
    const report = evaluatePlanGates(text, undefined, NEW_PLAN);

    // Assert
    expect(report.blocking.map((line) => line.split("`").slice(0, 2))).toEqual([
      ["Line 4: line-number citation ", "src/rule.py:12"],
      ["Line 5: commit-SHA citation ", "3f2c9ab41d"],
    ]);
  });
});
