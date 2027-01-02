"""Codex publication tests of the UX workflow library (issue #1326).

The library is stored once under ``extensions/drm-harness/resources/lib/ux-workflow``
as a byte copy of ``.claude/lib/ux-workflow`` and is published at
``.codex/lib/ux-workflow``. The publisher lists only the files directly under a
virtual root, so ``profiles/`` has its own pair. File trees are in memory.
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
LIBRARY_RELATIVE = Path("lib/ux-workflow")
DESTINATION_DIR = Path(".codex/lib/ux-workflow")
SEEDED_FILES: dict[str, str] = {
    "UxWorkflow.psm1": "# fixture root module\n",
    "profiles/web-react.json": '{"profile_id": "web-react", "fixture": true}\n',
}

WRITER_FILES = (
    "Invoke-UxImplementationHandoff.ps1",
    "UxHandoffDocument.psm1",
    "UxImplementationHandoff.psm1",
)


def _tree_bytes(root: Path) -> dict[str, bytes]:
    """Return every file under a directory as relative path to content bytes."""
    return {
        path.relative_to(root).as_posix(): path.read_bytes()
        for path in root.rglob("*")
        if path.is_file()
    }


def test_ux_workflow_directory_publishes_stored_resources() -> None:
    """Full-tree mode publishes the root module and a profile once, byte for byte."""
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


def test_ux_workflow_directory_publishes_writer_files() -> None:
    """Full-tree mode publishes the stored files of the handoff writer (issue #1330)."""
    # Arrange
    module = load_module()
    repo_root = Path("C:/repo")
    destination_root = Path("C:/dest")
    fs = RecordingFileSystem(
        files={repo_root / ".codex" / "config.toml": MemoryFile("trusted = true\n")}
    )
    fs.directories.update({repo_root, repo_root / ".codex", destination_root})
    stored_root = REPO_ROOT / RESOURCES_RELATIVE / LIBRARY_RELATIVE
    writer = {
        name: (stored_root / name).read_bytes().decode("utf-8") for name in WRITER_FILES
    }
    for name, text in writer.items():
        fs.files[repo_root / RESOURCES_RELATIVE / LIBRARY_RELATIVE / name] = MemoryFile(
            text
        )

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
    for name, text in writer.items():
        assert published.count((DESTINATION_DIR / name).as_posix()) == 1, name
        assert fs.read_text(destination_root / DESTINATION_DIR / name) == text, name


def test_ux_workflow_resources_match_claude_lib_sources() -> None:
    """The stored Codex copy holds the same files and bytes as `.claude/lib`."""
    # Arrange / Act
    canonical = _tree_bytes(REPO_ROOT / ".claude" / LIBRARY_RELATIVE)
    stored = _tree_bytes(REPO_ROOT / RESOURCES_RELATIVE / LIBRARY_RELATIVE)

    # Assert
    assert "UxWorkflow.psm1" in canonical
    assert "profiles/web-react.json" in canonical
    assert sorted(stored) == sorted(canonical)
    assert [name for name in canonical if stored[name] != canonical[name]] == []


def test_ux_workflow_pairs_are_last_two_virtual_directories() -> None:
    """Both pairs close the directory map, the library root before its profiles."""
    module = load_module()

    assert module.VIRTUAL_RESOURCE_DIRECTORIES[-2:] == (
        (DESTINATION_DIR, LIBRARY_RELATIVE),
        (DESTINATION_DIR / "profiles", LIBRARY_RELATIVE / "profiles"),
    )
