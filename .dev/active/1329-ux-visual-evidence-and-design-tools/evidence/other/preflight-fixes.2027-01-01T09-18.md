# Preflight Fixes

Timestamp: 2027-01-01T09-18
Plan: .dev/active/1329-ux-visual-evidence-and-design-tools/plan.2026-12-30T20-19.md
Command: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.validate_orchestration_artifacts plan .dev/active/1329-ux-visual-evidence-and-design-tools/plan.2026-12-30T20-19.md
EXIT_CODE: 0
Output Summary: plan validation passed before and after the fixes.
Signal: PREFLIGHT: REVISIONS REQUIRED (three substantive defects, returned separately)

No task was added, removed, or reordered, no box was checked, and no acceptance-criterion text changed.

## Gaps Decided by the Orchestrator

1. [P1-T2] | missing requirement and test | An output file that exists before its capture starts is a per-output `UX_CAPTURE_NO_OUTPUT` record: no Chrome start, no entry, no overwrite or deletion, both remedies in the message, other captures continue. Spec Behavior, run function, failure-code table, and Durable records; plan Reconciled Wave-0 Contracts, task behavior and tests; row PF-001.
2. [P1-T3] | missing requirement and test | `;`-separated `-Viewport` and `-SourcePath` arguments, the viewport value form, and the malformed-value refusal. Spec entry-script section and failure-code table; task behavior and tests; rows PF-002 to PF-004.
3. Spec `## Constraints & Risks` | stale statement | The sentence now states that the wave-0 contracts are merged and reconciled.

## Further Fixes

4. [P1-T2] | missing test | An `html-source` entry is added only for a source with at least one successful capture. Spec Behavior, R-039, PF-005.
5. [P1-T2] | missing test | A scale other than 1 is verified in the IHDR size check. PF-006.
6. [P1-T2] | wrong inventory row | R-032 named a mocked case; the real reader is now tested with an absent path and a tracked zero-byte file.
7. [P1-T2] | validator-blind: analyzer finding | `Read-UxEvidenceBytes` has a plural noun fixed by the specification, so the task names the `PSUseSingularNouns` suppression that the zero-finding condition of P3-T2 needs.
8. [P1-T1] | missing test | The `file:///` URL encodes a space and `#`, keeps a drive prefix, and does not double a leading slash. PF-007; the CI-only Pre-Mortem bullet was adjusted to match.
9. [P2-T6], [P1-T2] | missing task text and wrong inventory row | R-077 cited a runbook step that P2-T6 did not list. Inline SVG text carries `http://` namespace names, which the remote-reference check refuses, so the wrapper page embeds the stored SVG bytes as a base64 data URI. Spec Exports bullet, runbook content and token, capture test, R-077.
10. [P2-T2] | missing test | `-ExportPath` is normalized to forward slashes, because the wave-0 manifest refuses a backslash. Spec export function; PF-012.
11. [P2-T3] | missing test | `dispatch` and `probe` carry the `op_id` and the `ux-op-id` marker; a `confirmed` operation is not dispatched again; a `failed` record closes the operation. Spec next-action function; PF-008 to PF-010.
12. [P2-T3] | missing test | The spec offers only creation and reversible property changes, so every other write kind is refused, not only delete and replace. R-065.
13. [P2-T4] | missing task text and test | `verify-scope` appends the `scope_verified` record that a write needs, only on a match. Spec adapter section; PF-011.
14. [P2-T5] | missing test | The IPC template tokens `ElectronApi` and `window.electronAPI`. PF-013.
