"""Pin the tolerated, unvalidated ``task_trials`` checkpoint key (issue #1337).

The orchestrator main session writes ``task_trials`` only for a run with an
optional task trial. No validator reads the key, so each shape below must leave the
error list equal to the list for the same checkpoint without the key. A control
removes a required key, which proves the validator ran.

The base checkpoint is a committed back-compat fixture read in place; the key is
added in memory. No temporary file is created and no external process is started.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import cast

import pytest

import scripts.dev_tools.validate_orchestrator_state as state_validator

# This file lives at tests/scripts/dev_tools/, three parents below the repo root.
BASE_CHECKPOINT = (
    Path(__file__).resolve().parents[3]
    / "tests"
    / "fixtures"
    / "orchestrator_state_blocked_reason_backcompat"
    / "none.json"
)
KEY = "task_trials"

VALID_OBJECT: object = {
    "parallel_tasks": True,
    "routine_model": False,
    "trial_branches": ["feature/x-7-trial-P1-T1", "feature/x-7-trial-P1-T2"],
    "task_signals": {"P1-T1": {"cause_unknown": False}},
}
SHAPES: dict[str, object] = {
    "valid-object": VALID_OBJECT,
    "null": None,
    "string": "on",
    "non-boolean-flags": {"parallel_tasks": "true", "routine_model": 1},
}


def _checkpoint() -> dict[str, object]:
    """Read the committed back-compat checkpoint.

    Returns:
        dict[str, object]: A fresh parsed copy that the caller may mutate.
    """
    parsed = cast("object", json.loads(BASE_CHECKPOINT.read_text(encoding="utf-8")))
    return cast("dict[str, object]", parsed)


@pytest.mark.parametrize("require_complete", [False, True], ids=["plain", "complete"])
@pytest.mark.parametrize("shape", sorted(SHAPES))
def test_python_validation_ignores_task_trials(
    shape: str, require_complete: bool
) -> None:
    """Validation returns the same error list with and without the key.

    Args:
        shape (str): The name of the value stored under ``task_trials``.
        require_complete (bool): Whether completion is validated too.

    Returns:
        None: The test passes when the lists are equal.
    """
    # Arrange: the same checkpoint without and with the key.
    with_key = _checkpoint() | {KEY: SHAPES[shape]}

    # Act: validate both in the same mode.
    expected = state_validator.validate_orchestrator_state_text(
        json.dumps(_checkpoint()), require_complete=require_complete
    )
    observed = state_validator.validate_orchestrator_state_text(
        json.dumps(with_key), require_complete=require_complete
    )

    # Assert: the key changes nothing, and no error names it.
    assert observed == expected, f"task_trials shape {shape} changed the error list."
    assert KEY not in "\n".join(observed)


def test_control_missing_required_key_is_still_reported_with_task_trials() -> None:
    """Removing a required key is reported, which proves the validator ran.

    Returns:
        None: The test passes when only the missing key is reported.
    """
    # Arrange: a checkpoint with the key present and ``last_updated`` removed.
    checkpoint = _checkpoint() | {KEY: VALID_OBJECT}
    del checkpoint["last_updated"]

    # Act: validate in plain mode.
    errors = state_validator.validate_orchestrator_state_text(json.dumps(checkpoint))

    # Assert: the missing key is named and the tolerated key is not.
    assert "Checkpoint missing required key: last_updated" in errors
    assert KEY not in "\n".join(errors)
