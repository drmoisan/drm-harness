"""Unit tests for the G14 requirement-test-inventory plan-gate rule (issue #1332).

Every case builds its plan text in memory and compares whole finding strings.
The TypeScript twin `extensions/drm-harness/test/lib/validate/
plan-gate-inventory.test.ts` holds the same case names and input texts.
"""

from __future__ import annotations

from pathlib import Path
from typing import TYPE_CHECKING

import pytest

import scripts.dev_tools.validate_orchestration_artifacts as validator
from scripts.dev_tools.plan_gate_discrimination import (
    PlanGateReport,
    evaluate_plan_gates,
)
from scripts.dev_tools.plan_gate_inventory import evaluate_inventory_gates
from tests.scripts.dev_tools.validate_orchestration_artifacts_test_support import (
    build_read_text_stub,
)

if TYPE_CHECKING:
    from collections.abc import Mapping

_HEADING = "## Requirement Test Inventory"
# Six physical lines: the heading is line 6, and P1-T1 and P1-T2 are known.
_PREFIX = (
    "### Phase 1 — Work\n\n- [ ] [P1-T1] Do the work.\n"
    "- [ ] [P1-T2] Do more work.\n\n"
)
_VALID_ROW = "- R-001 | Rule one | P1-T1 | TEST: test_a.py test_one"
_BAD_ROW = "- not a row"


def _plan(*lines: str) -> str:
    """Return a plan whose inventory holds `lines`, the first one on line 8."""

    return f"{_PREFIX}{_HEADING}\n\n" + "\n".join(lines) + "\n"


# Typed so that the case tables below have fully known types.
_NONE: list[str] = []


def _cases(names: str, table: Mapping[str, object]) -> pytest.MarkDecorator:
    """Return a parametrize mark whose case IDs are the keys of `table`."""

    return pytest.mark.parametrize(names, list(table.values()), ids=list(table))


def _no_row(line: int) -> str:
    """Return the expected finding for a section with no row."""

    return (
        f"Line {line}: section `## Requirement Test Inventory` carries no row; "
        "add one row per testable requirement of the spec."
    )


def _at(line: int, detail: str) -> str:
    """Return an expected row finding for a physical line."""

    return f"Line {line}: requirement test inventory {detail}"


def _malformed(line: int) -> str:
    """Return the expected finding for a malformed row."""

    return _at(
        line,
        "bullet is not a well-formed row; write `- R-001 | <requirement> | P1-T1 "
        "| TEST: <named test>`, or end the row with `NO-TEST: <reason and "
        "evidence>`.",
    )


def _duplicate(line: int) -> str:
    """Return the expected finding for a repeated `R-001`."""

    detail = "is already used by an earlier row; give each row a unique ID."
    return _at(line, f"ID `R-001` {detail}")


def _placeholder(line: int, prefix: str) -> str:
    """Return the expected finding for a blank or placeholder `R-001` value."""

    detail = "name the test, or state the reason and its evidence."
    return _at(
        line, f"row `R-001` has a blank or placeholder `{prefix}` value; {detail}"
    )


def _unknown(line: int, task_id: str) -> str:
    """Return the expected finding for an undefined task ID of `R-001`."""

    detail = "which is not a task line of this plan; name an existing task."
    return _at(line, f"row `R-001` names task `{task_id}`, {detail}")


def _findings(text: str) -> list[str]:
    """Return the Blocking findings G14 reports for `text`."""

    report = PlanGateReport()
    evaluate_inventory_gates(report, text)
    return report.blocking


def test_g14_ignores_fenced_heading() -> None:
    """A fenced inventory heading opens no section."""

    text = f"{_PREFIX}```text\n{_HEADING}\n{_BAD_ROW}\n```\n{_BAD_ROW}\n"

    assert _findings(text) == []


def test_g14_ignores_fenced_row() -> None:
    """A fenced row is not evaluated and does not count as a row."""

    text = _plan("```text", _BAD_ROW, _VALID_ROW, "```")

    assert _findings(text) == [_no_row(6)]


def test_g14_fenced_task_line_is_unknown() -> None:
    """A task line inside a fence does not make its ID known."""

    text = "```text\n- [ ] [P1-T9] Fenced.\n```\n\n" + _plan(
        "- R-001 | Rule | P1-T9 | TEST: test_a"
    )

    assert _findings(text) == [_unknown(12, "P1-T9")]


@_cases("ending", {"crlf": "\r\n", "lf": "\n", "cr": "\r"})
def test_g14_line_endings_give_same_findings(ending: str) -> None:
    """Each line ending gives the same findings and line numbers."""

    text = _plan(_VALID_ROW, _BAD_ROW, "", _HEADING, "").replace("\n", ending)

    assert _findings(text) == [_malformed(9), _no_row(11)]


@_cases(
    "heading",
    {
        "plain": "## Requirement Test Inventory",
        "extra-space": "##   Requirement Test Inventory",
        "tab": "##\tRequirement Test Inventory",
        "trailing-space": "## Requirement Test Inventory  ",
        "trailing-tab": "## Requirement Test Inventory\t",
    },
)
def test_g14_heading_opens_section(heading: str) -> None:
    """Space and tab variants of the heading open a section."""

    assert _findings(f"{heading}\n") == [_no_row(1)]


@_cases(
    "heading",
    {
        "lower-case": "## requirement test inventory",
        "level-one": "# Requirement Test Inventory",
        "level-three": "### Requirement Test Inventory",
        "no-space": "##Requirement Test Inventory",
        "indented": " ## Requirement Test Inventory",
        "trailing-text": "## Requirement Test Inventory (draft)",
    },
)
def test_g14_other_heading_opens_no_section(heading: str) -> None:
    """Any other heading form opens no section."""

    assert _findings(f"{heading}\n\n{_BAD_ROW}\n") == []


@_cases(
    "tail, expected",
    {
        "level-one": (f"# Next\n{_BAD_ROW}\n", _NONE),
        "level-two": (f"## Next\n{_BAD_ROW}\n", _NONE),
        "bare-one": (f"#\n{_BAD_ROW}\n", _NONE),
        "bare-two": (f"##\n{_BAD_ROW}\n", _NONE),
        "tab-after-hash": (f"##\tNext\n{_BAD_ROW}\n", _NONE),
        "end-of-document": (_BAD_ROW, [_malformed(9)]),
    },
)
def test_g14_section_end(tail: str, expected: list[str]) -> None:
    """A level-one or level-two heading, or the document end, ends a section."""

    assert _findings(_plan(_VALID_ROW) + tail) == expected


@_cases(
    "lines, bad_line",
    {
        "level-three": (("### Group",), 9),
        "level-six": (("###### Group",), 9),
        "joined-text": (("##Group",), 9),
        "fenced-level-one": (("```text", "# Fenced", "```"), 11),
        "fenced-level-two": (("```text", "## Fenced", "```"), 11),
    },
)
def test_g14_section_continues(lines: tuple[str, ...], bad_line: int) -> None:
    """A deeper, joined, or fenced heading does not end the section."""

    assert _findings(_plan(*lines, _BAD_ROW)) == [_malformed(bad_line)]


def test_g14_repeated_heading_opens_another_section() -> None:
    """A repeated inventory heading opens a section that is evaluated."""

    text = _plan(_VALID_ROW, "", _HEADING, _BAD_ROW)

    assert _findings(text) == [_malformed(11)]


def test_g14_no_section_gives_no_finding() -> None:
    """A document with no inventory section gives no finding."""

    assert _findings(f"{_PREFIX}## Notes\n\n{_BAD_ROW}\n") == []


@_cases(
    "bullet",
    {
        "dash": "- x",
        "asterisk": "* x",
        "plus": "+ x",
        "space-indented": "  - x",
        "tab-indented": "\t- x",
        "tab-after-marker": "-\tx",
        "bare-marker": "-",
    },
)
def test_g14_bullet_markers(bullet: str) -> None:
    """Every bullet form is evaluated and therefore reported when malformed."""

    assert _findings(_plan(_VALID_ROW, bullet)) == [_malformed(9)]


@_cases(
    "line",
    {
        "joined-marker": "-x | y",
        "prose": "Prose about - rows.",
        "blank": "",
        "deeper-heading": "### Group",
        "html-comment": "<!-- - x -->",
    },
)
def test_g14_ignores_non_bullet_lines(line: str) -> None:
    """A line that is not a bullet is ignored."""

    assert _findings(_plan(_VALID_ROW, line)) == []


def test_g14_evaluates_bullet_in_multiline_comment() -> None:
    """Multi-line comments are not tracked, so a bullet inside is evaluated."""

    assert _findings(_plan(_VALID_ROW, "<!--", _BAD_ROW, "-->")) == [_malformed(10)]


@_cases(
    "text",
    {
        "before": f"{_BAD_ROW}\n\n{_plan(_VALID_ROW)}",
        "after": f"{_plan(_VALID_ROW)}\n## Notes\n\n{_BAD_ROW}\n",
    },
)
def test_g14_ignores_bullet_outside_section(text: str) -> None:
    """A bullet before or after the section is not evaluated."""

    assert _findings(text) == []


@_cases(
    "row",
    {
        "test": "- R-001 | Rule | P1-T1 | TEST: test_a.py test_one",
        "no-test": "- R-001 | Rule | P1-T1 | NO-TEST: model behavior; see replay",
        "preflight-row": "- PF-001 | Rule | P1-T1 | TEST: test_a.py test_one",
        "extra-whitespace": "-  R-001  |\tRule   one |  P1-T1 |  TEST:   test_a  ",
        "pipe-no-space": "- R-001 | a|b | P1-T1 | TEST: test_a",
        "pipe-left-space": "- R-001 | a |b | P1-T1 | TEST: test_a",
        "pipe-right-space": "- R-001 | a| b | P1-T1 | TEST: test_a",
        "tasks-comma": "- R-001 | Rule | P1-T1,P1-T2 | TEST: test_a",
        "tasks-comma-space": "- R-001 | Rule | P1-T1, P1-T2 | TEST: test_a",
        "value-without-space": "- R-001 | Rule | P1-T1 | TEST:test_a",
    },
)
def test_g14_accepts_valid_rows(row: str) -> None:
    """A well-formed row gives no finding."""

    assert _findings(_plan(row)) == []


@_cases(
    "row",
    {
        "indented": " - R-001 | Rule | P1-T1 | TEST: test_a",
        "asterisk": "* R-001 | Rule | P1-T1 | TEST: test_a",
        "plus": "+ R-001 | Rule | P1-T1 | TEST: test_a",
        "dash-tab": "-\tR-001 | Rule | P1-T1 | TEST: test_a",
        "three-fields": "- R-001 | Rule | P1-T1",
        "five-fields": "- R-001 | Rule | P1-T1 | TEST: test_a | more",
        "no-separator": "- R-001 Rule P1-T1 TEST: test_a",
        "empty-id": "-  | Rule | P1-T1 | TEST: test_a",
        "empty-requirement": "- R-001 |  | P1-T1 | TEST: test_a",
        "empty-tasks": "- R-001 | Rule |  | TEST: test_a",
        "empty-coverage": "- R-001 | Rule | P1-T1 | ",
        "id-lower-case": "- r-001 | Rule | P1-T1 | TEST: test_a",
        "id-other-prefix": "- X-001 | Rule | P1-T1 | TEST: test_a",
        "id-no-digits": "- R- | Rule | P1-T1 | TEST: test_a",
        "id-suffix": "- R-001a | Rule | P1-T1 | TEST: test_a",
        "id-non-ascii-digit": "- R-\u0661 | Rule | P1-T1 | TEST: test_a",
        "task-lower-case": "- R-001 | Rule | p1-t1 | TEST: test_a",
        "task-text": "- R-001 | Rule | P1-T1 and P1-T2 | TEST: test_a",
        "task-trailing-comma": "- R-001 | Rule | P1-T1, | TEST: test_a",
        "task-space-before-comma": "- R-001 | Rule | P1-T1 , P1-T2 | TEST: test_a",
        "task-non-ascii-digit": "- R-001 | Rule | P1-T\u0661 | TEST: test_a",
        "coverage-lower-case": "- R-001 | Rule | P1-T1 | test: test_a",
        "coverage-no-colon": "- R-001 | Rule | P1-T1 | TEST test_a",
        "coverage-other": "- R-001 | Rule | P1-T1 | see TEST: test_a",
        "wrapped-row": "- R-001 | Rule | P1-T1 |\n  TEST: test_a",
    },
)
def test_g14_reports_malformed_row(row: str) -> None:
    """A bullet that is not a well-formed row gives one finding at its line."""

    assert _findings(_plan(row)) == [_malformed(8)]


@_cases("lines", {"empty": (), "prose-only": ("Prose only.",)})
def test_g14_reports_section_without_row(lines: tuple[str, ...]) -> None:
    """A section with no bullet is reported at its heading."""

    assert _findings(_plan(*lines)) == [_no_row(6)]


def test_g14_reports_each_empty_section() -> None:
    """Each empty section is reported at its own heading."""

    assert _findings(f"{_HEADING}\n\n{_HEADING}\n## Notes\n") == [
        _no_row(1),
        _no_row(3),
    ]


def test_g14_malformed_bullet_is_not_an_empty_section() -> None:
    """A malformed bullet counts as a row for the no-row check."""

    assert _findings(_plan(_BAD_ROW)) == [_malformed(8)]


def test_g14_malformed_row_is_reported_once() -> None:
    """A malformed row is not checked for its ID, tasks, or value."""

    text = _plan(_VALID_ROW, "- R-001 | Rule | P9-T9 | TEST: TBD | more")

    assert _findings(text) == [_malformed(9)]


@_cases(
    "lines, expected",
    {
        "same-section": ((_VALID_ROW, _VALID_ROW), [_duplicate(9)]),
        "other-section": ((_VALID_ROW, _HEADING, _VALID_ROW), [_duplicate(10)]),
        "three-rows": (
            (_VALID_ROW, _VALID_ROW, _VALID_ROW),
            [_duplicate(9), _duplicate(10)],
        ),
    },
)
def test_g14_reports_duplicate_id(lines: tuple[str, ...], expected: list[str]) -> None:
    """Every later use of an ID is reported, across all inventory sections."""

    assert _findings(_plan(*lines)) == expected


@_cases(
    "first, expected",
    {
        "malformed-first": ("- R-001 | Rule | P1-T1", [_malformed(8)]),
        "leading-zeros": ("- R-1 | Rule | P1-T1 | TEST: test_a", _NONE),
        "other-prefix": ("- PF-001 | Rule | P1-T1 | TEST: test_a", _NONE),
    },
)
def test_g14_distinct_ids_give_no_duplicate(first: str, expected: list[str]) -> None:
    """Different ID texts, and the ID of a malformed row, are not duplicates."""

    assert _findings(_plan(first, _VALID_ROW)) == expected


@_cases(
    "coverage, prefix",
    {
        "blank-test": ("TEST:", "TEST:"),
        "blank-no-test": ("NO-TEST: ", "NO-TEST:"),
        "tbd": ("TEST: TBD", "TEST:"),
        "todo": ("TEST: TODO", "TEST:"),
        "not-applicable": ("NO-TEST: N/A", "NO-TEST:"),
        "none": ("NO-TEST: none", "NO-TEST:"),
        "dash": ("TEST: -", "TEST:"),
        "tbd-lower": ("TEST: tbd", "TEST:"),
        "todo-mixed": ("TEST: ToDo", "TEST:"),
        "not-applicable-lower": ("NO-TEST: n/a", "NO-TEST:"),
        "none-upper": ("NO-TEST: NONE", "NO-TEST:"),
        "angle-token": ("TEST: <named test>", "TEST:"),
        "angle-empty": ("TEST: <>", "TEST:"),
    },
)
def test_g14_reports_placeholder_value(coverage: str, prefix: str) -> None:
    """A blank or placeholder value is reported with its prefix."""

    text = _plan(f"- R-001 | Rule | P1-T1 | {coverage}")

    assert _findings(text) == [_placeholder(8, prefix)]


@_cases(
    "value",
    {
        "word-with-text": "none of the unit tests can observe it",
        "angle-with-text": "test_a <case>",
        "two-angle-tokens": "<a> <b>",
    },
)
def test_g14_accepts_longer_value(value: str) -> None:
    """A longer value that only contains a placeholder is accepted."""

    assert _findings(_plan(f"- R-001 | Rule | P1-T1 | NO-TEST: {value}")) == []


@_cases(
    "lead, tasks, expected",
    {
        "one": ("", "P9-T1", [_unknown(9, "P9-T1")]),
        "repeated": ("", "P9-T1, P9-T1", [_unknown(9, "P9-T1")]),
        "mixed-order": (
            "",
            "P9-T2, P1-T1, P9-T1",
            [_unknown(9, "P9-T2"), _unknown(9, "P9-T1")],
        ),
        "indented-task-line": (
            "  - [ ] [P9-T1] Indented.",
            "P9-T1",
            [_unknown(9, "P9-T1")],
        ),
        "prose-mention": ("See [P9-T1] for more.", "P9-T1", [_unknown(9, "P9-T1")]),
    },
)
def test_g14_reports_unknown_task(lead: str, tasks: str, expected: list[str]) -> None:
    """Each distinct unknown task ID is reported once, in field order."""

    text = f"{lead}\n" + _plan(f"- R-001 | Rule | {tasks} | TEST: test_a")

    assert _findings(text) == expected


@_cases(
    "before, after",
    {
        "before-section": ("- [ ] [P9-T1] Task.\n", ""),
        "after-section": ("", "## Notes\n- [ ] [P9-T1] Task.\n"),
        "checked-lower": ("- [x] [P9-T1] Task.\n", ""),
        "checked-upper": ("- [X] [P9-T1] Task.\n", ""),
    },
)
def test_g14_known_task_lines(before: str, after: str) -> None:
    """A task line anywhere in the plan makes its ID known."""

    row = "- R-001 | Rule | P9-T1 | TEST: test_a"

    assert _findings(before + _plan(row) + after) == []


def test_g14_uses_physical_line_numbers() -> None:
    """Fenced and blank lines count toward the reported line number."""

    text = _plan(_VALID_ROW, "", "```text", "fenced", "```", "", _BAD_ROW)

    assert _findings(text) == [_malformed(14)]


def test_g14_findings_follow_line_order() -> None:
    """Findings of several rows and sections appear in line order."""

    text = _plan(
        "- R-001 | Rule | P9-T1 | TEST: test_a",
        _BAD_ROW,
        "- R-001 | Rule | P1-T1 | TEST: test_a",
        _HEADING,
        _HEADING,
        "- R-001 | Rule | P1-T1 | TEST: TBD",
    )

    assert _findings(text) == [
        _unknown(8, "P9-T1"),
        _malformed(9),
        _duplicate(10),
        _no_row(11),
        _duplicate(13),
        _placeholder(13, "TEST:"),
    ]


def test_g14_findings_order_within_row() -> None:
    """One row reports duplicate ID, unknown task, then placeholder value."""

    text = _plan(_VALID_ROW, "- R-001 | Rule | P9-T1 | NO-TEST: TBD")

    assert _findings(text) == [
        _duplicate(9),
        _unknown(9, "P9-T1"),
        _placeholder(9, "NO-TEST:"),
    ]


def test_g14_adds_no_warning() -> None:
    """Every G14 finding is Blocking; the warning channel stays empty."""

    report = PlanGateReport()

    evaluate_inventory_gates(report, _plan(_BAD_ROW, _VALID_ROW, _VALID_ROW))

    assert report.blocking == [_malformed(8), _duplicate(10)]
    assert report.warnings == []


def test_evaluate_plan_gates_reports_g14_without_context() -> None:
    """The plan evaluation reports G14 when no repository context is given."""

    assert evaluate_plan_gates(_plan(_BAD_ROW)).blocking == [_malformed(8)]


def test_evaluate_plan_gates_reports_g14_with_context() -> None:
    """The plan evaluation reports G14 when a repository context is given."""

    # The plan states no command, so no rule queries the repository.
    context = validator.build_plan_gate_context(Path("/workspace"))

    report = evaluate_plan_gates(_plan(_BAD_ROW), context=context)

    assert report.blocking == [_malformed(8)]


def test_g14_findings_follow_document_gates() -> None:
    """G14 findings follow those of G11, G12, and G13."""

    filler = "\n" * 250
    text = _plan(_BAD_ROW) + f"## Notes\nSee line 26 and a1b2c3d4.\n{filler}"

    blocking = evaluate_plan_gates(text).blocking

    assert [finding.split("`")[0] for finding in blocking[:3]] == [
        "Line 10: line-number citation ",
        "Line 10: commit-SHA citation ",
        "Line 1: plan size ",
    ]
    assert blocking[3:] == [_malformed(8)]


def test_cli_rejects_plan_with_g14_finding(
    monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    """The CLI exits 1 and prints a G14 finding on standard error."""

    monkeypatch.setattr(validator, "_read_text", build_read_text_stub(_plan(_BAD_ROW)))

    assert validator.main(["plan", "ignored.md"]) == 1
    assert capsys.readouterr().err == f"{_malformed(8)}\n"


def test_cli_accepts_plan_without_inventory(monkeypatch: pytest.MonkeyPatch) -> None:
    """The CLI accepts a plan that carries no inventory section."""

    monkeypatch.setattr(validator, "_read_text", build_read_text_stub(_PREFIX))

    assert validator.main(["plan", "ignored.md"]) == 0
