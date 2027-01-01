"""Scheduling-mode field validators for the parallel checkpoints (issue #1294).

Purpose:
    Validate the optional fields that the speed-first scheduling mode records on
    the planner and orchestrator checkpoints: top-level ``scheduling_mode``,
    top-level ``duration_estimates``, ``items[].estimated_minutes``, and
    ``cost_class`` on ``conflict_edges[]`` and ``tolerated_overlaps[]``.

Responsibilities and usage:
    ``validate_scheduling_fields`` returns the field errors and
    ``hard_reason_rule_applies`` reports whether the tolerated-overlap
    hard-reason rule of ``_parallel_state_records.py`` applies. Both are called
    from ``validate_scheduling_decisions`` in that module. The TypeScript port is
    ``extensions/drm-harness/src/lib/validate/parallel-state-scheduling-fields.ts``
    and its error strings are byte-identical.

Key invariants and constraints:
    Every check is presence-gated: a checkpoint without the fields yields no
    error. A JSON ``null`` reads as absent for the hard-reason rule, as
    ``dict.get`` does, but a present ``null`` field value is still reported.

Raises and side effects:
    None. Every function is pure: it raises nothing, performs no I/O, and reads
    but never mutates its arguments.
"""

from __future__ import annotations

from typing import cast

from scripts.dev_tools._parallel_state_common import (
    enum_error,
    is_positive_integer,
    item_context,
)

# The scheduling modes; an absent mode reads safety_first (issue #1294).
SAFETY_FIRST_MODE = "safety_first"
VALID_SCHEDULING_MODES: tuple[str, ...] = (SAFETY_FIRST_MODE, "speed_first")

# The cost classes of a priced pair, in ascending order of cost.
VALID_COST_CLASSES: tuple[str, ...] = ("read_only", "mergeable", "remediation")

# Where the recorded remediation duration came from.
VALID_REMEDIATION_SOURCES: tuple[str, ...] = ("measured", "default")

# The pair-record lists that may carry ``cost_class``, in report order.
COST_CLASS_LISTS: tuple[str, ...] = ("conflict_edges", "tolerated_overlaps")


def hard_reason_rule_applies(state: dict[str, object]) -> bool:
    """Report whether a tolerated overlap must not carry a hard reason.

    Args:
        state (dict[str, object]): The parsed checkpoint mapping.

    Returns:
        bool: True when ``scheduling_mode`` is absent, null, or ``safety_first``.
    """
    mode = state.get("scheduling_mode")
    return mode is None or mode == SAFETY_FIRST_MODE


def _positive_integer_error(prefix: str, field: str, value: object) -> list[str]:
    """Return the error for a present value that is not a positive integer.

    Args:
        prefix (str): The error prefix naming the record.
        field (str): The field name relative to ``prefix``.
        value (object): The deserialized field value.

    Returns:
        list[str]: One error when ``value`` is not an integer of 1 or more,
        booleans included; otherwise an empty list.
    """
    if is_positive_integer(value):
        return []
    return [f"{prefix} {field} must be a positive integer; found: {value!r}."]


def _duration_estimate_errors(estimates: object, context: str) -> list[str]:
    """Check the ``duration_estimates`` object and its two optional fields.

    Args:
        estimates (object): The deserialized ``duration_estimates`` value.
        context (str): The checkpoint error prefix.

    Returns:
        list[str]: The shape error, or the ``remediation_minutes`` error then
        the ``remediation_source`` error; an empty list when valid.
    """
    if not isinstance(estimates, dict):
        return [f"{context} duration_estimates must be an object."]
    record = cast("dict[str, object]", estimates)
    errors: list[str] = []
    if "remediation_minutes" in record:
        errors.extend(
            _positive_integer_error(
                context,
                "duration_estimates.remediation_minutes",
                record["remediation_minutes"],
            )
        )
    source = record.get("remediation_source")
    if "remediation_source" in record and source not in VALID_REMEDIATION_SOURCES:
        errors.append(
            enum_error(
                context,
                "duration_estimates.remediation_source",
                VALID_REMEDIATION_SOURCES,
                source,
            )
        )
    return errors


def _item_estimate_errors(items: object, context: str) -> list[str]:
    """Check each item's optional ``estimated_minutes``.

    Args:
        items (object): The deserialized ``items`` value.
        context (str): The checkpoint error prefix.

    Returns:
        list[str]: One error per item whose present estimate is not a
        positive integer, in item order.
    """
    entries = cast("list[object]", items) if isinstance(items, list) else []
    errors: list[str] = []
    # A non-object item is reported by validate_items; it carries no estimate here.
    for index, entry in enumerate(entries):
        if isinstance(entry, dict) and "estimated_minutes" in entry:
            record = cast("dict[str, object]", entry)
            errors.extend(
                _positive_integer_error(
                    item_context(context, index),
                    "estimated_minutes",
                    record["estimated_minutes"],
                )
            )
    return errors


def _cost_class_errors(state: dict[str, object], context: str) -> list[str]:
    """Check the optional ``cost_class`` of each edge and tolerated overlap.

    Args:
        state (dict[str, object]): The parsed checkpoint mapping.
        context (str): The checkpoint error prefix.

    Returns:
        list[str]: One error per out-of-enum ``cost_class``, edges first, then
        tolerated overlaps, each in entry order.
    """
    errors: list[str] = []
    # Each list's own shape is checked elsewhere; only object entries are read.
    for name in COST_CLASS_LISTS:
        value = state.get(name)
        entries = cast("list[object]", value) if isinstance(value, list) else []
        for position, entry in enumerate(entries):
            if not isinstance(entry, dict) or "cost_class" not in entry:
                continue
            cost_class = cast("dict[str, object]", entry)["cost_class"]
            if cost_class not in VALID_COST_CLASSES:
                errors.append(
                    enum_error(
                        f"{context} {name}[{position}]",
                        "cost_class",
                        VALID_COST_CLASSES,
                        cost_class,
                    )
                )
    return errors


def validate_scheduling_fields(state: dict[str, object], context: str) -> list[str]:
    """Validate the scheduling-mode fields of one checkpoint (issue #1294).

    Args:
        state (dict[str, object]): The parsed checkpoint mapping.
        context (str): The checkpoint error prefix.

    Returns:
        list[str]: The ``scheduling_mode`` error, the ``duration_estimates``
        errors, the item estimate errors, then the ``cost_class`` errors; an
        empty list when every present field is well-formed.
    """
    errors: list[str] = []
    mode = state.get("scheduling_mode")
    if "scheduling_mode" in state and mode not in VALID_SCHEDULING_MODES:
        errors.append(
            enum_error(context, "scheduling_mode", VALID_SCHEDULING_MODES, mode)
        )
    if "duration_estimates" in state:
        errors.extend(_duration_estimate_errors(state["duration_estimates"], context))
    errors.extend(_item_estimate_errors(state.get("items"), context))
    errors.extend(_cost_class_errors(state, context))
    return errors
