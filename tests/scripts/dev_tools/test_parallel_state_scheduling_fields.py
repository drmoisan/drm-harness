"""Unit tests for the scheduling-mode field validators (issue #1294, AC-17).

The functions under test are pure, so each test builds a checkpoint mapping in
memory. The shared corpus in ``tests/fixtures/parallel_state_scheduling/`` pins
the same rules end to end through both validators.
"""

from __future__ import annotations

import pytest

from scripts.dev_tools._parallel_state_records import validate_scheduling_decisions
from scripts.dev_tools._parallel_state_scheduling_fields import (
    VALID_COST_CLASSES,
    VALID_SCHEDULING_MODES,
    hard_reason_rule_applies,
    validate_scheduling_fields,
)

CONTEXT = "Parallel checkpoint"


def hard_overlap_state(**extra: object) -> dict[str, object]:
    """Return a checkpoint with one tolerated overlap that carries a hard reason."""
    state: dict[str, object] = {
        "items": [{"issue_num": 1}, {"issue_num": 2}],
        "conflict_edges": [],
        "tolerated_overlaps": [
            {"a": 1, "b": 2, "reasons": ["shared_surface_overlap"]},
        ],
    }
    state.update(extra)
    return state


HARD_REASON_ERROR = (
    "Parallel checkpoint tolerated_overlaps[0] reasons must not contain a hard "
    "reason; found: ['shared_surface_overlap']."
)


@pytest.mark.parametrize(
    ("state", "expected"),
    [
        ({}, True),
        ({"scheduling_mode": None}, True),
        ({"scheduling_mode": "safety_first"}, True),
        ({"scheduling_mode": "speed_first"}, False),
        ({"scheduling_mode": "fastest"}, False),
    ],
    ids=["absent", "null", "safety-first", "speed-first", "out-of-enum"],
)
def test_hard_reason_rule_applies_only_without_speed_first(
    state: dict[str, object], expected: bool
) -> None:
    """The rule applies when the mode is absent, null, or safety_first."""
    # Act
    applies = hard_reason_rule_applies(state)

    # Assert
    assert applies is expected, state


def test_a_checkpoint_without_the_fields_has_no_error() -> None:
    """Every check is presence-gated."""
    # Arrange
    state: dict[str, object] = {"items": [{"issue_num": 1}], "conflict_edges": []}

    # Act / Assert
    assert validate_scheduling_fields(state, CONTEXT) == []


def test_well_formed_fields_are_accepted() -> None:
    """Every enum member and positive integer is accepted."""
    # Arrange
    state: dict[str, object] = {
        "scheduling_mode": "speed_first",
        "duration_estimates": {
            "remediation_minutes": 1,
            "remediation_source": "default",
        },
        "items": [{"estimated_minutes": 1}, {"estimated_minutes": 134}, {}],
        "conflict_edges": [{"cost_class": member} for member in VALID_COST_CLASSES],
        "tolerated_overlaps": [{"cost_class": "read_only"}, {}],
    }

    # Act / Assert
    assert validate_scheduling_fields(state, CONTEXT) == []


@pytest.mark.parametrize("mode", VALID_SCHEDULING_MODES)
def test_each_scheduling_mode_is_accepted(mode: str) -> None:
    """Both enum members pass."""
    assert validate_scheduling_fields({"scheduling_mode": mode}, CONTEXT) == []


@pytest.mark.parametrize(
    ("value", "rendered"),
    [("fastest", "'fastest'"), (None, "None"), (1, "1"), (True, "True")],
    ids=["unknown", "null", "integer", "boolean"],
)
def test_an_out_of_enum_scheduling_mode_is_rejected(
    value: object, rendered: str
) -> None:
    """A present mode outside the enum, including null, is reported."""
    # Act
    errors = validate_scheduling_fields({"scheduling_mode": value}, CONTEXT)

    # Assert
    assert errors == [
        "Parallel checkpoint scheduling_mode must be one of safety_first, "
        f"speed_first; found: {rendered}."
    ]


@pytest.mark.parametrize("value", [[60], "60", None, 60])
def test_a_duration_estimates_value_that_is_not_an_object_is_rejected(
    value: object,
) -> None:
    """``duration_estimates`` must be a mapping."""
    # Act
    errors = validate_scheduling_fields({"duration_estimates": value}, CONTEXT)

    # Assert
    assert errors == ["Parallel checkpoint duration_estimates must be an object."]


def test_an_empty_duration_estimates_object_is_accepted() -> None:
    """Both nested fields are optional."""
    assert validate_scheduling_fields({"duration_estimates": {}}, CONTEXT) == []


@pytest.mark.parametrize(
    ("value", "rendered"),
    [
        (0, "0"),
        (-5, "-5"),
        (True, "True"),
        (False, "False"),
        ("60", "'60'"),
        (2.5, "2.5"),
        (None, "None"),
    ],
    ids=["zero", "negative", "true", "false", "string", "float", "null"],
)
def test_a_remediation_minutes_below_one_or_not_integer_is_rejected(
    value: object, rendered: str
) -> None:
    """``remediation_minutes`` must be an integer of 1 or more."""
    # Act
    errors = validate_scheduling_fields(
        {"duration_estimates": {"remediation_minutes": value}}, CONTEXT
    )

    # Assert
    assert errors == [
        "Parallel checkpoint duration_estimates.remediation_minutes must be a "
        f"positive integer; found: {rendered}."
    ]


def test_both_duration_errors_are_reported_minutes_first() -> None:
    """A bad minutes value does not hide a bad source."""
    # Act
    errors = validate_scheduling_fields(
        {
            "duration_estimates": {
                "remediation_source": "guess",
                "remediation_minutes": 0,
            }
        },
        CONTEXT,
    )

    # Assert
    assert errors == [
        "Parallel checkpoint duration_estimates.remediation_minutes must be a "
        "positive integer; found: 0.",
        "Parallel checkpoint duration_estimates.remediation_source must be one of "
        "measured, default; found: 'guess'.",
    ]


@pytest.mark.parametrize(
    ("value", "rendered"),
    [(0, "0"), (True, "True"), (12.5, "12.5"), ("30", "'30'")],
    ids=["zero", "boolean", "float", "string"],
)
def test_an_item_estimate_below_one_or_not_integer_is_rejected(
    value: object, rendered: str
) -> None:
    """``items[].estimated_minutes`` must be an integer of 1 or more."""
    # Arrange
    state: dict[str, object] = {
        "items": [{"estimated_minutes": 5}, {"estimated_minutes": value}]
    }

    # Act
    errors = validate_scheduling_fields(state, CONTEXT)

    # Assert
    assert errors == [
        "Parallel checkpoint items[1] estimated_minutes must be a positive "
        f"integer; found: {rendered}."
    ]


def test_malformed_lists_and_entries_are_skipped() -> None:
    """Shapes owned by other validators contribute no field error here."""
    # Arrange
    state: dict[str, object] = {
        "items": [7, "x", None],
        "conflict_edges": "not-a-list",
        "tolerated_overlaps": [3, ["cost_class"]],
    }

    # Act / Assert
    assert validate_scheduling_fields(state, CONTEXT) == []


def test_cost_class_errors_are_reported_edges_first() -> None:
    """An out-of-enum class is reported per entry, edges before overlaps."""
    # Arrange
    state: dict[str, object] = {
        "conflict_edges": [{"cost_class": "mergeable"}, {"cost_class": None}],
        "tolerated_overlaps": [{"cost_class": "free"}],
    }

    # Act
    errors = validate_scheduling_fields(state, CONTEXT)

    # Assert
    assert errors == [
        "Parallel checkpoint conflict_edges[1] cost_class must be one of "
        "read_only, mergeable, remediation; found: None.",
        "Parallel checkpoint tolerated_overlaps[0] cost_class must be one of "
        "read_only, mergeable, remediation; found: 'free'.",
    ]


def test_field_errors_are_reported_in_field_order() -> None:
    """Mode, then duration estimates, then items, then cost classes."""
    # Arrange
    state: dict[str, object] = {
        "conflict_edges": [{"cost_class": "x"}],
        "items": [{"estimated_minutes": 0}],
        "duration_estimates": [],
        "scheduling_mode": "x",
    }

    # Act
    errors = validate_scheduling_fields(state, CONTEXT)

    # Assert
    assert [error.split(" ")[2] for error in errors] == [
        "scheduling_mode",
        "duration_estimates",
        "items[0]",
        "conflict_edges[0]",
    ]


@pytest.mark.parametrize(
    "extra",
    [{}, {"scheduling_mode": "safety_first"}],
    ids=["absent", "safety-first"],
)
def test_a_hard_reason_overlap_is_rejected_without_speed_first(
    extra: dict[str, object],
) -> None:
    """The existing message is kept when the mode is absent or safety_first."""
    # Act
    errors = validate_scheduling_decisions(hard_overlap_state(**extra), {1, 2}, CONTEXT)

    # Assert
    assert errors == [HARD_REASON_ERROR]


def test_a_hard_reason_overlap_is_accepted_under_speed_first() -> None:
    """Under speed_first a priced hard-reason pair may be tolerated."""
    # Arrange
    state = hard_overlap_state(scheduling_mode="speed_first")

    # Act
    errors = validate_scheduling_decisions(state, {1, 2}, CONTEXT)

    # Assert
    assert errors == []


def test_an_unknown_reason_is_still_rejected_under_speed_first() -> None:
    """Only the hard-reason rule is lifted; the reason enum still applies."""
    # Arrange
    state = hard_overlap_state(scheduling_mode="speed_first")
    state["tolerated_overlaps"] = [{"a": 1, "b": 2, "reasons": ["guess"]}]

    # Act
    errors = validate_scheduling_decisions(state, {1, 2}, CONTEXT)

    # Assert
    assert len(errors) == 1
    assert errors[0].startswith(
        "Parallel checkpoint tolerated_overlaps[0] reasons must be a non-empty list"
    ), errors


def test_scheduling_decisions_append_the_field_errors_last() -> None:
    """The dispatch reports the field errors after the existing errors."""
    # Arrange
    state = hard_overlap_state(scheduling_mode="safety_first")
    state["tolerated_overlaps"] = [
        {"a": 1, "b": 2, "reasons": ["shared_surface_overlap"], "cost_class": "x"}
    ]

    # Act
    errors = validate_scheduling_decisions(state, {1, 2}, CONTEXT)

    # Assert
    assert errors == [
        HARD_REASON_ERROR,
        "Parallel checkpoint tolerated_overlaps[0] cost_class must be one of "
        "read_only, mergeable, remediation; found: 'x'.",
    ]
