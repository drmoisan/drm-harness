"""Tests of the ``ux-state`` validator rules (issue #1326, schema S1).

Each ``test_<group>`` is parametrized by row id. The TypeScript port runs the
same groups and ids in ``ux-state-core.test.ts``. The wrong-type rows are in
``test_validate_ux_state_types.py``, and the ``rule`` row data is in
``ux_state_rule_rows.py``.
"""

from __future__ import annotations

import pytest

import scripts.dev_tools._orchestrator_state_blocked_reason as vocabulary
import scripts.dev_tools.validate_ux_state as validator
from scripts.dev_tools.validate_ux_state import validate_ux_state_text
from tests.scripts.dev_tools.ux_state_rule_rows import RULE
from tests.scripts.dev_tools.ux_state_test_support import (
    DELETE,
    Edits,
    Row,
    approved_gate,
    row_ids,
    state_text,
)

VALID: tuple[Row, ...] = (
    ("minimal", {"fixture": DELETE}, []),
    (
        "nullables",
        {
            "profile_id": "web-react",
            "pending_decision": None,
            "blocker_detail": None,
            "remaining_questions": [],
            "target_refs": [],
            "fixture": True,
        },
        [],
    ),
    ("stage-audit_discovery", {"stage": "audit_discovery"}, []),
    ("stage-structure", {"stage": "structure"}, []),
    ("stage-visual", {"stage": "visual"}, []),
    ("stage-interaction", {"stage": "interaction"}, []),
    ("stage-handoff", {"stage": "handoff"}, []),
    (
        "stage-complete",
        {
            "stage": "complete",
            "gates.G1": approved_gate("G1"),
            "gates.G2": approved_gate("G2"),
            "gates.G3": approved_gate("G3"),
            "gates.G4": approved_gate("G4"),
        },
        [],
    ),
    (
        "all-gate-statuses",
        {
            "gates.G1": approved_gate("G1"),
            "gates.G2.status": "in_review",
            "gates.G3.status": "stale",
            "gates.G4.status": "reopened",
        },
        [],
    ),
    (
        "finding-dispositions",
        {
            "blocking_findings": [
                {"id": "F-1", "gate": "G2", "disposition": "open"},
                {"id": "F-2", "gate": "G2", "disposition": "resolved"},
                {"id": "F-3", "gate": "G2", "disposition": "accepted"},
            ]
        },
        [],
    ),
    (
        "human-with-pending",
        {
            "blocked_reason": "human_decision_required",
            "pending_decision": {
                "gate": "G1",
                "question": "Approve the brief?",
                "options": ["approve", "revise"],
            },
        },
        [],
    ),
    ("non-mechanical-null-detail", {"blocked_reason": "external_dependency"}, []),
    (
        "last-updated-fractional-seconds",
        {"last_updated": "2026-12-31T00:00:00.125Z"},
        [],
    ),
    ("last-updated-leap-day", {"last_updated": "2028-02-29T23:59:59Z"}, []),
    ("next-action-no-break-space", {"next_action": "\u00a0"}, []),
)

MISSING_KEY: tuple[Row, ...] = (
    (
        "schema_version",
        {"schema_version": DELETE},
        ["UX state missing required key: schema_version."],
    ),
    (
        "artifact_type",
        {"artifact_type": DELETE},
        ["UX state missing required key: artifact_type."],
    ),
    (
        "workflow_slug",
        {"workflow_slug": DELETE},
        ["UX state missing required key: workflow_slug."],
    ),
    (
        "repository",
        {"repository": DELETE},
        ["UX state missing required key: repository."],
    ),
    (
        "profile_id",
        {"profile_id": DELETE},
        ["UX state missing required key: profile_id."],
    ),
    (
        "record_root",
        {"record_root": DELETE},
        ["UX state missing required key: record_root."],
    ),
    ("stage", {"stage": DELETE}, ["UX state missing required key: stage."]),
    ("gates", {"gates": DELETE}, ["UX state missing required key: gates."]),
    (
        "pending_decision",
        {"pending_decision": DELETE},
        ["UX state missing required key: pending_decision."],
    ),
    (
        "blocked_reason",
        {"blocked_reason": DELETE},
        ["UX state missing required key: blocked_reason."],
    ),
    (
        "blocker_detail",
        {"blocker_detail": DELETE},
        ["UX state missing required key: blocker_detail."],
    ),
    (
        "remaining_questions",
        {"remaining_questions": DELETE},
        ["UX state missing required key: remaining_questions."],
    ),
    (
        "target_refs",
        {"target_refs": DELETE},
        ["UX state missing required key: target_refs."],
    ),
    (
        "blocking_findings",
        {"blocking_findings": DELETE},
        ["UX state missing required key: blocking_findings."],
    ),
    (
        "next_action",
        {"next_action": DELETE},
        ["UX state missing required key: next_action."],
    ),
    (
        "last_updated",
        {"last_updated": DELETE},
        ["UX state missing required key: last_updated."],
    ),
)

GATE_VALUE: tuple[Row, ...] = (
    (
        "status-done",
        {"gates.G1.status": "done"},
        [
            (
                "UX state gates.G1.status must be one of: not_started, in_review, "
                'approved, stale, reopened; found: "done".'
            )
        ],
    ),
    (
        "status-case-variant",
        {"gates.G1.status": "Approved"},
        [
            (
                "UX state gates.G1.status must be one of: not_started, in_review, "
                'approved, stale, reopened; found: "Approved".'
            )
        ],
    ),
    (
        "approved-without-record-path",
        {"gates.G1": approved_gate("G1"), "gates.G1.approval_record_path": None},
        [
            (
                "UX state gates.G1.approval_record_path is required when status is "
                "approved."
            )
        ],
    ),
    (
        "approved-without-manifest",
        {"gates.G1": approved_gate("G1"), "gates.G1.manifest_sha256": None},
        ["UX state gates.G1.manifest_sha256 is required when status is approved."],
    ),
    (
        "record-path-outside-approvals",
        {"gates.G1.approval_record_path": ".dev/ux/fixture-checkout/G1-1.json"},
        [
            (
                "UX state gates.G1.approval_record_path must start with "
                '".dev/ux/fixture-checkout/approvals/"; found: '
                '".dev/ux/fixture-checkout/G1-1.json".'
            )
        ],
    ),
    (
        "manifest-uppercase",
        {"gates.G1.manifest_sha256": "B" * 64},
        [
            (
                "UX state gates.G1.manifest_sha256 must be null or 64 lowercase "
                "hexadecimal characters; found: "
                '"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB".'
            )
        ],
    ),
    (
        "manifest-63-chars",
        {"gates.G1.manifest_sha256": "b" * 63},
        [
            (
                "UX state gates.G1.manifest_sha256 must be null or 64 lowercase "
                "hexadecimal characters; found: "
                '"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb".'
            )
        ],
    ),
    (
        "manifest-trailing-newline",
        {"gates.G1.manifest_sha256": "b" * 64 + "\n"},
        [
            (
                "UX state gates.G1.manifest_sha256 must be null or 64 lowercase "
                "hexadecimal characters; found: "
                '"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb\\n".'
            )
        ],
    ),
    (
        "depends-on-gate-G5",
        {"gates.G1.depends_on": ["gate:G5"]},
        [
            (
                'UX state gates.G1.depends_on[0] must be "gate:G1" to "gate:G4" or '
                '"input:<tag>"; found: "gate:G5".'
            )
        ],
    ),
    (
        "depends-on-empty-input",
        {"gates.G1.depends_on": ["input:"]},
        [
            (
                'UX state gates.G1.depends_on[0] must be "gate:G1" to "gate:G4" or '
                '"input:<tag>"; found: "input:".'
            )
        ],
    ),
    (
        "depends-on-whitespace-input",
        {"gates.G1.depends_on": ["input:brief", "input: "]},
        [
            (
                'UX state gates.G1.depends_on[1] must be "gate:G1" to "gate:G4" or '
                '"input:<tag>"; found: "input: ".'
            )
        ],
    ),
    (
        "missing-status",
        {"gates.G1.status": DELETE},
        ["UX state gates.G1 missing required key: status."],
    ),
    (
        "missing-approval-record-path",
        {"gates.G1.approval_record_path": DELETE},
        ["UX state gates.G1 missing required key: approval_record_path."],
    ),
    (
        "missing-manifest-sha256",
        {"gates.G1.manifest_sha256": DELETE},
        ["UX state gates.G1 missing required key: manifest_sha256."],
    ),
    (
        "missing-depends-on",
        {"gates.G1.depends_on": DELETE},
        ["UX state gates.G1 missing required key: depends_on."],
    ),
)

INVARIANT: tuple[Row, ...] = (
    (
        "I1-gate-order",
        {"gates.G2": approved_gate("G2")},
        ["UX state gates.G2 must not be approved before gates.G1 is approved."],
    ),
    (
        "I2-human-without-pending",
        {"blocked_reason": "human_decision_required"},
        [
            (
                "UX state pending_decision is required when blocked_reason is "
                "human_decision_required."
            )
        ],
    ),
    (
        "I3-mechanical-without-detail",
        {"blocked_reason": "validator_failed"},
        [
            (
                "UX state blocker_detail is required when blocked_reason is the "
                "technical failure validator_failed."
            )
        ],
    ),
    (
        "I4-none-with-pending",
        {
            "pending_decision": {
                "gate": "G1",
                "question": "Approve the brief?",
                "options": ["approve", "revise"],
            }
        },
        ["UX state pending_decision must be null when blocked_reason is none."],
    ),
    (
        "I5-complete-unapproved",
        {"stage": "complete", "gates.G1": approved_gate("G1")},
        ["UX state stage must not be complete before gates.G2 is approved."],
    ),
)

TOLERANCE: tuple[Row, ...] = (
    ("unknown-top-level-key", {"coordinator_note": {"fixture": True}}, []),
)

RENDERING: tuple[Row, ...] = (
    (
        "error-prefix",
        {"stage": DELETE, "next_action": ""},
        [
            "UX state missing required key: stage.",
            'UX state next_action must be a non-empty string; found: "".',
        ],
    ),
    (
        "no-python-repr",
        {"stage": 'it\'s "new"'},
        [
            (
                "UX state stage must be one of: audit_discovery, structure, visual, "
                'interaction, handoff, complete; found: "it\'s \\"new\\"".'
            )
        ],
    ),
    (
        "non-ascii-value",
        {"stage": "r\u00e9vision \u2713"},
        [
            (
                "UX state stage must be one of: audit_discovery, structure, visual, "
                'interaction, handoff, complete; found: "r\xe9vision \u2713".'
            )
        ],
    ),
    (
        "lone-surrogate",
        {"stage": "\ud800"},
        [
            (
                "UX state stage must be one of: audit_discovery, structure, visual, "
                'interaction, handoff, complete; found: "\\ud800".'
            )
        ],
    ),
)

ROOT: tuple[tuple[str, str, list[str]], ...] = (
    ("array-root", "[]", ["UX state root must be a JSON object."]),
    ("string-root", '"ux-state"', ["UX state root must be a JSON object."]),
    ("null-root", "null", ["UX state root must be a JSON object."]),
    ("invalid-json", '{"schema_version": 1,', ["UX state is not valid JSON."]),
    ("empty-text", "", ["UX state is not valid JSON."]),
    ("nan-literal", '{"schema_version": NaN}', ["UX state is not valid JSON."]),
)


@pytest.mark.parametrize(("row_id", "edits", "expected"), VALID, ids=row_ids(VALID))
def test_valid(row_id: str, edits: Edits, expected: list[str]) -> None:
    """A state that meets the contract has no error."""
    # Arrange
    text = state_text(edits)

    # Act
    errors = validate_ux_state_text(text)

    # Assert
    assert errors == expected, row_id


@pytest.mark.parametrize(
    ("row_id", "edits", "expected"), MISSING_KEY, ids=row_ids(MISSING_KEY)
)
def test_missing_key(row_id: str, edits: Edits, expected: list[str]) -> None:
    """An absent required key is named."""
    # Arrange
    text = state_text(edits)

    # Act
    errors = validate_ux_state_text(text)

    # Assert
    assert errors == expected, row_id


@pytest.mark.parametrize(("row_id", "edits", "expected"), RULE, ids=row_ids(RULE))
def test_rule(row_id: str, edits: Edits, expected: list[str]) -> None:
    """A value that breaks its key rule is reported with the key."""
    # Arrange
    text = state_text(edits)

    # Act
    errors = validate_ux_state_text(text)

    # Assert
    assert errors == expected, row_id


@pytest.mark.parametrize(
    ("row_id", "edits", "expected"), GATE_VALUE, ids=row_ids(GATE_VALUE)
)
def test_gate_value(row_id: str, edits: Edits, expected: list[str]) -> None:
    """A gate value that breaks the gate table is reported."""
    # Arrange
    text = state_text(edits)

    # Act
    errors = validate_ux_state_text(text)

    # Assert
    assert errors == expected, row_id


@pytest.mark.parametrize(
    ("row_id", "edits", "expected"), INVARIANT, ids=row_ids(INVARIANT)
)
def test_invariant(row_id: str, edits: Edits, expected: list[str]) -> None:
    """Each cross-field invariant is enforced."""
    # Arrange
    text = state_text(edits)

    # Act
    errors = validate_ux_state_text(text)

    # Assert
    assert errors == expected, row_id


@pytest.mark.parametrize(
    ("row_id", "edits", "expected"), TOLERANCE, ids=row_ids(TOLERANCE)
)
def test_tolerance(row_id: str, edits: Edits, expected: list[str]) -> None:
    """An unknown top-level key is accepted."""
    # Arrange
    text = state_text(edits)

    # Act
    errors = validate_ux_state_text(text)

    # Assert
    assert errors == expected, row_id


@pytest.mark.parametrize(
    ("row_id", "edits", "expected"), RENDERING, ids=row_ids(RENDERING)
)
def test_rendering(row_id: str, edits: Edits, expected: list[str]) -> None:
    """Messages carry the prefix and render values as JSON."""
    # Arrange
    text = state_text(edits)

    # Act
    errors = validate_ux_state_text(text)

    # Assert
    assert errors == expected, row_id


def test_valid_schema_version_one_point_zero() -> None:
    """``valid[schema-version-one-point-zero]``: a JSON number equal to 1 is valid."""
    text = state_text().replace('"schema_version": 1,', '"schema_version": 1.0,')

    errors = validate_ux_state_text(text)

    assert '"schema_version": 1.0,' in text
    assert errors == []


@pytest.mark.parametrize(
    ("row_id", "text", "expected"), ROOT, ids=[row[0] for row in ROOT]
)
def test_root(row_id: str, text: str, expected: list[str]) -> None:
    """Text that is not a JSON object gives exactly one error."""
    errors = validate_ux_state_text(text)

    assert errors == expected, row_id


@pytest.mark.parametrize("name", ["imports-by-identity"])
def test_vocabulary(name: str) -> None:
    """The validator uses the shared vocabulary objects and holds no copy."""
    members = vars(validator)

    assert members["VALID_BLOCKED_REASONS"] is vocabulary.VALID_BLOCKED_REASONS, name
    assert members["classify_blocked_reason"] is vocabulary.classify_blocked_reason


@pytest.mark.parametrize("name", ["module-docstring-states-contract"])
def test_docs(name: str) -> None:
    """The module docstring names every key and every invariant."""
    docstring = validator.__doc__ or ""
    terms = [*validator.REQUIRED_KEYS, "fixture", "I1", "I2", "I3", "I4", "I5", "I6"]

    missing = [term for term in terms if term not in docstring]

    assert missing == [], name
