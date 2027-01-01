import { readFileSync } from "node:fs";
import * as path from "node:path";
import { describe, expect, it } from "@jest/globals";

import type { FileSystem } from "../../../src/lib/file-system";
import { validateArtifact } from "../../../src/lib/validate/orchestration-artifacts";
import { evaluatePlanGates } from "../../../src/lib/validate/plan-gate-discrimination";
import { evaluateInventoryGates } from "../../../src/lib/validate/plan-gate-inventory";
import {
  emptyPlanGateReport,
  type PlanGateContext,
} from "../../../src/lib/validate/plan-gate-rules";

/**
 * Unit tests for the G14 requirement-test-inventory rule (issue #1332).
 *
 * Every case builds its plan text in memory and compares whole finding strings.
 * The Python twin `tests/scripts/dev_tools/test_plan_gate_inventory.py` holds
 * the same case names and input texts.
 */

const HEADING = "## Requirement Test Inventory";
// The heading is line 6 of a built plan, and P1-T1 and P1-T2 are known.
const PREFIX =
  "### Phase 1 — Work\n\n- [ ] [P1-T1] Do the work.\n" +
  "- [ ] [P1-T2] Do more work.\n\n";
const VALID_ROW = "- R-001 | Rule one | P1-T1 | TEST: test_a.py test_one";
const BAD_ROW = "- not a row";

/** Return a plan whose inventory holds `lines`, the first one on line 8. */
function plan(...lines: readonly string[]): string {
  return `${PREFIX}${HEADING}\n\n${lines.join("\n")}\n`;
}

/** Return the expected finding for a section with no row. */
function noRow(line: number): string {
  return (
    `Line ${String(line)}: section \`## Requirement Test Inventory\` carries ` +
    "no row; add one row per testable requirement of the spec."
  );
}

/** Return an expected row finding for a physical line. */
function at(line: number, detail: string): string {
  return `Line ${String(line)}: requirement test inventory ${detail}`;
}

/** Return the expected finding for a malformed row. */
function malformed(line: number): string {
  return at(
    line,
    "bullet is not a well-formed row; write `- R-001 | <requirement> | P1-T1 " +
      "| TEST: <named test>`, or end the row with `NO-TEST: <reason and " +
      "evidence>`.",
  );
}

/** Return the expected finding for a repeated `R-001`. */
function duplicate(line: number): string {
  const detail =
    "is already used by an earlier row; give each row a unique ID.";
  return at(line, `ID \`R-001\` ${detail}`);
}

/** Return the expected finding for a blank or placeholder `R-001` value. */
function placeholder(line: number, prefix: string): string {
  const detail = "name the test, or state the reason and its evidence.";
  return at(
    line,
    `row \`R-001\` has a blank or placeholder \`${prefix}\` value; ${detail}`,
  );
}

/** Return the expected finding for an undefined task ID of `R-001`. */
function unknown(line: number, taskId: string): string {
  const detail =
    "which is not a task line of this plan; name an existing task.";
  return at(line, `row \`R-001\` names task \`${taskId}\`, ${detail}`);
}

/** Return the Blocking findings G14 reports for `text`. */
function findings(text: string): readonly string[] {
  const report = emptyPlanGateReport();
  evaluateInventoryGates(report, text);
  return report.blocking;
}

describe("plan-gate-inventory lines and sections", () => {
  it("test_g14_ignores_fenced_heading", () => {
    const text = `${PREFIX}\`\`\`text\n${HEADING}\n${BAD_ROW}\n\`\`\`\n${BAD_ROW}\n`;

    expect(findings(text)).toEqual([]);
  });

  it("test_g14_ignores_fenced_row", () => {
    const text = plan("```text", BAD_ROW, VALID_ROW, "```");

    expect(findings(text)).toEqual([noRow(6)]);
  });

  it("test_g14_fenced_task_line_is_unknown", () => {
    const text =
      "```text\n- [ ] [P1-T9] Fenced.\n```\n\n" +
      plan("- R-001 | Rule | P1-T9 | TEST: test_a");

    expect(findings(text)).toEqual([unknown(12, "P1-T9")]);
  });

  it.each([
    ["crlf", "\r\n"],
    ["lf", "\n"],
    ["cr", "\r"],
  ])("test_g14_line_endings_give_same_findings[%s]", (_name, ending) => {
    const text = plan(VALID_ROW, BAD_ROW, "", HEADING, "")
      .split("\n")
      .join(ending);

    expect(findings(text)).toEqual([malformed(9), noRow(11)]);
  });

  it.each([
    ["plain", "## Requirement Test Inventory"],
    ["extra-space", "##   Requirement Test Inventory"],
    ["tab", "##\tRequirement Test Inventory"],
    ["trailing-space", "## Requirement Test Inventory  "],
    ["trailing-tab", "## Requirement Test Inventory\t"],
  ])("test_g14_heading_opens_section[%s]", (_name, heading) => {
    expect(findings(`${heading}\n`)).toEqual([noRow(1)]);
  });

  it.each([
    ["lower-case", "## requirement test inventory"],
    ["level-one", "# Requirement Test Inventory"],
    ["level-three", "### Requirement Test Inventory"],
    ["no-space", "##Requirement Test Inventory"],
    ["indented", " ## Requirement Test Inventory"],
    ["trailing-text", "## Requirement Test Inventory (draft)"],
  ])("test_g14_other_heading_opens_no_section[%s]", (_name, heading) => {
    expect(findings(`${heading}\n\n${BAD_ROW}\n`)).toEqual([]);
  });

  it.each<[string, string, readonly string[]]>([
    ["level-one", `# Next\n${BAD_ROW}\n`, []],
    ["level-two", `## Next\n${BAD_ROW}\n`, []],
    ["bare-one", `#\n${BAD_ROW}\n`, []],
    ["bare-two", `##\n${BAD_ROW}\n`, []],
    ["tab-after-hash", `##\tNext\n${BAD_ROW}\n`, []],
    ["end-of-document", BAD_ROW, [malformed(9)]],
  ])("test_g14_section_end[%s]", (_name, tail, expected) => {
    expect(findings(plan(VALID_ROW) + tail)).toEqual(expected);
  });

  it.each<[string, readonly string[], number]>([
    ["level-three", ["### Group"], 9],
    ["level-six", ["###### Group"], 9],
    ["joined-text", ["##Group"], 9],
    ["fenced-level-one", ["```text", "# Fenced", "```"], 11],
    ["fenced-level-two", ["```text", "## Fenced", "```"], 11],
  ])("test_g14_section_continues[%s]", (_name, lines, badLine) => {
    expect(findings(plan(...lines, BAD_ROW))).toEqual([malformed(badLine)]);
  });

  it("test_g14_repeated_heading_opens_another_section", () => {
    const text = plan(VALID_ROW, "", HEADING, BAD_ROW);

    expect(findings(text)).toEqual([malformed(11)]);
  });

  it("test_g14_no_section_gives_no_finding", () => {
    expect(findings(`${PREFIX}## Notes\n\n${BAD_ROW}\n`)).toEqual([]);
  });
});

describe("plan-gate-inventory bullets", () => {
  it.each([
    ["dash", "- x"],
    ["asterisk", "* x"],
    ["plus", "+ x"],
    ["space-indented", "  - x"],
    ["tab-indented", "\t- x"],
    ["tab-after-marker", "-\tx"],
    ["bare-marker", "-"],
  ])("test_g14_bullet_markers[%s]", (_name, bullet) => {
    expect(findings(plan(VALID_ROW, bullet))).toEqual([malformed(9)]);
  });

  it.each([
    ["joined-marker", "-x | y"],
    ["prose", "Prose about - rows."],
    ["blank", ""],
    ["deeper-heading", "### Group"],
    ["html-comment", "<!-- - x -->"],
  ])("test_g14_ignores_non_bullet_lines[%s]", (_name, line) => {
    expect(findings(plan(VALID_ROW, line))).toEqual([]);
  });

  it("test_g14_evaluates_bullet_in_multiline_comment", () => {
    const text = plan(VALID_ROW, "<!--", BAD_ROW, "-->");

    expect(findings(text)).toEqual([malformed(10)]);
  });

  it.each([
    ["before", `${BAD_ROW}\n\n${plan(VALID_ROW)}`],
    ["after", `${plan(VALID_ROW)}\n## Notes\n\n${BAD_ROW}\n`],
  ])("test_g14_ignores_bullet_outside_section[%s]", (_name, text) => {
    expect(findings(text)).toEqual([]);
  });
});

describe("plan-gate-inventory rows", () => {
  it.each([
    ["test", "- R-001 | Rule | P1-T1 | TEST: test_a.py test_one"],
    ["no-test", "- R-001 | Rule | P1-T1 | NO-TEST: model behavior; see replay"],
    ["preflight-row", "- PF-001 | Rule | P1-T1 | TEST: test_a.py test_one"],
    [
      "extra-whitespace",
      "-  R-001  |\tRule   one |  P1-T1 |  TEST:   test_a  ",
    ],
    ["pipe-no-space", "- R-001 | a|b | P1-T1 | TEST: test_a"],
    ["pipe-left-space", "- R-001 | a |b | P1-T1 | TEST: test_a"],
    ["pipe-right-space", "- R-001 | a| b | P1-T1 | TEST: test_a"],
    ["tasks-comma", "- R-001 | Rule | P1-T1,P1-T2 | TEST: test_a"],
    ["tasks-comma-space", "- R-001 | Rule | P1-T1, P1-T2 | TEST: test_a"],
    ["value-without-space", "- R-001 | Rule | P1-T1 | TEST:test_a"],
  ])("test_g14_accepts_valid_rows[%s]", (_name, row) => {
    expect(findings(plan(row))).toEqual([]);
  });

  it.each([
    ["indented", " - R-001 | Rule | P1-T1 | TEST: test_a"],
    ["asterisk", "* R-001 | Rule | P1-T1 | TEST: test_a"],
    ["plus", "+ R-001 | Rule | P1-T1 | TEST: test_a"],
    ["dash-tab", "-\tR-001 | Rule | P1-T1 | TEST: test_a"],
    ["three-fields", "- R-001 | Rule | P1-T1"],
    ["five-fields", "- R-001 | Rule | P1-T1 | TEST: test_a | more"],
    ["no-separator", "- R-001 Rule P1-T1 TEST: test_a"],
    ["empty-id", "-  | Rule | P1-T1 | TEST: test_a"],
    ["empty-requirement", "- R-001 |  | P1-T1 | TEST: test_a"],
    ["empty-tasks", "- R-001 | Rule |  | TEST: test_a"],
    ["empty-coverage", "- R-001 | Rule | P1-T1 | "],
    ["id-lower-case", "- r-001 | Rule | P1-T1 | TEST: test_a"],
    ["id-other-prefix", "- X-001 | Rule | P1-T1 | TEST: test_a"],
    ["id-no-digits", "- R- | Rule | P1-T1 | TEST: test_a"],
    ["id-suffix", "- R-001a | Rule | P1-T1 | TEST: test_a"],
    ["id-non-ascii-digit", "- R-\u0661 | Rule | P1-T1 | TEST: test_a"],
    ["task-lower-case", "- R-001 | Rule | p1-t1 | TEST: test_a"],
    ["task-text", "- R-001 | Rule | P1-T1 and P1-T2 | TEST: test_a"],
    ["task-trailing-comma", "- R-001 | Rule | P1-T1, | TEST: test_a"],
    [
      "task-space-before-comma",
      "- R-001 | Rule | P1-T1 , P1-T2 | TEST: test_a",
    ],
    ["task-non-ascii-digit", "- R-001 | Rule | P1-T\u0661 | TEST: test_a"],
    ["coverage-lower-case", "- R-001 | Rule | P1-T1 | test: test_a"],
    ["coverage-no-colon", "- R-001 | Rule | P1-T1 | TEST test_a"],
    ["coverage-other", "- R-001 | Rule | P1-T1 | see TEST: test_a"],
    ["wrapped-row", "- R-001 | Rule | P1-T1 |\n  TEST: test_a"],
  ])("test_g14_reports_malformed_row[%s]", (_name, row) => {
    expect(findings(plan(row))).toEqual([malformed(8)]);
  });
});

describe("plan-gate-inventory findings", () => {
  it.each<[string, readonly string[]]>([
    ["empty", []],
    ["prose-only", ["Prose only."]],
  ])("test_g14_reports_section_without_row[%s]", (_name, lines) => {
    expect(findings(plan(...lines))).toEqual([noRow(6)]);
  });

  it("test_g14_reports_each_empty_section", () => {
    const text = `${HEADING}\n\n${HEADING}\n## Notes\n`;

    expect(findings(text)).toEqual([noRow(1), noRow(3)]);
  });

  it("test_g14_malformed_bullet_is_not_an_empty_section", () => {
    expect(findings(plan(BAD_ROW))).toEqual([malformed(8)]);
  });

  it("test_g14_malformed_row_is_reported_once", () => {
    const text = plan(VALID_ROW, "- R-001 | Rule | P9-T9 | TEST: TBD | more");

    expect(findings(text)).toEqual([malformed(9)]);
  });

  it.each<[string, readonly string[], readonly string[]]>([
    ["same-section", [VALID_ROW, VALID_ROW], [duplicate(9)]],
    ["other-section", [VALID_ROW, HEADING, VALID_ROW], [duplicate(10)]],
    [
      "three-rows",
      [VALID_ROW, VALID_ROW, VALID_ROW],
      [duplicate(9), duplicate(10)],
    ],
  ])("test_g14_reports_duplicate_id[%s]", (_name, lines, expected) => {
    expect(findings(plan(...lines))).toEqual(expected);
  });

  it.each<[string, string, readonly string[]]>([
    ["malformed-first", "- R-001 | Rule | P1-T1", [malformed(8)]],
    ["leading-zeros", "- R-1 | Rule | P1-T1 | TEST: test_a", []],
    ["other-prefix", "- PF-001 | Rule | P1-T1 | TEST: test_a", []],
  ])(
    "test_g14_distinct_ids_give_no_duplicate[%s]",
    (_name, first, expected) => {
      expect(findings(plan(first, VALID_ROW))).toEqual(expected);
    },
  );

  it.each([
    ["blank-test", "TEST:", "TEST:"],
    ["blank-no-test", "NO-TEST: ", "NO-TEST:"],
    ["tbd", "TEST: TBD", "TEST:"],
    ["todo", "TEST: TODO", "TEST:"],
    ["not-applicable", "NO-TEST: N/A", "NO-TEST:"],
    ["none", "NO-TEST: none", "NO-TEST:"],
    ["dash", "TEST: -", "TEST:"],
    ["tbd-lower", "TEST: tbd", "TEST:"],
    ["todo-mixed", "TEST: ToDo", "TEST:"],
    ["not-applicable-lower", "NO-TEST: n/a", "NO-TEST:"],
    ["none-upper", "NO-TEST: NONE", "NO-TEST:"],
    ["angle-token", "TEST: <named test>", "TEST:"],
    ["angle-empty", "TEST: <>", "TEST:"],
  ])("test_g14_reports_placeholder_value[%s]", (_name, coverage, prefix) => {
    const text = plan(`- R-001 | Rule | P1-T1 | ${coverage}`);

    expect(findings(text)).toEqual([placeholder(8, prefix)]);
  });

  it.each([
    ["word-with-text", "none of the unit tests can observe it"],
    ["angle-with-text", "test_a <case>"],
    ["two-angle-tokens", "<a> <b>"],
  ])("test_g14_accepts_longer_value[%s]", (_name, value) => {
    const text = plan(`- R-001 | Rule | P1-T1 | NO-TEST: ${value}`);

    expect(findings(text)).toEqual([]);
  });

  it.each<[string, string, string, readonly string[]]>([
    ["one", "", "P9-T1", [unknown(9, "P9-T1")]],
    ["repeated", "", "P9-T1, P9-T1", [unknown(9, "P9-T1")]],
    [
      "mixed-order",
      "",
      "P9-T2, P1-T1, P9-T1",
      [unknown(9, "P9-T2"), unknown(9, "P9-T1")],
    ],
    [
      "indented-task-line",
      "  - [ ] [P9-T1] Indented.",
      "P9-T1",
      [unknown(9, "P9-T1")],
    ],
    ["prose-mention", "See [P9-T1] for more.", "P9-T1", [unknown(9, "P9-T1")]],
  ])("test_g14_reports_unknown_task[%s]", (_name, lead, tasks, expected) => {
    const text = `${lead}\n${plan(`- R-001 | Rule | ${tasks} | TEST: test_a`)}`;

    expect(findings(text)).toEqual(expected);
  });

  it.each([
    ["before-section", "- [ ] [P9-T1] Task.\n", ""],
    ["after-section", "", "## Notes\n- [ ] [P9-T1] Task.\n"],
    ["checked-lower", "- [x] [P9-T1] Task.\n", ""],
    ["checked-upper", "- [X] [P9-T1] Task.\n", ""],
  ])("test_g14_known_task_lines[%s]", (_name, before, after) => {
    const row = "- R-001 | Rule | P9-T1 | TEST: test_a";

    expect(findings(before + plan(row) + after)).toEqual([]);
  });

  it("test_g14_uses_physical_line_numbers", () => {
    const text = plan(VALID_ROW, "", "```text", "fenced", "```", "", BAD_ROW);

    expect(findings(text)).toEqual([malformed(14)]);
  });

  it("test_g14_findings_follow_line_order", () => {
    const text = plan(
      "- R-001 | Rule | P9-T1 | TEST: test_a",
      BAD_ROW,
      "- R-001 | Rule | P1-T1 | TEST: test_a",
      HEADING,
      HEADING,
      "- R-001 | Rule | P1-T1 | TEST: TBD",
    );

    expect(findings(text)).toEqual([
      unknown(8, "P9-T1"),
      malformed(9),
      duplicate(10),
      noRow(11),
      duplicate(13),
      placeholder(13, "TEST:"),
    ]);
  });

  it("test_g14_findings_order_within_row", () => {
    const text = plan(VALID_ROW, "- R-001 | Rule | P9-T1 | NO-TEST: TBD");

    expect(findings(text)).toEqual([
      duplicate(9),
      unknown(9, "P9-T1"),
      placeholder(9, "NO-TEST:"),
    ]);
  });

  it("test_g14_adds_no_warning", () => {
    const report = emptyPlanGateReport();

    evaluateInventoryGates(report, plan(BAD_ROW, VALID_ROW, VALID_ROW));

    expect(report.blocking).toEqual([malformed(8), duplicate(10)]);
    expect(report.warnings).toEqual([]);
  });
});

describe("plan-gate-inventory wiring", () => {
  // Every repository query answers negatively, and no file is read.
  const context: PlanGateContext = {
    workspaceRoot: "/workspace",
    fileSystem: {} as FileSystem,
    git: {
      filesContaining: () => [],
      isTrackedFile: () => false,
      isTrackedDirectory: () => false,
      readTrackedText: () => "",
    },
  };

  it.each<[string, PlanGateContext | undefined]>([
    ["without", undefined],
    ["with", context],
  ])(
    "test_evaluate_plan_gates_reports_g14_%s_context",
    (_name, planContext) => {
      const report = evaluatePlanGates(plan(BAD_ROW), planContext);

      expect(report.blocking).toEqual([malformed(8)]);
    },
  );

  it("test_g14_findings_follow_document_gates", () => {
    const filler = "\n".repeat(250);
    const text = `${plan(BAD_ROW)}## Notes\nSee line 26 and a1b2c3d4.\n${filler}`;

    const { blocking } = evaluatePlanGates(text);

    expect(blocking.slice(0, 3).map((item) => item.split("`")[0])).toEqual([
      "Line 10: line-number citation ",
      "Line 10: commit-SHA citation ",
      "Line 1: plan size ",
    ]);
    expect(blocking.slice(3)).toEqual([malformed(8)]);
  });

  it("test_validate_artifact_rejects_plan_with_g14_finding", () => {
    const errors = validateArtifact({
      artifactType: "plan",
      text: plan(BAD_ROW),
    });

    expect(errors).toEqual([malformed(8)]);
  });

  it("test_validate_artifact_accepts_plan_without_inventory", () => {
    expect(validateArtifact({ artifactType: "plan", text: PREFIX })).toEqual(
      [],
    );
  });

  it("declares the jest coverage threshold for plan-gate-inventory.ts", () => {
    const config = path.resolve(__dirname, "../../../jest.config.cjs");

    expect(readFileSync(config, "utf8")).toMatch(
      /"\.\/src\/lib\/validate\/plan-gate-inventory\.ts":\s*\{\s*lines:\s*85,\s*branches:\s*75,?\s*\}/,
    );
  });
});
