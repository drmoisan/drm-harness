"""Unit tests for the risk rule and the `route_decision` completion checks (#1336).

The shared corpus `tests/fixtures/orchestrator_state_route_decision/corpus.json`
pins every result for this module, the TypeScript twin, and the PowerShell twin.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, TypedDict, cast

import pytest

from scripts.dev_tools._orchestrator_state_route_decision import (
    ROUTE_RISK_SIGNALS,
    resolve_route_decision,
    validate_route_decision,
)
from scripts.dev_tools._orchestrator_state_route_gates import (
    FAST_MODE_CHILD_CI_ERROR,
    load_routing_matrix,
)
from scripts.dev_tools.validate_orchestrator_state import (
    validate_orchestrator_state_text,
)
from tests.scripts.dev_tools.validate_orchestrator_state_test_support import (
    build_complete_small_state,
)

_CORPUS_PATH = (
    Path(__file__).resolve().parents[2]
    / "fixtures"
    / "orchestrator_state_route_decision"
    / "corpus.json"
)
# Every case the requirement test inventory names, except the one generated per
# signal, which the test derives from the known names.
_REQUIRED_RESOLVER_CASES = frozenset("""
    all-false all-true signals-null signals-list signals-string signals-empty
    name-missing name-unknown name-whitespace name-non-ascii name-case-variant
    name-zero-width-extra name-zero-width-replace value-string value-case-variant
    value-zero value-one value-null invalid-beside-true
    """.split())
_REQUIRED_COMPLETION_CASES = frozenset("""
    key-absent key-null key-case-variant check-1-list check-1-stops
    selected-route-id-wins selected-path-fallback route-id-null
    route-id-key-case-variant check-2 check-2-with-5-and-6 check-3 route-missing
    route-zero-width check-4 reason-missing reason-zero-width check-5
    selected-zero-width longer-path-allowed check-6-large check-6-case
    escalated-zero-width escalated-null check-7 escalated-large-accepted
    escalated-small-rejected extra-field combined-order
    """.split())


class _ResolverCase(TypedDict):
    """One risk-rule case."""

    id: str
    signals: object
    route: str
    reason: str


class _CompletionCase(TypedDict):
    """One completion-check case."""

    id: str
    checkpoint: dict[str, Any]
    errors: list[str]


class _Corpus(TypedDict):
    """The committed corpus document."""

    omitted_rows: list[dict[str, str]]
    known_signals: list[str]
    resolver_cases: list[_ResolverCase]
    completion_cases: list[_CompletionCase]


_CORPUS = cast("_Corpus", json.loads(_CORPUS_PATH.read_text(encoding="utf-8")))


def _decision(*, cause_unknown: bool, escalated: bool = False) -> dict[str, object]:
    """Return a consistent record whose only possible true signal is the cause."""

    signals: dict[str, object] = dict.fromkeys(ROUTE_RISK_SIGNALS, False)
    signals["cause_unknown"] = cause_unknown
    expected = resolve_route_decision(signals)
    return {
        "signals": signals,
        "route": expected.route,
        "reason": expected.reason,
        "escalated_from": "small" if escalated else None,
    }


@pytest.mark.parametrize(
    "case",
    _CORPUS["resolver_cases"],
    ids=[case["id"] for case in _CORPUS["resolver_cases"]],
)
def test_route_corpus_case(case: _ResolverCase) -> None:
    """The risk rule gives the route and reason of each corpus case."""

    assert resolve_route_decision(case["signals"]) == (case["route"], case["reason"])


@pytest.mark.parametrize(
    "case",
    _CORPUS["completion_cases"],
    ids=[case["id"] for case in _CORPUS["completion_cases"]],
)
def test_route_corpus_case_completion(case: _CompletionCase) -> None:
    """The completion checks give the ordered messages of each corpus case."""

    assert validate_route_decision(case["checkpoint"]) == case["errors"]


def test_route_corpus_has_required_cases_and_omissions() -> None:
    """The corpus holds each required case once and states the omitted rows."""

    # Arrange
    resolver = [case["id"] for case in _CORPUS["resolver_cases"]]
    completion = [case["id"] for case in _CORPUS["completion_cases"]]
    only_each = {f"only-{name}" for name in ROUTE_RISK_SIGNALS}

    # Act / Assert
    assert len(resolver) == len(set(resolver))
    assert len(completion) == len(set(completion))
    assert set(resolver) >= _REQUIRED_RESOLVER_CASES | only_each
    assert set(completion) >= _REQUIRED_COMPLETION_CASES
    assert [row["row"] for row in _CORPUS["omitted_rows"]] == [
        "an object with an empty key",
        "an object with two keys that differ only in case",
    ]
    assert all(row["reason"].strip() for row in _CORPUS["omitted_rows"])


def test_route_known_names() -> None:
    """The module holds exactly the signal names of the corpus."""

    assert list(ROUTE_RISK_SIGNALS) == _CORPUS["known_signals"]


def test_model_policy_signals_are_unchanged() -> None:
    """The route signals are separate from the model-policy signals."""

    complexity = load_routing_matrix()["model_policy"]["complexity"]
    assert [signal["name"] for signal in complexity["signals"]] == [
        "classifier_or_model_logic",
        "auth_or_token_handling",
        "concurrency_or_ordering",
        "cross_module_contract_change",
        "single_file_localized_edit",
        "mechanical_rename_or_move",
        "docs_or_comment_only",
    ]


def test_route_decision_ignored_without_completion() -> None:
    """A malformed record gives no error outside the completion gate."""

    # Arrange
    state = {**build_complete_small_state(), "route_decision": "small"}
    text = json.dumps(state)
    message = "route_decision must be an object."

    # Act
    plain = validate_orchestrator_state_text(text)
    complete = validate_orchestrator_state_text(text, require_complete=True)

    # Assert
    assert not any(message in error for error in plain)
    assert any(message in error for error in complete)


def test_route_decision_errors_follow_child_ci_error() -> None:
    """The route errors come directly after the fast-mode child CI error."""

    # Arrange
    state = {
        **build_complete_small_state(),
        "epic_mode": True,
        "fast_mode": True,
        "completed_steps": None,
        "route_decision": None,
    }

    # Act
    errors = validate_orchestrator_state_text(json.dumps(state), require_complete=True)

    # Assert
    start = errors.index(FAST_MODE_CHILD_CI_ERROR)
    assert errors[start + 1].endswith("route_decision must be an object.")
    assert "missing mandatory phase S3_promotion" in errors[start + 2]


def test_small_route_completion_requires_ci_gate() -> None:
    """A valid small decision does not remove the CI gate or its success path."""

    # Arrange
    state = {
        **build_complete_small_state(),
        "route_decision": _decision(cause_unknown=False),
    }
    gate = {
        "conclusion": "success",
        "head_sha": "head",
        "verified_at": "2026-04-07T10:00:00Z",
    }

    # Act
    without_gate = validate_orchestrator_state_text(
        json.dumps(state), require_complete=True
    )
    with_gate = validate_orchestrator_state_text(
        json.dumps({**state, "ci_gate": gate}), require_complete=True
    )

    # Assert
    assert len(without_gate) == 1
    assert "ci_gate must be an object" in without_gate[0]
    assert with_gate == []


def test_escalated_large_requires_receipts_and_pr_gate() -> None:
    """An escalated item carries the receipt and PR duties of the large route."""

    # Arrange: the small-path evidence of the item, with the escalated route.
    state = {
        **build_complete_small_state(),
        "route_id": "large",
        "path_selected": "large",
        "route_decision": _decision(cause_unknown=True, escalated=True),
    }

    # Act
    errors = validate_orchestrator_state_text(json.dumps(state), require_complete=True)

    # Assert
    assert any("pr_gate must be an object" in error for error in errors)
    for agent in ("task-researcher", "prd-feature", "pr-author"):
        assert f"Checkpoint missing required agent receipt: {agent}" in " ".join(errors)
    assert not any("route_decision" in error for error in errors)
