# Preflight Fixes

Timestamp: 2027-01-01T09-29
Plan: .dev/active/1329-ux-visual-evidence-and-design-tools/plan.2026-12-30T20-19.md
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1329-ux-visual-evidence-and-design-tools/plan.2026-12-30T20-19.md
EXIT_CODE: 0
Output Summary: plan validation passed before and after the fixes.
Signal: PREFLIGHT: ALL CLEAR

No task was added, removed, or reordered, no box was checked, and no acceptance-criterion text changed.
The three earlier substantive defects (lock lifetime, I3 outcomes, Chrome profile directory) and the Chrome time limit are settled.

## Decided by the Orchestrator

1. [P1-T2] | missing requirement and test | The last 12 bytes of a capture must be the complete zero-length IEND chunk with its CRC, otherwise `UX_CAPTURE_NOT_PNG`. Spec behavior, API, failure-code table, and testing strategy; task text; synthetic PNG builders; R-034 and PF-014; the scenario step of user-story.md.

## Undefined Details and Missing Tests

2. [P1-T2] | missing test | A supplied empty viewport list and a scaled size that is not whole are refused; products are decimal, because 1440 times 1.1 is not exact in binary arithmetic. PF-015.
3. [P1-T2] | missing requirement and test | The plan tested that prose source text gives no entry, but no rule refused it. A file without an HTML extension or an `<html` tag is `UX_CAPTURE_SOURCE_MISSING`. PF-016.
4. [P1-T2] | missing test | The remote-reference scheme check ignores letter case. PF-017.
5. [P1-T2] | missing test | The upper time limit bound (3601 refused), a profile path beside the repository root, and host-absolute test paths for the Windows shards. R-110 and R-117.
6. [P2-T2] | missing requirement and test | Error text or a truncated file stored as an export would have become an entry. The export must be a complete XML document with root `svg`, otherwise `PENPOT_EXPORT_MISSING`. PF-018.
7. [P2-T2] | undefined detail | The records that prove each live step are named, and only `source` exactly `live` counts. An empty journal test was added for R-086. PF-019.
8. [P2-T3] | undefined detail | Records of an open operation are accepted only from the lock holder, a repeated `dispatched` record needs a preceding `unknown`, and the lock check and append are one step. PF-020 to PF-022.
9. [P2-T3] | undefined detail | The latest `scope_verified` record decides the scope, the order of the `next` checks is fixed, the canonical payload has sorted keys, and absent or malformed journals are defined. PF-023, PF-024.
10. [P2-T4] | undefined detail | The adapter parameters for kind, payload, state, owner decision, export path, and digest, and the rules of `record` and `export`. PF-025 to PF-027.
