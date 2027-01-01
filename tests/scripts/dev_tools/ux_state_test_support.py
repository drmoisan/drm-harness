"""Fixture builders shared by the ``ux-state`` validator tests (issue #1326).

Every payload is a labeled fixture: it carries ``"fixture": true`` and
``fixture-`` prefixed identifiers. Nothing is read from or written to disk.
"""

from __future__ import annotations

import copy
import json
from typing import cast

# Marks a key that an edit removes instead of replacing.
DELETE = "$DELETE"
FIXTURE_SHA256 = "b" * 64

# One edited artifact: dotted key path to the new value, or to ``DELETE``.
Edits = dict[str, object]
# One parametrized row: id, edits of the valid fixture, and expected errors.
Row = tuple[str, Edits, list[str]]


def open_gate() -> dict[str, object]:
    """Return a gate that has not been started."""
    return {
        "status": "not_started",
        "approval_record_path": None,
        "manifest_sha256": None,
        "depends_on": [],
    }


def approved_gate(gate: str) -> dict[str, object]:
    """Return an approved fixture gate with both of its bindings.

    Args:
        gate (str): The gate name, ``G1`` to ``G4``.

    Returns:
        dict[str, object]: The gate value with its preceding-gate tag.
    """
    number = int(gate[1])
    return {
        "status": "approved",
        "approval_record_path": f".dev/ux/fixture-checkout/approvals/{gate}-1.json",
        "manifest_sha256": FIXTURE_SHA256,
        "depends_on": [] if number == 1 else [f"gate:G{number - 1}"],
    }


def build_state(edits: Edits | None = None) -> dict[str, object]:
    """Return the valid fixture state with the edits applied in order.

    Args:
        edits (Edits | None): Dotted key paths and their new values.

    Returns:
        dict[str, object]: A new state that shares no object with the edits.
    """
    state: dict[str, object] = {
        "schema_version": 1,
        "artifact_type": "ux-state",
        "workflow_slug": "fixture-checkout",
        "repository": "fixture-owner/fixture-app",
        "profile_id": None,
        "record_root": ".dev/ux/fixture-checkout/",
        "stage": "audit_discovery",
        "gates": {gate: open_gate() for gate in ("G1", "G2", "G3", "G4")},
        "pending_decision": None,
        "blocked_reason": "none",
        "blocker_detail": None,
        "remaining_questions": ["Which widths are in scope?"],
        "target_refs": ["src/checkout"],
        "blocking_findings": [],
        "next_action": "Interview the owner for the brief.",
        "last_updated": "2026-12-31T00:00:00Z",
        "fixture": True,
    }
    # Apply the edits in order, so a later edit can refine an earlier one.
    for path, value in (edits or {}).items():
        *parents, key = path.split(".")
        target = state
        for parent in parents:
            target = cast("dict[str, object]", target[parent])
        if value == DELETE:
            del target[key]
        else:
            target[key] = copy.deepcopy(value)
    return state


def state_text(edits: Edits | None = None) -> str:
    """Return the JSON text of the valid fixture state with the edits applied."""
    return json.dumps(build_state(edits))


def row_ids(rows: tuple[Row, ...]) -> list[str]:
    """Return the ids of the parametrized rows."""
    return [row[0] for row in rows]
