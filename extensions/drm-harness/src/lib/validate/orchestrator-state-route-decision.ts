/**
 * Risk rule and completion checks of the `route_decision` checkpoint key.
 *
 * Purpose:
 *     Mirror the Python authority in
 *     `scripts/dev_tools/_orchestrator_state_route_decision.py` (issue #1336):
 *     recorded risk signals select the `small` or `large` route of a standalone
 *     orchestrated item, and the completion checks compare the record with the
 *     selected route. Messages are byte-identical to Python and PowerShell and
 *     pinned by `tests/fixtures/orchestrator_state_route_decision/corpus.json`.
 *
 * This module imports nothing and has no side effects.
 */

/** The closed set of risk signals, separate from the model-policy signals. */
export const ROUTE_RISK_SIGNALS: readonly string[] = [
  "gate_or_validator_change",
  "cross_module_contract_change",
  "security_sensitive_change",
  "concurrency_or_ordering",
  "persistent_data_change",
  "classifier_or_model_logic",
  "cause_unknown",
];

const PREFIX = "Checkpoint completion validation failed: ";

/** The route and reason that the risk rule gives. */
export interface RouteDecision {
  readonly route: "small" | "large";
  readonly reason:
    "no_floor_signal" | "floor_signal_present" | "signals_invalid";
}

/**
 * Report whether a parsed JSON value is an object.
 *
 * @param value Parsed JSON value.
 * @returns True for an object that is neither null nor an array.
 */
function isJsonObject(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

/**
 * Return the route and reason for a recorded signal object.
 *
 * @param signals The parsed `signals` value of the checkpoint.
 * @returns `small` only for an object with exactly the known names, each the
 *     JSON boolean false; otherwise `large` with its reason.
 */
export function resolveRouteDecision(signals: unknown): RouteDecision {
  const names = isJsonObject(signals) ? Object.keys(signals) : [];
  const values = isJsonObject(signals) ? Object.values(signals) : [];
  const valid =
    names.length === ROUTE_RISK_SIGNALS.length &&
    names.every((name) => ROUTE_RISK_SIGNALS.includes(name)) &&
    values.every((value) => typeof value === "boolean");
  if (!valid) {
    return { route: "large", reason: "signals_invalid" };
  }
  return values.includes(true)
    ? { route: "large", reason: "floor_signal_present" }
    : { route: "small", reason: "no_floor_signal" };
}

/**
 * Return the completion errors of the `route_decision` key.
 *
 * @param state Checkpoint state object. The selected route is `route_id`, or
 *     `path_selected` when `route_id` is absent.
 * @returns The errors in their fixed order. An absent key gives none, so a
 *     checkpoint written before the key existed stays valid.
 */
export function validateRouteDecision(
  state: Record<string, unknown>,
): string[] {
  if (!Object.hasOwn(state, "route_decision")) {
    return [];
  }
  const decision = state["route_decision"];
  if (!isJsonObject(decision)) {
    return [`${PREFIX}route_decision must be an object.`];
  }
  const expected = resolveRouteDecision(decision["signals"]);
  const selected = Object.hasOwn(state, "route_id")
    ? state["route_id"]
    : state["path_selected"];
  const escalatedFrom = decision["escalated_from"] ?? null;

  const errors: string[] = [];
  if (expected.reason === "signals_invalid") {
    // An invalid record has no meaningful route or reason to compare.
    errors.push(
      "route_decision.signals must record every known risk signal, and no " +
        "other, as true or false.",
    );
  } else {
    if (decision["route"] !== expected.route) {
      errors.push(`route_decision.route must be ${expected.route}.`);
    }
    if (decision["reason"] !== expected.reason) {
      errors.push(`route_decision.reason must be ${expected.reason}.`);
    }
  }
  if (expected.route === "large" && selected === "small") {
    errors.push(
      "route_decision requires route large, but the selected route is small.",
    );
  }
  if (escalatedFrom !== null && escalatedFrom !== "small") {
    errors.push(
      "route_decision.escalated_from must be absent, null, or small.",
    );
  }
  if (escalatedFrom === "small" && expected.route === "small") {
    errors.push("route_decision.escalated_from small requires route large.");
  }
  return errors.map((error) => `${PREFIX}${error}`);
}
