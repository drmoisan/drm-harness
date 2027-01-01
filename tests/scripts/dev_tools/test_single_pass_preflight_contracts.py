"""Contract tests for single-pass preflight and remediation mode (issue #964).

These tests pin the contract text across the Claude, Codex, and Copilot
surfaces: the single-pass preflight rules and line formats, the at-most-one
return rule, the removal of loop mandates, the research and plan pre-mortem,
the final-phase self-review, the pre-feature-review self-review check, the
`Remediation-Mode:` definition, and the Copilot bundle copies. Every search
runs on whitespace-collapsed text so wrapped Markdown does not break it.
"""

from __future__ import annotations

import re
from pathlib import Path

import pytest

_REPO_ROOT = Path(__file__).resolve().parents[3]
_GB = "extensions/drm-harness/resources/customizations"
_FT = "extensions/drm-harness/resources/feature-templates"
_CONTRACTS = (
    ".claude/skills/atomic-plan-contract/SKILL.md",
    ".agents/skills/atomic-plan-contract/SKILL.md",
)
_RESOURCES = "extensions/drm-harness/resources"
_CONTRACT_COPIES = (
    *_CONTRACTS,
    f"{_RESOURCES}/claude-customizations/.claude/skills/atomic-plan-contract/SKILL.md",
    f"{_RESOURCES}/codex-and-agents-customizations/.agents/skills/"
    "atomic-plan-contract/SKILL.md",
)
_PREFLIGHT_SURFACES = (
    *_CONTRACTS,
    ".claude/agents/atomic-executor.md",
    ".claude/agents/atomic-planner.md",
)
_LINE_FORMATS = (
    "PREFLIGHT-FIX: <task id or heading> | <defect class> | <change made>",
    "PREFLIGHT-DEFECT: <task id or heading> | <defect class> | <required change>",
    "preflight-fix-record: <path>",
)
_DIRECTIVE_SENTENCE = (
    "The preflight directive belongs in the delegation prompt, never in a plan file."
)
_LABELS = (
    "Review checklists",
    "Coverage",
    "Mirror parity",
    "File size",
    "Test isolation",
    "CI-only behavior",
    "Evidence",
)
_RESEARCH_SURFACES = (
    ".claude/agents/task-researcher.md",
    ".claude/skills/research-issue/SKILL.md",
    ".agents/skills/research-issue/SKILL.md",
    ".github/agents/task-researcher.agent.md",
)
_TEMPLATES = ("bug", "feature", "refactor")
_REMEDIATION_SURFACES = (
    ".claude/skills/orchestrate/SKILL.md",
    ".claude/agents/orchestrator.md",
    ".claude/skills/remediation-handoff-atomic-planner/SKILL.md",
    ".agents/skills/remediation-handoff-atomic-planner/SKILL.md",
    ".codex/prompts/feature-review-remediate.md",
)
_COPILOT_BASE_EDITED = (
    ".github/agents/atomic_executor.agent.md",
    ".github/agents/atomic_planning.agent.md",
    ".github/agents/task-researcher.agent.md",
    ".github/agents/orchestrator.agent.md",
    ".github/prompts/generate-atomic-plan.prompt.md",
)
_COPILOT_LANGUAGE_EXECUTORS = tuple(
    f".github/agents/{lang}-atomic-executor.agent.md"
    for lang in ("csharp", "powershell", "python")
)
_COPILOT_LANGUAGE_AGENTS = (
    *(
        f".github/agents/{lang}-{role}.agent.md"
        for lang in ("csharp", "powershell", "python")
        for role in ("atomic-planning", "orchestrator")
    ),
    ".github/agents/csharp-typed-engineer.agent.md",
    ".github/agents/powershell-typed-engineer.agent.md",
)
_ROUTER_AND_PROMPT_SURFACES = (
    *(
        f"{root}/skills/{lang}-change-budget-router/SKILL.md"
        for root in (".claude", ".agents")
        for lang in ("csharp", "powershell", "python")
    ),
    *(
        f".github/prompts/{name}.prompt.md"
        for name in (
            "orchestrate-work",
            "orchestrate-python-work",
            "orchestrate-powershell-work",
            "orchestrate-csharp-work",
        )
    ),
)
_COPILOT_EDITED = (
    *_COPILOT_BASE_EDITED,
    *_COPILOT_LANGUAGE_EXECUTORS,
    *_COPILOT_LANGUAGE_AGENTS,
)
_LOOP_MANDATES = (
    "validate -> delta -> planner-revise -> validate loop",
    "validate → delta → planner-revise → validate loop",
    "automatically hand off back",
    "Loop requirement:",
    "iterate until final `PREFLIGHT: ALL CLEAR`",
    "preflight validation loop",
    "repeat until `PREFLIGHT: ALL CLEAR`",
    "preflight until `PREFLIGHT: ALL CLEAR`",
)
_WHITESPACE = re.compile(r"\s+")


def _read(relative_path: str) -> str:
    """Return the whitespace-collapsed UTF-8 text of a committed file."""

    text = (_REPO_ROOT / relative_path).read_text(encoding="utf-8")
    return _WHITESPACE.sub(" ", text)


def _lacking(paths: tuple[str, ...], tokens: tuple[str, ...]) -> dict[str, list[str]]:
    """Return, per path, the tokens its text does not contain."""

    result: dict[str, list[str]] = {}
    for path in paths:
        text = _read(path)
        missing = [token for token in tokens if token not in text]
        if missing:
            result[path] = missing
    return result


def test_contract_and_agents_state_single_pass_preflight() -> None:
    """Contracts and Claude agents state the single-pass rules and formats."""

    # Arrange
    tokens = (
        "Review the entire plan in one pass",
        "Trivial defects",
        "Substantive defects",
        *_LINE_FORMATS,
        _DIRECTIVE_SENTENCE,
    )

    # Act
    lacking = _lacking(_PREFLIGHT_SURFACES, tokens)

    # Assert
    assert lacking == {}, f"single-pass preflight text missing: {lacking}"


def test_at_most_one_return_is_stated() -> None:
    """The at-most-one-return rule and its halts are stated where required."""

    # Arrange
    halt = 'blocked_reason: "validator_failed"'

    # Act
    lacking = _lacking(
        (".claude/skills/orchestrate/SKILL.md", ".claude/agents/atomic-planner.md"),
        (halt, "at most once"),
    )
    remediation = _read(".claude/skills/remediation-handoff-atomic-planner/SKILL.md")
    epic_plan = _read(".claude/skills/epic-plan/SKILL.md")

    # Assert
    assert lacking == {}, f"at-most-one-return text missing: {lacking}"
    assert "preflight.iterations > 1" in remediation
    assert "single-pass preflight rule" in epic_plan
    assert "iterating plan revisions until" not in epic_plan


def test_codex_and_copilot_executors_drop_loop_mandates() -> None:
    """The Codex and Copilot executors carry no loop mandate and state single pass.

    The language-specific Copilot executors, planners, orchestrators, and typed
    engineers are checked too, because they repeated the base loop mandates.
    """

    # Arrange
    paths = (
        ".codex/agents/atomic-executor.toml",
        ".github/agents/atomic_executor.agent.md",
        *_COPILOT_LANGUAGE_EXECUTORS,
    )
    copilot_agents = (
        *paths[1:],
        *_COPILOT_LANGUAGE_AGENTS,
        *_ROUTER_AND_PROMPT_SURFACES,
    )

    # Act
    present = {
        path: [
            mandate
            for mandate in _LOOP_MANDATES
            if mandate.lower() in _read(path).lower()
        ]
        for path in (*paths, *copilot_agents)
    }
    lacking = _lacking(
        paths, ("A plan returns to the planner at most once", "PREFLIGHT-DEFECT:")
    )

    # Assert
    assert all(not found for found in present.values()), f"loop mandates: {present}"
    assert lacking == {}, f"single-pass text missing: {lacking}"


def test_feature_research_requires_premortem() -> None:
    """Every research surface requires the pre-mortem and exempts .dev/research/."""

    # Arrange
    tokens = (
        "## Pre-Mortem",
        *(f"`{label}`" for label in _LABELS),
        "One-off research under `.dev/research/` is exempt.",
    )

    # Act
    lacking = _lacking(_RESEARCH_SURFACES, tokens)

    # Assert
    assert lacking == {}, f"research pre-mortem text missing: {lacking}"


def test_plan_templates_carry_premortem_skeleton() -> None:
    """Each plan template has the skeleton and equals its bundled copy."""

    # Arrange
    tokens = ("## Pre-Mortem", *(f"- {label}:" for label in _LABELS))
    paths = tuple(
        f".dev/templates/{kind}/plan.yyyy-MM-ddTHH-mm.md" for kind in _TEMPLATES
    )

    # Act
    lacking = _lacking(paths, tokens)
    differing = [
        kind
        for kind in _TEMPLATES
        if (_REPO_ROOT / f".dev/templates/{kind}/plan.yyyy-MM-ddTHH-mm.md").read_bytes()
        != (_REPO_ROOT / f"{_FT}/{kind}/plan.yyyy-MM-ddTHH-mm.md").read_bytes()
    ]

    # Assert
    assert lacking == {}, f"template skeleton missing: {lacking}"
    assert differing == [], f"bundled templates differ: {differing}"


def test_contract_requires_final_phase_self_review() -> None:
    """Every contract copy requires the final-phase self-review artifact."""

    # Arrange / Act
    lacking = _lacking(
        _CONTRACTS,
        (
            "**Final-phase self-review.**",
            "`<FEATURE>/evidence/qa-gates/self-review.<timestamp>.md`",
            "`resolve_policy_audit_template_asset`",
        ),
    )

    # Assert
    assert lacking == {}, f"self-review requirement missing: {lacking}"


def test_pre_feature_review_commit_starts_with_self_review_check() -> None:
    """The pre-feature-review commit section begins with the self-review check."""

    # Arrange
    text = (_REPO_ROOT / ".claude/skills/orchestrate/SKILL.md").read_text(
        encoding="utf-8"
    )
    start = text.index("## Pre-Feature-Review Commit")
    section = text[start : text.index("\n## ", start + 1)]

    # Act
    first_step = section[section.index("\n1. ") :].split("\n2. ")[0]

    # Assert
    assert "Confirm the self-review" in first_step
    assert "`self-review.*.md`" in first_step
    assert "no FAIL row" in first_step
    assert "proportionate correction" in first_step


def test_remediation_surfaces_define_remediation_mode() -> None:
    """Every remediation surface defines both remediation modes and the rule."""

    # Arrange / Act
    lacking = _lacking(
        _REMEDIATION_SURFACES,
        (
            "Remediation-Mode: proportionate",
            "Remediation-Mode: design",
            "a public interface",
            "BLOCKED at preflight (before [P0-T1])",
        ),
    )

    # Assert
    assert lacking == {}, f"remediation mode text missing: {lacking}"


def test_copilot_bundle_copies_match_canonical() -> None:
    """Each edited Copilot file equals its bundled copy byte for byte."""

    # Arrange / Act
    differing = [
        path
        for path in _COPILOT_EDITED
        if (_REPO_ROOT / path).read_bytes() != (_REPO_ROOT / _GB / path).read_bytes()
    ]

    # Assert
    assert differing == [], f"bundled Copilot copies differ: {differing}"


def test_contract_requires_tests_asserting_changed_existing_behavior() -> None:
    """Every contract copy requires naming tests that assert changed behavior.

    The rule sits inside the design-level section, names the behavior kinds,
    the search, both dispositions, and the self-review obligation.
    """

    # Arrange
    tokens = (
        "**Changed existing behavior names its asserting tests.**",
        "an existing function, script, fixture, or test stub",
        "signature, argv, output, exit status, or the files it writes",
        "searching the test tree for the symbol, the file name, and the asserted "
        "output",
        "unchanged because it is unaffected, or updated, with the reason for the "
        "update",
        "adversarial self-review includes this search",
    )

    # Act
    sections: dict[str, str] = {}
    for path in _CONTRACTS:
        text = _read(path)
        start = text.index("## Design-Level Plan Contract (Mandatory)")
        sections[path] = text[start : text.index(" ## ", start + 1)]
    lacking = {
        path: [token for token in tokens if token not in section]
        for path, section in sections.items()
        if any(token not in section for token in tokens)
    }

    # Assert
    assert lacking == {}, f"changed-behavior rule missing from section: {lacking}"


def test_contract_premortem_test_isolation_states_parallel_gates() -> None:
    """Every contract copy states the parallel gates and names no removed run."""

    # Arrange
    removed = (
        "seeded shuffled",
        "reversed-order run",
        "at least three seeds",
        "file-order run",
        "isolation runs",
    )

    # Act
    lacking = _lacking(
        _CONTRACT_COPIES,
        (
            "one `Invoke-PoshQCParallelTest` run",
            "one `pytest -n auto` run",
            "Jest through its normal parallel workers",
            "re-run only after a fix",
        ),
    )
    # Fold case per copy, so a reintroduced token fails in the copy that holds it.
    offending = {
        path: [token for token in removed if token in _read(path).casefold()]
        for path in _CONTRACT_COPIES
    }

    # Assert
    assert lacking == {}, f"Test isolation definition missing: {lacking}"
    assert not any(offending.values()), f"contract names removed runs: {offending}"


def test_contract_premortem_mirror_parity_requires_brief_update_task() -> None:
    """The contract's Mirror parity label requires a task that updates the brief.

    The obligation sits inside the design-level section of every contract
    copy and names the triggering fact kinds, the four copies, and the bullet.
    """

    # Arrange
    tokens = (
        "The `Mirror parity` bullet also covers the execution-environment brief",
        "adds or renames a CI job, changes a required status context, a tool "
        "route, or a batch-budget rule",
        "includes a task that updates the brief in the same change, in all four "
        "byte-identical copies",
        "the bullet names that task",
    )

    # Act
    lacking: dict[str, list[str]] = {}
    for path in _CONTRACTS:
        text = _read(path)
        start = text.index("## Design-Level Plan Contract (Mandatory)")
        section = text[start : text.index(" ## ", start + 1)]
        missing = [token for token in tokens if token not in section]
        if missing:
            lacking[path] = missing

    # Assert
    assert lacking == {}, f"Mirror parity brief obligation missing: {lacking}"


# Issue #1335: the tier check inside the existing staging step.
_BUNDLES = {
    ".claude": f"{_RESOURCES}/claude-customizations/.claude",
    ".agents": f"{_RESOURCES}/codex-and-agents-customizations/.agents",
}
_STAGING_STEPS = tuple(
    (f"{prefix}/skills/orchestrate/SKILL.md", heading, number, following)
    for root, heading, number, following in (
        (".claude", "## Pre-Feature-Review Commit", 3, "`Agent(commit-message)`"),
        (".agents", "## Pre-Review Commit", 1, "`collect_commit_context`"),
    )
    for prefix in (root, _BUNDLES[root])
)
# Issue #1334 added the phase-gate check as step 2 of the Claude section.
_STEP_COUNTS = {"## Pre-Feature-Review Commit": 6, "## Pre-Review Commit": 5}
# The CLI is not pushed down, so the skill names it without an invocation form;
# test_skill_bundle_contract_repo.py rejects an invocation of an unbundled script.
_TIER_COMMAND = (
    "`scripts.dev_tools.check_quality_tiers` with `--repo-root <worktree>`, "
    "through Poetry in module form"
)


def _section_lines(relative_path: str, heading: str) -> list[str]:
    """Return the lines below a level 2 heading, up to the next one."""

    lines = (_REPO_ROOT / relative_path).read_text(encoding="utf-8").splitlines()
    assert lines.count(heading) == 1, f"{relative_path}: {heading}"
    start = lines.index(heading) + 1
    ends = (i for i in range(start, len(lines)) if lines[i].startswith("## "))
    return lines[start : next(ends, len(lines))]


def _steps(relative_path: str, heading: str) -> dict[int, str]:
    """Return the numbered steps of a section with their continuation lines."""

    steps: dict[int, list[str]] = {}
    current = 0
    for line in _section_lines(relative_path, heading):
        match = re.match(r"(\d+)\. ", line)
        if match:
            current = int(match[1])
            assert current not in steps, f"{relative_path}: duplicate step {current}"
            steps[current] = []
        elif line and not line.startswith(" "):
            current = 0
        if current:
            steps[current].append(line)
    return {number: "\n".join(text) for number, text in steps.items()}


@pytest.mark.parametrize(
    ("path", "heading", "number", "following"), _STAGING_STEPS, ids=str
)
def test_staging_step_runs_tier_check(
    path: str, heading: str, number: int, following: str
) -> None:
    """The staging step alone stages and then runs the tier check."""

    del following
    steps = _steps(path, heading)
    step = _WHITESPACE.sub(" ", steps[number])
    assert 0 <= step.find("`git add -A`") < step.find(_TIER_COMMAND)
    assert "lacks `yaml`" in step
    assert "from the main checkout with an absolute `--repo-root`" in step
    others = [text for key, text in steps.items() if key != number]
    assert not [text for text in others if "check_quality_tiers" in text]


@pytest.mark.parametrize(
    "row",
    [
        "| `quality-tiers.yml` or the script is absent | Skip |",
        "| Exit 0 | Continue to the commit |",
        "| Exit 1 with any of QT002 to QT008 | Correct the manifest, stage it, "
        "and run the check again before the commit |",
        "| Any other failure, including QT009 or an import failure | State it in the "
        "run's final report and continue; CI still runs the check |",
    ],
)
@pytest.mark.parametrize(
    ("path", "heading", "number", "following"), _STAGING_STEPS, ids=str
)
def test_staging_step_states_tier_check_conditions(
    path: str, heading: str, number: int, following: str, row: str
) -> None:
    """The staging step holds each row of the condition table."""

    del following
    step_lines = _steps(path, heading)[number].splitlines()
    assert row in [line.strip() for line in step_lines]


@pytest.mark.parametrize(
    ("path", "heading", "number", "following"), _STAGING_STEPS, ids=str
)
def test_staging_step_numbering_unchanged(
    path: str, heading: str, number: int, following: str
) -> None:
    """The section keeps its step count, and the commit-message step comes next."""

    steps = _steps(path, heading)
    assert list(steps) == list(range(1, _STEP_COUNTS[heading] + 1))
    assert following in steps[number + 1]


# Issue #1335: the two added self-review rows and the removed duplicate paragraph.
_ROWS_HEADING = "## Final-Phase Self-Review Rows (Mandatory)"


def _self_review_row(relative_path: str, label: str) -> str:
    """Return the one self-review row that begins with the label."""

    lines = _section_lines(relative_path, _ROWS_HEADING)
    rows = [line for line in lines if line.startswith(f"- **{label}.**")]
    assert len(rows) == 1, f"{relative_path}: {label}"
    return rows[0]


@pytest.mark.parametrize("path", _CONTRACT_COPIES)
def test_self_review_rows_section_placement(path: str) -> None:
    """The section stands between the headings stated for each runtime."""

    text = (_REPO_ROOT / path).read_text(encoding="utf-8")
    headings = [line for line in text.splitlines() if line.startswith("## ")]
    position = headings.index(_ROWS_HEADING)
    following = (
        "## Planner Adversarial Self-Review (Mandatory)"
        if ".claude/" in path
        else "## Preflight Validation (Planner ↔ Executor)"
    )
    assert headings[position - 1] == "## Expect-Fail Test Tasks"
    assert headings[position + 1] == following


@pytest.mark.parametrize("path", _CONTRACT_COPIES)
def test_superseded_statement_row(path: str) -> None:
    """The row states its triggers, searches, dispositions, and outcomes."""

    row = _self_review_row(path, "Superseded statements")
    fragments = (
        "changes a rule, a default, a command, or the order of a procedure",
        "search the repository for the old wording and for the name of the thing",
        "read the rest of any changed procedure document",
        "as updated, still correct, or out of scope with a reason",
        "A statement that is now false is a FAIL.",
        "The row is N/A when the diff changes none of these.",
    )
    assert [text for text in fragments if text not in row] == []


@pytest.mark.parametrize("path", _CONTRACT_COPIES)
def test_multi_runtime_edge_value_row(path: str) -> None:
    """The row states its trigger, the five values, and its outcomes."""

    row = _self_review_row(path, "Multi-runtime edge values")
    fragments = (
        "implemented in two or more of Python, TypeScript, and PowerShell",
        "null, blank, whitespace-only, case-variant key or value, and non-ASCII text",
        "An omitted value is recorded with a reason.",
        "A missing applicable row is a FAIL.",
        "The row is N/A when no such rule changed.",
    )
    assert [text for text in fragments if text not in row] == []


@pytest.mark.parametrize("path", _CONTRACT_COPIES)
def test_output_summary_paragraph_appears_once(path: str) -> None:
    """The paragraph stays under Phase 0 only, and the lines above the other stay."""

    prefix = "`Output Summary:` is mandatory for each command-step artifact"
    text = (_REPO_ROOT / path).read_text(encoding="utf-8")
    phase_zero = _section_lines(path, "## Phase 0 Requirements")
    clause = _section_lines(path, "## Non-Overridable Evidence Path Clause")
    assert text.count(prefix) == 1
    assert len([line for line in phase_zero if line.startswith(prefix)]) == 1
    assert [line.split(" ")[0:3] for line in clause if line][-3:] == [
        ["For", "short-path/minimal-audit", "plans,"],
        ["-", "baseline", "command-step"],
        ["-", "approved-plan", "checklist"],
    ]
