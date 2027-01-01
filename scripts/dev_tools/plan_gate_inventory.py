"""Evaluate the document-level plan-gate rule G14.

Purpose:
    Check the rows of a plan's `## Requirement Test Inventory` section (issue
    #1332). G14 reports a section with no row, a bullet that is not a
    well-formed row, a repeated row ID, a task ID that is not a task line of
    the plan, and a blank or placeholder test or reason.

Responsibilities and scope boundaries:
    The rule is document-level and context-free, and a plan without the section
    gives no finding. It cannot detect a requirement that the inventory omits
    or a named test that does not exist; preflight, execution, and feature
    review cover those.

Key invariants:
    Every finding string is byte-identical to the TypeScript twin
    `plan-gate-inventory.ts`. Values are rendered verbatim between backticks,
    never through a Python representation, because that form selects its quote
    character from the value. `PlanGateReport` is imported under
    `TYPE_CHECKING` only, so the runtime import graph stays acyclic.

Side effects:
    None. The module reads no file, clock, environment variable, or git state.
"""

from __future__ import annotations

import re
from typing import TYPE_CHECKING, NamedTuple

from scripts.dev_tools.plan_gate_commands import normalize_plan_whitespace
from scripts.dev_tools.plan_gate_document import (
    BLOCKING_CHANNEL,
    G13_TASK_PATTERN,
    unfenced_lines,
)

if TYPE_CHECKING:
    from scripts.dev_tools.plan_gate_discrimination import PlanGateReport

G14_SEVERITY: str = BLOCKING_CHANNEL

_ROW_PREFIX = "- "
_FIELD_SEPARATOR = " | "
_FIELD_COUNT = 4
_COVERAGE_PREFIXES = ("TEST:", "NO-TEST:")

_SECTION_RE = re.compile(r"^##[ \t]+Requirement Test Inventory[ \t]*$")
_SECTION_END_RE = re.compile(r"^#{1,2}(?:[ \t]|$)")
_BULLET_RE = re.compile(r"^[ \t]*[-*+](?:[ \t]|$)")
_ID_RE = re.compile(r"(?:R|PF)-[0-9]+")
_TASKS_RE = re.compile(r"P[0-9]+-T[0-9]+(?:, ?P[0-9]+-T[0-9]+)*")
_TASK_ID_RE = re.compile(r"P[0-9]+-T[0-9]+")
_TASK_LINE_RE = re.compile(G13_TASK_PATTERN)
# A blank value, a placeholder word, or one angle-bracket token; ASCII case only.
_PLACEHOLDER_RE = re.compile(
    r"(?:|TBD|TODO|N/A|none|-|<[^<>]*>)", re.ASCII | re.IGNORECASE
)


class _InventoryRow(NamedTuple):
    """The checked fields of one well-formed inventory row."""

    row_id: str
    task_ids: list[str]
    prefix: str
    value: str


def _known_task_ids(lines: list[tuple[int, str]]) -> set[str]:
    """Return the ID of every canonical task line among the unfenced lines."""

    known: set[str] = set()
    for _, line in lines:
        match = _TASK_LINE_RE.match(line)
        if match is not None:
            known.update(_TASK_ID_RE.findall(match.group(0)))
    return known


def _parse_row(line: str) -> _InventoryRow | None:
    """Return the fields of a well-formed row, or `None` for any other bullet.

    Normalization collapses adjacent separators, so a row with exactly four
    intended fields, one of them empty, does not split into four fields and is
    malformed. A row with an additional separator can still split into four
    fields; the field checks below then judge it.
    """

    if not line.startswith(_ROW_PREFIX):
        return None
    text = normalize_plan_whitespace(line[len(_ROW_PREFIX) :])
    fields = text.split(_FIELD_SEPARATOR)
    if len(fields) != _FIELD_COUNT:
        return None
    row_id, _, tasks, coverage = fields
    if _ID_RE.fullmatch(row_id) is None or _TASKS_RE.fullmatch(tasks) is None:
        return None
    for prefix in _COVERAGE_PREFIXES:
        if coverage.startswith(prefix):
            value = normalize_plan_whitespace(coverage[len(prefix) :])
            return _InventoryRow(row_id, _TASK_ID_RE.findall(tasks), prefix, value)
    return None


def _no_row_message(line_number: int) -> str:
    """Return the finding for a section that holds no bullet."""

    return (
        f"Line {line_number}: section `## Requirement Test Inventory` carries no "
        "row; add one row per testable requirement of the spec."
    )


def _malformed_row_message(line_number: int) -> str:
    """Return the finding for a bullet that is not a well-formed row."""

    return (
        f"Line {line_number}: requirement test inventory bullet is not a "
        "well-formed row; write `- R-001 | <requirement> | P1-T1 | TEST: <named "
        "test>`, or end the row with `NO-TEST: <reason and evidence>`."
    )


def _row_messages(
    line_number: int, row: _InventoryRow, used_ids: set[str], known_tasks: set[str]
) -> list[str]:
    """Return the findings of one well-formed row, in reporting order.

    Args:
        line_number (int): 1-based physical line number of the row.
        row (_InventoryRow): Parsed fields of the row.
        used_ids (set[str]): IDs of the earlier well-formed rows.
        known_tasks (set[str]): IDs of the plan's canonical task lines.

    Returns:
        list[str]: Duplicate ID, then unknown tasks, then placeholder value.
    """

    start = f"Line {line_number}: requirement test inventory"
    messages: list[str] = []
    if row.row_id in used_ids:
        messages.append(
            f"{start} ID `{row.row_id}` is already used by an earlier row; give "
            "each row a unique ID."
        )
    # A dictionary keeps field order while dropping repeated task IDs.
    for task_id in dict.fromkeys(row.task_ids):
        if task_id not in known_tasks:
            messages.append(
                f"{start} row `{row.row_id}` names task `{task_id}`, which is not "
                "a task line of this plan; name an existing task."
            )
    if _PLACEHOLDER_RE.fullmatch(row.value) is not None:
        messages.append(
            f"{start} row `{row.row_id}` has a blank or placeholder "
            f"`{row.prefix}` value; name the test, or state the reason and its "
            "evidence."
        )
    return messages


def evaluate_inventory_gates(report: PlanGateReport, text: str) -> None:
    """Append every G14 finding for the plan text to the report.

    Args:
        report (PlanGateReport): Accumulating report; findings are appended to
            the channel of `G14_SEVERITY` in line order.
        text (str): Full plan document text.

    Returns:
        None.

    Raises:
        None.

    Side Effects:
        Mutates the channel of `report` that `G14_SEVERITY` selects.
    """

    channel = report.blocking if G14_SEVERITY == BLOCKING_CHANNEL else report.warnings
    lines = unfenced_lines(text)
    known_tasks = _known_task_ids(lines)
    used_ids: set[str] = set()
    in_section = False
    # Heading line of the open section while that section holds no bullet.
    empty_heading: int | None = None

    for line_number, line in lines:
        # A heading of level one or two closes the open section, and an
        # inventory heading opens the next one.
        if _SECTION_END_RE.match(line):
            if empty_heading is not None:
                channel.append(_no_row_message(empty_heading))
            in_section = _SECTION_RE.match(line) is not None
            empty_heading = line_number if in_section else None
            continue
        if not in_section or _BULLET_RE.match(line) is None:
            continue
        empty_heading = None
        row = _parse_row(line)
        if row is None:
            channel.append(_malformed_row_message(line_number))
            continue
        channel.extend(_row_messages(line_number, row, used_ids, known_tasks))
        used_ids.add(row.row_id)

    if empty_heading is not None:
        channel.append(_no_row_message(empty_heading))
