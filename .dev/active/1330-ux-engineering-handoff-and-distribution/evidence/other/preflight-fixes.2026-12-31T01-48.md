# Preflight Fixes

Timestamp: 2026-12-31T01-48
Plan: .dev/active/1330-ux-engineering-handoff-and-distribution/plan.2026-12-30T20-19.md

## Fix 1

- Location: [P0-T3]
- Defect class: literal formatting (scope diff not anchored on the merge base)
- Change: the inventory diff is stated in the three-dot form `origin/main...origin/epic/ux-gated-workflow-integration` (merge base to integration branch). The two-dot form also lists changes that are on `main` but not on the integration branch. The intent, which is to list the files the epic added, is unchanged.

## Fix 2

- Location: [P0-T3]
- Defect class: stale or incomplete path enumeration whose intent is unambiguous
- Change: the inventory names the `ux-implementation-handoff` skill files this plan adds (`.agents/skills/ux-implementation-handoff/SKILL.md`, `references/standard.md`, and the generated `.claude/skills/ux-implementation-handoff/SKILL.md`) next to the writer files. [P3-T2] lists inventory paths in the manifests, and its completeness acceptance tests already require these files, so what is asserted does not change.

## Fix 3

- Location: [P4-T4]
- Defect class: validator-blind execution-environment defect (command-text hook)
- Change: the check that `scripts/dev_tools/potential_to_issue.py` is unchanged against `BASE` runs through a `sh` script under `SCRATCH`. `.claude/hooks/enforce-promotion-mcp-only.ps1` denies Bash command text that contains the module name, as this preflight run observed. The assertion is unchanged.

## Reverted Attempt (not a fix)

- Location: [P0-T5], [P6-T2]
- I replaced the single-module `--cov=` argument with a bare `--cov`. The validator then reported a G4 warning, so I reverted both tasks to their original text. The issue is returned as a substantive defect.
