"""Evaluate the document-level plan-gate rule G15.

Purpose:
    Check that each code task of a new plan carries a `Context:` block (issue
    #1336). G15 reports a missing block, a block above the row limit, a block
    without a well-formed `Edit` row, a malformed row, and a repeated block.

Responsibilities and scope boundaries:
    The rule is document-level and context-free, and it applies only to a plan
    whose file stamp is at or after `PLAN_CONTEXT_CUTOFF`. It cannot detect a
    wrong symbol, an incomplete list, or a code task whose task line names no
    code path; preflight covers those.

Key invariants:
    Every finding string is byte-identical to the TypeScript twin
    `plan-gate-context.ts`. `PlanGateReport` is imported under `TYPE_CHECKING`
    only, so the runtime import graph stays acyclic.

Side effects:
    None. The module reads no file, clock, environment variable, or git state.
"""

from __future__ import annotations

import re
from types import MappingProxyType
from typing import TYPE_CHECKING, NamedTuple

from scripts.dev_tools.plan_gate_commands import (
    PLAN_WHITESPACE_CLASS,
    normalize_plan_whitespace,
)
from scripts.dev_tools.plan_gate_document import (
    BLOCKING_CHANNEL,
    G13_TASK_PATTERN,
    INLINE_CODE_PATTERN,
    plan_file_stamp,
    unfenced_lines,
)
from scripts.dev_tools.plan_gate_inventory import PLACEHOLDER_RE

if TYPE_CHECKING:
    from collections.abc import Mapping

    from scripts.dev_tools.plan_gate_discrimination import PlanGateReport

G15_SEVERITY: str = BLOCKING_CHANNEL

CONTEXT_ROW_LIMIT = 6

# One fixed instant, written once per stamp zone. It lies after the commit, so a
# plan that a parallel item writes before this rule merges stays valid.
PLAN_CONTEXT_CUTOFF: Mapping[str, str] = MappingProxyType(
    {
        "America/New_York": "2027-01-02T00-00",
        "UTC": "2027-01-02T05-00",
    }
)

_EDIT_KIND = "Edit"
_PHASE_GATE_TAG = "[phase-gate]"
_EXEMPT_VERBS = frozenset(
    {
        "Read",
        "Verify",
        "Confirm",
        "Inspect",
        "Review",
        "Baseline",
        "Run",
        "Execute",
    }
)

_TASK_RE = re.compile(G13_TASK_PATTERN)
_TASK_ID_RE = re.compile(r"P([0-9]+)-T[0-9]+")
_TAG_RE = re.compile(r"[ \t]*(\[[^\[\]]*\])")
_LETTERS_RE = re.compile(r"[A-Za-z]+")
_HEADING_RE = re.compile(r"^#{1,6}(?:[ \t]|$)")
_HEADER_RE = re.compile(r"  - Context:[ \t]*")
_ROW_RE = re.compile(r"    - (Edit|Match|Test): `([^`]+)` \| `([^`]+)`[ \t]*")
_INLINE_CODE_RE = re.compile(INLINE_CODE_PATTERN)
_WHITESPACE_RE = re.compile(PLAN_WHITESPACE_CLASS)
_CODE_SUFFIX_RE = re.compile(
    r"\.(?:py|ps1|psm1|psd1|ts|tsx|js|cjs|mjs|cs|sh)$", re.ASCII | re.IGNORECASE
)


class _Task(NamedTuple):
    """One canonical task line with the unfenced lines of its window."""

    line_number: int
    task_id: str
    phase: int
    rest: str
    window: list[tuple[int, str]]


def _tasks(text: str) -> list[_Task]:
    """Return every unfenced task line with its window, in source order.

    The window ends at the next task line or the next unfenced heading.
    """

    tasks: list[_Task] = []
    window: list[tuple[int, str]] | None = None
    for line_number, line in unfenced_lines(text):
        task_line = _TASK_RE.match(line)
        task_id = _TASK_ID_RE.search(task_line.group(0)) if task_line else None
        if task_line is not None and task_id is not None:
            window = []
            tasks.append(
                _Task(
                    line_number,
                    task_id.group(0),
                    int(task_id.group(1)),
                    line[task_line.end() :],
                    window,
                )
            )
        elif _HEADING_RE.match(line):
            window = None
        elif window is not None:
            window.append((line_number, line))
    return tasks


def _is_code_task(task: _Task, highest_phase: int) -> bool:
    """Return whether the task must carry a `Context:` block.

    Args:
        task (_Task): Task under judgement.
        highest_phase (int): Highest phase number of the plan's task lines.

    Returns:
        bool: False for phase 0, for the final phase of a plan with a phase 2 or
        higher, for a phase gate, for a task that starts with an exempt verb,
        and for a task line without a code-path span.
    """

    if task.phase == 0 or (highest_phase >= 2 and task.phase == highest_phase):
        return False
    position = 0
    # Consume the bracketed tags that directly follow the task ID.
    while (tag := _TAG_RE.match(task.rest, position)) is not None:
        if tag.group(1) == _PHASE_GATE_TAG:
            return False
        position = tag.end()
    verb = _LETTERS_RE.search(task.rest, position)
    if verb is not None and verb.group(0) in _EXEMPT_VERBS:
        return False
    spans = [span[1:-1] for span in _INLINE_CODE_RE.findall(task.rest)]
    return any(
        _WHITESPACE_RE.search(span) is None and _CODE_SUFFIX_RE.search(span) is not None
        for span in spans
    )


def _row_kind(line: str) -> str | None:
    """Return the kind of a well-formed row, or `None` for any other line."""

    row = _ROW_RE.fullmatch(line)
    if row is None:
        return None
    kind, path, symbol = row.groups()
    if _WHITESPACE_RE.search(path) is not None:
        return None
    # A blank value matches the placeholder pattern as well.
    for value in (path, symbol):
        if PLACEHOLDER_RE.fullmatch(normalize_plan_whitespace(value)) is not None:
            return None
    return kind


def _block_lines(
    window: list[tuple[int, str]], header_index: int
) -> list[tuple[int, str]]:
    """Return the consecutive block lines after the header of a window."""

    block: list[tuple[int, str]] = []
    expected = window[header_index][0] + 1
    for line_number, line in window[header_index + 1 :]:
        # A gap in the numbers is a fenced line, which ends the block.
        if line_number != expected or not line.startswith("    "):
            break
        if not normalize_plan_whitespace(line):
            break
        block.append((line_number, line))
        expected += 1
    return block


def _task_messages(task: _Task) -> list[str]:
    """Return the findings of one code task, in reporting order."""

    headers = [
        index
        for index, (_, line) in enumerate(task.window)
        if _HEADER_RE.fullmatch(line)
    ]
    if not headers:
        return [
            f"Line {task.line_number}: code task `{task.task_id}` carries no "
            "`Context:` block; add one with at least one `Edit` row under the "
            "task line."
        ]

    block = _block_lines(task.window, headers[0])
    kinds = [(line_number, _row_kind(line)) for line_number, line in block]
    start = f"Line {task.window[headers[0]][0]}: `Context:` block of task"
    messages: list[str] = []
    if len(block) > CONTEXT_ROW_LIMIT:
        messages.append(
            f"{start} `{task.task_id}` has {len(block)} rows, above the limit of "
            f"{CONTEXT_ROW_LIMIT}; keep only the rows the task needs."
        )
    if all(kind != _EDIT_KIND for _, kind in kinds):
        messages.append(
            f"{start} `{task.task_id}` has no well-formed `Edit` row; name at "
            "least one symbol the task creates or changes."
        )
    messages.extend(
        f"Line {line_number}: `Context:` row of task `{task.task_id}` is not well "
        "formed; write `- Edit:`, `- Match:`, or `- Test:` indented four spaces, "
        "then a backticked path, a vertical bar, and a backticked symbol."
        for line_number, kind in kinds
        if kind is None
    )
    messages.extend(
        f"Line {task.window[index][0]}: code task `{task.task_id}` repeats the "
        "`Context:` block; keep one block per task."
        for index in headers[1:]
    )
    return messages


def evaluate_context_gates(
    report: PlanGateReport,
    text: str,
    *,
    plan_path: str | None = None,
    cutoff: Mapping[str, str] = PLAN_CONTEXT_CUTOFF,
) -> None:
    """Append every G15 finding for the plan text to the report.

    Args:
        report (PlanGateReport): Accumulating report; findings are appended to
            the channel of `G15_SEVERITY` in source order.
        text (str): Full plan document text.
        plan_path (str | None): Plan-file path, used only to read its stamp.
        cutoff (Mapping[str, str]): Cutoff stamp per zone. Tests inject a pair.

    Returns:
        None. A plan that cannot be shown to be new gives no finding: no path,
        an unrecognized name, a zone without a cutoff entry, or an earlier stamp.

    Raises:
        None.

    Side Effects:
        Mutates the channel of `report` that `G15_SEVERITY` selects.
    """

    stamped = plan_file_stamp(plan_path)
    if stamped is None:
        return
    stamp, zone = stamped
    first_checked = cutoff.get(zone)
    if first_checked is None or stamp < first_checked:
        return

    channel = report.blocking if G15_SEVERITY == BLOCKING_CHANNEL else report.warnings
    tasks = _tasks(text)
    highest_phase = max((task.phase for task in tasks), default=0)
    for task in tasks:
        if _is_code_task(task, highest_phase):
            channel.extend(_task_messages(task))
