"""Speed-first pricing of one detected conflict (issue #1294).

Purpose and responsibilities:
    Price a detected conflict by the time needed to reconcile it rather than by
    a per-path sum. Each overlap element of the pair is placed in one class
    (``read_only``, ``mergeable``, or ``remediation``); every class present
    contributes its cost once, and the pair is an edge only when that cost
    exceeds the time saved by running the two items concurrently. No class is
    hard. ``_blast_radius_scheduling`` dispatches here when the run's
    ``scheduling_mode`` is ``speed_first``.

Classification (first matching class wins within a row):
    - Overlapping path pair ``(pa, pb)``: ``read_only`` when ``pa`` matches
      item a's ``read_paths`` or ``pb`` matches item b's ``read_paths``;
      ``mergeable`` when a concrete entry matches ``append_only_paths`` or
      ``speed_first.regenerated_paths``, when both entries are declared
      separable on their own side, or when the pair is not two equal concrete
      entries; otherwise ``remediation``.
    - Shared surface ``s``: ``read_only`` when ``s`` matches either item's
      ``read_paths``; ``mergeable`` when ``s`` matches ``append_only_paths`` or
      ``regenerated_paths``; otherwise ``remediation``.
    - Shared module ``m``: ``read_only`` when one item has at least one path
      inside ``m`` and every such path matches its ``read_paths``; otherwise
      ``mergeable``.
    - Shared contract identifier: always ``remediation``.
    Matching uses the mergeable matcher (exact entries and ``**`` globs).

Invariants, constraints, and side effects:
    Every function is pure. This module does not import the scheduling module
    at run time, so the scheduling reader can validate the ``speed_first``
    member through ``speed_first_config`` without an import cycle. The
    PowerShell mirror ``.claude/lib/blast-radius/BlastRadiusSpeedFirst.psm1``
    reproduces these semantics and error strings; this module is the reference.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import TYPE_CHECKING, cast

from scripts.dev_tools._blast_radius_glob import _entries_overlap, is_glob_entry
from scripts.dev_tools._blast_radius_guards import require_mapping
from scripts.dev_tools._blast_radius_mergeable import (
    config_mergeable_paths,
    exclude_mergeable_paths,
    matches_mergeable_path,
)
from scripts.dev_tools._blast_radius_validation import resolve_modules

if TYPE_CHECKING:
    from collections.abc import Mapping, Sequence

    from scripts.dev_tools._blast_radius_scheduling import (
        ConflictTolerance,
        ItemAccess,
    )
    from scripts.dev_tools.compute_blast_radius import BlastRadius

__all__ = [
    "COST_CLASSES",
    "MERGE_PASS_MINUTES_DEFAULT",
    "REMEDIATION_MINUTES_DEFAULT",
    "SPEED_FIRST_MEMBER",
    "SpeedFirstConfig",
    "SpeedFirstDecision",
    "classify_pair",
    "decide_pair_speed_first",
    "speed_first_config",
]

# The optional conflict_tolerance member and the label every reader error carries.
SPEED_FIRST_MEMBER = "speed_first"
_LABEL = f'config["conflict_tolerance"]["{SPEED_FIRST_MEMBER}"]'

# Built-in defaults, applied per member when the member or the key is absent.
MERGE_PASS_MINUTES_DEFAULT = 15
REMEDIATION_MINUTES_DEFAULT = 60
_MERGE_MINUTES_NAME = "merge_pass_minutes"
_REMEDIATION = "remediation_minutes"
_REGENERATED = "regenerated_paths"
_MEMBER_NAMES: tuple[str, ...] = (_MERGE_MINUTES_NAME, _REMEDIATION, _REGENERATED)

# Cost classes in ascending order; the highest class present is the cost_class.
READ_ONLY = "read_only"
MERGEABLE = "mergeable"
REMEDIATION = "remediation"
COST_CLASSES: tuple[str, ...] = (READ_ONLY, MERGEABLE, REMEDIATION)

# tolerance_percent is a percentage of the benefit.
_PERCENT = 100


@dataclass(frozen=True)
class SpeedFirstConfig:
    """Validated reading of ``conflict_tolerance.speed_first``.

    Attributes:
        merge_pass_minutes (int): Cost of one merge or regeneration pass.
        remediation_minutes (int): Cost of one remediation cycle.
        regenerated_paths (tuple[str, ...]): Regenerated-file patterns, sorted
            and deduplicated, matched with the mergeable matcher.
    """

    merge_pass_minutes: int = MERGE_PASS_MINUTES_DEFAULT
    remediation_minutes: int = REMEDIATION_MINUTES_DEFAULT
    regenerated_paths: tuple[str, ...] = ()


@dataclass(frozen=True)
class SpeedFirstDecision:
    """The speed-first verdict of one detected conflict.

    Attributes:
        edge (bool): Whether the pair is a scheduling edge.
        hard (bool): Always ``False``; no class is hard under speed_first.
        cost (int): Reconciliation cost in minutes.
        benefit (int): Time saved in minutes.
        cost_class (str): The highest class present.
        reason (str): The first kind of the relation's reason list.
    """

    edge: bool
    hard: bool
    cost: int
    benefit: int
    cost_class: str
    reason: str


def speed_first_config(config: Mapping[str, object]) -> SpeedFirstConfig:
    """Read and strictly validate the optional ``speed_first`` member.

    Args:
        config (Mapping[str, object]): Parsed ``config/blast-radius.json``.

    Returns:
        SpeedFirstConfig: The validated member; each absent name, an absent
        member, and an absent ``conflict_tolerance`` key read as the built-in
        defaults (15, 60, and no regenerated paths).

    Raises:
        TypeError: If the member or a value has a wrong type; booleans are
            rejected where an integer is required.
        ValueError: If the member carries an unknown name or an integer is
            below 1. Every message names the key.
    """
    tolerance = require_mapping(config, "config").get("conflict_tolerance")
    if tolerance is None:
        return SpeedFirstConfig()
    member_map = require_mapping(tolerance, 'config["conflict_tolerance"]')
    if SPEED_FIRST_MEMBER not in member_map:
        return SpeedFirstConfig()

    raw = member_map[SPEED_FIRST_MEMBER]
    if not isinstance(raw, dict):
        raise TypeError(f"{_LABEL} must be an object.")
    member = cast("Mapping[str, object]", raw)
    # Every other name is rejected, so a misspelled name fails fast.
    unknown = sorted(name for name in member if name not in _MEMBER_NAMES)
    if unknown:
        raise ValueError(f"{_LABEL} carries unknown members: {', '.join(unknown)}.")

    return SpeedFirstConfig(
        merge_pass_minutes=_read_minutes(
            member, _MERGE_MINUTES_NAME, MERGE_PASS_MINUTES_DEFAULT
        ),
        remediation_minutes=_read_minutes(
            member, _REMEDIATION, REMEDIATION_MINUTES_DEFAULT
        ),
        regenerated_paths=_read_patterns(member),
    )


def classify_pair(
    radius_a: BlastRadius,
    radius_b: BlastRadius,
    config: Mapping[str, object],
    tolerance: ConflictTolerance,
    speed: SpeedFirstConfig,
    *,
    access_a: ItemAccess,
    access_b: ItemAccess,
) -> tuple[str, ...]:
    """Return the distinct classes of a pair's overlap elements, in class order.

    Args:
        radius_a (BlastRadius): First radius.
        radius_b (BlastRadius): Second radius.
        config (Mapping[str, object]): Parsed truth table; ``mergeable_paths``
            and ``modules`` are read.
        tolerance (ConflictTolerance): Supplies ``append_only_paths``.
        speed (SpeedFirstConfig): Supplies ``regenerated_paths``.
        access_a (ItemAccess): First item's access declarations.
        access_b (ItemAccess): Second item's access declarations.

    Returns:
        tuple[str, ...]: The classes present, ordered as ``COST_CLASSES``.
    """
    mergeable_patterns = tolerance.append_only_paths + speed.regenerated_paths
    present: set[str] = set()

    # Path pairs use the relation's own exclusion and overlap primitive.
    mergeable = config_mergeable_paths(config)
    for entry_a in exclude_mergeable_paths(radius_a.paths, mergeable):
        for entry_b in exclude_mergeable_paths(radius_b.paths, mergeable):
            if _entries_overlap(entry_a, entry_b):
                present.add(
                    _path_pair_class(
                        entry_a, entry_b, mergeable_patterns, access_a, access_b
                    )
                )

    for surface in set(radius_a.shared_surfaces) & set(radius_b.shared_surfaces):
        present.add(_surface_class(surface, mergeable_patterns, access_a, access_b))

    for module in set(radius_a.modules) & set(radius_b.modules):
        one_side_reads = _module_read_only(
            radius_a, access_a, module, config
        ) or _module_read_only(radius_b, access_b, module, config)
        present.add(READ_ONLY if one_side_reads else MERGEABLE)

    if set(radius_a.contracts) & set(radius_b.contracts):
        present.add(REMEDIATION)

    return tuple(name for name in COST_CLASSES if name in present)


def decide_pair_speed_first(
    radius_a: BlastRadius,
    radius_b: BlastRadius,
    config: Mapping[str, object],
    tolerance: ConflictTolerance,
    *,
    reasons: Sequence[str],
    band_a: str | None = None,
    band_b: str | None = None,
    estimated_a: int | None = None,
    estimated_b: int | None = None,
    access_a: ItemAccess,
    access_b: ItemAccess,
    remediation_minutes: int | None = None,
) -> SpeedFirstDecision:
    """Decide one detected conflict under the speed-first rule.

    Args:
        radius_a (BlastRadius): First radius.
        radius_b (BlastRadius): Second radius.
        config (Mapping[str, object]): Parsed truth table carrying
            ``conflict_tolerance``.
        tolerance (ConflictTolerance): The validated ``conflict_tolerance``.
        reasons (Sequence[str]): The relation's reason kinds, in canonical
            order; must be non-empty.
        band_a (str | None): First item's band, or ``None`` for default_band.
        band_b (str | None): Second item's band, or ``None`` for default_band.
        estimated_a (int | None): First item's remaining minutes, if estimated.
        estimated_b (int | None): Second item's remaining minutes, if estimated.
        access_a (ItemAccess): First item's access declarations.
        access_b (ItemAccess): Second item's access declarations.
        remediation_minutes (int | None): The run's remediation minutes; when
            ``None``, the config member (default 60) applies.

    Returns:
        SpeedFirstDecision: The verdict, with ``hard`` False.

    Raises:
        ValueError: If ``reasons`` is empty or a band is not configured.
    """
    if not reasons:
        raise ValueError("speed-first pricing needs a detected conflict.")
    speed = speed_first_config(config)
    classes = classify_pair(
        radius_a,
        radius_b,
        config,
        tolerance,
        speed,
        access_a=access_a,
        access_b=access_b,
    )
    remediation = (
        speed.remediation_minutes
        if remediation_minutes is None
        else remediation_minutes
    )
    # Each class present is reconciled by one pass, so each is counted once.
    class_cost = {READ_ONLY: 0, MERGEABLE: speed.merge_pass_minutes}
    cost = sum(class_cost.get(name, remediation) for name in classes)
    benefit = min(
        _remaining(estimated_a, band_a, tolerance),
        _remaining(estimated_b, band_b, tolerance),
    )
    percent = tolerance.tolerance_percent
    edge = percent == 0 or cost * _PERCENT > benefit * percent
    cost_class = classes[-1] if classes else READ_ONLY
    return SpeedFirstDecision(edge, False, cost, benefit, cost_class, reasons[0])


def _remaining(
    estimate: int | None, band: str | None, tolerance: ConflictTolerance
) -> int:
    """Return an item's remaining minutes: its estimate, else its band duration."""
    return tolerance.band_duration(band) if estimate is None else estimate


def _path_pair_class(
    entry_a: str,
    entry_b: str,
    patterns: tuple[str, ...],
    access_a: ItemAccess,
    access_b: ItemAccess,
) -> str:
    """Classify one overlapping path pair (first matching class wins)."""
    if matches_mergeable_path(entry_a, access_a.read_paths) or matches_mergeable_path(
        entry_b, access_b.read_paths
    ):
        return READ_ONLY
    concrete = tuple(entry for entry in (entry_a, entry_b) if not is_glob_entry(entry))
    if any(matches_mergeable_path(entry, patterns) for entry in concrete):
        return MERGEABLE
    if matches_mergeable_path(
        entry_a, access_a.separable_paths
    ) and matches_mergeable_path(entry_b, access_b.separable_paths):
        return MERGEABLE
    if len(concrete) == 2 and entry_a == entry_b:
        return REMEDIATION
    return MERGEABLE


def _surface_class(
    surface: str,
    patterns: tuple[str, ...],
    access_a: ItemAccess,
    access_b: ItemAccess,
) -> str:
    """Classify one shared surface (first matching class wins)."""
    if matches_mergeable_path(surface, access_a.read_paths) or matches_mergeable_path(
        surface, access_b.read_paths
    ):
        return READ_ONLY
    if matches_mergeable_path(surface, patterns):
        return MERGEABLE
    return REMEDIATION


def _module_read_only(
    radius: BlastRadius, access: ItemAccess, module: str, config: Mapping[str, object]
) -> bool:
    """Report whether the item has paths inside a module and only reads them."""
    inside = [
        path for path in radius.paths if module in resolve_modules([path], config)
    ]
    return bool(inside) and all(
        matches_mergeable_path(path, access.read_paths) for path in inside
    )


def _read_minutes(member: Mapping[str, object], name: str, default: int) -> int:
    """Read one optional integer name of at least 1 (booleans rejected)."""
    if name not in member:
        return default
    value = member[name]
    if isinstance(value, bool) or not isinstance(value, int):
        raise TypeError(f'{_LABEL}["{name}"] must be an integer >= 1.')
    if value < 1:
        raise ValueError(f'{_LABEL}["{name}"] must be an integer >= 1.')
    return value


def _read_patterns(member: Mapping[str, object]) -> tuple[str, ...]:
    """Read the optional pattern list, sorted and deduplicated."""
    if _REGENERATED not in member:
        return ()
    value = member[_REGENERATED]
    message = f'{_LABEL}["{_REGENERATED}"] must be a list of non-empty strings.'
    if not isinstance(value, list):
        raise TypeError(message)
    entries = cast("list[object]", value)
    if not all(isinstance(entry, str) and entry.strip() for entry in entries):
        raise TypeError(message)
    return tuple(sorted({cast("str", entry) for entry in entries}))
