import { describe, expect, it } from "@jest/globals";

import {
  evaluateInventoryGates,
  G14_SEVERITY,
} from "../../../src/lib/validate/plan-gate-inventory";
import { emptyPlanGateReport } from "../../../src/lib/validate/plan-gate-rules";

/**
 * Parity rows for the G14 rule (issue #1332).
 *
 * The input texts and expected strings are double-quoted literals that
 * `tests/scripts/dev_tools/test_plan_gate_inventory_parity.py` asserts verbatim,
 * so a divergence in either runtime fails there or here.
 */

const ROWS: ReadonlyArray<[string, string, readonly string[]]> = [
  [
    "no-row",
    "## Requirement Test Inventory\n",
    [
      "Line 1: section `## Requirement Test Inventory` carries no row; add one row per testable requirement of the spec.",
    ],
  ],
  [
    "malformed-row",
    "## Requirement Test Inventory\n- R-001 | Rule | P1-T1\n",
    [
      "Line 2: requirement test inventory bullet is not a well-formed row; write `- R-001 | <requirement> | P1-T1 | TEST: <named test>`, or end the row with `NO-TEST: <reason and evidence>`.",
    ],
  ],
  [
    "duplicate-id",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- R-001 | One | P1-T1 | TEST: test_a\n- R-001 | Two | P1-T1 | TEST: test_b\n",
    [
      "Line 4: requirement test inventory ID `R-001` is already used by an earlier row; give each row a unique ID.",
    ],
  ],
  [
    "placeholder-test",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- R-002 | One | P1-T1 | TEST: TBD\n",
    [
      "Line 3: requirement test inventory row `R-002` has a blank or placeholder `TEST:` value; name the test, or state the reason and its evidence.",
    ],
  ],
  [
    "placeholder-no-test",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- PF-001 | One | P1-T1 | NO-TEST: <reason>\n",
    [
      "Line 3: requirement test inventory row `PF-001` has a blank or placeholder `NO-TEST:` value; name the test, or state the reason and its evidence.",
    ],
  ],
  [
    "blank-value",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- R-005 | One | P1-T1 | TEST:\n",
    [
      "Line 3: requirement test inventory row `R-005` has a blank or placeholder `TEST:` value; name the test, or state the reason and its evidence.",
    ],
  ],
  [
    "whitespace-value",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- R-006 | One | P1-T1 | TEST:  \t \n",
    [
      "Line 3: requirement test inventory row `R-006` has a blank or placeholder `TEST:` value; name the test, or state the reason and its evidence.",
    ],
  ],
  [
    "case-variant-value",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- R-007 | One | P1-T1 | TEST: tbd\n",
    [
      "Line 3: requirement test inventory row `R-007` has a blank or placeholder `TEST:` value; name the test, or state the reason and its evidence.",
    ],
  ],
  [
    "non-ascii-id",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- R-١ | One | P1-T1 | TEST: test_a\n",
    [
      "Line 3: requirement test inventory bullet is not a well-formed row; write `- R-001 | <requirement> | P1-T1 | TEST: <named test>`, or end the row with `NO-TEST: <reason and evidence>`.",
    ],
  ],
  [
    "unknown-task",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- R-003 | One | P1-T1, P2-T4 | TEST: test_a\n",
    [
      "Line 3: requirement test inventory row `R-003` names task `P2-T4`, which is not a task line of this plan; name an existing task.",
    ],
  ],
  [
    "apostrophe",
    "## Requirement Test Inventory\n- R-004 | The plan's rule isn't lost | P3-T1 | TEST: test_it's\n",
    [
      "Line 2: requirement test inventory row `R-004` names task `P3-T1`, which is not a task line of this plan; name an existing task.",
    ],
  ],
  [
    "finding-order",
    "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n- R-001 | One | P1-T1 | TEST: test_a\n- R-001 | Two | P9-T2, P9-T1 | NO-TEST: none\n- broken\n## Requirement Test Inventory\n",
    [
      "Line 4: requirement test inventory ID `R-001` is already used by an earlier row; give each row a unique ID.",
      "Line 4: requirement test inventory row `R-001` names task `P9-T2`, which is not a task line of this plan; name an existing task.",
      "Line 4: requirement test inventory row `R-001` names task `P9-T1`, which is not a task line of this plan; name an existing task.",
      "Line 4: requirement test inventory row `R-001` has a blank or placeholder `NO-TEST:` value; name the test, or state the reason and its evidence.",
      "Line 5: requirement test inventory bullet is not a well-formed row; write `- R-001 | <requirement> | P1-T1 | TEST: <named test>`, or end the row with `NO-TEST: <reason and evidence>`.",
      "Line 6: section `## Requirement Test Inventory` carries no row; add one row per testable requirement of the spec.",
    ],
  ],
];

describe("plan-gate-inventory parity", () => {
  it.each(ROWS)(
    "row %s matches the expected findings",
    (_name, text, expected) => {
      // Arrange
      const report = emptyPlanGateReport();

      // Act
      evaluateInventoryGates(report, text);

      // Assert
      expect(report.blocking).toEqual(expected);
    },
  );

  it("declares G14 on the Blocking channel", () => {
    // Arrange / Act / Assert
    expect(G14_SEVERITY).toBe("blocking");
  });
});
