"""Risk rule and completion checks of the `route_decision` checkpoint key.

Purpose:
    Select the `small` or `large` route of a standalone orchestrated item from
    its recorded risk signals, and check the recorded decision at completion
    (issue #1336).

Invariants / Constraints:
    - File count is not an input. Any signal object that is not complete and
      boolean selects `large`.
    - Names and values are compared exactly, so a case variant or a zero-width
      suffix is another value.
    - Messages are byte-identical to the TypeScript twin
      `orchestrator-state-route-decision.ts` and the PowerShell twin
      `OrchestratorStateRouteDecision.psm1`. The corpus
      `tests/fixtures/orchestrator_state_route_decision/corpus.json` pins them.
    - The module imports nothing from `scripts.dev_tools`.

Side Effects:
    None.
"""

from __future__ import annotations

from typing import Any, NamedTuple, cast

ROUTE_DECISION_KEY = "route_decision"
# The closed set of risk signals. It is separate from the model-policy signals.
ROUTE_RISK_SIGNALS = (
    "gate_or_validator_change",
    "cross_module_contract_change",
    "security_sensitive_change",
    "concurrency_or_ordering",
    "persistent_data_change",
    "classifier_or_model_logic",
    "cause_unknown",
)
SMALL_ROUTE = "small"
LARGE_ROUTE = "large"
REASON_NO_SIGNAL = "no_floor_signal"
REASON_SIGNAL_PRESENT = "floor_signal_present"
REASON_INVALID = "signals_invalid"

_PREFIX = "Checkpoint completion validation failed: "


class RouteDecision(NamedTuple):
    """The route and reason that the risk rule gives."""

    route: str
    reason: str


def resolve_route_decision(signals: object) -> RouteDecision:
    """Return the route and reason for a recorded signal object.

    Args:
        signals (object): The parsed `signals` value of the checkpoint.

    Returns:
        RouteDecision: `small` only for an object with exactly the known names,
        each the JSON boolean false; otherwise `large` with its reason.

    Raises:
        None.
    """

    if not isinstance(signals, dict):
        return RouteDecision(LARGE_ROUTE, REASON_INVALID)
    values = cast("dict[str, object]", signals)
    if set(values) != set(ROUTE_RISK_SIGNALS) or not all(
        isinstance(value, bool) for value in values.values()
    ):
        return RouteDecision(LARGE_ROUTE, REASON_INVALID)
    if any(values.values()):
        return RouteDecision(LARGE_ROUTE, REASON_SIGNAL_PRESENT)
    return RouteDecision(SMALL_ROUTE, REASON_NO_SIGNAL)


def validate_route_decision(state: dict[str, Any]) -> list[str]:
    """Return the completion errors of the `route_decision` key.

    Args:
        state (dict[str, Any]): Parsed checkpoint state. The selected route is
            `route_id`, or `path_selected` when `route_id` is absent.

    Returns:
        list[str]: The errors in their fixed order. An absent key gives none, so
        a checkpoint written before the key existed stays valid.

    Raises:
        None.
    """

    if ROUTE_DECISION_KEY not in state:
        return []
    raw_decision: object = state[ROUTE_DECISION_KEY]
    if not isinstance(raw_decision, dict):
        return [f"{_PREFIX}route_decision must be an object."]
    decision = cast("dict[str, object]", raw_decision)
    expected = resolve_route_decision(decision.get("signals"))
    selected: object = state.get("route_id", state.get("path_selected"))
    escalated_from = decision.get("escalated_from")

    errors: list[str] = []
    if expected.reason == REASON_INVALID:
        # An invalid record has no meaningful route or reason to compare.
        errors.append(
            "route_decision.signals must record every known risk signal, and no "
            "other, as true or false."
        )
    else:
        if decision.get("route") != expected.route:
            errors.append(f"route_decision.route must be {expected.route}.")
        if decision.get("reason") != expected.reason:
            errors.append(f"route_decision.reason must be {expected.reason}.")
    if expected.route == LARGE_ROUTE and selected == SMALL_ROUTE:
        errors.append(
            "route_decision requires route large, but the selected route is small."
        )
    if escalated_from is not None and escalated_from != SMALL_ROUTE:
        errors.append("route_decision.escalated_from must be absent, null, or small.")
    if escalated_from == SMALL_ROUTE and expected.route == SMALL_ROUTE:
        errors.append("route_decision.escalated_from small requires route large.")
    return [f"{_PREFIX}{error}" for error in errors]
