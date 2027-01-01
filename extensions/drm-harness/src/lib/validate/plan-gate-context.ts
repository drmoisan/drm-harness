import {
  normalizePlanWhitespace,
  PLAN_WHITESPACE_CLASS,
} from "./plan-gate-commands";
import {
  G13_TASK_PATTERN,
  INLINE_CODE_PATTERN,
  planFileStamp,
  unfencedLines,
} from "./plan-gate-document";
import { PLACEHOLDER_RE } from "./plan-gate-inventory";
import { BLOCKING_CHANNEL, type PlanGateReport } from "./plan-gate-rules";

/**
 * Evaluate the document-level plan-gate rule G15.
 *
 * Purpose:
 *     Port `scripts/dev_tools/plan_gate_context.py`. G15 checks that each code
 *     task of a new plan carries a `Context:` block (issue #1336): it reports a
 *     missing block, a block above the row limit, a block without a well-formed
 *     `Edit` row, a malformed row, and a repeated block. It applies only to a
 *     plan whose file stamp is at or after `PLAN_CONTEXT_CUTOFF`.
 *
 * Invariants / Constraints:
 *     - Every finding string is byte-identical to the Python rule's message.
 *     - No pattern uses lookbehind, so both regular-expression dialects agree.
 *
 * Side Effects:
 *     None. The module reads no file, clock, environment variable, or git state.
 */

/** G15's severity channel, mirroring the Python constant exactly. */
export const G15_SEVERITY: string = "blocking";

/** Highest number of block lines a `Context:` block may hold. */
export const CONTEXT_ROW_LIMIT = 6;

/**
 * One fixed instant, written once per stamp zone. It lies after the commit, so
 * a plan that a parallel item writes before this rule merges stays valid.
 */
export const PLAN_CONTEXT_CUTOFF: Readonly<Record<string, string>> =
  Object.freeze({
    "America/New_York": "2027-01-02T00-00",
    UTC: "2027-01-02T05-00",
  });

const EDIT_KIND = "Edit";
const PHASE_GATE_TAG = "[phase-gate]";
const EXEMPT_VERBS: ReadonlySet<string> = new Set([
  "Read",
  "Verify",
  "Confirm",
  "Inspect",
  "Review",
  "Baseline",
  "Run",
  "Execute",
]);

const TASK_RE = new RegExp(G13_TASK_PATTERN);
const TASK_ID_RE = /P([0-9]+)-T[0-9]+/;
const TAG_RE = /^[ \t]*(\[[^[\]]*\])/;
const LETTERS_RE = /[A-Za-z]+/;
const HEADING_RE = /^#{1,6}(?:[ \t]|$)/;
const HEADER_RE = /^ {2}- Context:[ \t]*$/;
const ROW_RE = /^ {4}- (Edit|Match|Test): `([^`]+)` \| `([^`]+)`[ \t]*$/;
const WHITESPACE_RE = new RegExp(PLAN_WHITESPACE_CLASS);
const CODE_SUFFIX_RE = /\.(?:py|ps1|psm1|psd1|ts|tsx|js|cjs|mjs|cs|sh)$/i;

/** One canonical task line with the unfenced lines of its window. */
interface ContextTask {
  readonly lineNumber: number;
  readonly taskId: string;
  readonly phase: number;
  readonly rest: string;
  readonly window: Array<[number, string]>;
}

/**
 * Return every unfenced task line with its window, in source order.
 *
 * @param text Full plan document text.
 * @returns The tasks. A window ends at the next task line or unfenced heading.
 */
function contextTasks(text: string): ContextTask[] {
  const tasks: ContextTask[] = [];
  let window: Array<[number, string]> | null = null;
  for (const [lineNumber, line] of unfencedLines(text)) {
    const taskLine = TASK_RE.exec(line)?.[0];
    const taskId = taskLine === undefined ? null : TASK_ID_RE.exec(taskLine);
    if (taskLine !== undefined && taskId !== null) {
      window = [];
      tasks.push({
        lineNumber,
        taskId: taskId[0],
        phase: Number(taskId[1]),
        rest: line.slice(taskLine.length),
        window,
      });
    } else if (HEADING_RE.test(line)) {
      window = null;
    } else {
      window?.push([lineNumber, line]);
    }
  }
  return tasks;
}

/**
 * Return whether the task must carry a `Context:` block.
 *
 * @param task Task under judgement.
 * @param highestPhase Highest phase number of the plan's task lines.
 * @returns False for phase 0, for the final phase of a plan with a phase 2 or
 *     higher, for a phase gate, for a task that starts with an exempt verb, and
 *     for a task line without a code-path span.
 */
function isCodeTask(task: ContextTask, highestPhase: number): boolean {
  if (task.phase === 0 || (highestPhase >= 2 && task.phase === highestPhase)) {
    return false;
  }
  let action = task.rest;
  // Consume the bracketed tags that directly follow the task ID.
  for (let tag = TAG_RE.exec(action); tag !== null; tag = TAG_RE.exec(action)) {
    if (tag[1] === PHASE_GATE_TAG) {
      return false;
    }
    action = action.slice(tag[0].length);
  }
  if (EXEMPT_VERBS.has(LETTERS_RE.exec(action)?.[0] ?? "")) {
    return false;
  }
  return [...task.rest.matchAll(new RegExp(INLINE_CODE_PATTERN, "g"))]
    .map((match) => match[0].slice(1, -1))
    .some((span) => !WHITESPACE_RE.test(span) && CODE_SUFFIX_RE.test(span));
}

/**
 * Return the kind of a well-formed row, or null for any other line.
 *
 * @param line Block line.
 * @returns `Edit`, `Match`, `Test`, or null.
 */
function rowKind(line: string): string | null {
  const row = ROW_RE.exec(line);
  if (row === null) {
    return null;
  }
  const [, kind, path, symbol] = row as unknown as [
    string,
    string,
    string,
    string,
  ];
  // A blank value matches the placeholder pattern as well.
  const placeholder = [path, symbol].some((value) =>
    PLACEHOLDER_RE.test(normalizePlanWhitespace(value)),
  );
  return WHITESPACE_RE.test(path) || placeholder ? null : kind;
}

/**
 * Return the consecutive block lines after the header of a window.
 *
 * @param window Unfenced lines of the task window.
 * @param headerIndex Index of the header in the window.
 * @returns The block lines with their numbers.
 */
function blockLines(
  window: ReadonlyArray<[number, string]>,
  headerIndex: number,
): Array<[number, string]> {
  const block: Array<[number, string]> = [];
  let previous = window[headerIndex]?.[0] ?? 0;
  for (const [lineNumber, line] of window.slice(headerIndex + 1)) {
    // A gap in the numbers is a fenced line, which ends the block.
    if (
      lineNumber !== previous + 1 ||
      !line.startsWith("    ") ||
      normalizePlanWhitespace(line) === ""
    ) {
      break;
    }
    block.push([lineNumber, line]);
    previous = lineNumber;
  }
  return block;
}

/**
 * Return the findings of one code task, in reporting order.
 *
 * @param task Code task.
 * @returns The finding strings.
 */
function taskMessages(task: ContextTask): string[] {
  const id = task.taskId;
  const headers = task.window.flatMap(([lineNumber, line], index) =>
    HEADER_RE.test(line) ? [{ lineNumber, index }] : [],
  );
  const [first, ...repeated] = headers;
  if (first === undefined) {
    return [
      `Line ${String(task.lineNumber)}: code task \`${id}\` carries no ` +
        "`Context:` block; add one with at least one `Edit` row under the " +
        "task line.",
    ];
  }

  const rows = blockLines(task.window, first.index).map(
    ([lineNumber, line]) => ({ lineNumber, kind: rowKind(line) }),
  );
  const start = `Line ${String(first.lineNumber)}: \`Context:\` block of task`;
  const messages: string[] = [];
  if (rows.length > CONTEXT_ROW_LIMIT) {
    messages.push(
      `${start} \`${id}\` has ${String(rows.length)} rows, above the limit of ` +
        `${String(CONTEXT_ROW_LIMIT)}; keep only the rows the task needs.`,
    );
  }
  if (rows.every((row) => row.kind !== EDIT_KIND)) {
    messages.push(
      `${start} \`${id}\` has no well-formed \`Edit\` row; name at least one ` +
        "symbol the task creates or changes.",
    );
  }
  for (const row of rows) {
    if (row.kind === null) {
      messages.push(
        `Line ${String(row.lineNumber)}: \`Context:\` row of task \`${id}\` is ` +
          "not well formed; write `- Edit:`, `- Match:`, or `- Test:` indented " +
          "four spaces, then a backticked path, a vertical bar, and a " +
          "backticked symbol.",
      );
    }
  }
  for (const header of repeated) {
    messages.push(
      `Line ${String(header.lineNumber)}: code task \`${id}\` repeats the ` +
        "`Context:` block; keep one block per task.",
    );
  }
  return messages;
}

/**
 * Append every G15 finding for the plan text to the report.
 *
 * @param report Accumulating report; findings go to the channel of
 *     `G15_SEVERITY` in source order.
 * @param text Full plan document text.
 * @param planPath Plan-file path, used only to read its stamp.
 * @param cutoff Cutoff stamp per zone. Tests inject a pair.
 * @returns Nothing. Mutates the supplied report. A plan that cannot be shown to
 *     be new gives no finding: no path, an unrecognized name, a zone without a
 *     cutoff entry, or an earlier stamp.
 */
export function evaluateContextGates(
  report: PlanGateReport,
  text: string,
  planPath?: string,
  cutoff: Readonly<Record<string, string>> = PLAN_CONTEXT_CUTOFF,
): void {
  const stamped = planFileStamp(planPath);
  if (stamped === undefined) {
    return;
  }
  const [stamp, zone] = stamped;
  const firstChecked = cutoff[zone];
  if (firstChecked === undefined || stamp < firstChecked) {
    return;
  }

  const channel =
    G15_SEVERITY === BLOCKING_CHANNEL ? report.blocking : report.warnings;
  const tasks = contextTasks(text);
  const highestPhase = Math.max(0, ...tasks.map((task) => task.phase));
  for (const task of tasks) {
    if (isCodeTask(task, highestPhase)) {
      channel.push(...taskMessages(task));
    }
  }
}
