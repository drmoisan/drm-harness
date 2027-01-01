"""Validate the gated UX workflow run-state artifact.

Purpose:
    Enforce the contract of ``artifacts/orchestration/ux-state.json`` (issue
    #1326, schema S1), the disposable run state of a gated UX workflow. The
    TypeScript port ``extensions/drm-harness/src/lib/validate/ux-state-core.ts``
    reproduces every error string byte for byte, and both read the shared
    corpus ``tests/fixtures/ux_state/``.

Contract (required top-level keys):
    - ``schema_version``: the number 1 (``1.0`` is accepted, a boolean is not).
    - ``artifact_type``: ``"ux-state"``.
    - ``workflow_slug``: kebab-case, lowercase letters and digits separated by
      single hyphens.
    - ``repository`` and ``next_action``: non-empty strings.
    - ``profile_id`` and ``blocker_detail``: null or a non-empty string.
    - ``record_root``: ``.dev/ux/<workflow_slug>/``.
    - ``stage``: ``audit_discovery``, ``structure``, ``visual``,
      ``interaction``, ``handoff``, or ``complete``.
    - ``gates``: exactly ``G1`` to ``G4``. Each gate holds ``status``
      (``not_started``, ``in_review``, ``approved``, ``stale``, ``reopened``),
      ``approval_record_path`` (null, or a path under
      ``<record_root>approvals/``), ``manifest_sha256`` (null, or 64 lowercase
      hexadecimal characters), and ``depends_on`` (``gate:G1`` to ``gate:G4``
      or ``input:<tag>`` entries). An approved gate needs the path and hash.
    - ``pending_decision``: null or ``{gate, question, options}``.
    - ``blocked_reason``: a member of the shared vocabulary of
      ``_orchestrator_state_blocked_reason``, which is imported, not copied.
    - ``remaining_questions`` and ``target_refs``: lists of non-empty strings.
    - ``blocking_findings``: ``{id, gate, disposition}`` entries with unique
      ids and disposition ``open``, ``resolved``, or ``accepted``.
    - ``last_updated``: ISO 8601 UTC date-time ``YYYY-MM-DDThh:mm:ss[.f]Z``.
    The optional ``fixture`` is a boolean. Unknown top-level keys are tolerated.

Invariants:
    - I1: a gate is approved only when every earlier gate is approved.
    - I2: ``human_decision_required`` needs a ``pending_decision``.
    - I3: a mechanical ``blocked_reason`` needs a ``blocker_detail``.
    - I4: ``none`` excludes a ``pending_decision``.
    - I5: stage ``complete`` needs every gate approved.
    - I6: text that is not JSON, or a non-object root, gives one error.

Producer guidance:
    Waiting for a person is ``human_decision_required``, an unavailable tool is
    ``external_dependency``, and a technical failure is a mechanical member
    such as ``validator_failed``.

Constraints:
    Errors begin with ``UX state``. Strings render as JSON and every other
    value as its type name, so both runtimes print the same text. No JSON
    Schema file is read and the input is never mutated.
"""

from __future__ import annotations

import json
import re
from typing import NoReturn, cast

from scripts.dev_tools._orchestrator_state_blocked_reason import (
    VALID_BLOCKED_REASONS,
    classify_blocked_reason,
)
from scripts.dev_tools._ux_state_gates import (
    CONTEXT,
    GATE_KEYS,
    VALID_GATE_TEXT,
    is_non_empty_string,
    missing_keys,
    render_value,
    string_list_errors,
    validate_gates,
)

ARTIFACT_TYPE = "ux-state"

REQUIRED_KEYS: tuple[str, ...] = (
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
)

VALID_STAGES: tuple[str, ...] = (
    "audit_discovery",
    "structure",
    "visual",
    "interaction",
    "handoff",
    "complete",
)
VALID_DISPOSITIONS: tuple[str, ...] = ("open", "resolved", "accepted")

SLUG_RE = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
LAST_UPDATED_RE = re.compile(
    r"([0-9]{4})-([0-9]{2})-([0-9]{2})"
    r"T([0-9]{2}):([0-9]{2}):([0-9]{2})(?:\.[0-9]+)?Z"
)


def _reject_constant(name: str) -> NoReturn:
    """Reject the ``NaN`` and ``Infinity`` literals, which are not JSON.

    Args:
        name (str): The literal the decoder found.

    Returns:
        NoReturn: The function always raises.

    Raises:
        ValueError: Always, so the decoder reports the text as invalid.
    """
    raise ValueError(f"not a JSON value: {name}")


def _is_utc_date_time(value: object) -> bool:
    """Return whether a value is a real calendar UTC date-time ending in ``Z``.

    Args:
        value (object): The candidate ``last_updated`` value.

    Returns:
        bool: True for a string in the documented form with a valid calendar
        date and time. The arithmetic is explicit, so the TypeScript port
        accepts exactly the same values.
    """
    match = LAST_UPDATED_RE.fullmatch(value) if isinstance(value, str) else None
    if match is None:
        return False
    year, month, day, hour, minute, second = (int(part) for part in match.groups())
    if not 1 <= month <= 12:
        return False
    is_leap = year % 4 == 0 and (year % 100 != 0 or year % 400 == 0)
    february = 29 if is_leap else 28
    month_days = (31, february, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
    return (
        1 <= day <= month_days[month - 1]
        and hour <= 23
        and minute <= 59
        and second <= 59
    )


def _validate_identity(state: dict[str, object]) -> list[str]:
    """Check the keys from ``schema_version`` to ``stage`` in table order.

    Args:
        state (dict[str, object]): The parsed artifact. An absent key already
            has its own error, so each check runs only when the key is present.

    Returns:
        list[str]: One error per violated rule.
    """
    errors: list[str] = []
    version = state.get("schema_version")
    # A boolean equals 1 in Python, so it is excluded before the comparison.
    if "schema_version" in state and (isinstance(version, bool) or version != 1):
        errors.append(
            f"{CONTEXT} schema_version must be 1; found: {render_value(version)}."
        )
    artifact_type = state.get("artifact_type")
    if "artifact_type" in state and artifact_type != ARTIFACT_TYPE:
        errors.append(
            f'{CONTEXT} artifact_type must be "{ARTIFACT_TYPE}"; '
            f"found: {render_value(artifact_type)}."
        )
    slug = state.get("workflow_slug")
    if "workflow_slug" in state and not (
        isinstance(slug, str) and SLUG_RE.fullmatch(slug)
    ):
        errors.append(
            f"{CONTEXT} workflow_slug must be kebab-case (lowercase letters and "
            f"digits separated by single hyphens); found: {render_value(slug)}."
        )
    errors.extend(_text_errors(state, "repository", nullable=False))
    errors.extend(_text_errors(state, "profile_id", nullable=True))
    root = state.get("record_root")
    # The expected root is known only when the slug is a string; otherwise the
    # slug error stands alone and the root is checked for its type.
    if "record_root" in state and isinstance(slug, str):
        expected = f".dev/ux/{slug}/"
        if root != expected:
            errors.append(
                f"{CONTEXT} record_root must be {render_value(expected)}; "
                f"found: {render_value(root)}."
            )
    elif "record_root" in state and not isinstance(root, str):
        errors.append(
            f"{CONTEXT} record_root must be a string; found: {render_value(root)}."
        )
    stage = state.get("stage")
    if "stage" in state and stage not in VALID_STAGES:
        errors.append(
            f"{CONTEXT} stage must be one of: {', '.join(VALID_STAGES)}; "
            f"found: {render_value(stage)}."
        )
    return errors


def _text_errors(state: dict[str, object], key: str, *, nullable: bool) -> list[str]:
    """Check one top-level text key for a non-empty string.

    Args:
        state (dict[str, object]): The parsed artifact.
        key (str): The key to check; an absent key is skipped.
        nullable (bool): Whether null is also valid.

    Returns:
        list[str]: Zero or one error.
    """
    value = state.get(key)
    if key not in state or is_non_empty_string(value):
        return []
    if nullable and value is None:
        return []
    rule = "null or a non-empty string" if nullable else "a non-empty string"
    return [f"{CONTEXT} {key} must be {rule}; found: {render_value(value)}."]


def _validate_pending_decision(value: object) -> list[str]:
    """Check a present ``pending_decision`` value.

    Args:
        value (object): Null, or the decision object.

    Returns:
        list[str]: One error per violated rule.
    """
    where = f"{CONTEXT} pending_decision"
    if value is None:
        return []
    if not isinstance(value, dict):
        return [f"{where} must be null or a JSON object; found: {render_value(value)}."]
    decision = cast("dict[str, object]", value)
    errors = missing_keys(decision, ("gate", "question", "options"), where)
    gate = decision.get("gate")
    if "gate" in decision and gate not in GATE_KEYS:
        errors.append(
            f"{where}.gate must be one of: {VALID_GATE_TEXT}; "
            f"found: {render_value(gate)}."
        )
    question = decision.get("question")
    if "question" in decision and not is_non_empty_string(question):
        errors.append(
            f"{where}.question must be a non-empty string; "
            f"found: {render_value(question)}."
        )
    options = decision.get("options")
    if options == []:
        errors.append(f"{where}.options must not be empty.")
    elif "options" in decision:
        errors.extend(string_list_errors(options, f"{where}.options"))
    return errors


def _validate_blocking_findings(value: object) -> list[str]:
    """Check a present ``blocking_findings`` value.

    Args:
        value (object): The candidate list of finding objects.

    Returns:
        list[str]: One error per violated rule, in entry order.
    """
    where = f"{CONTEXT} blocking_findings"
    if not isinstance(value, list):
        return [f"{where} must be a list; found: {render_value(value)}."]
    errors: list[str] = []
    seen: set[str] = set()
    # Check every entry, so one pass reports each malformed finding.
    for index, entry in enumerate(cast("list[object]", value)):
        at = f"{where}[{index}]"
        if not isinstance(entry, dict):
            errors.append(f"{at} must be a JSON object; found: {render_value(entry)}.")
            continue
        finding = cast("dict[str, object]", entry)
        errors.extend(missing_keys(finding, ("id", "gate", "disposition"), at))
        identifier = finding.get("id")
        # Only a usable id can be compared with the earlier ids.
        if isinstance(identifier, str) and is_non_empty_string(identifier):
            if identifier in seen:
                errors.append(
                    f"{at}.id must be unique; found again: {render_value(identifier)}."
                )
            seen.add(identifier)
        elif "id" in finding:
            errors.append(
                f"{at}.id must be a non-empty string; "
                f"found: {render_value(identifier)}."
            )
        gate = finding.get("gate")
        if "gate" in finding and gate not in GATE_KEYS:
            errors.append(
                f"{at}.gate must be one of: {VALID_GATE_TEXT}; "
                f"found: {render_value(gate)}."
            )
        disposition = finding.get("disposition")
        if "disposition" in finding and disposition not in VALID_DISPOSITIONS:
            errors.append(
                f"{at}.disposition must be one of: {', '.join(VALID_DISPOSITIONS)}; "
                f"found: {render_value(disposition)}."
            )
    return errors


def _validate_run_fields(state: dict[str, object]) -> list[str]:
    """Check the keys from ``pending_decision`` to ``fixture`` in table order.

    Args:
        state (dict[str, object]): The parsed artifact.

    Returns:
        list[str]: One error per violated rule.
    """
    errors = _validate_pending_decision(state.get("pending_decision"))
    reason = state.get("blocked_reason")
    # Null classifies as not blocked in the shared module, but this key is not
    # nullable, so membership is decided on strings only.
    if "blocked_reason" in state and not (
        isinstance(reason, str) and reason in VALID_BLOCKED_REASONS
    ):
        errors.append(
            f"{CONTEXT} blocked_reason must be a member of the shared "
            f"blocked_reason vocabulary; found: {render_value(reason)}."
        )
    errors.extend(_text_errors(state, "blocker_detail", nullable=True))
    # Both reference lists share one rule.
    for key in ("remaining_questions", "target_refs"):
        if key in state:
            errors.extend(string_list_errors(state[key], f"{CONTEXT} {key}"))
    if "blocking_findings" in state:
        errors.extend(_validate_blocking_findings(state["blocking_findings"]))
    errors.extend(_text_errors(state, "next_action", nullable=False))
    updated = state.get("last_updated")
    if "last_updated" in state and not _is_utc_date_time(updated):
        errors.append(
            f"{CONTEXT} last_updated must be an ISO 8601 UTC date-time in the form "
            f"YYYY-MM-DDThh:mm:ssZ; found: {render_value(updated)}."
        )
    fixture = state.get("fixture", False)
    if not isinstance(fixture, bool):
        errors.append(
            f"{CONTEXT} fixture must be a boolean; found: {render_value(fixture)}."
        )
    return errors


def _validate_blocked_state(state: dict[str, object]) -> list[str]:
    """Check invariants I2 to I4 between the blocker and its detail fields.

    Args:
        state (dict[str, object]): The parsed artifact. An absent partner key
            already has its own error and is not reported again.

    Returns:
        list[str]: One error per violated invariant.
    """
    reason = state.get("blocked_reason")
    if not (isinstance(reason, str) and reason in VALID_BLOCKED_REASONS):
        return []
    errors: list[str] = []
    has_decision_key = "pending_decision" in state
    has_decision = state.get("pending_decision") is not None
    # I2 and I4 are opposite rules about the same field, so at most one applies.
    if reason == "human_decision_required" and has_decision_key and not has_decision:
        errors.append(
            f"{CONTEXT} pending_decision is required when blocked_reason is "
            "human_decision_required."
        )
    if reason == "none" and has_decision:
        errors.append(
            f"{CONTEXT} pending_decision must be null when blocked_reason is none."
        )
    is_mechanical = classify_blocked_reason(reason) == "mechanical"
    detail_is_null = "blocker_detail" in state and state["blocker_detail"] is None
    if is_mechanical and detail_is_null:
        errors.append(
            f"{CONTEXT} blocker_detail is required when blocked_reason is the "
            f"technical failure {reason}."
        )
    return errors


def _validate_gate_order(state: dict[str, object], statuses: list[str]) -> list[str]:
    """Check invariants I1 and I5 over the four gate statuses.

    Args:
        state (dict[str, object]): The parsed artifact.
        statuses (list[str]): The statuses of ``G1`` to ``G4`` in order, or an
            empty list when any of them is absent or invalid.

    Returns:
        list[str]: One error per violated invariant.
    """
    errors: list[str] = []
    first_open: str | None = None
    # Walk the gates in order and keep the first one that is not approved, so
    # every later approval names the gate that blocks it.
    for gate, status in zip(GATE_KEYS, statuses, strict=False):
        if status != "approved":
            first_open = first_open or gate
        elif first_open is not None:
            errors.append(
                f"{CONTEXT} gates.{gate} must not be approved before "
                f"gates.{first_open} is approved."
            )
    if state.get("stage") == "complete" and first_open is not None:
        errors.append(
            f"{CONTEXT} stage must not be complete before gates.{first_open} "
            "is approved."
        )
    return errors


def validate_ux_state_text(text: str) -> list[str]:
    """Validate the text of a ``ux-state.json`` artifact.

    Args:
        text (str): The full artifact text.

    Returns:
        list[str]: Error strings in a fixed order: missing keys, the keys in
        table order, then invariants I1 to I5. An empty list means valid.
    """
    try:
        # Every number is read as a float, as in the TypeScript runtime.
        parsed: object = json.loads(
            text, parse_constant=_reject_constant, parse_int=float
        )
    except ValueError:
        return [f"{CONTEXT} is not valid JSON."]
    if not isinstance(parsed, dict):
        return [f"{CONTEXT} root must be a JSON object."]
    state = cast("dict[str, object]", parsed)
    errors = missing_keys(state, REQUIRED_KEYS, CONTEXT)
    errors.extend(_validate_identity(state))
    statuses: list[str] = []
    if "gates" in state:
        gate_errors, statuses = validate_gates(state["gates"], state.get("record_root"))
        errors.extend(gate_errors)
    errors.extend(_validate_run_fields(state))
    errors.extend(_validate_gate_order(state, statuses))
    errors.extend(_validate_blocked_state(state))
    return errors
