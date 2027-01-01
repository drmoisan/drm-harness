"""Unit tests for the G15 context-block plan-gate rule (issue #1336).

The shared corpus `tests/fixtures/plan_gate_context/corpus.json` pins every
finding for this module and for the TypeScript twin
`extensions/drm-harness/test/lib/validate/plan-gate-context.test.ts`.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import TypedDict, cast

import pytest

import scripts.dev_tools.validate_orchestration_artifacts as validator
from scripts.dev_tools.plan_gate_context import (
    PLAN_CONTEXT_CUTOFF,
    evaluate_context_gates,
)
from scripts.dev_tools.plan_gate_discrimination import (
    PlanGateReport,
    evaluate_plan_gates,
)
from tests.scripts.dev_tools.validate_orchestration_artifacts_test_support import (
    build_read_text_stub,
)

_CORPUS_PATH = (
    Path(__file__).resolve().parents[2]
    / "fixtures"
    / "plan_gate_context"
    / "corpus.json"
)
# Every case the requirement test inventory names.
_REQUIRED_CASES = frozenset("""
    header-trailing-blank header-wrong-indent block-ends-blank block-ends-fence
    block-ends-indent block-ends-whitespace-only three-kinds row-no-backticks
    kind-case-variant path-space path-nbsp symbol-bar symbol-non-ascii path-blank
    symbol-whitespace-only placeholder-each placeholder-case-variant
    placeholder-padded one-row six-rows no-test-row window-next-task
    window-heading window-fenced exempt-phase-0 exempt-highest-2
    highest-1-checked exempt-phase-gate exempt-second-tag expect-fail-checked
    exempt-verb-each verb-case-variant verb-prefix-word suffix-each suffix-upper
    span-with-space suffix-markdown path-in-sub-bullet test-writing-task
    non-code-malformed missing-block seven-rows no-edit-row empty-block
    two-malformed-rows repeated-header-twice second-block-malformed
    combined-order two-tasks-order ny-before ny-at ny-after utc-before utc-at
    utc-after no-path unrecognized-name
    """.split())
_NEW_PLAN = "plan.2027-01-02T00-00.md"
_TASK = "- [ ] [P1-T1] Add the rule in `src/rule.py`."
_BARE_PLAN = f"### Phase 1 — Work\n{_TASK}\n"
_MISSING = (
    "Line 2: code task `P1-T1` carries no `Context:` block; add one with at "
    "least one `Edit` row under the task line."
)


class _Case(TypedDict):
    """One corpus case."""

    id: str
    plan_path: str | None
    plan_lines: list[str]
    findings: list[str]


def _load_cases() -> list[_Case]:
    """Return the committed corpus cases."""

    corpus = json.loads(_CORPUS_PATH.read_text(encoding="utf-8"))
    return cast("list[_Case]", corpus["cases"])


_CASES = _load_cases()


@pytest.mark.parametrize("case", _CASES, ids=[case["id"] for case in _CASES])
def test_context_corpus_case(case: _Case) -> None:
    """Each corpus plan gives exactly its findings, in order."""

    # Arrange
    report = PlanGateReport()

    # Act
    evaluate_context_gates(
        report, "\n".join(case["plan_lines"]), plan_path=case["plan_path"]
    )

    # Assert
    assert report.blocking == case["findings"]
    assert report.warnings == []


def test_context_corpus_has_required_cases() -> None:
    """The corpus holds each required case once."""

    # Arrange
    names = [case["id"] for case in _CASES]

    # Act / Assert
    assert len(names) == len(set(names))
    assert set(names) >= _REQUIRED_CASES


def test_context_cutoff_values() -> None:
    """The cutoff is one instant, written once per stamp zone."""

    assert dict(PLAN_CONTEXT_CUTOFF) == {
        "America/New_York": "2027-01-02T00-00",
        "UTC": "2027-01-02T05-00",
    }


def test_zone_without_cutoff_gives_no_finding() -> None:
    """A stamp whose zone has no cutoff entry is treated as an existing plan."""

    # Arrange
    report = PlanGateReport()

    # Act
    evaluate_context_gates(
        report,
        _BARE_PLAN,
        plan_path=_NEW_PLAN,
        cutoff={"UTC": "2000-01-01T00-00"},
    )

    # Assert
    assert report == PlanGateReport()


def test_context_findings_are_blocking() -> None:
    """The plan route reports a G15 finding as Blocking, not as a Warning."""

    # Act
    report = evaluate_plan_gates(_BARE_PLAN, plan_path=_NEW_PLAN)

    # Assert
    assert report.blocking == [_MISSING]
    assert report.warnings == []


def test_plan_route_passes_path_and_runs_g15_after_g14() -> None:
    """The evaluator receives the plan path and reports after G14."""

    # Arrange
    text = f"{_BARE_PLAN}## Requirement Test Inventory\n"

    # Act
    new = evaluate_plan_gates(text, plan_path=_NEW_PLAN)
    earlier = evaluate_plan_gates(text, plan_path="plan.2027-01-01T23-59.md")

    # Assert
    assert [line.split(";")[0] for line in new.blocking] == [
        "Line 3: section `## Requirement Test Inventory` carries no row",
        "Line 2: code task `P1-T1` carries no `Context:` block",
    ]
    assert earlier.blocking == new.blocking[:1]


def test_g11_and_g12_apply_inside_context_block() -> None:
    """A line citation and a commit SHA in a block row stay reported."""

    # Arrange
    text = (
        f"{_BARE_PLAN}  - Context:\n"
        "    - Edit: `src/rule.py:12` | `run`\n"
        "    - Match: `src/base.py` | `3f2c9ab41d`\n"
    )

    # Act
    report = evaluate_plan_gates(text, plan_path=_NEW_PLAN)

    # Assert
    assert [line.split("`")[:2] for line in report.blocking] == [
        ["Line 4: line-number citation ", "src/rule.py:12"],
        ["Line 5: commit-SHA citation ", "3f2c9ab41d"],
    ]


@pytest.mark.parametrize(
    ("name", "expected"),
    [(_NEW_PLAN, (1, f"{_MISSING}\n")), ("plan.2027-01-01T23-59.md", (0, ""))],
)
def test_plan_subcommand_reports_g15_for_new_plans_only(
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
    name: str,
    expected: tuple[int, str],
) -> None:
    """The `plan` subcommand passes the path, so the stamp decides."""

    # Arrange
    monkeypatch.setattr(validator, "_read_text", build_read_text_stub(_BARE_PLAN))

    # Act
    exit_code = validator.main(["plan", name])

    # Assert
    assert (exit_code, capsys.readouterr().err) == expected
