"""The parallel-planner validator tolerates ``planner_worktrees`` records (issue #1298).

The parallel planner records its preparation worktrees in an optional
``planner_worktrees`` list of its checkpoint, and the Claude removal gates read
those records. The validator states no rule for the key, so its error list must
be the same with and without it, for a valid and for an invalid checkpoint.
"""

from __future__ import annotations

import json

import pytest

from scripts.dev_tools.validate_parallel_planner_state import (
    validate_parallel_planner_state_text,
)
from tests.scripts.dev_tools.parallel_planner_state_builders import (
    build_valid_planner_state,
)

NAMED_RECORD: dict[str, object] = {
    "branch": "replan/item-a",
    "purpose": "preparation",
    "preparation_status": "prepared",
    "feature_folder": ".dev/active/item-a",
    "item_branch": "feature/item-a",
    "recorded_at": "2027-01-01T00:00:00Z",
}
DETACHED_RECORD: dict[str, object] = {
    "branch": None,
    "path": ".claude/worktrees/plan-a",
    "purpose": "preparation",
    "preparation_status": "in_progress",
    "feature_folder": ".dev/active/item-a",
    "recorded_at": "2027-01-01T00:00:00Z",
}


@pytest.mark.parametrize(
    "records",
    [[NAMED_RECORD], [DETACHED_RECORD], [NAMED_RECORD, DETACHED_RECORD]],
    ids=["named", "detached", "both"],
)
@pytest.mark.parametrize("valid", [True, False], ids=["valid-state", "invalid-state"])
def test_planner_worktrees_key_does_not_change_errors(
    records: list[dict[str, object]], valid: bool
) -> None:
    """The error list is equal with and without the key, and matches the state."""

    # Arrange: an invalid state lacks the required items list.
    state = build_valid_planner_state()
    if not valid:
        del state["items"]
    expected = validate_parallel_planner_state_text(json.dumps(state))
    assert (expected == []) is valid

    # Act
    actual = validate_parallel_planner_state_text(
        json.dumps({**state, "planner_worktrees": records})
    )

    # Assert
    assert actual == expected
