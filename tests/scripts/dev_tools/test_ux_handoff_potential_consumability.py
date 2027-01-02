"""Consumability tests for the UX implementation handoff entry (issue #1330).

The golden entry of the synthetic UX fixture passes through the unchanged promotion
code with in-memory fakes, and the fixture run state passes the Python validator.
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import TYPE_CHECKING, cast

import pytest

from scripts.dev_tools.new_active_feature_folder_markdown import (
    get_section as folder_section,
)
from scripts.dev_tools.potential_to_issue import GhResult, promote_potential
from scripts.dev_tools.potential_to_issue_content import (
    get_section as promotion_section,
)
from scripts.dev_tools.validate_ux_state import validate_ux_state_text
from tests.scripts.dev_tools.potential_to_issue_test_support import (
    FakeFileSystem,
    FakeGhClient,
)

if TYPE_CHECKING:
    from collections.abc import Callable

FIXTURE_ROOT = (
    Path(__file__).resolve().parents[3]
    / "tests"
    / "fixtures"
    / "ux_electron_react_sidecar"
)
WORKSPACE = Path("workspace")
ENTRY_PATH = WORKSPACE / ".dev" / "potential" / "2026-12-31-ux-sample-slice-1.md"
# The five section headings that the promotion copies into the issue body.
COPIED_SECTIONS = (
    "Problem / Why",
    "Proposed Behavior",
    "Acceptance Criteria (early draft)",
    "Constraints & Risks",
    "Test Conditions to Consider",
)
SUBSECTIONS = (
    "Approved Scope and Revisions",
    "Approved Artifacts (SHA-256)",
    "Screen, State, and Transition Mapping",
    "Components, Styles, Tokens, and Assets",
    "Platform Boundaries to Preserve",
    "First Bounded Slice",
    "Exclusions",
    "Return-to-Design Conditions",
    "Accepted Uncertainties",
    "Enforcement Limits",
)


def _section(text: str, heading: str) -> str:
    """Return the body below one level-2 heading of the entry.

    Args:
        text (str): The entry text with LF line endings.
        heading (str): The heading text without its marker.

    Returns:
        str: The body without surrounding white space.
    """
    return text.split(f"\n## {heading}\n", 1)[1].split("\n## ", 1)[0].strip()


def test_golden_entry_promotes_with_every_subsection_and_citation() -> None:
    """The promotion keeps the title, each subsection, and each citation."""
    # Arrange
    entry = (FIXTURE_ROOT / "expected" / "ux-sample-slice-1.md").read_text(
        encoding="utf-8"
    )
    filesystem = FakeFileSystem()
    filesystem.files[ENTRY_PATH] = entry
    client = FakeGhClient(
        GhResult(["https://github.com/fixture-owner/fixture-app/issues/4242"], 0)
    )
    emitted: list[str] = []

    # Act
    outcome = promote_potential(
        str(ENTRY_PATH),
        "feature",
        fs=filesystem,
        gh=client,
        workspace=WORKSPACE,
        work_mode="full-feature",
        emit=emitted.append,
    )

    # Assert: the issue carries the feature prefix and the heading of the entry.
    assert outcome.exit_code == 0, emitted
    title, body, label = client.calls[0][1]
    assert title == "Feature: ux-sample-slice-1"
    assert label == "feature"

    # Every copied section reaches the body without a change.
    for heading in COPIED_SECTIONS:
        section = _section(entry, heading)
        assert section, heading
        assert section in body, heading

    # Every subsection is in the entry and in the body, and neither has another one.
    headings = re.findall(r"^### (.+)$", entry, flags=re.MULTILINE)
    assert tuple(headings) == SUBSECTIONS
    for heading in headings:
        assert f"### {heading}\n" in body, heading

    # Each manifest and artifact hash of the copied sections is in the body. The
    # handoff hash is metadata of the entry, so the promotion does not copy it.
    citations = re.findall(r"SHA-256 `([0-9a-f]{64})`", entry)
    assert len(citations) == 14
    for citation in citations:
        assert citation in body, citation

    # The promoted copy names the feature folder that the next step creates.
    assert outcome.destination is not None
    promoted = filesystem.files[outcome.destination]
    status = re.search(r"^- Status: (.+)$", promoted, flags=re.MULTILINE)
    assert status is not None
    assert "/4242-ux-sample-slice-1/ (Issue #4242)" in status.group(1)


def _entry_with_marker_lines(prefix: str) -> str:
    """Return the golden entry with marker lines in two input places.

    Args:
        prefix (str): The text that the writer puts before each ``##`` marker.

    Returns:
        str: The entry whose first slice and first exclusion hold the lines.
    """
    entry = (FIXTURE_ROOT / "expected" / "ux-sample-slice-1.md").read_text(
        encoding="utf-8"
    )
    first_slice = "Read-only list of imports with progress."
    exclusion = "- Removal of an import"
    assert entry.count(first_slice) == 1
    assert entry.count(exclusion) == 1
    slice_lines = [
        first_slice,
        f"{prefix}## Injected",
        f"{prefix}##\tInjected",
        f"{prefix}##",
        "```text",
        f"{prefix}## Fenced",
        "```",
    ]
    return entry.replace(first_slice, "\n".join(slice_lines)).replace(
        exclusion, f"{exclusion}\n  {prefix}## Injected"
    )


@pytest.mark.parametrize(
    "get_section",
    [
        pytest.param(promotion_section, id="promotion"),
        pytest.param(folder_section, id="folder"),
    ],
)
def test_escaped_markers_start_no_section(
    get_section: Callable[[str, str], str],
) -> None:
    """Both steps of the procedure keep the section around escaped markers."""
    # Arrange
    golden = (FIXTURE_ROOT / "expected" / "ux-sample-slice-1.md").read_text(
        encoding="utf-8"
    )
    entry = _entry_with_marker_lines("\\")

    # Act
    behavior = get_section(entry, "Proposed Behavior")
    criteria = get_section(entry, "Acceptance Criteria (early draft)")

    # Assert: the seven subsections and each marker line stay in the section.
    headings = re.findall(r"^### (.+)$", behavior, flags=re.MULTILINE)
    assert tuple(headings) == SUBSECTIONS[:7]
    lines = behavior.split("\n")
    for line in (
        "\\## Injected",
        "\\##\tInjected",
        "\\##",
        "\\## Fenced",
        "  \\## Injected",
    ):
        assert lines.count(line) == 1, line
    assert criteria
    assert criteria == get_section(golden, "Acceptance Criteria (early draft)")


def test_blank_before_a_marker_ends_a_section_for_the_folder_reader() -> None:
    """A leading blank does not protect a marker from the folder reader."""
    # Arrange
    entry = _entry_with_marker_lines(" ")

    # Act
    behavior = folder_section(entry, "Proposed Behavior")

    # Assert: the section ends at the first marker line of the first slice.
    assert "### First Bounded Slice" in behavior
    assert "### Exclusions" not in behavior


def test_fixture_ux_state_validates() -> None:
    """The run state of the fixture is a valid complete ``ux-state`` artifact."""
    # Arrange
    manifest = cast(
        "dict[str, object]",
        json.loads((FIXTURE_ROOT / "fixture-manifest.json").read_text("utf-8")),
    )
    state = cast("dict[str, object]", manifest["ux_state"])

    # Act
    errors = validate_ux_state_text(json.dumps(state))

    # Assert
    assert errors == []
    assert state["stage"] == "complete"
    assert state["fixture"] is True
