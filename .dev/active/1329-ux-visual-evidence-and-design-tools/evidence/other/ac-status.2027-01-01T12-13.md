# Acceptance criteria status

Timestamp: 2027-01-01T12-13
Command: review of each criterion in `spec.md` and `user-story.md` against the final gates (`qa-gates/local-final-qc.2027-01-01T12-12.md`)
EXIT_CODE: 0
Output Summary: 42 of 49 criteria are checked. The other 7 are marked `(pending integration CI)` and stay open. No criterion text changed.

Every test file below passed in the final Pester run. Files without a path are under `tests/scripts/claude-lib/ux-evidence/`; `UxGateState.Readiness.Tests.ps1` is under `tests/scripts/claude-lib/ux-workflow/`.

## spec.md

| Line | Criterion | State | Evidence |
| --- | --- | --- | --- |
| 640 | UX-03: entries per source and viewport | checked | `UxEvidenceCapture.Tests.ps1`; mocked browser seam; paths and hashes asserted |
| 641 | UX-03: viewport order and defaults | checked | `UxEvidenceCapture.Viewport.Tests.ps1` |
| 642 | UX-03: absent source and remote reference | checked | `UxEvidenceCapture.Tests.ps1` |
| 643 | Process seam | checked | `UxEvidenceCapture.Contract.Tests.ps1`, `UxEvidenceCapture.Tests.ps1`; AST check of the two seams; no temporary file and no environment variable in the suites |
| 644 | Portable Chrome resolution | checked | `UxChromeResolution.Tests.ps1`; Windows, macOS, and Linux through injected host inputs |
| 645 | Chrome arguments | checked | `UxChromeResolution.Tests.ps1`, `UxEvidenceCapture.Tests.ps1` |
| 646 | PNG validation | checked | `UxEvidenceCapture.Tests.ps1`, `UxEvidenceCapture.Process.Tests.ps1` |
| 647 | Hashing | checked | `UxEvidenceCapture.Tests.ps1`, `UxEvidenceCapture.Contract.Tests.ps1`; empty-input and `abc` vectors; call to the wave-0 hash function |
| 648 | Failed capture | checked | `UxEvidenceCapture.Tests.ps1`, `UxGateState.Readiness.Tests.ps1`; no entry for a failed output; the wave-0 readiness query keeps a gate without a manifest pending |
| 649 | Prose never accepted | checked | `UxEvidenceCapture.Tests.ps1`, `UxPenpotObservation.Tests.ps1` |
| 650 | Manifest shape | checked | `UxEvidenceCapture.Contract.Tests.ps1`, `UxPenpotObservation.Tests.ps1`; round trips through `New-UxApprovalManifest`; the wave-0 contract was present at Phase 0 |
| 651 | UX-11: not configured | checked | `UxPenpotObservation.Tests.ps1`, `Invoke-UxPenpotAdapter.Tests.ps1`, `UxEvidenceCapture.Contract.Tests.ps1`; the capture module imports no Penpot module |
| 652 | UX-12: disconnect reasons | checked | `UxPenpotObservation.Tests.ps1`; labeled fixtures |
| 653 | UX-12: missing export and digest mismatch | checked | `UxPenpotObservation.Tests.ps1`, `Invoke-UxPenpotAdapter.Tests.ps1` |
| 654 | UX-12: valid export entries | checked | `UxPenpotObservation.Tests.ps1` |
| 655 | UX-12: explicit targets and scope | checked | `UxPenpotObservation.Tests.ps1`, `UxPenpotJournal.Tests.ps1` |
| 656 | UX-12: serialization | checked | `UxPenpotJournal.Tests.ps1` |
| 657 | UX-12: idempotent resume | checked | `UxPenpotJournal.Tests.ps1`, `Invoke-UxPenpotAdapter.Tests.ps1` |
| 658 | UX-12: non-destructive scope | checked | `UxPenpotObservation.Tests.ps1`, `UxPenpotJournal.Tests.ps1` |
| 659 | UX-12: unknown errors | checked | `UxPenpotObservation.Tests.ps1`, `Invoke-UxPenpotAdapter.Tests.ps1` |
| 660 | UX-12: I3 fallback | checked | `UxPenpotJournal.Tests.ps1`, `UxPenpotRunbook.Tests.ps1`; five labeled fixtures; section 8 of the runbook |
| 661 | Fixture guard | checked | `UxPenpotFixtures.Tests.ps1`, `UxPenpotObservation.Tests.ps1` |
| 662 | Credentials and configuration | checked | `UxPenpotRunbook.Tests.ps1`, `UxPenpotFixtures.Tests.ps1`; leak scan 0 failures |
| 663 | Live-check runbook | checked | `UxPenpotRunbook.Tests.ps1`; `penpot-live-check.*.md` records `unverified` |
| 664 | UX-13: templates and tokens | checked | `UxPreviewTemplates.Tests.ps1` |
| 665 | UX-13: disclaimer | checked | `UxPreviewTemplates.Tests.ps1` |
| 666 | No npm dependency | checked | `UxPreviewTemplates.Tests.ps1`; neither `package.json` is in the branch diff |

Pending integration CI, unchecked:

- Bundle copies and manifest: every new `.claude/lib/ux-evidence/` file has a byte-identical copy under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/` and a `core.json` entry, and the resource-contract, pack-manifest-completeness, and dependency-closure suites pass (pending integration CI).
- Coverage: each new PowerShell production file under `.claude/lib/ux-evidence/` has line coverage >= 85% (no branch gate applies to PowerShell) (pending integration CI).
- File size: every new production and test file stays at or below 800 lines, with no PowerShell production file above the 500-line guidance tier without a recorded split assessment (pending integration CI).
- Toolchain: formatting, PSScriptAnalyzer linting, and the Pester suites pass in a single clean pass on the integration branch (pending integration CI).

## user-story.md

| Line | Criterion | State | Evidence |
| --- | --- | --- | --- |
| 90 | UX-03: PNG and hash per source and viewport | checked | `UxEvidenceCapture.Tests.ps1`; also seen with a real browser in the non-gate `chrome-smoke.*.md` |
| 91 | UX-03: viewport order | checked | `UxEvidenceCapture.Viewport.Tests.ps1` |
| 92 | Specific failure codes | checked | `UxEvidenceCapture.Tests.ps1`, `UxEvidenceCapture.Viewport.Tests.ps1`, `UxChromeResolution.Tests.ps1`, `Invoke-UxEvidenceCapture.Tests.ps1` |
| 93 | Prose is never evidence | checked | `UxEvidenceCapture.Tests.ps1`, `UxPenpotObservation.Tests.ps1` |
| 94 | Portable Chrome and sandbox opt-in | checked | `UxChromeResolution.Tests.ps1`, `UxEvidenceCapture.Tests.ps1`; real browser only on Linux |
| 95 | Unit tests behind seams | checked | `UxEvidenceCapture.Contract.Tests.ps1` |
| 96 | UX-11: works without Penpot | checked | `UxPenpotObservation.Tests.ps1`, `Invoke-UxPenpotAdapter.Tests.ps1`, `UxEvidenceCapture.Contract.Tests.ps1` |
| 97 | UX-12: specific reports | checked | `UxPenpotObservation.Tests.ps1`, `UxPenpotJournal.Tests.ps1`; labeled fixtures |
| 98 | UX-12: explicit, serialized, resumable writes | checked | `UxPenpotJournal.Tests.ps1`, `Invoke-UxPenpotAdapter.Tests.ps1` |
| 99 | UX-12: hashed SVG export | checked | `UxPenpotObservation.Tests.ps1` |
| 100 | Fixture labels and live status | checked | `UxPenpotFixtures.Tests.ps1`, `UxPenpotObservation.Tests.ps1` |
| 101 | Runbook and unverified live check | checked | `UxPenpotRunbook.Tests.ps1`; `penpot-live-check.*.md` |
| 102 | No credential and no configuration edit | checked | `UxPenpotRunbook.Tests.ps1`, `UxPenpotFixtures.Tests.ps1` |
| 103 | UX-13: templates, guidance, disclaimer | checked | `UxPreviewTemplates.Tests.ps1` |
| 104 | No npm dependency | checked | `UxPreviewTemplates.Tests.ps1` |

Pending integration CI, unchecked:

- Every new `.claude/lib/ux-evidence/` file has a byte-identical bundle copy and a `core.json` entry, and the bundle and pack-manifest contract suites pass (pending integration CI).
- New PowerShell production files each reach line coverage >= 85% (no branch gate for PowerShell) (pending integration CI).
- All new files stay within the 500/700/800 line tiers, with none above 800 lines (pending integration CI).

## Limits

- The live Penpot check is unverified. Every Penpot result is from a labeled synthetic fixture.
- The local figures for the pending criteria meet the thresholds: lowest coverage of a new file 91.84%, largest new file 484 lines, bundle and manifest suites without a failure.
