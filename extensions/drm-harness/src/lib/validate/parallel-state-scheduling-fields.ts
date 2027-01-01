/**
 * Scheduling-mode field validators for the parallel checkpoints (issue #1294).
 *
 * Purpose:
 *     TypeScript port of `scripts/dev_tools/_parallel_state_scheduling_fields.py`.
 *     Validates the optional fields that the speed-first scheduling mode records
 *     on the planner and orchestrator checkpoints: top-level `scheduling_mode`,
 *     top-level `duration_estimates`, `items[].estimated_minutes`, and
 *     `cost_class` on `conflict_edges[]` and `tolerated_overlaps[]`.
 *
 * Responsibilities:
 *     `validateSchedulingFields` returns the field errors and
 *     `hardReasonRuleApplies` reports whether the tolerated-overlap hard-reason
 *     rule of `parallel-state-records.ts` applies. Both are called from
 *     `validateSchedulingDecisions` in that module.
 *
 * Invariants / Constraints:
 *     - Error strings are byte-identical to the Python source.
 *     - Every check is presence-gated: a checkpoint without the fields yields no
 *       error. A JSON `null` reads as absent for the hard-reason rule, as
 *       `dict.get` does, but a present `null` field value is still reported.
 *
 * Side Effects:
 *     None; every function is pure and never mutates its arguments.
 */

import {
  enumError,
  isEnumMember,
  isObject,
  isPositiveInteger,
  itemContext,
  pythonRepr,
} from "./parallel-state-shared";

/** The mode an absent `scheduling_mode` reads as (issue #1294). */
const SAFETY_FIRST_MODE = "safety_first";

/** The scheduling modes, in canonical order. */
const VALID_SCHEDULING_MODES: readonly string[] = [
  SAFETY_FIRST_MODE,
  "speed_first",
];

/** The cost classes of a priced pair, in ascending order of cost. */
const VALID_COST_CLASSES: readonly string[] = [
  "read_only",
  "mergeable",
  "remediation",
];

/** Where the recorded remediation duration came from. */
const VALID_REMEDIATION_SOURCES: readonly string[] = ["measured", "default"];

/** The pair-record lists that may carry `cost_class`, in report order. */
const COST_CLASS_LISTS: readonly string[] = [
  "conflict_edges",
  "tolerated_overlaps",
];

/**
 * Report whether a tolerated overlap must not carry a hard reason.
 *
 * @param state The parsed checkpoint object.
 * @returns True when `scheduling_mode` is absent, null, or `safety_first`.
 */
export function hardReasonRuleApplies(state: Record<string, unknown>): boolean {
  const mode = state["scheduling_mode"];
  return mode === undefined || mode === null || mode === SAFETY_FIRST_MODE;
}

/**
 * Return the error for a present value that is not a positive integer.
 *
 * @param prefix The error prefix naming the record.
 * @param field The field name relative to `prefix`.
 * @param value The deserialized field value.
 * @returns One error when `value` is not an integer of 1 or more; booleans fail.
 */
function positiveIntegerError(
  prefix: string,
  field: string,
  value: unknown,
): string[] {
  if (isPositiveInteger(value)) {
    return [];
  }
  return [
    `${prefix} ${field} must be a positive integer; found: ${pythonRepr(value)}.`,
  ];
}

/**
 * Check the `duration_estimates` object and its two optional fields.
 *
 * @param estimates The deserialized `duration_estimates` value.
 * @param context The checkpoint error prefix.
 * @returns The shape error, or the `remediation_minutes` error then the
 * `remediation_source` error; an empty list when valid.
 */
function durationEstimateErrors(estimates: unknown, context: string): string[] {
  if (!isObject(estimates)) {
    return [`${context} duration_estimates must be an object.`];
  }
  const errors: string[] = [];
  if ("remediation_minutes" in estimates) {
    errors.push(
      ...positiveIntegerError(
        context,
        "duration_estimates.remediation_minutes",
        estimates["remediation_minutes"],
      ),
    );
  }
  const source = estimates["remediation_source"];
  if (
    "remediation_source" in estimates &&
    !isEnumMember(VALID_REMEDIATION_SOURCES, source)
  ) {
    errors.push(
      enumError(
        context,
        "duration_estimates.remediation_source",
        VALID_REMEDIATION_SOURCES,
        source,
      ),
    );
  }
  return errors;
}

/**
 * Check each item's optional `estimated_minutes`.
 *
 * @param items The deserialized `items` value.
 * @param context The checkpoint error prefix.
 * @returns One error per item whose present estimate is not a positive integer.
 */
function itemEstimateErrors(items: unknown, context: string): string[] {
  const entries: unknown[] = Array.isArray(items) ? items : [];
  const errors: string[] = [];
  // A non-object item is reported by validateItems; it carries no estimate here.
  entries.forEach((entry: unknown, index: number) => {
    if (isObject(entry) && "estimated_minutes" in entry) {
      errors.push(
        ...positiveIntegerError(
          itemContext(context, index),
          "estimated_minutes",
          entry["estimated_minutes"],
        ),
      );
    }
  });
  return errors;
}

/**
 * Check the optional `cost_class` of each edge and tolerated overlap.
 *
 * @param state The parsed checkpoint object.
 * @param context The checkpoint error prefix.
 * @returns One error per out-of-enum `cost_class`, edges first, then
 * tolerated overlaps, each in entry order.
 */
function costClassErrors(
  state: Record<string, unknown>,
  context: string,
): string[] {
  const errors: string[] = [];
  // Each list's own shape is checked elsewhere; only object entries are read.
  for (const name of COST_CLASS_LISTS) {
    const value = state[name];
    const entries: unknown[] = Array.isArray(value) ? value : [];
    entries.forEach((entry: unknown, position: number) => {
      if (!isObject(entry) || !("cost_class" in entry)) {
        return;
      }
      const costClass = entry["cost_class"];
      if (!isEnumMember(VALID_COST_CLASSES, costClass)) {
        errors.push(
          enumError(
            `${context} ${name}[${String(position)}]`,
            "cost_class",
            VALID_COST_CLASSES,
            costClass,
          ),
        );
      }
    });
  }
  return errors;
}

/**
 * Validate the scheduling-mode fields of one checkpoint (issue #1294).
 *
 * @param state The parsed checkpoint object.
 * @param context The checkpoint error prefix.
 * @returns The `scheduling_mode` error, the `duration_estimates` errors, the
 * item estimate errors, then the `cost_class` errors; empty when well-formed.
 */
export function validateSchedulingFields(
  state: Record<string, unknown>,
  context: string,
): string[] {
  const errors: string[] = [];
  const mode = state["scheduling_mode"];
  if (
    "scheduling_mode" in state &&
    !isEnumMember(VALID_SCHEDULING_MODES, mode)
  ) {
    errors.push(
      enumError(context, "scheduling_mode", VALID_SCHEDULING_MODES, mode),
    );
  }
  if ("duration_estimates" in state) {
    errors.push(
      ...durationEstimateErrors(state["duration_estimates"], context),
    );
  }
  errors.push(...itemEstimateErrors(state["items"], context));
  errors.push(...costClassErrors(state, context));
  return errors;
}
