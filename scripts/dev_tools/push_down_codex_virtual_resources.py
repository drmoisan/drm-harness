"""Shared-resource mapping and publication completeness for Codex push-down.

Purpose:
    Map resources stored once under the extension resources directory to their
    destination-relative paths, apply pack selection to those destinations, and
    reject a pack-mode run that cannot publish every selected path.
"""

from __future__ import annotations

from pathlib import Path
from typing import TYPE_CHECKING

try:
    from scripts.dev_tools.push_down_codex_pack_selection import (
        CSHARP_CANONICAL_PATHS,
        CSharpVariant,
        ManifestError,
        resolve_variant_source_path,
    )
except ModuleNotFoundError as error:  # pragma: no cover - bundled import fallback
    if error.name is None or not error.name.startswith("scripts"):
        raise
    from dev_tools.push_down_codex_pack_selection import (
        CSHARP_CANONICAL_PATHS,
        CSharpVariant,
        ManifestError,
        resolve_variant_source_path,
    )

if TYPE_CHECKING:
    from scripts.dev_tools.push_down_copilot_customizations_filesystem import (
        PushDownFileSystem,
    )

ROUTING_CONFIG_RELATIVE_PATH = Path("config/orchestration-routing.json")
CODEX_ROUTING_LIB_RELATIVE_DIR = Path(".codex/lib/codex-routing")
# Each pair maps a destination-relative path to the resource path read from the
# bundle parent directory. The two paths differ for the codex-routing modules,
# which are published under `.codex/lib` but stored once under `resources/lib`.
VIRTUAL_RESOURCE_PAIRS: tuple[tuple[Path, Path], ...] = (
    (ROUTING_CONFIG_RELATIVE_PATH, ROUTING_CONFIG_RELATIVE_PATH),
    (
        Path("config/orchestration-handoff-registry.json"),
        Path("config/orchestration-handoff-registry.json"),
    ),
    (
        Path("config/orchestration-handoff.schema.json"),
        Path("config/orchestration-handoff.schema.json"),
    ),
    (
        CODEX_ROUTING_LIB_RELATIVE_DIR / "CodexTopology.psm1",
        Path("lib/codex-routing/CodexTopology.psm1"),
    ),
    (
        CODEX_ROUTING_LIB_RELATIVE_DIR / "CodexDeployment.psm1",
        Path("lib/codex-routing/CodexDeployment.psm1"),
    ),
    (
        CODEX_ROUTING_LIB_RELATIVE_DIR / "CodexDiscoveryRouting.psm1",
        Path("lib/codex-routing/CodexDiscoveryRouting.psm1"),
    ),
)
# Each pair maps a destination-relative helper directory to the resource
# directory read from the bundle parent. Every file stored under the resource
# directory maps to the destination directory with the same name, so a helper
# library added by a later task needs no per-file entry here. The map records
# storage locations only; pack manifests decide what a pack-mode run publishes.
DISCOVERY_VALIDATION_LIB_RELATIVE_DIR = Path(".codex/lib/discovery-validation")
EPIC_WAVE_LIB_RELATIVE_DIR = Path(".codex/lib/epic-wave")
DEVELOPMENT_DOCS_LIB_RELATIVE_DIR = Path(".codex/lib/development-docs")
UX_EVIDENCE_LIB_RELATIVE_DIR = Path(".codex/lib/ux-evidence")
UX_APPROVAL_LIB_RELATIVE_DIR = Path(".codex/lib/ux-approval")
UX_WORKFLOW_LIB_RELATIVE_DIR = Path(".codex/lib/ux-workflow")
VIRTUAL_RESOURCE_DIRECTORIES: tuple[tuple[Path, Path], ...] = (
    (DISCOVERY_VALIDATION_LIB_RELATIVE_DIR, Path("lib/discovery-validation")),
    (EPIC_WAVE_LIB_RELATIVE_DIR, Path("lib/epic-wave")),
    (DEVELOPMENT_DOCS_LIB_RELATIVE_DIR, Path("lib/development-docs")),
    (UX_EVIDENCE_LIB_RELATIVE_DIR, Path("lib/ux-evidence")),
    (UX_EVIDENCE_LIB_RELATIVE_DIR / "templates", Path("lib/ux-evidence/templates")),
    (UX_APPROVAL_LIB_RELATIVE_DIR, Path("lib/ux-approval")),
    (UX_WORKFLOW_LIB_RELATIVE_DIR, Path("lib/ux-workflow")),
    (UX_WORKFLOW_LIB_RELATIVE_DIR / "profiles", Path("lib/ux-workflow/profiles")),
)
VIRTUAL_ROOT_FOLDERS: tuple[Path, ...] = (
    ROUTING_CONFIG_RELATIVE_PATH.parent,
    CODEX_ROUTING_LIB_RELATIVE_DIR,
    *(destination for destination, _resource in VIRTUAL_RESOURCE_DIRECTORIES),
)


class VirtualResourceFileSystem:
    """Expose shared bundle resources at their destination-relative paths.

    Purpose:
        Publish resources that are stored once under the extension resources
        directory (the parent of the Codex bundle root) as if they lived in the
        source tree, including resources whose destination path differs from
        their stored path.

    Responsibilities:
        Redirects `is_file` and `read_text` for every mapped destination path
        to its resource path, and answers `list_files` for a virtual root from
        the map only. Pack selection of mapped directory files is applied to
        the destination path. It does not rewrite content and delegates every
        other operation unchanged.

    Usage:
        Construct one instance per publish run, around the filtering file
        system, and hand it to the copy engine.

    Key invariants:
        A virtual root never lists physical files, so an unmapped file under a
        source `config/` directory is not published. Only mapped paths whose
        resource file exists are listed. The `VIRTUAL_RESOURCE_PAIRS` paths are
        mapped in every mode.

    Attributes:
        _inner: Filtering file system used for reads, checks, and writes.
        _virtual_paths: Map from source-rooted destination path to the
            resource path under the bundle parent.
        _virtual_roots: Source-rooted directories answered from the map.
    """

    def __init__(
        self,
        inner: PushDownFileSystem,
        *,
        unfiltered: PushDownFileSystem,
        source_root: Path,
        bundle_root: Path,
        published_paths: frozenset[str] | None = None,
    ) -> None:
        """Build the destination-to-resource map for one publish run.

        Args:
            inner (PushDownFileSystem): Filtering file system that serves every
                operation after construction.
            unfiltered (PushDownFileSystem): File system without pack
                filtering, used only to list mapped resource directories.
            source_root (Path): Source tree root the publisher walks.
            bundle_root (Path): Codex bundle root; its parent holds the
                resources.
            published_paths (frozenset[str] | None): Selected destination paths,
                or None for full-tree mode.

        Returns:
            None.
        """
        self._inner = inner
        self._virtual_paths = {
            source_root / destination: bundle_root.parent / resource
            for destination, resource in VIRTUAL_RESOURCE_PAIRS
        }
        # A mapped helper directory contributes one entry per selected resource
        # file. Stored paths never appear in a manifest, so the listing must be
        # unfiltered and selection applied to the destination path.
        for destination_dir, resource_dir in VIRTUAL_RESOURCE_DIRECTORIES:
            resource_root = bundle_root.parent / resource_dir
            for resource_path in unfiltered.list_files(resource_root):
                destination = destination_dir / resource_path.relative_to(resource_root)
                # Full-tree mode keeps every file; pack mode keeps listed ones.
                if published_paths is None or destination.as_posix() in published_paths:
                    self._virtual_paths[source_root / destination] = resource_path
        self._virtual_roots = frozenset(
            source_root / root for root in VIRTUAL_ROOT_FOLDERS
        )

    def list_files(self, root: Path) -> list[Path]:
        """List a virtual root from the map, or delegate a physical root.

        Args:
            root (Path): Source-rooted directory the publisher enumerates.

        Returns:
            list[Path]: Sorted mapped destination paths directly under a
            virtual root whose resource exists, or the inner listing for any
            other root.
        """
        # A virtual root is answered from the map alone so physical files that
        # sit beside the mapped paths (for example `config/unrelated.json`)
        # are never published.
        if root in self._virtual_roots:
            # Keep direct children only; nested folders are separate roots.
            return sorted(
                virtual_path
                for virtual_path, resource_path in self._virtual_paths.items()
                if virtual_path.parent == root and self._inner.is_file(resource_path)
            )
        return self._inner.list_files(root)

    def is_dir(self, path: Path) -> bool:
        """Delegate a directory check.

        Args:
            path (Path): Path to inspect.

        Returns:
            bool: The inner result.
        """

        return self._inner.is_dir(path)

    def is_file(self, path: Path) -> bool:
        """Check a file, resolving a mapped destination to its resource.

        Args:
            path (Path): Source-rooted path to inspect.

        Returns:
            bool: True when the file behind `path` exists.
        """

        return self._inner.is_file(self._virtual_paths.get(path, path))

    def read_text(self, path: Path) -> str:
        """Read a file, resolving a mapped destination to its resource.

        Args:
            path (Path): Source-rooted path to read.

        Returns:
            str: Content of the file behind `path`.

        Raises:
            OSError: Propagated from the inner file system.
        """

        return self._inner.read_text(self._virtual_paths.get(path, path))

    def write_text(self, path: Path, content: str) -> None:
        """Delegate a write.

        Args:
            path (Path): Destination file path.
            content (str): Text to write.

        Returns:
            None.
        """

        self._inner.write_text(path, content)

    def ensure_dir(self, path: Path) -> None:
        """Delegate directory creation.

        Args:
            path (Path): Directory to create.

        Returns:
            None.
        """

        self._inner.ensure_dir(path)


def assert_listed_paths_published(
    published_paths: frozenset[str],
    *,
    fs: PushDownFileSystem,
    source_root: Path,
    root_folders: tuple[Path, ...],
    csharp_variant: CSharpVariant,
    variant_root: Path,
) -> None:
    """Fail when a selected path would not be published by the copy engine.

    The function only reads, so a failure leaves the destination untouched.

    Args:
        published_paths (frozenset[str]): Destination paths the selected
            manifests list.
        fs (PushDownFileSystem): Composed file system the copy engine will use.
        source_root (Path): Source tree root the publisher walks.
        root_folders (tuple[Path, ...]): Roots the copy engine enumerates.
        csharp_variant (CSharpVariant): Selected C# variant.
        variant_root (Path): Root holding the legacy C# read sources.

    Returns:
        None.

    Raises:
        ManifestError: When any listed path is not publishable; the message
            names every such path in sorted order.
    """
    # Enumerate exactly what the copy engine will enumerate.
    enumerated = {
        path.relative_to(source_root).as_posix()
        for root in root_folders
        for path in fs.list_files(source_root / root)
    }
    # The legacy variant reads canonical C# paths from another location. A
    # missing read source would fail the copy after earlier files were written.
    if csharp_variant == "legacy":
        # Drop each canonical path whose legacy read source does not exist.
        enumerated -= {
            relative
            for relative in CSHARP_CANONICAL_PATHS
            if not fs.is_file(
                variant_root / resolve_variant_source_path(relative, "legacy")
            )
        }
    missing = sorted(published_paths - enumerated)
    # Any listed path left over would be silently omitted by the copy.
    if missing:
        raise ManifestError(
            "Codex pack manifest paths cannot be published: " + ", ".join(missing)
        )
