"""Python and TypeScript parity tests for the G14 rule (issue #1332).

The rows below are duplicated as double-quoted string literals in
`extensions/drm-harness/test/lib/validate/plan-gate-inventory-parity.test.ts`.
Each input text and each expected string must appear verbatim in that file, so
a divergence in either runtime fails here or in the Jest suite.
"""

from __future__ import annotations

import json
import re
from pathlib import Path

import pytest

from scripts.dev_tools.plan_gate_discrimination import PlanGateReport
from scripts.dev_tools.plan_gate_document import BLOCKING_CHANNEL
from scripts.dev_tools.plan_gate_inventory import (
    G14_SEVERITY,
    evaluate_inventory_gates,
)

_REPO_ROOT = Path(__file__).resolve().parents[3]
_EXTENSION = _REPO_ROOT / "extensions" / "drm-harness"
_PY_MODULE = _REPO_ROOT / "scripts" / "dev_tools" / "plan_gate_inventory.py"
_TS_MODULE = _EXTENSION / "src" / "lib" / "validate" / "plan-gate-inventory.ts"
_TS_PARITY_SUITE = (
    _EXTENSION / "test" / "lib" / "validate" / "plan-gate-inventory-parity.test.ts"
)

_ROWS: tuple[tuple[str, str, tuple[str, ...]], ...] = (
    (
        "no-row",
        "## Requirement Test Inventory\n",
        (
            "Line 1: section `## Requirement Test Inventory` carries no row; add "
            "one row per testable requirement of the spec.",
        ),
    ),
    (
        "malformed-row",
        "## Requirement Test Inventory\n- R-001 | Rule | P1-T1\n",
        (
            "Line 2: requirement test inventory bullet is not a well-formed row; "
            "write `- R-001 | <requirement> | P1-T1 | TEST: <named test>`, or end "
            "the row with `NO-TEST: <reason and evidence>`.",
        ),
    ),
    (
        "duplicate-id",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- R-001 | One | P1-T1 | TEST: test_a\n"
        "- R-001 | Two | P1-T1 | TEST: test_b\n",
        (
            "Line 4: requirement test inventory ID `R-001` is already used by an "
            "earlier row; give each row a unique ID.",
        ),
    ),
    (
        "placeholder-test",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- R-002 | One | P1-T1 | TEST: TBD\n",
        (
            "Line 3: requirement test inventory row `R-002` has a blank or "
            "placeholder `TEST:` value; name the test, or state the reason and "
            "its evidence.",
        ),
    ),
    (
        "placeholder-no-test",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- PF-001 | One | P1-T1 | NO-TEST: <reason>\n",
        (
            "Line 3: requirement test inventory row `PF-001` has a blank or "
            "placeholder `NO-TEST:` value; name the test, or state the reason and "
            "its evidence.",
        ),
    ),
    (
        "blank-value",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- R-005 | One | P1-T1 | TEST:\n",
        (
            "Line 3: requirement test inventory row `R-005` has a blank or "
            "placeholder `TEST:` value; name the test, or state the reason and its "
            "evidence.",
        ),
    ),
    (
        "whitespace-value",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- R-006 | One | P1-T1 | TEST:  \t \n",
        (
            "Line 3: requirement test inventory row `R-006` has a blank or "
            "placeholder `TEST:` value; name the test, or state the reason and its "
            "evidence.",
        ),
    ),
    (
        "case-variant-value",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- R-007 | One | P1-T1 | TEST: tbd\n",
        (
            "Line 3: requirement test inventory row `R-007` has a blank or "
            "placeholder `TEST:` value; name the test, or state the reason and its "
            "evidence.",
        ),
    ),
    (
        "non-ascii-id",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- R-١ | One | P1-T1 | TEST: test_a\n",
        (
            "Line 3: requirement test inventory bullet is not a well-formed row; "
            "write `- R-001 | <requirement> | P1-T1 | TEST: <named test>`, or end "
            "the row with `NO-TEST: <reason and evidence>`.",
        ),
    ),
    (
        "unknown-task",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- R-003 | One | P1-T1, P2-T4 | TEST: test_a\n",
        (
            "Line 3: requirement test inventory row `R-003` names task `P2-T4`, "
            "which is not a task line of this plan; name an existing task.",
        ),
    ),
    (
        "apostrophe",
        "## Requirement Test Inventory\n"
        "- R-004 | The plan's rule isn't lost | P3-T1 | TEST: test_it's\n",
        (
            "Line 2: requirement test inventory row `R-004` names task `P3-T1`, "
            "which is not a task line of this plan; name an existing task.",
        ),
    ),
    (
        "finding-order",
        "- [ ] [P1-T1] Do.\n## Requirement Test Inventory\n"
        "- R-001 | One | P1-T1 | TEST: test_a\n"
        "- R-001 | Two | P9-T2, P9-T1 | NO-TEST: none\n"
        "- broken\n## Requirement Test Inventory\n",
        (
            "Line 4: requirement test inventory ID `R-001` is already used by an "
            "earlier row; give each row a unique ID.",
            "Line 4: requirement test inventory row `R-001` names task `P9-T2`, "
            "which is not a task line of this plan; name an existing task.",
            "Line 4: requirement test inventory row `R-001` names task `P9-T1`, "
            "which is not a task line of this plan; name an existing task.",
            "Line 4: requirement test inventory row `R-001` has a blank or "
            "placeholder `NO-TEST:` value; name the test, or state the reason and "
            "its evidence.",
            "Line 5: requirement test inventory bullet is not a well-formed row; "
            "write `- R-001 | <requirement> | P1-T1 | TEST: <named test>`, or end "
            "the row with `NO-TEST: <reason and evidence>`.",
            "Line 6: section `## Requirement Test Inventory` carries no row; add "
            "one row per testable requirement of the spec.",
        ),
    ),
)


@pytest.mark.parametrize(
    ("name", "text", "expected"), _ROWS, ids=[row[0] for row in _ROWS]
)
def test_inventory_gate_messages_match_expected_rows(
    name: str, text: str, expected: tuple[str, ...]
) -> None:
    """Each parity row matches the Python findings for its input text."""

    # Arrange
    report = PlanGateReport()

    # Act
    evaluate_inventory_gates(report, text)

    # Assert
    assert tuple(report.blocking) == expected, f"row {name}: {report.blocking}"


def test_typescript_parity_suite_carries_identical_inputs_and_findings() -> None:
    """The Jest suite holds every row's name, input text, and expected strings."""

    # Arrange: a JSON string literal is also the TypeScript literal of the text.
    suite = _TS_PARITY_SUITE.read_text(encoding="utf-8")
    literals = [
        json.dumps(value, ensure_ascii=False)
        for name, text, expected in _ROWS
        for value in (name, text, *expected)
    ]

    # Act
    missing = [literal for literal in literals if literal not in suite]

    # Assert
    assert missing == [], f"TypeScript parity suite lacks: {missing}"


def test_inventory_gate_severity_is_blocking() -> None:
    """G14 is Blocking in Python and in the TypeScript module."""

    # Arrange
    module = _TS_MODULE.read_text(encoding="utf-8")

    # Act
    match = re.search(r'G14_SEVERITY\s*:\s*string\s*=\s*"([^"]+)"', module)

    # Assert
    assert G14_SEVERITY == BLOCKING_CHANNEL
    assert match is not None, "G14_SEVERITY not declared in the TypeScript module"
    assert match.group(1) == BLOCKING_CHANNEL


def test_inventory_modules_use_no_repr() -> None:
    """Neither module renders a value through a Python representation."""

    # Arrange
    python_source = _PY_MODULE.read_text(encoding="utf-8")
    typescript_source = _TS_MODULE.read_text(encoding="utf-8")

    # Act / Assert
    assert "repr(" not in python_source, "Python module must not call repr("
    assert "!r" not in python_source, "Python module must not use the !r flag"
    assert "pythonRepr" not in typescript_source, "TypeScript must not use pythonRepr"
