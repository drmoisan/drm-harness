"""Gate-value rules and shared value checks of the ``ux-state`` validator.

Purpose:
    Hold the ``gates`` object rules of schema S1 (issue #1326) and the small
    value checks that ``scripts/dev_tools/validate_ux_state.py`` also uses, so
    each file stays focused and below the file-size guidance tier.

Constraints:
    Every function is pure. Error strings match the TypeScript port
    ``extensions/drm-harness/src/lib/validate/ux-state-core.ts`` byte for byte.
"""

from __future__ import annotations

import json
import re
from typing import cast

CONTEXT = "UX state"

GATE_KEYS: tuple[str, ...] = ("G1", "G2", "G3", "G4")
VALID_GATE_TEXT = ", ".join(GATE_KEYS)
VALID_GATE_STATUSES: tuple[str, ...] = (
    "not_started",
    "in_review",
    "approved",
    "stale",
    "reopened",
)
GATE_VALUE_KEYS: tuple[str, ...] = (
    "status",
    "approval_record_path",
    "manifest_sha256",
    "depends_on",
)

# The whitespace set is named explicitly, because ``str.strip`` and the
# TypeScript ``trim`` remove different characters.
NON_EMPTY_RE = re.compile(r"[^ \t\n\r\v\f]")
SHA256_RE = re.compile(r"[0-9a-f]{64}")
GATE_TAG_RE = re.compile(r"gate:G[1-4]")
LONE_SURROGATE_RE = re.compile("[\ud800-\udfff]")
INPUT_TAG_PREFIX = "input:"


def is_non_empty_string(value: object) -> bool:
    """Return whether a value is a string with a visible character.

    Args:
        value (object): The candidate value.

    Returns:
        bool: True when the string holds a character other than space, tab,
        LF, CR, VT, and FF.
    """
    return isinstance(value, str) and NON_EMPTY_RE.search(value) is not None


def render_value(value: object) -> str:
    """Render a JSON value for an error message, identically in both runtimes.

    Args:
        value (object): The parsed JSON value.

    Returns:
        str: The JSON form of a string or boolean, ``null``, or the type name
        of a number, list, or object. A lone surrogate is escaped, as
        ``JSON.stringify`` does, so the message can always be encoded.
    """
    # The boolean test precedes the number case, because bool is an int.
    if isinstance(value, str):
        return LONE_SURROGATE_RE.sub(
            lambda match: f"\\u{ord(match.group()):04x}",
            json.dumps(value, ensure_ascii=False),
        )
    if value is None or isinstance(value, bool):
        return json.dumps(value)
    if isinstance(value, list):
        return "a list"
    return "an object" if isinstance(value, dict) else "a number"


def missing_keys(
    mapping: dict[str, object], keys: tuple[str, ...], where: str
) -> list[str]:
    """Report every absent required key of an object.

    Args:
        mapping (dict[str, object]): The parsed object.
        keys (tuple[str, ...]): The required keys in report order.
        where (str): The message prefix that names the object.

    Returns:
        list[str]: One error per absent key.
    """
    # Report all absent keys at once, so one pass names every field to add.
    return [
        f"{where} missing required key: {key}." for key in keys if key not in mapping
    ]


def string_list_errors(value: object, where: str) -> list[str]:
    """Check a list of non-empty strings.

    Args:
        value (object): The candidate list; an empty list is valid.
        where (str): The message prefix that names the field.

    Returns:
        list[str]: One error for a value that is not a list, otherwise one
        error per invalid entry.
    """
    if not isinstance(value, list):
        return [f"{where} must be a list; found: {render_value(value)}."]
    # Name each invalid entry by its index.
    return [
        f"{where}[{index}] must be a non-empty string; found: {render_value(entry)}."
        for index, entry in enumerate(cast("list[object]", value))
        if not is_non_empty_string(entry)
    ]


def _depends_on_errors(value: object, where: str) -> list[str]:
    """Check the ``depends_on`` tags of one gate.

    Args:
        value (object): The candidate tag list.
        where (str): The message prefix that names the field.

    Returns:
        list[str]: One error per violated rule.
    """
    if not isinstance(value, list):
        return [f"{where} must be a list; found: {render_value(value)}."]
    errors: list[str] = []
    # Accept a gate tag or an input tag whose name is not blank.
    for index, entry in enumerate(cast("list[object]", value)):
        is_gate_tag = isinstance(entry, str) and GATE_TAG_RE.fullmatch(entry)
        is_input_tag = (
            isinstance(entry, str)
            and entry.startswith(INPUT_TAG_PREFIX)
            and is_non_empty_string(entry[len(INPUT_TAG_PREFIX) :])
        )
        if not is_gate_tag and not is_input_tag:
            errors.append(
                f'{where}[{index}] must be "gate:G1" to "gate:G4" or '
                f'"input:<tag>"; found: {render_value(entry)}.'
            )
    return errors


def _validate_gate(value: object, where: str, record_root: object) -> list[str]:
    """Check one gate value against the gate table of S1.

    Args:
        value (object): The candidate gate value.
        where (str): The message prefix that names the gate.
        record_root (object): The artifact's ``record_root``; the approval
            path prefix is checked only when it is a string.

    Returns:
        list[str]: One error per violated rule, in table order.
    """
    if not isinstance(value, dict):
        return [f"{where} must be a JSON object; found: {render_value(value)}."]
    gate = cast("dict[str, object]", value)
    errors = missing_keys(gate, GATE_VALUE_KEYS, where)
    status = gate.get("status")
    if "status" in gate and status not in VALID_GATE_STATUSES:
        errors.append(
            f"{where}.status must be one of: {', '.join(VALID_GATE_STATUSES)}; "
            f"found: {render_value(status)}."
        )
    # An approved gate needs both bindings; every other status may leave them null.
    for key in ("approval_record_path", "manifest_sha256"):
        if status == "approved" and key in gate and gate[key] is None:
            errors.append(f"{where}.{key} is required when status is approved.")
    path = gate.get("approval_record_path")
    if path is not None and not isinstance(path, str):
        errors.append(
            f"{where}.approval_record_path must be null or a string; "
            f"found: {render_value(path)}."
        )
    elif isinstance(path, str) and isinstance(record_root, str):
        prefix = f"{record_root}approvals/"
        if not path.startswith(prefix):
            errors.append(
                f"{where}.approval_record_path must start with "
                f"{render_value(prefix)}; found: {render_value(path)}."
            )
    digest = gate.get("manifest_sha256")
    if digest is not None and not (
        isinstance(digest, str) and SHA256_RE.fullmatch(digest)
    ):
        errors.append(
            f"{where}.manifest_sha256 must be null or 64 lowercase hexadecimal "
            f"characters; found: {render_value(digest)}."
        )
    if "depends_on" in gate:
        errors.extend(_depends_on_errors(gate["depends_on"], f"{where}.depends_on"))
    return errors


def validate_gates(value: object, record_root: object) -> tuple[list[str], list[str]]:
    """Check the ``gates`` object and collect the gate statuses.

    Args:
        value (object): The candidate ``gates`` value.
        record_root (object): The artifact's ``record_root``.

    Returns:
        tuple[list[str], list[str]]: The errors, and the statuses of ``G1`` to
        ``G4`` in order. The status list is empty when any status is absent or
        invalid, so the gate-order invariants read complete data only.
    """
    where = f"{CONTEXT} gates"
    if not isinstance(value, dict):
        return [f"{where} must be a JSON object; found: {render_value(value)}."], []
    gates = cast("dict[str, object]", value)
    errors: list[str] = []
    if set(gates) != set(GATE_KEYS):
        errors.append(f"{where} must have exactly the keys {VALID_GATE_TEXT}.")
    statuses: list[str] = []
    # Check the gates that are present, in gate order, whatever keys surround them.
    for key in GATE_KEYS:
        if key not in gates:
            continue
        gate = gates[key]
        errors.extend(_validate_gate(gate, f"{where}.{key}", record_root))
        status = (
            cast("dict[str, object]", gate).get("status")
            if isinstance(gate, dict)
            else None
        )
        if isinstance(status, str) and status in VALID_GATE_STATUSES:
            statuses.append(status)
    return errors, statuses if len(statuses) == len(GATE_KEYS) else []
