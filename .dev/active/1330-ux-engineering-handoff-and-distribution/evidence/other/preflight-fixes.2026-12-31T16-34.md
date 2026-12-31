# Preflight Fixes (Round Five)

Timestamp: 2026-12-31T16-34
Plan: .dev/active/1330-ux-engineering-handoff-and-distribution/plan.2026-12-30T20-19.md

## Fix 1

- Location: [P0-T3]
- Defect class: wording ambiguity whose intent is unambiguous (validator-blind)
- Change: the inventory row previously recorded either the target manifests or `virtual: .codex/lib/ux-workflow`. That wording read as if a file published through the Codex virtual directory needs no manifest entry. `extensions/drm-harness/resources/codex-and-agents-customizations/pack-manifests/core.json` lists the existing virtual-directory files (for example `.codex/lib/epic-wave/EpicWave.psm1`), and `test_ux_epic_paths_listed_in_core_manifests` of [P3-T2] requires each published `.codex/lib/ux-workflow/` path to be in the Codex `core.json`. The row now records `virtual: .codex/lib/ux-workflow` in addition to the target, and the target is the Codex `core.json` entry of the `.codex/lib/ux-workflow/` path. The assertions of [P3-T2] are unchanged.
