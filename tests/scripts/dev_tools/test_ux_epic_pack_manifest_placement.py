"""Placement of the UX files of epic #1325 in the pack manifests (issue #1330).

The completeness tests accept a file that any pack lists. A destination that selects
only the ``core`` pack then misses a UX file listed elsewhere, so this module checks
the pack of each file. ``EXPECTED_PATHS`` is the ``Placement expected list`` of the
epic file inventory of issue #1330: the published path of every UX file that the
epic added. The bundle trees and the manifests are read from disk, and nothing is
written.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import cast

REPO_ROOT = Path(__file__).resolve().parents[3]
RESOURCES = REPO_ROOT / "extensions" / "drm-harness" / "resources"
SURFACES = (
    "claude-customizations",
    "codex-and-agents-customizations",
    "customizations",
)
# These names hold ``-ux-`` inside a segment and do not start with ``ux-``.
INNER_UX_HOOKS = (
    "record-ux-approval.ps1",
    "enforce-ux-write-boundary.ps1",
    "enforce-ux-agent-write-scope.ps1",
    "enforce-ux-approve-typed-invocation.ps1",
    "enforce-orchestration-preimplementation-gate-ux-records.ps1",
)
EXPECTED_PATHS = (
    ".agents/skills/ux-approve/SKILL.md",
    ".agents/skills/ux-approve/references/standard.md",
    ".agents/skills/ux-brief/SKILL.md",
    ".agents/skills/ux-brief/references/standard.md",
    ".agents/skills/ux-design/SKILL.md",
    ".agents/skills/ux-design/references/standard.md",
    ".agents/skills/ux-implementation-handoff/SKILL.md",
    ".agents/skills/ux-implementation-handoff/references/standard.md",
    ".agents/skills/ux-orchestrate/SKILL.md",
    ".agents/skills/ux-orchestrate/references/standard.md",
    ".agents/skills/ux-review/SKILL.md",
    ".agents/skills/ux-review/references/standard.md",
    ".claude/agents/ux-brief-facilitator.md",
    ".claude/agents/ux-designer.md",
    ".claude/agents/ux-reviewer.md",
    ".claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1",
    ".claude/hooks/enforce-ux-agent-write-scope.ps1",
    ".claude/hooks/enforce-ux-approve-typed-invocation.ps1",
    ".claude/hooks/enforce-ux-write-boundary.ps1",
    ".claude/hooks/record-ux-approval.ps1",
    ".claude/hooks/ux-write-boundary-command-scan.ps1",
    ".claude/hooks/ux-write-boundary-command-structure.ps1",
    ".claude/hooks/ux-write-boundary-command-words.ps1",
    ".claude/hooks/ux-write-boundary-command.ps1",
    ".claude/hooks/ux-write-boundary-policy.ps1",
    ".claude/lib/ux-approval/UxApprovalReceipt.psm1",
    ".claude/lib/ux-approval/UxApprovalReceiptLookup.psm1",
    ".claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1",
    ".claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1",
    ".claude/lib/ux-evidence/UxChromeResolution.psm1",
    ".claude/lib/ux-evidence/UxEvidenceCapture.psm1",
    ".claude/lib/ux-evidence/UxPenpotJournal.psm1",
    ".claude/lib/ux-evidence/UxPenpotObservation.psm1",
    ".claude/lib/ux-evidence/penpot-live-check-runbook.md",
    ".claude/lib/ux-evidence/templates/ipc-mock-adapter.ts.template",
    ".claude/lib/ux-evidence/templates/msw-handlers.ts.template",
    ".claude/lib/ux-evidence/templates/preview-guidance.md",
    ".claude/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template",
    ".claude/lib/ux-evidence/templates/storybook-story.tsx.template",
    ".claude/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1",
    ".claude/lib/ux-workflow/UxApprovalRecord.psm1",
    ".claude/lib/ux-workflow/UxApprovalRecordShape.psm1",
    ".claude/lib/ux-workflow/UxBlockedReason.psm1",
    ".claude/lib/ux-workflow/UxCommon.psm1",
    ".claude/lib/ux-workflow/UxGateState.psm1",
    ".claude/lib/ux-workflow/UxHandoffDocument.psm1",
    ".claude/lib/ux-workflow/UxImplementationHandoff.psm1",
    ".claude/lib/ux-workflow/UxManifest.psm1",
    ".claude/lib/ux-workflow/UxProfile.psm1",
    ".claude/lib/ux-workflow/UxResumption.psm1",
    ".claude/lib/ux-workflow/UxWorkflow.psm1",
    ".claude/lib/ux-workflow/profiles/electron-react-sidecar.json",
    ".claude/lib/ux-workflow/profiles/web-react.json",
    ".claude/skills/ux-approve/SKILL.md",
    ".claude/skills/ux-brief/SKILL.md",
    ".claude/skills/ux-design/SKILL.md",
    ".claude/skills/ux-implementation-handoff/SKILL.md",
    ".claude/skills/ux-orchestrate/SKILL.md",
    ".claude/skills/ux-review/SKILL.md",
    ".codex/agents/ux-brief-facilitator-c1.toml",
    ".codex/agents/ux-brief-facilitator-c2.toml",
    ".codex/agents/ux-brief-facilitator-c3-elevated.toml",
    ".codex/agents/ux-brief-facilitator-c3.toml",
    ".codex/agents/ux-brief-facilitator-c4.toml",
    ".codex/agents/ux-brief-facilitator.toml",
    ".codex/agents/ux-designer-c1.toml",
    ".codex/agents/ux-designer-c2.toml",
    ".codex/agents/ux-designer-c3-elevated.toml",
    ".codex/agents/ux-designer-c3.toml",
    ".codex/agents/ux-designer-c4.toml",
    ".codex/agents/ux-designer.toml",
    ".codex/agents/ux-reviewer-c1.toml",
    ".codex/agents/ux-reviewer-c2.toml",
    ".codex/agents/ux-reviewer-c3-elevated.toml",
    ".codex/agents/ux-reviewer-c3.toml",
    ".codex/agents/ux-reviewer-c4.toml",
    ".codex/agents/ux-reviewer.toml",
    ".codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1",
    ".codex/hooks/enforce-ux-write-boundary.ps1",
    ".codex/hooks/record-ux-approval.ps1",
    ".codex/hooks/ux-write-boundary-command-scan.ps1",
    ".codex/hooks/ux-write-boundary-command-structure.ps1",
    ".codex/hooks/ux-write-boundary-command-words.ps1",
    ".codex/hooks/ux-write-boundary-command.ps1",
    ".codex/hooks/ux-write-boundary-policy.ps1",
    ".codex/lib/ux-approval/UxApprovalReceipt.psm1",
    ".codex/lib/ux-approval/UxApprovalReceiptLookup.psm1",
    ".codex/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1",
    ".codex/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1",
    ".codex/lib/ux-evidence/UxChromeResolution.psm1",
    ".codex/lib/ux-evidence/UxEvidenceCapture.psm1",
    ".codex/lib/ux-evidence/UxPenpotJournal.psm1",
    ".codex/lib/ux-evidence/UxPenpotObservation.psm1",
    ".codex/lib/ux-evidence/penpot-live-check-runbook.md",
    ".codex/lib/ux-evidence/templates/ipc-mock-adapter.ts.template",
    ".codex/lib/ux-evidence/templates/msw-handlers.ts.template",
    ".codex/lib/ux-evidence/templates/preview-guidance.md",
    ".codex/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template",
    ".codex/lib/ux-evidence/templates/storybook-story.tsx.template",
    ".codex/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1",
    ".codex/lib/ux-workflow/UxApprovalRecord.psm1",
    ".codex/lib/ux-workflow/UxApprovalRecordShape.psm1",
    ".codex/lib/ux-workflow/UxBlockedReason.psm1",
    ".codex/lib/ux-workflow/UxCommon.psm1",
    ".codex/lib/ux-workflow/UxGateState.psm1",
    ".codex/lib/ux-workflow/UxHandoffDocument.psm1",
    ".codex/lib/ux-workflow/UxImplementationHandoff.psm1",
    ".codex/lib/ux-workflow/UxManifest.psm1",
    ".codex/lib/ux-workflow/UxProfile.psm1",
    ".codex/lib/ux-workflow/UxResumption.psm1",
    ".codex/lib/ux-workflow/UxWorkflow.psm1",
    ".codex/lib/ux-workflow/profiles/electron-react-sidecar.json",
    ".codex/lib/ux-workflow/profiles/web-react.json",
)


def _surface_of(path: str) -> str:
    """Return the bundle that publishes a path."""
    if path.startswith(".claude/"):
        return "claude-customizations"
    if path.startswith((".codex/", ".agents/")):
        return "codex-and-agents-customizations"
    return "customizations"


def _expected_packs(path: str) -> set[str]:
    """Return the packs that list a path: shared skills are also in ``shared``."""
    if path.startswith(".agents/skills/"):
        if path.endswith("/references/standard.md"):
            return {"shared"}
        return {"core", "shared"}
    return {"core"}


def _packs_by_path(surface: str) -> dict[str, list[str]]:
    """Return every listed path of a surface with each listing of it."""
    packs: dict[str, list[str]] = {}
    for manifest in sorted((RESOURCES / surface / "pack-manifests").glob("*.json")):
        document = json.loads(manifest.read_text(encoding="utf-8"))
        for path in cast("list[str]", document["paths"]):
            packs.setdefault(path, []).append(manifest.stem)
    return packs


def _bundled_paths() -> set[str]:
    """Return the published path of every file of the bundles and UX libraries."""
    paths: set[str] = set()
    for surface in SURFACES:
        root = RESOURCES / surface
        for file in root.rglob("*"):
            relative = file.relative_to(root)
            if file.is_file() and relative.parts[0] != "pack-manifests":
                paths.add(relative.as_posix())
    library_root = RESOURCES / "lib"
    for library in library_root.glob("ux-*"):
        for file in library.rglob("*"):
            if file.is_file():
                paths.add(f".codex/lib/{file.relative_to(library_root).as_posix()}")
    return paths


def _is_ux_path(path: str) -> bool:
    """Return whether a segment starts with ``ux-`` or contains ``-ux-``."""
    return any(part.startswith("ux-") or "-ux-" in part for part in path.split("/"))


def test_ux_epic_paths_listed_in_core_manifests() -> None:
    """Each UX file is listed once in each pack of its surface, and in no other pack."""
    # Arrange
    listings = {surface: _packs_by_path(surface) for surface in SURFACES}
    paths = {path for path in _bundled_paths() if _is_ux_path(path)}

    # Act
    problems = [
        f"{path}: listed in {found}, expected {wanted} ({_surface_of(path)})"
        for path in sorted(paths.union(EXPECTED_PATHS))
        if (found := sorted(listings[_surface_of(path)].get(path, [])))
        != (wanted := sorted(_expected_packs(path)))
    ]

    # Assert
    assert problems == []


def test_ux_epic_selection_matches_expected_list() -> None:
    """The bundles hold exactly the UX files of the inventory."""
    # Arrange
    bundled = _bundled_paths()
    expected = set(EXPECTED_PATHS)

    # Act
    selected = {path for path in bundled if _is_ux_path(path)}

    # Assert
    assert len(expected) == len(EXPECTED_PATHS)
    assert sorted(selected - expected) == []
    assert sorted(expected - bundled) == []
    assert ".agents/skills/ux-implementation-handoff/SKILL.md" in selected
    names = {path.rsplit("/", 1)[-1] for path in selected}
    assert [name for name in INNER_UX_HOOKS if name not in names] == []
