"""Codex publication tests of the UX evidence library (issue #1330).

The library is stored once under ``extensions/drm-harness/resources/lib/ux-evidence``
as a byte copy of ``.claude/lib/ux-evidence`` and is published at
``.codex/lib/ux-evidence``. The publisher lists only the files directly under a
virtual root, so ``templates/`` has its own pair. File trees are in memory.
"""

from __future__ import annotations

from pathlib import Path

from tests.scripts.dev_tools.push_down_customizations_test_support import (
    MemoryFile,
    RecordingFileSystem,
    load_module,
)

REPO_ROOT = Path(__file__).resolve().parents[3]
RESOURCES_RELATIVE = Path("extensions/drm-harness/resources")
LIBRARY_RELATIVE = Path("lib/ux-evidence")
DESTINATION_DIR = Path(".codex/lib/ux-evidence")
SEEDED_FILES: dict[str, str] = {
    "UxEvidenceCapture.psm1": "# fixture capture module\n",
    "templates/preview-guidance.md": "# Fixture guidance\n",
}


def _tree_bytes(root: Path) -> dict[str, bytes]:
    """Return every file under a directory as relative path to content bytes."""
    return {
        path.relative_to(root).as_posix(): path.read_bytes()
        for path in root.rglob("*")
        if path.is_file()
    }


def test_ux_evidence_directory_publishes_stored_resources() -> None:
    """Full-tree mode publishes a module and a template once, byte for byte."""
    # Arrange
    module = load_module()
    repo_root = Path("C:/repo")
    destination_root = Path("C:/dest")
    fs = RecordingFileSystem(
        files={repo_root / ".codex" / "config.toml": MemoryFile("trusted = true\n")}
    )
    fs.directories.update({repo_root, repo_root / ".codex", destination_root})
    # Distinct contents prove that the mapping is per file.
    for name, text in SEEDED_FILES.items():
        stored = repo_root / RESOURCES_RELATIVE / LIBRARY_RELATIVE / name
        fs.files[stored] = MemoryFile(text)

    # Act
    summary = module.push_down_customizations(
        repo_root=repo_root,
        destination_root=destination_root,
        fs=fs,
        source_root=repo_root,
        artifact_root=destination_root,
    )

    # Assert
    published = [result.relative_path for result in summary.files]
    for name, text in SEEDED_FILES.items():
        assert published.count((DESTINATION_DIR / name).as_posix()) == 1, name
        assert fs.read_text(destination_root / DESTINATION_DIR / name) == text, name


def test_ux_evidence_resources_match_claude_lib_sources() -> None:
    """The stored Codex copy holds the same files and bytes as `.claude/lib`."""
    # Arrange / Act
    canonical = _tree_bytes(REPO_ROOT / ".claude" / LIBRARY_RELATIVE)
    stored = _tree_bytes(REPO_ROOT / RESOURCES_RELATIVE / LIBRARY_RELATIVE)

    # Assert
    assert "UxEvidenceCapture.psm1" in canonical
    assert "templates/preview-guidance.md" in canonical
    assert sorted(stored) == sorted(canonical)
    assert [name for name in canonical if stored[name] != canonical[name]] == []


def test_ux_evidence_pairs_precede_ux_workflow_pairs() -> None:
    """Each pair occurs once, and both stand before the ``ux-workflow`` pairs."""
    module = load_module()
    pairs = list(module.VIRTUAL_RESOURCE_DIRECTORIES)
    library = pairs.index((DESTINATION_DIR, LIBRARY_RELATIVE))
    templates = pairs.index(
        (DESTINATION_DIR / "templates", LIBRARY_RELATIVE / "templates")
    )
    workflow = pairs.index((Path(".codex/lib/ux-workflow"), Path("lib/ux-workflow")))

    assert len(set(pairs)) == len(pairs)
    assert library < templates < workflow
