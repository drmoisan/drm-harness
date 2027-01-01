"""Unit and fixture tests for speed-first pricing (issue #1294, P1-T1).

Covers ``scripts/dev_tools/_blast_radius_speed_first.py``: every row of the
class table, class-once pricing, the first-reason rule, the tie and tolerance-0
verdicts, the benefit from ``estimated_minutes`` and its band fallback, the
remediation-minutes order, the built-in defaults, and every reader error. The
shared corpus under ``tests/fixtures/blast_radius/speed_first`` is read in
place; no temporary file is created and no external process is started.
"""

from __future__ import annotations

import copy
from typing import TYPE_CHECKING, cast

import pytest

from scripts.dev_tools._blast_radius_scheduling import (
    ItemAccess,
    config_conflict_tolerance,
)
from scripts.dev_tools._blast_radius_speed_first import (
    SpeedFirstConfig,
    classify_pair,
    decide_pair_speed_first,
    speed_first_config,
)
from scripts.dev_tools.compute_blast_radius import BlastRadius
from tests.scripts.dev_tools.blast_radius_speed_first_test_support import (
    ERRORS_STEM,
    case_config,
    fixture_items,
    load_fixture,
    pairwise_speed_first,
    records,
    scheduling_stems,
)

if TYPE_CHECKING:
    from collections.abc import Mapping, Sequence

NO_ACCESS = ItemAccess()
BASE_STEM = "speed-first-ac5-surfaces-same-file-contract"


def radius(
    *,
    paths: Sequence[str] = (),
    modules: Sequence[str] = (),
    shared_surfaces: Sequence[str] = (),
    contracts: Sequence[str] = (),
) -> BlastRadius:
    """Build a declared radius whose unspecified levels are empty."""
    return BlastRadius(
        paths=paths,
        modules=modules,
        shared_surfaces=shared_surfaces,
        contracts=contracts,
        source="declared",
        computed_at="2026-12-30T00-00",
    )


def base_config() -> dict[str, object]:
    """Return a fresh copy of the corpus base config (committed minutes)."""
    return copy.deepcopy(
        dict(cast("Mapping[str, object]", load_fixture(BASE_STEM)["config"]))
    )


def classes(
    a: BlastRadius,
    b: BlastRadius,
    *,
    access_a: ItemAccess = NO_ACCESS,
    access_b: ItemAccess = NO_ACCESS,
    config: Mapping[str, object] | None = None,
) -> tuple[str, ...]:
    """Classify one pair under the base config."""
    cfg = base_config() if config is None else config
    return classify_pair(
        a,
        b,
        cfg,
        config_conflict_tolerance(cfg),
        speed_first_config(cfg),
        access_a=access_a,
        access_b=access_b,
    )


@pytest.mark.parametrize("stem", scheduling_stems())
def test_fixture_pairwise_decisions_match_pinned_expectations(stem: str) -> None:
    """Each fixture case reproduces its pinned per-pair speed-first decisions."""
    fixture = load_fixture(stem)
    if fixture.get("entry_point_only"):
        pytest.skip("the absent-key fixture is decided by the entry point (P1-T2)")
    items = fixture_items(fixture)
    config = cast("Mapping[str, object]", fixture["config"])

    for index, case in enumerate(records(fixture["cases"])):
        edges, tolerated = pairwise_speed_first(
            items,
            case_config(config, case),
            cast("int | None", case.get("remediation_minutes")),
        )

        label = f"{stem} case {index}"
        assert edges == case["expected_edges"], label
        assert tolerated == case["expected_tolerated"], label


def test_path_pair_rows() -> None:
    """Each path-pair row of the class table yields its class."""
    read_a = ItemAccess(read_paths=("src/x.py",))
    separable = ItemAccess(separable_paths=("src/x.py",))
    same = radius(paths=["src/x.py"])

    assert classes(same, same, access_a=read_a) == ("read_only",)
    assert classes(same, same, access_b=ItemAccess(read_paths=("src/**",))) == (
        "read_only",
    )
    assert classes(radius(paths=["CHANGELOG.md"]), radius(paths=["CHANGELOG.md"])) == (
        "mergeable",
    )
    assert classes(
        radius(paths=[".claude/rules/a.md"]), radius(paths=[".claude/rules/a.md"])
    ) == ("mergeable",)
    assert classes(same, same, access_a=separable, access_b=separable) == ("mergeable",)
    assert classes(same, same, access_a=separable) == ("remediation",)
    assert classes(radius(paths=["src"]), same) == ("mergeable",)
    assert classes(radius(paths=["src/**"]), same) == ("mergeable",)
    assert classes(same, same) == ("remediation",)


def test_shared_surface_module_and_contract_rows() -> None:
    """Shared surfaces, modules, and contracts classify by their own rows."""
    surface = radius(shared_surfaces=["config/s.json"])
    reads_surface = ItemAccess(read_paths=("config/s.json",))
    module_a = radius(paths=["config/a.json"], modules=["config"])
    module_b = radius(paths=["config/b.json"], modules=["config"])
    reads_module = ItemAccess(read_paths=("config/a.json",))

    assert classes(surface, surface, access_b=reads_surface) == ("read_only",)
    lock = radius(shared_surfaces=["poetry.lock"])
    assert classes(lock, lock) == ("mergeable",)
    assert classes(surface, surface) == ("remediation",)
    assert classes(module_a, module_b, access_a=reads_module) == ("read_only",)
    assert classes(module_a, module_b) == ("mergeable",)
    assert classes(radius(modules=["config"]), radius(modules=["config"])) == (
        "mergeable",
    ), "a module with no path inside it on either side is not read_only"
    contract = radius(contracts=["computeWidget"])
    assert classes(contract, contract, access_a=ItemAccess(read_paths=("**",))) == (
        "remediation",
    )


def test_each_class_contributes_once() -> None:
    """Several mergeable elements cost one pass; adding remediation adds 60."""
    config = base_config()
    tolerance = config_conflict_tolerance(config)
    many = radius(paths=["a/CHANGELOG.md", "b/CHANGELOG.md", "poetry.lock"])
    mixed = radius(paths=["a/CHANGELOG.md", "src/x.py"], contracts=["c"])

    first = decide_pair_speed_first(
        many,
        many,
        config,
        tolerance,
        reasons=["path_overlap"],
        access_a=NO_ACCESS,
        access_b=NO_ACCESS,
    )
    second = decide_pair_speed_first(
        mixed,
        mixed,
        config,
        tolerance,
        reasons=["path_overlap", "contract_dependency"],
        band_a="C4",
        band_b="C4",
        access_a=NO_ACCESS,
        access_b=NO_ACCESS,
    )

    assert (first.cost, first.cost_class, first.hard) == (15, "mergeable", False)
    assert (second.cost, second.cost_class, second.edge) == (75, "remediation", False)
    assert second.reason == "path_overlap", "the reason is the first relation kind"


def test_verdict_tie_tolerated_and_tolerance_zero_strict() -> None:
    """cost == benefit is tolerated; tolerance 0 makes every conflict an edge."""
    config = base_config()
    same = radius(paths=["src/x.py"])
    zero = copy.deepcopy(config)
    cast("dict[str, object]", zero["conflict_tolerance"])["tolerance_percent"] = 0

    tie = decide_pair_speed_first(
        same,
        same,
        config,
        config_conflict_tolerance(config),
        reasons=["path_overlap"],
        estimated_a=60,
        estimated_b=90,
        access_a=NO_ACCESS,
        access_b=NO_ACCESS,
    )
    strict = decide_pair_speed_first(
        same,
        same,
        zero,
        config_conflict_tolerance(zero),
        reasons=["path_overlap"],
        estimated_a=600,
        estimated_b=900,
        access_a=NO_ACCESS,
        access_b=NO_ACCESS,
    )

    assert (tie.cost, tie.benefit, tie.edge) == (60, 60, False)
    assert strict.edge and not strict.hard


def test_benefit_reads_estimate_then_band_then_default_band() -> None:
    """An estimate wins; an absent estimate reads the band or default_band."""
    config = base_config()
    tolerance = config_conflict_tolerance(config)
    same = radius(paths=["src/x.py"])

    def benefit(estimated_b: int | None, band_b: str | None) -> int:
        decision = decide_pair_speed_first(
            same,
            same,
            config,
            tolerance,
            reasons=["path_overlap"],
            estimated_a=200,
            estimated_b=estimated_b,
            band_b=band_b,
            access_a=NO_ACCESS,
            access_b=NO_ACCESS,
        )
        return decision.benefit

    assert benefit(150, None) == 150
    assert benefit(None, "C2") == 45
    assert benefit(None, None) == 30, "absent band reads default_band C1"


def test_remediation_minutes_passed_then_member_then_default() -> None:
    """The passed value wins, then the config member, then 60."""
    config = base_config()
    member = cast("dict[str, object]", config["conflict_tolerance"])
    cast("dict[str, object]", member["speed_first"])["remediation_minutes"] = 50
    absent = copy.deepcopy(config)
    del cast("dict[str, object]", absent["conflict_tolerance"])["speed_first"]
    same = radius(paths=["src/x.py"])

    def cost(cfg: Mapping[str, object], passed: int | None) -> int:
        return decide_pair_speed_first(
            same,
            same,
            cfg,
            config_conflict_tolerance(cfg),
            reasons=["path_overlap"],
            band_a="C4",
            band_b="C4",
            access_a=NO_ACCESS,
            access_b=NO_ACCESS,
            remediation_minutes=passed,
        ).cost

    assert cost(config, 40) == 40
    assert cost(config, None) == 50
    assert cost(absent, None) == 60


def test_no_classified_element_costs_zero() -> None:
    """A conflict reported by an injected relation with no element costs 0."""
    config = base_config()
    decision = decide_pair_speed_first(
        radius(paths=["a.py"]),
        radius(paths=["b.py"]),
        config,
        config_conflict_tolerance(config),
        reasons=["path_overlap"],
        access_a=NO_ACCESS,
        access_b=NO_ACCESS,
    )

    assert (decision.cost, decision.cost_class, decision.edge) == (
        0,
        "read_only",
        False,
    )


def test_empty_reasons_fail_fast() -> None:
    """Pricing without a detected conflict is rejected."""
    config = base_config()
    with pytest.raises(ValueError, match="detected conflict"):
        decide_pair_speed_first(
            radius(),
            radius(),
            config,
            config_conflict_tolerance(config),
            reasons=[],
            access_a=NO_ACCESS,
            access_b=NO_ACCESS,
        )


def test_config_defaults_fixture_reads_built_in_defaults() -> None:
    """conflict_tolerance present, speed_first absent: the reader accepts it (AC-10)."""
    fixture = load_fixture("speed-first-config-defaults")
    config = cast("Mapping[str, object]", fixture["config"])

    config_conflict_tolerance(config)
    reading = speed_first_config(config)

    expected = cast("Mapping[str, object]", fixture["expected_speed_first_config"])
    assert reading == SpeedFirstConfig(
        merge_pass_minutes=cast("int", expected["merge_pass_minutes"]),
        remediation_minutes=cast("int", expected["remediation_minutes"]),
        regenerated_paths=tuple(cast("list[str]", expected["regenerated_paths"])),
    )
    assert reading == SpeedFirstConfig(15, 60, ())


def test_speed_first_config_absent_key_and_partial_member() -> None:
    """An absent key reads the defaults; a partial member defaults the rest."""
    config = base_config()
    member = cast("dict[str, object]", config["conflict_tolerance"])
    member["speed_first"] = {
        "merge_pass_minutes": 7,
        "regenerated_paths": ["b", "a", "b"],
    }

    assert speed_first_config({"version": 1}) == SpeedFirstConfig()
    assert speed_first_config(config) == SpeedFirstConfig(7, 60, ("a", "b"))

    # A member that names only remediation_minutes reads no regenerated paths.
    member["speed_first"] = {"remediation_minutes": 30}
    assert speed_first_config(config) == SpeedFirstConfig(15, 30, ())


@pytest.mark.parametrize(
    "case",
    records(load_fixture(ERRORS_STEM)["cases"]),
    ids=[cast("str", c["name"]) for c in records(load_fixture(ERRORS_STEM)["cases"])],
)
def test_speed_first_reader_errors_name_the_key(case: Mapping[str, object]) -> None:
    """Each invalid speed_first shape fails with the shared error text."""
    tolerance = copy.deepcopy(
        dict(cast("Mapping[str, object]", load_fixture(ERRORS_STEM)["tolerance"]))
    )
    tolerance["speed_first"] = case["speed_first"]
    config = {"version": 1, "conflict_tolerance": tolerance}

    with pytest.raises((TypeError, ValueError)) as direct:
        speed_first_config(config)
    with pytest.raises((TypeError, ValueError)) as through_reader:
        config_conflict_tolerance(config)

    assert str(direct.value) == case["expected_error"]
    assert str(through_reader.value) == case["expected_error"]


def test_reader_still_rejects_other_unknown_members() -> None:
    """Admitting speed_first does not admit any other unknown member."""
    config = base_config()
    cast("dict[str, object]", config["conflict_tolerance"])["speed_second"] = {}

    with pytest.raises(ValueError, match="speed_second"):
        config_conflict_tolerance(config)
