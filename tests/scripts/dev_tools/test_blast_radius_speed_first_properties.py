"""Property tests of the speed_first scheduling mode (issue #1294, AC-9).

Purpose:
    Check six properties of ``schedule_conflict_edges(..., mode="speed_first")``
    and ``decide_pair(..., mode="speed_first")`` at ``tolerance_percent`` 100
    over generated item sets: every edge has ``cost > benefit``; every record
    carries integer ``cost`` and ``benefit`` and a ``cost_class``; every edge and
    every tolerated pair decision records ``hard`` false; the edge set is a
    subset of the detected conflicts; the result is invariant to input order;
    and the pair decision is symmetric.

Generation:
    ``hypothesis`` is not a dependency of this repository, and issue #1294
    adds none, so the item sets come from a seeded linear congruential
    generator. Each base seed yields a fixed sequence of item sets, every
    assertion message names the seed of the failing set, and a failure is
    reproduced by regenerating that one seed. Nothing here reads the clock,
    writes a file, or starts a process.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import TYPE_CHECKING

import pytest

from scripts.dev_tools._blast_radius_conflicts import conflicts
from scripts.dev_tools._blast_radius_scheduling import (
    ItemAccess,
    PairDecision,
    SchedulingItem,
    decide_pair,
    schedule_conflict_edges,
)
from scripts.dev_tools._blast_radius_speed_first import COST_CLASSES
from scripts.dev_tools.compute_blast_radius import BlastRadius

if TYPE_CHECKING:
    from collections.abc import Sequence

COMPUTED_AT = "2026-12-30T00-00"
BASE_SEEDS: tuple[int, ...] = (1, 7, 42, 1294, 65537, 2026, 31337, 99991)
SETS_PER_SEED = 25

# Choice pools: concrete, directory, and glob paths; an append-only file; a
# regenerated output; a module path; two surfaces; and two contracts.
PATH_POOL: tuple[str, ...] = (
    "src/a.py",
    "src/b.py",
    "src/",
    "src/**/*.py",
    "docs/CHANGELOG.md",
    "gen/out.json",
    "config/app.json",
    "lib/x.ts",
)
MODULE_POOL: tuple[str, ...] = ("config",)
SURFACE_POOL: tuple[str, ...] = ("surface-a", "surface-b")
CONTRACT_POOL: tuple[str, ...] = ("contract-1", "contract-2")
BAND_POOL: tuple[str | None, ...] = ("C1", "C2", "C3", "C4", None)

CONFIG: dict[str, object] = {
    "version": 1,
    "shared_surfaces": [],
    "shared_surface_globs": [],
    "mergeable_paths": ["**/*.csproj"],
    "conflict_tolerance": {
        "tolerance_percent": 100,
        "weights": {
            "same_file": 8,
            "possible_overlap": 2,
            "append_only": 1,
            "module": 2,
            "contract": 8,
        },
        "band_durations": {"C1": 30, "C2": 45, "C3": 90, "C4": 180},
        "default_band": "C1",
        "append_only_paths": ["**/CHANGELOG.md"],
        "speed_first": {"regenerated_paths": ["gen/**"]},
    },
    "modules": {"config": ["config/**"]},
    "over_breadth_fraction": 0.25,
}

_MODULUS = 2**64
_MULTIPLIER = 6364136223846793005
_INCREMENT = 1442695040888963407


class SeededGenerator:
    """A deterministic linear congruential generator over a 64-bit state."""

    def __init__(self, seed: int) -> None:
        """Start the sequence at ``seed``."""
        self._state = seed % _MODULUS

    def below(self, bound: int) -> int:
        """Return an integer in ``[0, bound)`` from the high bits of the state."""
        self._state = (self._state * _MULTIPLIER + _INCREMENT) % _MODULUS
        return (self._state >> 33) % bound

    def subset(self, pool: Sequence[str], limit: int) -> tuple[str, ...]:
        """Return up to ``limit`` distinct pool members, in pool order."""
        if not pool:
            return ()
        chosen = {pool[self.below(len(pool))] for _ in range(self.below(limit + 1))}
        return tuple(entry for entry in pool if entry in chosen)


@dataclass(frozen=True)
class GeneratedSet:
    """One generated item set and the seed that produced it."""

    seed: int
    items: tuple[SchedulingItem, ...]


def generate_item(generator: SeededGenerator, key: int) -> SchedulingItem:
    """Generate one scheduling item with optional band, estimate, and access."""
    paths = generator.subset(PATH_POOL, 3)
    radius = BlastRadius(
        paths=paths,
        modules=generator.subset(MODULE_POOL, 1),
        shared_surfaces=generator.subset(SURFACE_POOL, 1),
        contracts=generator.subset(CONTRACT_POOL, 1) if generator.below(4) == 0 else (),
        source="declared",
        computed_at=COMPUTED_AT,
    )
    reads = generator.subset((*paths, *radius.shared_surfaces), 2)
    access = ItemAccess(
        read_paths=reads,
        separable_paths=tuple(p for p in generator.subset(paths, 2) if p not in reads),
    )
    estimate = 5 + generator.below(120) if generator.below(2) == 0 else None
    band = BAND_POOL[generator.below(len(BAND_POOL))]
    return SchedulingItem(key, radius, band, access, estimate)


def generated_sets(base_seed: int) -> list[GeneratedSet]:
    """Generate the item sets of one base seed, each tagged with its own seed."""
    sets: list[GeneratedSet] = []
    for offset in range(SETS_PER_SEED):
        seed = base_seed * 1000 + offset
        generator = SeededGenerator(seed)
        count = 2 + generator.below(5)
        sets.append(
            GeneratedSet(
                seed,
                tuple(generate_item(generator, key) for key in range(1, count + 1)),
            )
        )
    return sets


def schedule(items: Sequence[SchedulingItem]) -> list[dict[str, object]]:
    """Schedule under speed_first and return every serialized record."""
    result = schedule_conflict_edges(items, CONFIG, mode="speed_first")
    return [edge.to_dict() for edge in result.edges] + [
        overlap.to_dict() for overlap in result.tolerated_overlaps
    ]


def by_key(items: Sequence[SchedulingItem]) -> dict[int, SchedulingItem]:
    """Index the items of a set by key."""
    return {item.key: item for item in items}


def decide(first: SchedulingItem, second: SchedulingItem) -> PairDecision:
    """Decide one ordered pair under speed_first with both items' data."""
    return decide_pair(
        first.radius,
        second.radius,
        CONFIG,
        band_a=first.band,
        band_b=second.band,
        access_a=first.access,
        access_b=second.access,
        mode="speed_first",
        estimated_a=first.estimated_minutes,
        estimated_b=second.estimated_minutes,
    )


@pytest.mark.parametrize("base_seed", BASE_SEEDS)
def test_property_every_edge_costs_more_than_its_benefit(base_seed: int) -> None:
    """At tolerance 100 an edge is recorded only when cost exceeds benefit."""
    for generated in generated_sets(base_seed):
        result = schedule_conflict_edges(generated.items, CONFIG, mode="speed_first")

        for edge in result.edges:
            assert edge.cost > edge.benefit, f"seed={generated.seed} {edge}"
        for overlap in result.tolerated_overlaps:
            assert overlap.cost <= overlap.benefit, f"seed={generated.seed} {overlap}"


@pytest.mark.parametrize("base_seed", BASE_SEEDS)
def test_property_records_carry_integer_prices_and_a_cost_class(base_seed: int) -> None:
    """Every edge and tolerated overlap carries integer prices and a class."""
    for generated in generated_sets(base_seed):
        for record in schedule(generated.items):
            label = f"seed={generated.seed} {record}"
            assert type(record["cost"]) is int, label
            assert type(record["benefit"]) is int, label
            assert record["cost_class"] in COST_CLASSES, label


@pytest.mark.parametrize("base_seed", BASE_SEEDS)
def test_property_no_speed_first_decision_is_hard(base_seed: int) -> None:
    """Every edge records hard false, and every tolerated pair decides hard false."""
    for generated in generated_sets(base_seed):
        result = schedule_conflict_edges(generated.items, CONFIG, mode="speed_first")
        items = by_key(generated.items)

        for edge in result.edges:
            assert edge.hard is False, f"seed={generated.seed} {edge}"
        # The overlap record has no hard field, so it is read from the decision.
        for overlap in result.tolerated_overlaps:
            decision = decide(items[overlap.a], items[overlap.b])
            assert decision.hard is False, f"seed={generated.seed}"


@pytest.mark.parametrize("base_seed", BASE_SEEDS)
def test_property_edges_are_detected_conflicts(base_seed: int) -> None:
    """The edge set is a subset of the pairs the relation detects."""
    for generated in generated_sets(base_seed):
        result = schedule_conflict_edges(generated.items, CONFIG, mode="speed_first")
        items = by_key(generated.items)

        for edge in result.edges:
            detected = conflicts(items[edge.a].radius, items[edge.b].radius, CONFIG)
            assert detected.conflict, f"seed={generated.seed} {edge}"


@pytest.mark.parametrize("base_seed", BASE_SEEDS)
def test_property_result_is_invariant_to_input_order(base_seed: int) -> None:
    """Reversing or rotating the input leaves the scheduling result unchanged."""
    for generated in generated_sets(base_seed):
        items = list(generated.items)
        expected = schedule_conflict_edges(items, CONFIG, mode="speed_first")
        rotated = items[1:] + items[:1]

        for reordered in (list(reversed(items)), rotated):
            observed = schedule_conflict_edges(reordered, CONFIG, mode="speed_first")
            assert observed == expected, f"seed={generated.seed}"


@pytest.mark.parametrize("base_seed", BASE_SEEDS)
def test_property_pair_decision_is_symmetric(base_seed: int) -> None:
    """Swapping the two items, with their data, leaves the decision unchanged."""
    for generated in generated_sets(base_seed):
        for index, first in enumerate(generated.items):
            for second in generated.items[index + 1 :]:
                forward = decide(first, second)
                backward = decide(second, first)
                label = f"seed={generated.seed} pair=({first.key}, {second.key})"
                assert forward == backward, label


def test_generator_is_deterministic_and_exercises_every_class() -> None:
    """The same seed yields the same sets, and the corpus reaches every class."""
    first = generated_sets(BASE_SEEDS[0])
    second = generated_sets(BASE_SEEDS[0])
    classes = {
        record["cost_class"]
        for base_seed in BASE_SEEDS
        for generated in generated_sets(base_seed)
        for record in schedule(generated.items)
    }
    results = [
        schedule_conflict_edges(generated.items, CONFIG, mode="speed_first")
        for base_seed in BASE_SEEDS
        for generated in generated_sets(base_seed)
    ]

    assert first == second
    assert classes == set(COST_CLASSES)
    # Both record kinds occur, so no property above holds vacuously.
    assert sum(len(result.edges) for result in results) > 0
    assert sum(len(result.tolerated_overlaps) for result in results) > 0
