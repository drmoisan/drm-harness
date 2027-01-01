"""Shared readers for the speed-first fixture corpus (issue #1294).

Purpose:
    Load the committed fixtures under ``tests/fixtures/blast_radius/speed_first``
    and apply a case's overrides, so the unit, entry-point, and property suites
    read the corpus the same way. Nothing here writes a file or starts a process.
"""

from __future__ import annotations

import copy
import json
from dataclasses import dataclass
from pathlib import Path
from typing import TYPE_CHECKING, cast

from scripts.dev_tools._blast_radius_conflicts import conflicts
from scripts.dev_tools._blast_radius_scheduling import (
    ItemAccess,
    config_conflict_tolerance,
)
from scripts.dev_tools._blast_radius_speed_first import decide_pair_speed_first
from scripts.dev_tools.compute_blast_radius import BlastRadius

if TYPE_CHECKING:
    from collections.abc import Mapping

REPO_ROOT = Path(__file__).resolve().parents[3]
SPEED_FIRST_DIR = REPO_ROOT / "tests" / "fixtures" / "blast_radius" / "speed_first"
ERRORS_STEM = "speed-first-config-errors"


@dataclass(frozen=True)
class FixtureItem:
    """One fixture item: key, radius, band, access lists, and optional estimate."""

    key: int
    radius: BlastRadius
    band: str | None
    access: ItemAccess
    estimated_minutes: int | None


def load_fixture(stem: str) -> Mapping[str, object]:
    """Read one committed speed-first fixture as a JSON object."""
    text = (SPEED_FIRST_DIR / f"{stem}.json").read_text(encoding="utf-8")
    return cast("Mapping[str, object]", json.loads(text))


def scheduling_stems() -> tuple[str, ...]:
    """List the scheduling fixture stems (every fixture except the error table)."""
    return tuple(
        path.stem
        for path in sorted(SPEED_FIRST_DIR.glob("*.json"))
        if path.stem != ERRORS_STEM
    )


def records(value: object) -> list[Mapping[str, object]]:
    """Narrow a fixture array of objects for the type checker."""
    return cast("list[Mapping[str, object]]", value)


def fixture_items(fixture: Mapping[str, object]) -> list[FixtureItem]:
    """Build the fixture items, keeping access lists and estimates."""
    return [
        FixtureItem(
            key=cast("int", item["key"]),
            radius=BlastRadius.from_dict(cast("Mapping[str, object]", item["radius"])),
            band=cast("str | None", item.get("band")),
            access=ItemAccess(
                read_paths=tuple(cast("list[str]", item.get("read_paths", []))),
                separable_paths=tuple(
                    cast("list[str]", item.get("separable_paths", []))
                ),
            ),
            estimated_minutes=cast("int | None", item.get("estimated_minutes")),
        )
        for item in records(fixture["items"])
    ]


def case_config(
    config: Mapping[str, object], case: Mapping[str, object]
) -> Mapping[str, object]:
    """Return the fixture config with the case's overrides applied.

    A non-null ``tolerance_percent`` replaces the member; a ``speed_first_member``
    key replaces the speed_first member, and a null value removes it.
    """
    replaced = copy.deepcopy(dict(config))
    tolerance = cast("dict[str, object] | None", replaced.get("conflict_tolerance"))
    if tolerance is not None and case.get("tolerance_percent") is not None:
        tolerance["tolerance_percent"] = case["tolerance_percent"]
    if tolerance is not None and "speed_first_member" in case:
        if case["speed_first_member"] is None:
            tolerance.pop("speed_first", None)
        else:
            tolerance["speed_first"] = case["speed_first_member"]
    return replaced


def pairwise_speed_first(
    items: list[FixtureItem],
    config: Mapping[str, object],
    remediation_minutes: int | None = None,
) -> tuple[list[dict[str, object]], list[dict[str, object]]]:
    """Decide every detected pair with ``decide_pair_speed_first`` alone.

    Returns:
        tuple: The edge records and tolerated-overlap records, each sorted by
        ``(a, b)``, in the checkpoint dict shape with ``cost_class``.
    """
    tolerance = config_conflict_tolerance(config)
    ordered = sorted(items, key=lambda entry: entry.key)
    edges: list[dict[str, object]] = []
    tolerated: list[dict[str, object]] = []
    for index, first in enumerate(ordered):
        for second in ordered[index + 1 :]:
            result = conflicts(first.radius, second.radius, config)
            if not result.conflict:
                continue
            reasons = [reason.kind for reason in result.reasons]
            decision = decide_pair_speed_first(
                first.radius,
                second.radius,
                config,
                tolerance,
                reasons=reasons,
                band_a=first.band,
                band_b=second.band,
                estimated_a=first.estimated_minutes,
                estimated_b=second.estimated_minutes,
                access_a=first.access,
                access_b=second.access,
                remediation_minutes=remediation_minutes,
            )
            pair: dict[str, object] = {"a": first.key, "b": second.key}
            prices = {"cost": decision.cost, "benefit": decision.benefit}
            if decision.edge:
                edges.append(
                    {**pair, "reason": decision.reason, "hard": decision.hard}
                    | prices
                    | {"cost_class": decision.cost_class}
                )
            else:
                tolerated.append(
                    {**pair, "reasons": reasons}
                    | prices
                    | {"cost_class": decision.cost_class}
                )
    return edges, tolerated
