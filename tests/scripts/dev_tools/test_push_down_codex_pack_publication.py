"""Pack publication completeness tests for the Codex publisher (issue #1375).

The per-pack test publishes the real repository tree for every pack selection
and compares the published set with the manifest JSON. It reads through the
real filesystem and holds every write in memory, so it creates no file.
"""

from __future__ import annotations

import json
from functools import cache
from pathlib import Path
from typing import TYPE_CHECKING

import pytest

from scripts.dev_tools.push_down_copilot_customizations import RealPushDownFileSystem
from tests.scripts.dev_tools.push_down_customizations_test_support import (
    CODEX_BUNDLE_ROOT,
    load_module,
)

if TYPE_CHECKING:
    from scripts.dev_tools.push_down_codex_pack_selection import CSharpVariant

REPO_ROOT = Path(__file__).resolve().parents[3]
MANIFEST_DIR = REPO_ROOT / CODEX_BUNDLE_ROOT / "pack-manifests"
SYNTHETIC_DESTINATION = Path("/synthetic-codex-destination")


@cache
def _real_listing(root: Path) -> tuple[Path, ...]:
    """List one real directory once per test module.

    Args:
        root: Directory to enumerate.

    Returns:
        tuple[Path, ...]: Sorted files beneath `root`.
    """
    return tuple(RealPushDownFileSystem().list_files(root))


@cache
def _real_text(path: Path) -> str:
    """Read one real file once per test module.

    Args:
        path: File to read.

    Returns:
        str: UTF-8 content of the file.
    """
    return RealPushDownFileSystem().read_text(path)


class RepositoryOverlayFileSystem:
    """Read the real repository and keep every write in memory.

    Purpose:
        Let the publisher run against the tracked tree without creating a file.

    Responsibilities:
        Serves listings and text from cached real reads and records writes and
        directories in memory. It never writes to disk.

    Usage:
        Create one instance per publish run, then inspect the run summary.

    Key invariants:
        The destination root is synthetic, so its state comes from memory only.

    Attributes:
        written: Text written during the run, keyed by path.
        directories: Directories created or registered during the run.
    """

    def __init__(self, *, destination_root: Path) -> None:
        """Register the synthetic destination.

        Args:
            destination_root: Destination the publisher validates and fills.

        Returns:
            None.
        """
        self.written: dict[Path, str] = {}
        self.directories: set[Path] = {destination_root}

    def list_files(self, root: Path) -> list[Path]:
        """Return the cached real listing of `root`."""

        return list(_real_listing(root))

    def is_dir(self, path: Path) -> bool:
        """Return whether `path` is a recorded or real directory."""

        return path in self.directories or path.is_dir()

    def is_file(self, path: Path) -> bool:
        """Return whether `path` is a recorded or real file."""

        return path in self.written or path.is_file()

    def read_text(self, path: Path) -> str:
        """Return recorded text, or the cached real content."""

        if path in self.written:
            return self.written[path]
        return _real_text(path)

    def write_text(self, path: Path, content: str) -> None:
        """Record a write in memory."""

        self.written[path] = content

    def ensure_dir(self, path: Path) -> None:
        """Record a directory in memory."""

        self.directories.add(path)


def _manifest_paths(name: str) -> set[str]:
    """Read the `paths` of one real manifest straight from its JSON.

    Args:
        name: Manifest file stem.

    Returns:
        set[str]: Destination-relative paths the manifest lists.
    """
    payload = json.loads(_real_text(MANIFEST_DIR / f"{name}.json"))
    return set(payload["paths"])


@pytest.mark.parametrize(
    ("pack", "csharp_variant", "manifest_name"),
    [
        pytest.param("core", "modern", "core", id="core"),
        pytest.param("python", "modern", "python", id="python"),
        pytest.param("powershell", "modern", "powershell", id="powershell"),
        pytest.param("typescript", "modern", "typescript", id="typescript"),
        pytest.param("csharp", "modern", "csharp-modern", id="csharp-modern"),
        pytest.param("csharp", "legacy", "csharp-legacy", id="csharp-legacy"),
    ],
)
def test_pack_selection_publishes_every_manifest_path(
    pack: str, csharp_variant: CSharpVariant, manifest_name: str
) -> None:
    """Every listed path is published and only pair destinations are extra."""
    # Arrange
    module = load_module()
    fs = RepositoryOverlayFileSystem(destination_root=SYNTHETIC_DESTINATION)
    expected = _manifest_paths("core") | _manifest_paths(manifest_name)
    # The pair destinations are the only files published without being listed.
    pair_destinations = {
        destination.as_posix()
        for destination, _resource in module.VIRTUAL_RESOURCE_PAIRS
    }

    # Act
    summary = module.push_down_customizations(
        repo_root=REPO_ROOT,
        destination_root=SYNTHETIC_DESTINATION,
        fs=fs,
        source_root=REPO_ROOT,
        artifact_root=SYNTHETIC_DESTINATION,
        packs=frozenset({pack}),
        csharp_variant=csharp_variant,
    )

    # Assert
    published = {result.relative_path for result in summary.files}
    missing = sorted(expected - published)
    assert not missing, f"listed but not published: {missing}"
    unexpected = sorted(published - expected - pair_destinations)
    assert not unexpected, f"published but not listed: {unexpected}"
