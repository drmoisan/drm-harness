"""CLI-dispatch tests for the ``ux-state`` artifact type (issue #1326).

The artifact text is injected through the ``_read_text`` seam, so no file is
created. Every payload is a labeled fixture.
"""

from __future__ import annotations

import argparse
from typing import TYPE_CHECKING, cast

import pytest

import scripts.dev_tools.validate_orchestration_artifacts as validator
from tests.scripts.dev_tools.ux_state_test_support import state_text
from tests.scripts.dev_tools.validate_orchestration_artifacts_test_support import (
    build_read_text_stub,
)

if TYPE_CHECKING:
    from collections.abc import Callable

ARTIFACT_TYPE = "ux-state"
ARTIFACT_PATH = "artifacts/orchestration/ux-state.json"


@pytest.mark.parametrize("name", ["valid-fixture-exits-zero"])
def test_dispatch_valid(
    name: str, monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    """A valid artifact exits 0 with the pass message."""
    # Arrange
    monkeypatch.setattr(validator, "_read_text", build_read_text_stub(state_text()))

    # Act
    exit_code = validator.main([ARTIFACT_TYPE, ARTIFACT_PATH])

    # Assert
    captured = capsys.readouterr()
    assert exit_code == 0, name
    assert captured.out == f"ux-state validation passed: {ARTIFACT_PATH}\n"
    assert captured.err == ""


@pytest.mark.parametrize("name", ["invalid-fixture-exits-one"])
def test_dispatch_invalid(
    name: str, monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    """An invalid artifact exits 1 with the validator errors on stderr."""
    # Arrange
    text = state_text({"artifact_type": "orchestrator-state", "next_action": ""})
    monkeypatch.setattr(validator, "_read_text", build_read_text_stub(text))

    # Act
    exit_code = validator.main([ARTIFACT_TYPE, ARTIFACT_PATH])

    # Assert
    captured = capsys.readouterr()
    assert exit_code == 1, name
    assert captured.out == ""
    assert captured.err.splitlines() == [
        'UX state artifact_type must be "ux-state"; found: "orchestrator-state".',
        'UX state next_action must be a non-empty string; found: "".',
    ]


@pytest.mark.parametrize("name", ["unknown-type-still-fails"])
def test_dispatch_unknown_type(name: str, monkeypatch: pytest.MonkeyPatch) -> None:
    """An unregistered type still reaches the unsupported-type fallback."""
    # Arrange: read the private dispatch function through vars(), as the
    # parallel dispatch tests do, to avoid a private-usage finding.
    monkeypatch.setattr(validator, "_read_text", build_read_text_stub(state_text()))
    validate_from_args = cast(
        "Callable[[argparse.Namespace], list[str]]",
        vars(validator)["_validate_from_args"],
    )
    namespace = argparse.Namespace(artifact_type="ux-status-doc", path=ARTIFACT_PATH)

    # Act
    errors = validate_from_args(namespace)

    # Assert
    assert errors == ["Unsupported artifact type: ux-status-doc"], name


@pytest.mark.parametrize("name", ["subparser-takes-only-a-path"])
def test_dispatch_subparser(name: str, capsys: pytest.CaptureFixture[str]) -> None:
    """The subparser accepts a path and rejects the flags of other types."""
    # Arrange
    parser = validator.build_parser()

    # Act
    args = parser.parse_args([ARTIFACT_TYPE, ARTIFACT_PATH])
    with pytest.raises(SystemExit) as raised:
        parser.parse_args([ARTIFACT_TYPE, ARTIFACT_PATH, "--require-complete"])

    # Assert
    assert vars(args) == {"artifact_type": ARTIFACT_TYPE, "path": ARTIFACT_PATH}, name
    assert raised.value.code == 2
    assert "--require-complete" in capsys.readouterr().err
