/**
 * Validator of the gated UX workflow run-state artifact.
 *
 * Purpose:
 *     Port `scripts/dev_tools/validate_ux_state.py` and its helper
 *     `scripts/dev_tools/_ux_state_gates.py` (issue #1326, schema S1), which
 *     validate `artifacts/orchestration/ux-state.json`. Every error string is
 *     byte-identical to the Python string; both runtimes read the shared corpus
 *     `tests/fixtures/ux_state/`.
 *
 * Contract (required top-level keys):
 *     - `schema_version`: the number 1 (`1.0` is accepted, a boolean is not).
 *     - `artifact_type`: `"ux-state"`.
 *     - `workflow_slug`: kebab-case, lowercase letters and digits separated by
 *       single hyphens.
 *     - `repository` and `next_action`: non-empty strings.
 *     - `profile_id` and `blocker_detail`: null or a non-empty string.
 *     - `record_root`: `.dev/ux/<workflow_slug>/`.
 *     - `stage`: `audit_discovery`, `structure`, `visual`, `interaction`,
 *       `handoff`, or `complete`.
 *     - `gates`: exactly `G1` to `G4`. Each gate holds `status` (`not_started`,
 *       `in_review`, `approved`, `stale`, `reopened`), `approval_record_path`
 *       (null, or a path under `<record_root>approvals/`), `manifest_sha256`
 *       (null, or 64 lowercase hexadecimal characters), and `depends_on`
 *       (`gate:G1` to `gate:G4` or `input:<tag>` entries). An approved gate
 *       needs the path and the hash.
 *     - `pending_decision`: null or `{gate, question, options}`.
 *     - `blocked_reason`: a member of the shared vocabulary of
 *       `orchestrator-state-blocked-reason.ts`, which is imported, not copied.
 *     - `remaining_questions` and `target_refs`: lists of non-empty strings.
 *     - `blocking_findings`: `{id, gate, disposition}` entries with unique ids
 *       and disposition `open`, `resolved`, or `accepted`.
 *     - `last_updated`: ISO 8601 UTC date-time `YYYY-MM-DDThh:mm:ss[.f]Z`.
 *     The optional `fixture` is a boolean. Unknown top-level keys are tolerated.
 *
 * Invariants:
 *     - I1: a gate is approved only when every earlier gate is approved.
 *     - I2: `human_decision_required` needs a `pending_decision`.
 *     - I3: a mechanical `blocked_reason` needs a `blocker_detail`.
 *     - I4: `none` excludes a `pending_decision`.
 *     - I5: stage `complete` needs every gate approved.
 *     - I6: text that is not JSON, or a non-object root, gives one error.
 *
 * Side Effects:
 *     None. Every function is pure and no JSON Schema file is read.
 */

import {
  classifyBlockedReason,
  VALID_BLOCKED_REASONS,
} from "./orchestrator-state-blocked-reason";

type JsonObject = Record<string, unknown>;

const CONTEXT = "UX state";
const ARTIFACT_TYPE = "ux-state";

const REQUIRED_KEYS: readonly string[] = [
  "schema_version",
  "artifact_type",
  "workflow_slug",
  "repository",
  "profile_id",
  "record_root",
  "stage",
  "gates",
  "pending_decision",
  "blocked_reason",
  "blocker_detail",
  "remaining_questions",
  "target_refs",
  "blocking_findings",
  "next_action",
  "last_updated",
];
const VALID_STAGES: readonly unknown[] = [
  "audit_discovery",
  "structure",
  "visual",
  "interaction",
  "handoff",
  "complete",
];
const GATE_KEYS = ["G1", "G2", "G3", "G4"] as const;
const VALID_GATES: readonly unknown[] = GATE_KEYS;
const VALID_GATE_STATUSES: readonly unknown[] = [
  "not_started",
  "in_review",
  "approved",
  "stale",
  "reopened",
];
const VALID_DISPOSITIONS: readonly unknown[] = ["open", "resolved", "accepted"];
const GATE_VALUE_KEYS: readonly string[] = [
  "status",
  "approval_record_path",
  "manifest_sha256",
  "depends_on",
];

const SLUG_RE = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
const SHA256_RE = /^[0-9a-f]{64}$/;
const GATE_TAG_RE = /^gate:G[1-4]$/;
const INPUT_TAG_PREFIX = "input:";
// The whitespace set is named explicitly, because `trim` and the Python `strip`
// remove different characters.
const NON_EMPTY_RE = /[^ \t\n\r\v\f]/;
const LAST_UPDATED_RE =
  /^([0-9]{4})-([0-9]{2})-([0-9]{2})T([0-9]{2}):([0-9]{2}):([0-9]{2})(?:\.[0-9]+)?Z$/;

/** Return whether a parsed value is a JSON object. */
function isObject(value: unknown): value is JsonObject {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

/** Return whether an object holds a key of its own. */
function has(mapping: JsonObject, key: string): boolean {
  return Object.hasOwn(mapping, key);
}

/** Return whether a value is a string with a character outside the named whitespace set. */
function isNonEmptyString(value: unknown): value is string {
  return typeof value === "string" && NON_EMPTY_RE.test(value);
}

/**
 * Render a JSON value for an error message, identically in both runtimes: the
 * JSON form of a string or boolean, `null`, or the type name of anything else.
 */
function renderValue(value: unknown): string {
  if (
    value === null ||
    typeof value === "string" ||
    typeof value === "boolean"
  ) {
    return JSON.stringify(value);
  }
  if (Array.isArray(value)) {
    return "a list";
  }
  return typeof value === "object" ? "an object" : "a number";
}

/** Report every absent required key of an object, in the order of `keys`. */
function missingKeys(
  mapping: JsonObject,
  keys: readonly string[],
  where: string,
): string[] {
  return keys
    .filter((key) => !has(mapping, key))
    .map((key) => `${where} missing required key: ${key}.`);
}

/** Report a value that is not a member of an ordered enum. */
function enumErrors(
  value: unknown,
  members: readonly unknown[],
  where: string,
): string[] {
  return members.includes(value)
    ? []
    : [
        `${where} must be one of: ${members.join(", ")}; found: ${renderValue(value)}.`,
      ];
}

/** Check a list of non-empty strings; an empty list is valid. */
function stringListErrors(value: unknown, where: string): string[] {
  if (!Array.isArray(value)) {
    return [`${where} must be a list; found: ${renderValue(value)}.`];
  }
  return value.flatMap((entry: unknown, index) =>
    isNonEmptyString(entry)
      ? []
      : [
          `${where}[${index}] must be a non-empty string; found: ${renderValue(entry)}.`,
        ],
  );
}

/** Check one top-level text key; an absent key already has its own error. */
function textErrors(
  state: JsonObject,
  key: string,
  nullable: boolean,
): string[] {
  const value = state[key];
  if (!has(state, key) || isNonEmptyString(value)) {
    return [];
  }
  if (nullable && value === null) {
    return [];
  }
  const rule = nullable ? "null or a non-empty string" : "a non-empty string";
  return [`${CONTEXT} ${key} must be ${rule}; found: ${renderValue(value)}.`];
}

/**
 * Return whether a value is a real calendar UTC date-time ending in `Z`. The
 * arithmetic is explicit, so Python accepts exactly the same values.
 */
function isUtcDateTime(value: unknown): boolean {
  const match = typeof value === "string" ? LAST_UPDATED_RE.exec(value) : null;
  if (match === null) {
    return false;
  }
  const [year = 0, month = 0, day = 0, hour = 0, minute = 0, second = 0] = match
    .slice(1)
    .map(Number);
  const isLeap = year % 4 === 0 && (year % 100 !== 0 || year % 400 === 0);
  const february = isLeap ? 29 : 28;
  const monthDays = [31, february, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  // An out-of-range month has no length, so no day can match it.
  return (
    day >= 1 &&
    day <= (monthDays[month - 1] ?? 0) &&
    hour <= 23 &&
    minute <= 59 &&
    second <= 59
  );
}

/** Check the keys from `schema_version` to `stage` in table order. */
function validateIdentity(state: JsonObject): string[] {
  const errors: string[] = [];
  const version = state["schema_version"];
  if (has(state, "schema_version") && version !== 1) {
    errors.push(
      `${CONTEXT} schema_version must be 1; found: ${renderValue(version)}.`,
    );
  }
  const artifactType = state["artifact_type"];
  if (has(state, "artifact_type") && artifactType !== ARTIFACT_TYPE) {
    errors.push(
      `${CONTEXT} artifact_type must be "${ARTIFACT_TYPE}"; found: ${renderValue(artifactType)}.`,
    );
  }
  const slug = state["workflow_slug"];
  if (
    has(state, "workflow_slug") &&
    !(typeof slug === "string" && SLUG_RE.test(slug))
  ) {
    errors.push(
      `${CONTEXT} workflow_slug must be kebab-case (lowercase letters and digits separated by single hyphens); found: ${renderValue(slug)}.`,
    );
  }
  errors.push(...textErrors(state, "repository", false));
  errors.push(...textErrors(state, "profile_id", true));
  const root = state["record_root"];
  // The expected root is known only when the slug is a string; otherwise the
  // slug error stands alone and the root is checked for its type.
  if (has(state, "record_root") && typeof slug === "string") {
    const expected = `.dev/ux/${slug}/`;
    if (root !== expected) {
      errors.push(
        `${CONTEXT} record_root must be ${renderValue(expected)}; found: ${renderValue(root)}.`,
      );
    }
  } else if (has(state, "record_root") && typeof root !== "string") {
    errors.push(
      `${CONTEXT} record_root must be a string; found: ${renderValue(root)}.`,
    );
  }
  if (has(state, "stage")) {
    errors.push(
      ...enumErrors(state["stage"], VALID_STAGES, `${CONTEXT} stage`),
    );
  }
  return errors;
}

/** Check the `depends_on` tags of one gate. */
function dependsOnErrors(value: unknown, where: string): string[] {
  if (!Array.isArray(value)) {
    return [`${where} must be a list; found: ${renderValue(value)}.`];
  }
  // Accept a gate tag or an input tag whose name is not blank.
  return value.flatMap((entry: unknown, index) =>
    typeof entry === "string" &&
    (GATE_TAG_RE.test(entry) ||
      (entry.startsWith(INPUT_TAG_PREFIX) &&
        isNonEmptyString(entry.slice(INPUT_TAG_PREFIX.length))))
      ? []
      : [
          `${where}[${index}] must be "gate:G1" to "gate:G4" or "input:<tag>"; found: ${renderValue(entry)}.`,
        ],
  );
}

/** Check one gate value against the gate table of S1, in table order. */
function validateGate(
  gate: unknown,
  where: string,
  recordRoot: unknown,
): string[] {
  if (!isObject(gate)) {
    return [`${where} must be a JSON object; found: ${renderValue(gate)}.`];
  }
  const errors = missingKeys(gate, GATE_VALUE_KEYS, where);
  const status = gate["status"];
  if (has(gate, "status")) {
    errors.push(...enumErrors(status, VALID_GATE_STATUSES, `${where}.status`));
  }
  // An approved gate needs both bindings; every other status may leave them null.
  for (const key of ["approval_record_path", "manifest_sha256"]) {
    if (status === "approved" && gate[key] === null) {
      errors.push(`${where}.${key} is required when status is approved.`);
    }
  }
  const path = gate["approval_record_path"] ?? null;
  if (path !== null && typeof path !== "string") {
    errors.push(
      `${where}.approval_record_path must be null or a string; found: ${renderValue(path)}.`,
    );
  } else if (path !== null && typeof recordRoot === "string") {
    const prefix = `${recordRoot}approvals/`;
    if (!path.startsWith(prefix)) {
      errors.push(
        `${where}.approval_record_path must start with ${renderValue(prefix)}; found: ${renderValue(path)}.`,
      );
    }
  }
  const digest = gate["manifest_sha256"] ?? null;
  if (
    digest !== null &&
    !(typeof digest === "string" && SHA256_RE.test(digest))
  ) {
    errors.push(
      `${where}.manifest_sha256 must be null or 64 lowercase hexadecimal characters; found: ${renderValue(digest)}.`,
    );
  }
  if (has(gate, "depends_on")) {
    errors.push(...dependsOnErrors(gate["depends_on"], `${where}.depends_on`));
  }
  return errors;
}

/** The errors of the `gates` object and the statuses of G1 to G4 in order. */
interface GateResult {
  readonly errors: string[];
  /** Empty when any status is absent or invalid, so invariants read complete data only. */
  readonly statuses: unknown[];
}

/** Check the `gates` object and collect the gate statuses. */
function validateGates(gates: unknown, recordRoot: unknown): GateResult {
  const where = `${CONTEXT} gates`;
  if (!isObject(gates)) {
    return {
      errors: [`${where} must be a JSON object; found: ${renderValue(gates)}.`],
      statuses: [],
    };
  }
  const errors: string[] = [];
  const present = GATE_KEYS.filter((key) => has(gates, key));
  if (
    present.length !== GATE_KEYS.length ||
    Object.keys(gates).length !== GATE_KEYS.length
  ) {
    errors.push(`${where} must have exactly the keys ${GATE_KEYS.join(", ")}.`);
  }
  const statuses: unknown[] = [];
  for (const key of present) {
    const gate = gates[key];
    errors.push(...validateGate(gate, `${where}.${key}`, recordRoot));
    const status = isObject(gate) ? gate["status"] : undefined;
    if (VALID_GATE_STATUSES.includes(status)) {
      statuses.push(status);
    }
  }
  return {
    errors,
    statuses: statuses.length === GATE_KEYS.length ? statuses : [],
  };
}

/** Check a present `pending_decision` value. */
function validatePendingDecision(decision: unknown): string[] {
  const where = `${CONTEXT} pending_decision`;
  if (decision === null) {
    return [];
  }
  if (!isObject(decision)) {
    return [
      `${where} must be null or a JSON object; found: ${renderValue(decision)}.`,
    ];
  }
  const errors = missingKeys(decision, ["gate", "question", "options"], where);
  if (has(decision, "gate")) {
    errors.push(...enumErrors(decision["gate"], VALID_GATES, `${where}.gate`));
  }
  const question = decision["question"];
  if (has(decision, "question") && !isNonEmptyString(question)) {
    errors.push(
      `${where}.question must be a non-empty string; found: ${renderValue(question)}.`,
    );
  }
  const options = decision["options"];
  if (Array.isArray(options) && options.length === 0) {
    errors.push(`${where}.options must not be empty.`);
  } else if (has(decision, "options")) {
    errors.push(...stringListErrors(options, `${where}.options`));
  }
  return errors;
}

/** Check a present `blocking_findings` value, in entry order. */
function validateBlockingFindings(findings: unknown): string[] {
  const where = `${CONTEXT} blocking_findings`;
  if (!Array.isArray(findings)) {
    return [`${where} must be a list; found: ${renderValue(findings)}.`];
  }
  const errors: string[] = [];
  const seen = new Set<string>();
  // Check every entry, so one pass reports each malformed finding.
  for (const [index, finding] of (findings as unknown[]).entries()) {
    const at = `${where}[${index}]`;
    if (!isObject(finding)) {
      errors.push(
        `${at} must be a JSON object; found: ${renderValue(finding)}.`,
      );
      continue;
    }
    errors.push(...missingKeys(finding, ["id", "gate", "disposition"], at));
    const id = finding["id"];
    // Only a usable id can be compared with the earlier ids.
    if (isNonEmptyString(id)) {
      if (seen.has(id)) {
        errors.push(
          `${at}.id must be unique; found again: ${renderValue(id)}.`,
        );
      }
      seen.add(id);
    } else if (has(finding, "id")) {
      errors.push(
        `${at}.id must be a non-empty string; found: ${renderValue(id)}.`,
      );
    }
    if (has(finding, "gate")) {
      errors.push(...enumErrors(finding["gate"], VALID_GATES, `${at}.gate`));
    }
    if (has(finding, "disposition")) {
      errors.push(
        ...enumErrors(
          finding["disposition"],
          VALID_DISPOSITIONS,
          `${at}.disposition`,
        ),
      );
    }
  }
  return errors;
}

/** Return whether a value is a string member of the shared blocked-reason vocabulary. */
function isBlockedReason(reason: unknown): reason is string {
  return typeof reason === "string" && VALID_BLOCKED_REASONS.has(reason);
}

/** Check the keys from `pending_decision` to `fixture` in table order. */
function validateRunFields(state: JsonObject): string[] {
  const errors = validatePendingDecision(state["pending_decision"] ?? null);
  const reason = state["blocked_reason"];
  if (has(state, "blocked_reason") && !isBlockedReason(reason)) {
    errors.push(
      `${CONTEXT} blocked_reason must be a member of the shared blocked_reason vocabulary; found: ${renderValue(reason)}.`,
    );
  }
  errors.push(...textErrors(state, "blocker_detail", true));
  for (const key of ["remaining_questions", "target_refs"]) {
    if (has(state, key)) {
      errors.push(...stringListErrors(state[key], `${CONTEXT} ${key}`));
    }
  }
  if (has(state, "blocking_findings")) {
    errors.push(...validateBlockingFindings(state["blocking_findings"]));
  }
  errors.push(...textErrors(state, "next_action", false));
  const updated = state["last_updated"];
  if (has(state, "last_updated") && !isUtcDateTime(updated)) {
    errors.push(
      `${CONTEXT} last_updated must be an ISO 8601 UTC date-time in the form YYYY-MM-DDThh:mm:ssZ; found: ${renderValue(updated)}.`,
    );
  }
  const fixture = state["fixture"];
  if (has(state, "fixture") && typeof fixture !== "boolean") {
    errors.push(
      `${CONTEXT} fixture must be a boolean; found: ${renderValue(fixture)}.`,
    );
  }
  return errors;
}

/** Check invariants I1 and I5; an empty status list contributes no error. */
function validateGateOrder(state: JsonObject, statuses: unknown[]): string[] {
  const errors: string[] = [];
  let firstOpen: string | undefined;
  // Keep the first gate that is not approved, so every later approval names the
  // gate that blocks it.
  for (const [index, status] of statuses.entries()) {
    const gate = GATE_KEYS[index];
    if (status !== "approved") {
      firstOpen ??= gate;
    } else if (firstOpen !== undefined) {
      errors.push(
        `${CONTEXT} gates.${gate} must not be approved before gates.${firstOpen} is approved.`,
      );
    }
  }
  if (state["stage"] === "complete" && firstOpen !== undefined) {
    errors.push(
      `${CONTEXT} stage must not be complete before gates.${firstOpen} is approved.`,
    );
  }
  return errors;
}

/**
 * Check invariants I2 to I4. An absent partner key already has its own error,
 * so each rule tests for an explicit null.
 */
function validateBlockedState(state: JsonObject): string[] {
  const reason = state["blocked_reason"];
  if (!isBlockedReason(reason)) {
    return [];
  }
  const errors: string[] = [];
  const decision = state["pending_decision"];
  if (reason === "human_decision_required" && decision === null) {
    errors.push(
      `${CONTEXT} pending_decision is required when blocked_reason is human_decision_required.`,
    );
  }
  if (reason === "none" && (decision ?? null) !== null) {
    errors.push(
      `${CONTEXT} pending_decision must be null when blocked_reason is none.`,
    );
  }
  if (
    classifyBlockedReason(reason) === "mechanical" &&
    state["blocker_detail"] === null
  ) {
    errors.push(
      `${CONTEXT} blocker_detail is required when blocked_reason is the technical failure ${reason}.`,
    );
  }
  return errors;
}

/**
 * Validate the text of a `ux-state.json` artifact.
 *
 * @param text The full artifact text.
 * @returns Error strings in a fixed order: missing keys, the keys in table
 *     order, then invariants I1 to I5. An empty array means valid.
 */
export function validateUxStateText(text: string): string[] {
  let state: unknown;
  try {
    state = JSON.parse(text);
  } catch {
    return [`${CONTEXT} is not valid JSON.`];
  }
  if (!isObject(state)) {
    return [`${CONTEXT} root must be a JSON object.`];
  }
  const gateResult = has(state, "gates")
    ? validateGates(state["gates"], state["record_root"])
    : { errors: [], statuses: [] };
  return [
    ...missingKeys(state, REQUIRED_KEYS, CONTEXT),
    ...validateIdentity(state),
    ...gateResult.errors,
    ...validateRunFields(state),
    ...validateGateOrder(state, gateResult.statuses),
    ...validateBlockedState(state),
  ];
}
