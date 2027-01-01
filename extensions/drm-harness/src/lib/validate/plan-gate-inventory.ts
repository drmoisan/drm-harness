import { normalizePlanWhitespace } from "./plan-gate-commands";
import { G13_TASK_PATTERN, unfencedLines } from "./plan-gate-document";
import { BLOCKING_CHANNEL, type PlanGateReport } from "./plan-gate-rules";

/**
 * Evaluate the document-level plan-gate rule G14.
 *
 * Purpose:
 *     Port `scripts/dev_tools/plan_gate_inventory.py`. G14 checks the rows of a
 *     plan's `## Requirement Test Inventory` section (issue #1332): it reports a
 *     section with no row, a bullet that is not a well-formed row, a repeated
 *     row ID, a task ID that is not a task line of the plan, and a blank or
 *     placeholder test or reason. A plan without the section gives no finding.
 *
 * Invariants / Constraints:
 *     - Every finding string is byte-identical to the Python rule's message.
 *     - Values are rendered verbatim between backticks.
 *     - No pattern uses lookbehind, so both regular-expression dialects agree.
 *
 * Side Effects:
 *     None. The module reads no file, clock, environment variable, or git state.
 */

/** G14's severity channel, mirroring the Python constant exactly. */
export const G14_SEVERITY: string = "blocking";

const ROW_PREFIX = "- ";
const FIELD_SEPARATOR = " | ";
const FIELD_COUNT = 4;
const COVERAGE_PREFIXES = ["TEST:", "NO-TEST:"] as const;

const SECTION_RE = /^##[ \t]+Requirement Test Inventory[ \t]*$/;
const SECTION_END_RE = /^#{1,2}(?:[ \t]|$)/;
const BULLET_RE = /^[ \t]*[-*+](?:[ \t]|$)/;
const ID_RE = /^(?:R|PF)-[0-9]+$/;
const TASKS_RE = /^P[0-9]+-T[0-9]+(?:, ?P[0-9]+-T[0-9]+)*$/;
const TASK_ID_RE = /P[0-9]+-T[0-9]+/g;
const TASK_LINE_RE = new RegExp(G13_TASK_PATTERN);
/** A blank value, a placeholder word, or one angle-bracket token. */
export const PLACEHOLDER_RE = /^(?:|TBD|TODO|N\/A|none|-|<[^<>]*>)$/i;

/** The checked fields of one well-formed inventory row. */
interface InventoryRow {
  readonly rowId: string;
  readonly taskIds: readonly string[];
  readonly prefix: string;
  readonly value: string;
}

/**
 * Return the ID of every canonical task line among the unfenced lines.
 *
 * @param lines Unfenced lines with their numbers.
 * @returns The set of known task IDs.
 */
function knownTaskIds(lines: ReadonlyArray<[number, string]>): Set<string> {
  const known = new Set<string>();
  for (const [, line] of lines) {
    const taskLine = TASK_LINE_RE.exec(line)?.[0] ?? "";
    for (const match of taskLine.matchAll(TASK_ID_RE)) {
      known.add(match[0]);
    }
  }
  return known;
}

/**
 * Return the fields of a well-formed row, or null for any other bullet.
 *
 * Normalization collapses adjacent separators, so a row with exactly four
 * intended fields, one of them empty, does not split into four fields and is
 * malformed. A row with an additional separator can still split into four
 * fields; the field checks below then judge it.
 *
 * @param line Bullet line of an inventory section.
 * @returns The parsed row, or null when the bullet is malformed.
 */
function parseRow(line: string): InventoryRow | null {
  if (!line.startsWith(ROW_PREFIX)) {
    return null;
  }
  const fields = normalizePlanWhitespace(line.slice(ROW_PREFIX.length)).split(
    FIELD_SEPARATOR,
  );
  if (fields.length !== FIELD_COUNT) {
    return null;
  }
  const [rowId, , tasks, coverage] = fields as [string, string, string, string];
  if (!ID_RE.test(rowId) || !TASKS_RE.test(tasks)) {
    return null;
  }
  const prefix = COVERAGE_PREFIXES.find((item) => coverage.startsWith(item));
  if (prefix === undefined) {
    return null;
  }
  return {
    rowId,
    taskIds: [...tasks.matchAll(TASK_ID_RE)].map((match) => match[0]),
    prefix,
    value: normalizePlanWhitespace(coverage.slice(prefix.length)),
  };
}

/**
 * Return the finding for a section that holds no bullet.
 *
 * @param lineNumber Line number of the section heading.
 * @returns The finding string.
 */
function noRowMessage(lineNumber: number): string {
  return (
    `Line ${String(lineNumber)}: section \`## Requirement Test Inventory\` ` +
    "carries no row; add one row per testable requirement of the spec."
  );
}

/**
 * Return the finding for a bullet that is not a well-formed row.
 *
 * @param lineNumber Line number of the bullet.
 * @returns The finding string.
 */
function malformedRowMessage(lineNumber: number): string {
  return (
    `Line ${String(lineNumber)}: requirement test inventory bullet is not a ` +
    "well-formed row; write `- R-001 | <requirement> | P1-T1 | TEST: <named " +
    "test>`, or end the row with `NO-TEST: <reason and evidence>`."
  );
}

/**
 * Return the findings of one well-formed row, in reporting order.
 *
 * @param lineNumber Line number of the row.
 * @param row Parsed fields of the row.
 * @param usedIds IDs of the earlier well-formed rows.
 * @param knownTasks IDs of the plan's canonical task lines.
 * @returns Duplicate ID, then unknown tasks, then placeholder value.
 */
function rowMessages(
  lineNumber: number,
  row: InventoryRow,
  usedIds: ReadonlySet<string>,
  knownTasks: ReadonlySet<string>,
): string[] {
  const start = `Line ${String(lineNumber)}: requirement test inventory`;
  const messages: string[] = [];
  if (usedIds.has(row.rowId)) {
    messages.push(
      `${start} ID \`${row.rowId}\` is already used by an earlier row; give ` +
        "each row a unique ID.",
    );
  }
  // A set keeps field order while dropping repeated task IDs.
  for (const taskId of new Set(row.taskIds)) {
    if (!knownTasks.has(taskId)) {
      messages.push(
        `${start} row \`${row.rowId}\` names task \`${taskId}\`, which is not ` +
          "a task line of this plan; name an existing task.",
      );
    }
  }
  if (PLACEHOLDER_RE.test(row.value)) {
    messages.push(
      `${start} row \`${row.rowId}\` has a blank or placeholder ` +
        `\`${row.prefix}\` value; name the test, or state the reason and its ` +
        "evidence.",
    );
  }
  return messages;
}

/**
 * Append every G14 finding for the plan text to the report.
 *
 * @param report Accumulating report; findings go to the channel of
 *     `G14_SEVERITY` in line order.
 * @param text Full plan document text.
 * @returns Nothing. Mutates the supplied report.
 */
export function evaluateInventoryGates(
  report: PlanGateReport,
  text: string,
): void {
  const channel =
    G14_SEVERITY === BLOCKING_CHANNEL ? report.blocking : report.warnings;
  const lines = unfencedLines(text);
  const knownTasks = knownTaskIds(lines);
  const usedIds = new Set<string>();
  let inSection = false;
  // Heading line of the open section while that section holds no bullet.
  let emptyHeading: number | null = null;

  for (const [lineNumber, line] of lines) {
    // A heading of level one or two closes the open section, and an inventory
    // heading opens the next one.
    if (SECTION_END_RE.test(line)) {
      if (emptyHeading !== null) {
        channel.push(noRowMessage(emptyHeading));
      }
      inSection = SECTION_RE.test(line);
      emptyHeading = inSection ? lineNumber : null;
      continue;
    }
    if (!inSection || !BULLET_RE.test(line)) {
      continue;
    }
    emptyHeading = null;
    const row = parseRow(line);
    if (row === null) {
      channel.push(malformedRowMessage(lineNumber));
      continue;
    }
    channel.push(...rowMessages(lineNumber, row, usedIds, knownTasks));
    usedIds.add(row.rowId);
  }

  if (emptyHeading !== null) {
    channel.push(noRowMessage(emptyHeading));
  }
}
