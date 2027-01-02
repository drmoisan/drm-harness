"""Wrong-type rows of the ``ux-state`` validator tests (issue #1326, schema S1).

Each row replaces one value with a value of another JSON type and expects the
error that names the key. ``test_validate_ux_state.py`` holds the other groups.
"""

from __future__ import annotations

import pytest

from scripts.dev_tools.validate_ux_state import validate_ux_state_text
from tests.scripts.dev_tools.ux_state_test_support import (
    Edits,
    Row,
    row_ids,
    state_text,
)

TYPE_MISMATCH: tuple[Row, ...] = (
    (
        "schema-version-string",
        {"schema_version": "1"},
        ['UX state schema_version must be 1; found: "1".'],
    ),
    (
        "artifact-type-not-string",
        {"artifact_type": 1},
        ['UX state artifact_type must be "ux-state"; found: a number.'],
    ),
    (
        "workflow-slug-not-string",
        {"workflow_slug": 7},
        [
            (
                "UX state workflow_slug must be kebab-case (lowercase letters and "
                "digits separated by single hyphens); found: a number."
            )
        ],
    ),
    (
        "repository-not-string",
        {"repository": ["fixture-app"]},
        ["UX state repository must be a non-empty string; found: a list."],
    ),
    (
        "repository-null",
        {"repository": None},
        ["UX state repository must be a non-empty string; found: null."],
    ),
    (
        "profile-id-not-string-or-null",
        {"profile_id": {"fixture": True}},
        ["UX state profile_id must be null or a non-empty string; found: an object."],
    ),
    (
        "record-root-not-string",
        {"record_root": 5},
        [
            (
                'UX state record_root must be ".dev/ux/fixture-checkout/"; found: a '
                "number."
            )
        ],
    ),
    (
        "record-root-and-slug-not-string",
        {"workflow_slug": None, "record_root": None},
        [
            (
                "UX state workflow_slug must be kebab-case (lowercase letters and "
                "digits separated by single hyphens); found: null."
            ),
            "UX state record_root must be a string; found: null.",
        ],
    ),
    (
        "stage-not-string",
        {"stage": 3},
        [
            (
                "UX state stage must be one of: audit_discovery, structure, visual, "
                "interaction, handoff, complete; found: a number."
            )
        ],
    ),
    (
        "stage-null",
        {"stage": None},
        [
            (
                "UX state stage must be one of: audit_discovery, structure, visual, "
                "interaction, handoff, complete; found: null."
            )
        ],
    ),
    (
        "gates-not-object",
        {"gates": []},
        ["UX state gates must be a JSON object; found: a list."],
    ),
    (
        "gate-value-not-object",
        {"gates.G1": "approved"},
        ['UX state gates.G1 must be a JSON object; found: "approved".'],
    ),
    (
        "gate-status-not-string",
        {"gates.G1.status": False},
        [
            (
                "UX state gates.G1.status must be one of: not_started, in_review, "
                "approved, stale, reopened; found: false."
            )
        ],
    ),
    (
        "approval-record-path-not-string-or-null",
        {"gates.G1.approval_record_path": []},
        [
            (
                "UX state gates.G1.approval_record_path must be null or a string; "
                "found: a list."
            )
        ],
    ),
    (
        "gate-manifest-not-string-or-null",
        {"gates.G1.manifest_sha256": 64},
        [
            (
                "UX state gates.G1.manifest_sha256 must be null or 64 lowercase "
                "hexadecimal characters; found: a number."
            )
        ],
    ),
    (
        "gate-depends-on-not-list",
        {"gates.G1.depends_on": "gate:G1"},
        ['UX state gates.G1.depends_on must be a list; found: "gate:G1".'],
    ),
    (
        "gate-depends-on-entry-not-string",
        {"gates.G1.depends_on": [1]},
        [
            (
                'UX state gates.G1.depends_on[0] must be "gate:G1" to "gate:G4" or '
                '"input:<tag>"; found: a number.'
            )
        ],
    ),
    (
        "pending-decision-not-object-or-null",
        {"blocked_reason": "human_decision_required", "pending_decision": "G1"},
        ['UX state pending_decision must be null or a JSON object; found: "G1".'],
    ),
    (
        "pending-decision-options-not-list",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": "G1",
                "question": "Approve the brief?",
                "options": "approve",
            },
        },
        ['UX state pending_decision.options must be a list; found: "approve".'],
    ),
    (
        "pending-decision-question-not-string",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": "G1",
                "question": 1,
                "options": ["approve", "revise"],
            },
        },
        [
            (
                "UX state pending_decision.question must be a non-empty string; found: "
                "a number."
            )
        ],
    ),
    (
        "pending-decision-gate-not-string",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": 1,
                "question": "Approve the brief?",
                "options": ["approve", "revise"],
            },
        },
        [
            (
                "UX state pending_decision.gate must be one of: G1, G2, G3, G4; found: "
                "a number."
            )
        ],
    ),
    (
        "pending-decision-option-not-string",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": "G1",
                "question": "Approve the brief?",
                "options": [None],
            },
        },
        [
            (
                "UX state pending_decision.options[0] must be a non-empty string; "
                "found: null."
            )
        ],
    ),
    (
        "blocked-reason-not-string",
        {"blocked_reason": ["none"]},
        [
            (
                "UX state blocked_reason must be a member of the shared blocked_reason "
                "vocabulary; found: a list."
            )
        ],
    ),
    (
        "blocked-reason-null",
        {"blocked_reason": None},
        [
            (
                "UX state blocked_reason must be a member of the shared blocked_reason "
                "vocabulary; found: null."
            )
        ],
    ),
    (
        "blocker-detail-not-string-or-null",
        {"blocker_detail": 1},
        [
            (
                "UX state blocker_detail must be null or a non-empty string; found: a "
                "number."
            )
        ],
    ),
    (
        "remaining-questions-not-list",
        {"remaining_questions": "Which width?"},
        ['UX state remaining_questions must be a list; found: "Which width?".'],
    ),
    (
        "remaining-questions-entry-not-string",
        {"remaining_questions": [True]},
        ["UX state remaining_questions[0] must be a non-empty string; found: true."],
    ),
    (
        "target-refs-not-list",
        {"target_refs": None},
        ["UX state target_refs must be a list; found: null."],
    ),
    (
        "target-refs-entry-not-string",
        {"target_refs": [2]},
        ["UX state target_refs[0] must be a non-empty string; found: a number."],
    ),
    (
        "blocking-findings-not-list",
        {"blocking_findings": {"fixture": True}},
        ["UX state blocking_findings must be a list; found: an object."],
    ),
    (
        "blocking-finding-not-object",
        {"blocking_findings": ["F-1"]},
        ['UX state blocking_findings[0] must be a JSON object; found: "F-1".'],
    ),
    (
        "finding-id-not-string",
        {"blocking_findings": [{"id": 1, "gate": "G1", "disposition": "open"}]},
        [
            (
                "UX state blocking_findings[0].id must be a non-empty string; found: a "
                "number."
            )
        ],
    ),
    (
        "finding-gate-not-string",
        {"blocking_findings": [{"id": "F-1", "gate": None, "disposition": "open"}]},
        [
            (
                "UX state blocking_findings[0].gate must be one of: G1, G2, G3, G4; "
                "found: null."
            )
        ],
    ),
    (
        "finding-disposition-not-string",
        {"blocking_findings": [{"id": "F-1", "gate": "G1", "disposition": 1}]},
        [
            (
                "UX state blocking_findings[0].disposition must be one of: open, "
                "resolved, accepted; found: a number."
            )
        ],
    ),
    (
        "next-action-not-string",
        {"next_action": None},
        ["UX state next_action must be a non-empty string; found: null."],
    ),
    (
        "last-updated-not-string",
        {"last_updated": 20261231},
        [
            (
                "UX state last_updated must be an ISO 8601 UTC date-time in the form "
                "YYYY-MM-DDThh:mm:ssZ; found: a number."
            )
        ],
    ),
    (
        "fixture-not-bool",
        {"fixture": "true"},
        ['UX state fixture must be a boolean; found: "true".'],
    ),
)


@pytest.mark.parametrize(
    ("row_id", "edits", "expected"), TYPE_MISMATCH, ids=row_ids(TYPE_MISMATCH)
)
def test_type_mismatch(row_id: str, edits: Edits, expected: list[str]) -> None:
    """A value of the wrong JSON type is reported with the key."""
    # Arrange
    text = state_text(edits)

    # Act
    errors = validate_ux_state_text(text)

    # Assert
    assert errors == expected, row_id
