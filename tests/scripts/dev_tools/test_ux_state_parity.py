"""Shared corpus for the ``ux-state`` validators (issue #1326).

Each file of ``tests/fixtures/ux_state/`` holds a labeled fixture checkpoint and
its ordered expected errors. This suite runs every file through the Python
validator; the TypeScript port reads the same files in
``extensions/drm-harness/test/lib/validate/ux-state-parity.test.ts``, so the two
runtimes must produce byte-identical error strings. A string checkpoint is raw
artifact text, because a JSON round trip would drop ``1.0`` and cannot hold
invalid JSON. Fixtures are read in place; no file is created.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import cast

import pytest

from scripts.dev_tools.validate_ux_state import validate_ux_state_text

REPO_ROOT = Path(__file__).resolve().parents[3]
CORPUS_DIR = REPO_ROOT / "tests" / "fixtures" / "ux_state"

# Floor on corpus size, so a broken glob cannot make the parametrized lane pass
# vacuously.
MINIMUM_CASE_COUNT = 20

# The values on which the two runtimes could differ; each must stay in the corpus.
EDGE_VALUE_CASES: tuple[str, ...] = (
    "accept-next-action-no-break-space",
    "accept-schema-version-one-point-zero",
    "reject-root-empty-text",
    "reject-root-invalid-json",
    "reject-root-nan-literal",
    "reject-root-null",
    "reject-rendering-non-ascii-value",
    "reject-rule-last-updated-impossible-date",
    "reject-rule-next-action-empty",
    "reject-rule-next-action-whitespace",
    "reject-rule-stage-case-variant",
    "reject-rule-workflow-slug-non-ascii",
    "reject-type-mismatch-blocked-reason-null",
    "reject-type-mismatch-repository-null",
)


def corpus_paths() -> list[Path]:
    """Return the committed corpus files in name order."""
    return sorted(CORPUS_DIR.glob("*.json"))


def load_case(path: Path) -> dict[str, object]:
    """Read one corpus file as a JSON object."""
    return cast("dict[str, object]", json.loads(path.read_text(encoding="utf-8")))


def checkpoint_text(case: dict[str, object]) -> str:
    """Return a case's artifact text; a string checkpoint is raw text already."""
    checkpoint = case["checkpoint"]
    return checkpoint if isinstance(checkpoint, str) else json.dumps(checkpoint)


def test_corpus_meets_the_floor() -> None:
    """The corpus holds at least the declared number of cases."""
    count = len(corpus_paths())

    assert count >= MINIMUM_CASE_COUNT, f"expected {MINIMUM_CASE_COUNT}, found {count}"


def test_corpus_holds_the_edge_value_cases() -> None:
    """Every edge-value case is present in the corpus."""
    # Arrange
    stems = {path.stem for path in corpus_paths()}

    # Act
    missing = [name for name in EDGE_VALUE_CASES if name not in stems]

    # Assert
    assert missing == [], missing


@pytest.mark.parametrize("path", corpus_paths(), ids=lambda path: path.stem)
def test_every_corpus_case_is_labeled_fixture(path: Path) -> None:
    """The case, and every object checkpoint in it, is labeled as a fixture."""
    # Arrange / Act
    case = load_case(path)
    checkpoint = case["checkpoint"]

    # Assert
    assert case["fixture"] is True, path.stem
    assert case["name"] == path.stem
    assert case["artifact_type"] == "ux-state"
    if isinstance(checkpoint, dict):
        assert cast("dict[str, object]", checkpoint)["fixture"] is True, path.stem


@pytest.mark.parametrize("path", corpus_paths(), ids=lambda path: path.stem)
def test_validator_reproduces_the_expected_errors(path: Path) -> None:
    """The validator returns exactly the case's expected errors, in order."""
    case = load_case(path)

    errors = validate_ux_state_text(checkpoint_text(case))

    assert errors == case["expected_errors"], path.stem
