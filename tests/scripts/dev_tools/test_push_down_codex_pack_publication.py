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
    MemoryFile,
    RecordingFileSystem,
    load_module,
    write_manifest,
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


SYNTHETIC_ROOT = Path("C:/repo")
SYNTHETIC_TARGET = Path("C:/dest")
CONFIG_PATH = ".codex/config.toml"
LIBRARY_PATH = ".codex/lib/discovery-validation/Listed.psm1"
LEGACY_CANONICAL_PATH = ".agents/skills/csharp/SKILL.md"


def _library_resource(destination: str) -> Path:
    """Return the bundle-parent location that stores one `.codex/lib` file.

    Args:
        destination: Destination-relative path beginning with `.codex/lib/`.

    Returns:
        Path: Source-rooted path of the stored resource.
    """
    resources_root = (SYNTHETIC_ROOT / CODEX_BUNDLE_ROOT).parent
    return resources_root / "lib" / destination.removeprefix(".codex/lib/")


def _synthetic_tree(
    core_paths: list[str], *, stored: tuple[str, ...] = ()
) -> RecordingFileSystem:
    """Build an in-memory source tree whose root contains the bundle.

    Args:
        core_paths: Paths listed by the synthetic core manifest.
        stored: Extra `.codex/lib` destinations whose resource file exists.

    Returns:
        RecordingFileSystem: Tree holding one physical `.codex` file, the core
        manifest, the requested resources, and an empty destination.
    """
    fs = RecordingFileSystem(
        files={SYNTHETIC_ROOT / CONFIG_PATH: MemoryFile("trusted = true\n")}
    )
    fs.directories.update({SYNTHETIC_ROOT, SYNTHETIC_TARGET})
    write_manifest(fs, SYNTHETIC_ROOT, "core", core_paths)
    # Each stored library file lives under the bundle parent, not under `.codex`.
    for destination in stored:
        fs.files[_library_resource(destination)] = MemoryFile(f"# {destination}\n")
    return fs


def _snapshot(fs: RecordingFileSystem) -> tuple[dict[Path, str], set[Path]]:
    """Capture every file and directory of the recording file system.

    Args:
        fs: File system to capture.

    Returns:
        tuple[dict[Path, str], set[Path]]: File contents and directories.
    """
    # Copy the content so a later overwrite is also detected.
    files = {path: entry.content for path, entry in fs.files.items()}
    return files, set(fs.directories)


def _publish(
    fs: RecordingFileSystem,
    *,
    packs: frozenset[str] | None = frozenset({"core"}),
    csharp_variant: CSharpVariant = "modern",
) -> None:
    """Run the publisher over the synthetic tree.

    Args:
        fs: Synthetic source tree and destination.
        packs: Selected pack names, or None for full-tree mode.
        csharp_variant: C# variant the run selects.

    Returns:
        None.
    """
    load_module().push_down_customizations(
        repo_root=SYNTHETIC_ROOT,
        destination_root=SYNTHETIC_TARGET,
        fs=fs,
        source_root=SYNTHETIC_ROOT,
        artifact_root=SYNTHETIC_TARGET,
        packs=packs,
        csharp_variant=csharp_variant,
    )


def test_listed_library_file_is_published_in_pack_mode() -> None:
    """A listed library file is published when the source holds the bundle."""
    # Arrange
    fs = _synthetic_tree([CONFIG_PATH, LIBRARY_PATH], stored=(LIBRARY_PATH,))

    # Act
    _publish(fs)

    # Assert
    assert fs.is_file(SYNTHETIC_TARGET / LIBRARY_PATH), "listed file not published"
    assert fs.read_text(SYNTHETIC_TARGET / LIBRARY_PATH) == f"# {LIBRARY_PATH}\n"


def test_unlisted_library_file_is_not_published_in_pack_mode() -> None:
    """A stored library file that no selected manifest lists is not published."""
    # Arrange
    fs = _synthetic_tree([CONFIG_PATH], stored=(LIBRARY_PATH,))

    # Act
    _publish(fs)

    # Assert
    assert not fs.is_file(SYNTHETIC_TARGET / LIBRARY_PATH)


@pytest.mark.parametrize(
    ("unpublishable", "stored"),
    [
        pytest.param(".agents/skills/missing/SKILL.md", (), id="physical-source"),
        pytest.param(
            ".codex/lib/discovery-validation/Missing.psm1", (), id="library-source"
        ),
        pytest.param(
            ".codex/lib/unmapped/Tool.psm1",
            (".codex/lib/unmapped/Tool.psm1",),
            id="unmapped-library-folder",
        ),
    ],
)
def test_unpublishable_listed_path_raises_before_any_write(
    unpublishable: str, stored: tuple[str, ...]
) -> None:
    """A listed path that cannot be published fails the run without a write."""
    # Arrange
    module = load_module()
    fs = _synthetic_tree([CONFIG_PATH, unpublishable], stored=stored)
    before = _snapshot(fs)

    # Act
    with pytest.raises(module.ManifestError) as error:
        _publish(fs)

    # Assert
    assert unpublishable in str(error.value)
    assert _snapshot(fs) == before


def test_error_names_every_missing_path_in_sorted_order() -> None:
    """The error lists all missing paths, sorted, whatever the manifest order."""
    # Arrange
    module = load_module()
    missing = [
        ".codex/lib/discovery-validation/Zulu.psm1",
        ".agents/skills/alpha/SKILL.md",
        ".codex/agents/mike.toml",
    ]
    fs = _synthetic_tree([CONFIG_PATH, *missing])
    before = _snapshot(fs)

    # Act
    with pytest.raises(module.ManifestError) as error:
        _publish(fs)

    # Assert
    message = str(error.value)
    # Every path must be named; its position then shows the reporting order.
    positions = [message.index(path) for path in sorted(missing)]
    assert positions == sorted(positions)
    assert CONFIG_PATH not in message
    assert _snapshot(fs) == before


def test_missing_legacy_variant_source_raises_before_any_write() -> None:
    """A canonical C# path without its legacy read source fails before writes."""
    # Arrange
    module = load_module()
    fs = _synthetic_tree([CONFIG_PATH])
    fs.files[SYNTHETIC_ROOT / LEGACY_CANONICAL_PATH] = MemoryFile("modern\n")
    write_manifest(fs, SYNTHETIC_ROOT, "csharp-legacy", [LEGACY_CANONICAL_PATH])
    before = _snapshot(fs)

    # Act
    with pytest.raises(module.ManifestError) as error:
        _publish(fs, packs=frozenset({"csharp"}), csharp_variant="legacy")

    # Assert
    assert LEGACY_CANONICAL_PATH in str(error.value)
    assert _snapshot(fs) == before


def test_main_propagates_manifest_error_for_missing_path() -> None:
    """The CLI entry point lets the error escape, so the process exits non-zero."""
    # Arrange
    module = load_module()
    fs = _synthetic_tree([CONFIG_PATH, LIBRARY_PATH])

    # Act / Assert
    with pytest.raises(module.ManifestError, match="Listed.psm1"):
        module.main(
            ["--destination", str(SYNTHETIC_TARGET), "--packs", "core"],
            repo_root=SYNTHETIC_ROOT,
            fs=fs,
        )


def test_full_tree_mode_ignores_unpublishable_manifest_path() -> None:
    """Full-tree mode runs no completeness check."""
    # Arrange
    fs = _synthetic_tree([CONFIG_PATH, ".agents/skills/missing/SKILL.md"])

    # Act
    _publish(fs, packs=None)

    # Assert
    assert fs.is_file(SYNTHETIC_TARGET / CONFIG_PATH)
