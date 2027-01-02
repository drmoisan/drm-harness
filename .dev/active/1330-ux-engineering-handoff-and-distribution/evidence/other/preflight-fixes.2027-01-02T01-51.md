# Preflight Fixes (Plan Version 0.6)

Timestamp: 2027-01-02T01-51
Plan: .dev/active/1330-ux-engineering-handoff-and-distribution/plan.2026-12-30T20-19.md

No test was run. The plan validator (Python CLI, `plan` subcommand) passed before and after the edits.

## Fix 1

- Location: [P1-T1], inventory rows W38 (PF) and U02
- Defect class: missing test that an existing task can own
- Change: `spec.md` states that a record marked as a fixture is refused by the command-line writer. The plan validated the mark on the G4 record only. The mapping of `UPSTREAM_GATE_NOT_CURRENT` and one test now cover a G1 to G3 record.

## Fix 2

- Location: [P1-T2], `Content` tests
- Defect class: ambiguous upstream call
- Change: `Get-UxInvalidatedGates` takes the changed tags without the `input:` prefix. A prefixed value reopens nothing. The task text now says so.

## Fix 3

- Location: [P1-T2], `Paths` tests, inventory row I05 (PF)
- Defect class: missing test that an existing task can own
- Change: `Resolve-DevelopmentDocsRoot` returns `Succeeded` false for an unknown root value. The writer throws the resolver's reason before any write; a test is named.

## Fix 4

- Location: [P1-T3], `RepositoryRoot` default
- Defect class: validator-blind defect, form that an existing contract test rejects
- Change: `pack_manifest_dependency_scan.py` reads a `Join-Path` from the script folder to a parent folder as a dependency target, so `test_push_down_pack_manifest_dependency_closure.py` would fail. The text names the nested `Split-Path` form, which the scanner accepts.

## Fix 5

- Location: [P1-T3], inventory row A01
- Defect class: missing test that an existing task can own
- Change: `spec.md` assigns exit code 2 to invalid arguments. The cases now include a `-SliceNumber` that is not a positive integer.

## Fix 6

- Location: [P1-T4]
- Defect class: incomplete handling of a branch that the plan already allows
- Change: if [P1-T2] splits the module, the fixed expected lists of [P0-T3] would lack the second file and the placement test would fail. [P1-T4] then writes a newer inventory file with the added paths.

## Fix 7

- Location: [P3-T1], existing tests that read the constant
- Defect class: existing test without a disposition
- Change: `test_push_down_codex_and_agents_virtual_paths.py` and `codex-agents-customizations.test.ts` read the virtual root constants by containment and are now listed as unchanged.
