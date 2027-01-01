# Feature Audit: UX visual evidence and design tools (Issue #1329)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1329-ux-visual-evidence-and-design-tools`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-visual-evidence-and-design-tools-1329`
**Work Mode:** `full-feature`
**Audit Type:** Reaudit of remediation cycle 1

---

## Scope and Baseline

- **Base branch:** `epic/ux-gated-workflow-integration` (commit `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9`)
- **Head branch/commit:** `feature/ux-visual-evidence-and-design-tools-1329` (commit `5c605f5f4874325e9dfe3ebb74a7c9f939bfbf47`)
- **Merge base:** `ff4f1ee33ce1b8acaea1b271e5dc54a1ec88b0e9`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt`
  - Secondary baseline diff: `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1329-ux-visual-evidence-and-design-tools/evidence/**`
  - Additional evidence: coverage figures of the committed gate evidence; reviewer runs of the adapter in a scratch directory with synthetic observations
- **Feature folder used:** `.dev/active/1329-ux-visual-evidence-and-design-tools`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` states `- Work Mode: full-feature`.
- **Scope note:** full branch diff, 111 files. No CI run exists for this head, because CI runs on the integration branch after the merge. The seven criteria that name integration CI are therefore UNVERIFIED and not blocking.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1329-ux-visual-evidence-and-design-tools/spec.md`: primary, 31 criteria
- `.dev/active/1329-ux-visual-evidence-and-design-tools/user-story.md`: secondary, 18 criteria

### From spec.md

1. S1: UX-03 (evidence side): for an alternative with one or more HTML sources, `Invoke-UxEvidenceCaptureRun` produces one `png-capture` entry per source and viewport and one `html-source` entry per source, each with a repository-relative forward-slash path and a SHA-256, verified by Pester tests with a mocked browser seam.
2. S2: UX-03 (evidence side): viewports resolve in the order explicit parameter, then profile field `evidence_viewports`, then the documented defaults (`desktop` 1440x900 scale 1; `narrow` 390x844 scale 1), and an invalid viewport fails with `UX_CAPTURE_INVALID_VIEWPORT` before any process start, verified by Pester tests.
3. S3: UX-03 (evidence side): an HTML source that is absent fails with `UX_CAPTURE_SOURCE_MISSING`, and a source that references `http://` or `https://` content fails with `UX_CAPTURE_REMOTE_REFERENCE`, each with no entry emitted.
4. S4: Process seam: `Invoke-UxChromeExe` is the only function that starts a process and `Read-UxEvidenceBytes` is the only file-byte read; unit tests mock both, launch no browser, create no temporary files, and set no environment variables.
5. S5: Portable Chrome resolution: `Resolve-UxChromePath` follows the order explicit parameter, `UX_CHROME_PATH`, `CHROME_PATH`, PATH lookup, platform defaults for Windows, macOS, and Linux, with every host-dependent input injectable; when nothing is found it fails with `UX_CHROME_NOT_FOUND` naming every location tried.
6. S6: Chrome arguments: `Get-UxChromeArgumentList` returns the documented ordered list, includes `--disable-gpu` only for Windows, and includes `--no-sandbox` only on explicit opt-in (`-AllowNoSandbox` or `UX_CHROME_NO_SANDBOX=1`), with the run output recording `no_sandbox_used`.
7. S7: PNG validation: a capture succeeds only when the output exists, starts with the PNG signature followed by an IHDR chunk, and has IHDR width and height equal to viewport times scale; otherwise it fails with `UX_CAPTURE_NO_OUTPUT`, `UX_CAPTURE_NOT_PNG`, or `UX_CAPTURE_SIZE_MISMATCH`, regardless of Chrome's exit code.
8. S8: Hashing: `Get-UxEvidenceSha256` computes SHA-256 over the exact file bytes and returns 64 lowercase hexadecimal characters, verified against the empty-input and `abc` vectors; when wave 0 exports a hash function, the capture tool calls it.
9. S9: Failed capture: a capture failure emits no manifest entry for that output and returns a failure record with its code, while other outputs in the same run still produce entries, so the gate stays pending through the wave-0 readiness query.
10. S10: Prose never accepted: no code path in the capture tool or the Penpot adapter converts prose, an unknown result, or a failure into a manifest entry.
11. S11: Manifest shape: entries match the wave-0 shape recorded at plan Phase 0 (assumed `path`, `sha256`, `kind` in `html-source`, `png-capture`, `penpot-export`, `penpot-target`, `viewport` metadata, and Penpot IDs for `penpot-target`), and Phase 0 records BLOCKED if `.claude/lib/ux-workflow/UxWorkflow.psm1` is absent on the integration branch.
12. S12: UX-11: with no `penpot` tools observed, the adapter reports `not_configured` and `PENPOT_NOT_CONFIGURED`, and evidence capture runs with no Penpot input and no dependency on the adapter modules.
13. S13: UX-12: a disconnected session is reported as `PENPOT_DISCONNECTED` with reason `no_session`, and the documented "appears to be suspended" text is reported with reason `tab_suspended`, verified against labeled fixtures.
14. S14: UX-12: an empty SVG export or an absent export file is reported as `PENPOT_EXPORT_MISSING` with no manifest entry, and a stored export whose hash differs from a supplied plugin-side digest is reported as `PENPOT_EXPORT_DIGEST_MISMATCH`.
15. S15: UX-12: a valid SVG export produces a `penpot-export` entry with the SHA-256 of the stored file and a `penpot-target` entry with `file_id`, `page_id`, and `board_id`.
16. S16: UX-12 explicit targets: a write without explicit `file_id`, `page_id`, and `board_id` targets, or with an implicit target such as `"selection"`, is rejected; a write is released only after a `scope_verified` record matching its targets, and a mismatch yields `PENPOT_SCOPE_MISMATCH` and blocks writes.
17. S17: UX-12 serialization: while an operation on a Penpot file is `dispatched` or `unknown`, `Get-UxPenpotNextAction` releases no further write for that file, and a second session receives `PENPOT_WRITE_LOCKED`.
18. S18: UX-12 idempotent resume: an interrupted `dispatched` operation becomes `unknown` and is probed read-only; a probe that finds the `op_id` marker records `confirmed` without re-dispatch; a probe that finds no marker releases one re-dispatch; a further `unknown` for the same `op_id` yields `PENPOT_RESUME_BLOCKED`.
19. S19: UX-12 non-destructive scope: delete and replace operations are rejected with `PENPOT_UNSUPPORTED_OPERATION`, and the documented file-access error text maps to `PENPOT_UNSUPPORTED_OPERATION`.
20. S20: UX-12 unknown errors: an unrecognized error maps to `PENPOT_UNKNOWN_ERROR` with the raw error text preserved and is never classified as success.
21. S21: UX-12 I3 fallback: when the journal records that plugin data tagging is unavailable, `Resolve-UxPenpotResume` resolves an `unknown` operation from journal state plus a read-back comparison of the board contents against the journaled payload, and records the in-plugin digest comparison as not performed, verified by a labeled fixture test and described in the runbook.
22. S22: Fixture guard: every committed or inline Penpot fixture carries `"fixture": true` and the label `FIXTURE: synthetic Penpot MCP response; not a live result`; fixture observations are recorded as `source: fixture`; `Get-UxPenpotLiveCheckStatus` returns `verified` only from `source: live` records for every live-check step and returns `unverified` for any fixture-only journal.
23. S23: Credentials and configuration: no credential, token, or MCP key is committed, and no code reads or edits `~/.claude.json`, `~/.codex/config.toml`, or the project `.mcp.json`.
24. S24: Live-check runbook: `.claude/lib/ux-evidence/penpot-live-check-runbook.md` documents user-scope registration for Claude Code and Codex, owner authentication, a scoped read, one reversible change on a designated test board, an SVG export with hash, and confirmation of inferences I1 to I3; the live check is reported as `unverified`, naming owner authentication as the missing prerequisite, until the owner runs it (D6, D10).
25. S25: UX-13: `storybook-story.tsx.template` (CSF3), `msw-handlers.ts.template`, `ipc-mock-adapter.ts.template`, `sidecar-mock-adapter.ts.template`, and `preview-guidance.md` exist under `.claude/lib/ux-evidence/templates/`, contain the required tokens, document their placeholder tokens, and the IPC mock does not expose `ipcRenderer` directly, verified by a read-only Pester contract suite.
26. S26: UX-13: every template carries the disclaimer that preview evidence is not validation of native Electron focus, shortcuts, native dialogs, window sizing or scaling, or sidecar lifecycle, and `preview-guidance.md` states that such checks are recorded as not performed until run in the shell.
27. S27: No npm dependency: the root `package.json` and `extensions/drm-harness/package.json` declare no `msw`, `storybook`, or `@storybook/*` dependency and no other new dependency, verified by the template contract suite.
28. S28: Bundle copies and manifest: every new `.claude/lib/ux-evidence/` file has a byte-identical copy under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/` and a `core.json` entry, and the resource-contract, pack-manifest-completeness, and dependency-closure suites pass (pending integration CI).
29. S29: Coverage: each new PowerShell production file under `.claude/lib/ux-evidence/` has line coverage >= 85% (no branch gate applies to PowerShell) (pending integration CI).
30. S30: File size: every new production and test file stays at or below 800 lines, with no PowerShell production file above the 500-line guidance tier without a recorded split assessment (pending integration CI).
31. S31: Toolchain: formatting, PSScriptAnalyzer linting, and the Pester suites pass in a single clean pass on the integration branch (pending integration CI).

### From user-story.md

1. U1: UX-03 (evidence side): as the owner, I receive one PNG per HTML source and viewport for each alternative, each recorded as a `png-capture` manifest entry with a lowercase hexadecimal SHA-256 of the stored bytes, plus an `html-source` entry per source.
2. U2: UX-03 (evidence side): capture viewports come from an explicit list, else the profile field `evidence_viewports`, else the documented defaults (`desktop` 1440x900 scale 1; `narrow` 390x844 scale 1).
3. U3: As the owner, I see a specific failure code (`UX_CAPTURE_NO_OUTPUT`, `UX_CAPTURE_NOT_PNG`, `UX_CAPTURE_SIZE_MISMATCH`, `UX_CHROME_NOT_FOUND`, `UX_CAPTURE_SOURCE_MISSING`, `UX_CAPTURE_REMOTE_REFERENCE`, or `UX_CAPTURE_INVALID_VIEWPORT`) for any capture that fails, no manifest entry is emitted for it, and the gate stays pending.
4. U4: Prose is never accepted as evidence: no failure, unknown result, or prose description becomes a manifest entry.
5. U5: Chrome is resolved portably on Windows, macOS, and Linux through an explicit path, `UX_CHROME_PATH`, `CHROME_PATH`, PATH lookup, or platform defaults, and `--no-sandbox` is used only on explicit opt-in recorded in the run output.
6. U6: Unit tests launch no browser, create no temporary files, and set no environment variables; the browser and file reads sit behind mocked seams.
7. U7: UX-11: without Penpot configured, the adapter reports `PENPOT_NOT_CONFIGURED`, and evidence capture and the other stages work without it.
8. U8: UX-12: a disconnect (`PENPOT_DISCONNECTED`), a missing export (`PENPOT_EXPORT_MISSING`), a scope mismatch (`PENPOT_SCOPE_MISMATCH`), a locked write (`PENPOT_WRITE_LOCKED`), an unsupported or destructive operation (`PENPOT_UNSUPPORTED_OPERATION`), and an unrecognized error (`PENPOT_UNKNOWN_ERROR`, raw text preserved) are each reported specifically against labeled fixtures.
9. U9: UX-12: writes require explicit file, page, and board targets verified before release, are serialized per Penpot file, and resume after interruption confirms or re-dispatches once without duplicate or destructive changes; a repeated unknown result yields `PENPOT_RESUME_BLOCKED`.
10. U10: UX-12: a valid Penpot SVG export is hashed from the stored file and recorded as `penpot-export` and `penpot-target` entries with its Penpot IDs.
11. U11: Every simulated Penpot response is labeled as a fixture, and the live-check status is `verified` only from live records; fixture success is never reported as a live result.
12. U12: The live-check runbook exists, and the live check is reported as `unverified`, naming owner authentication as the missing prerequisite, until the owner runs it (D6, D10).
13. U13: No credential is committed and no user configuration (`~/.claude.json`, `~/.codex/config.toml`) or project `.mcp.json` is edited.
14. U14: UX-13: Storybook CSF3, MSW HTTP handler, IPC mock-adapter, and sidecar mock-adapter templates plus preview guidance exist, handle HTTP and IPC boundaries, and each carries the disclaimer that preview evidence is not native Electron validation.
15. U15: No npm dependency is added to the root `package.json` or `extensions/drm-harness/package.json`.
16. U16: Every new `.claude/lib/ux-evidence/` file has a byte-identical bundle copy and a `core.json` entry, and the bundle and pack-manifest contract suites pass (pending integration CI).
17. U17: New PowerShell production files each reach line coverage >= 85% (no branch gate for PowerShell) (pending integration CI).
18. U18: All new files stay within the 500/700/800 line tiers, with none above 800 lines (pending integration CI).

---

## Acceptance Criteria Evaluation

Test files are under `tests/scripts/claude-lib/ux-evidence/`. The reviewer read them and did not re-run the suite. The remediation gate repeats all of these files after the fixes: 588 passed, 0 failed.

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|-----------|--------|----------|--------------------------|-------|
| S1 | UX-03 (evidence side) | PASS | UxEvidenceCapture.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S2 | UX-03 (evidence side) | PASS | UxEvidenceCapture.Viewport.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S3 | UX-03 (evidence side) | PASS | UxEvidenceCapture.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S4 | Process seam | PASS | UxEvidenceCapture.Contract.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | The Penpot journal has its own line-I/O seams, as the spec API section states |
| S5 | Portable Chrome resolution | PASS | UxChromeResolution.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S6 | Chrome arguments | PASS | UxChromeResolution.Tests.ps1; UxEvidenceCapture.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S7 | PNG validation | PASS | UxEvidenceCapture.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S8 | Hashing | PASS | UxEvidenceCapture.Tests.ps1; UxEvidenceCapture.Contract.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S9 | Failed capture | PASS | UxEvidenceCapture.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S10 | Prose never accepted | PASS | UxEvidenceCapture.Tests.ps1; UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S11 | Manifest shape | PASS | UxEvidenceCapture.Contract.Tests.ps1; upstream-contract evidence | launcher `pester` suite, final run (read from evidence) | - |
| S12 | UX-11 | PASS | UxPenpotObservation.Tests.ps1; UxEvidenceCapture.Contract.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S13 | UX-12 | PASS | UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S14 | UX-12 | PASS | UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S15 | UX-12 | PASS | UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | Finding F4 concerns the observation that `export` accepts, not the entry format |
| S16 | UX-12 explicit targets | PARTIAL | UxPenpotJournal.Tests.ps1; UxPenpotObservation.Tests.ps1; reviewer reproduction | launcher `pester` suite, final run (read from evidence) | Explicit targets and text identifiers are checked. F4: an observation whose identifiers are empty lists gives a `scope_verified` record instead of `PENPOT_SCOPE_MISMATCH` |
| S17 | UX-12 serialization | PASS | UxPenpotJournal.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S18 | UX-12 idempotent resume | PARTIAL | UxPenpotJournal.Tests.ps1; Invoke-UxPenpotAdapter.Tests.ps1; reviewer reproduction | launcher `pester` suite, final run (read from evidence) | F1 and F3 are fixed. F4: a probe with an empty list as board identifier releases the re-dispatch. F5: an interrupted write can be closed as `failed` from an observation without a tool call, which skips the probe |
| S19 | UX-12 non-destructive scope | PASS | UxPenpotJournal.Tests.ps1; UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S20 | UX-12 unknown errors | PASS | UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S21 | UX-12 I3 fallback | PASS | UxPenpotJournal.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S22 | Fixture guard | PASS | UxPenpotFixtures.Tests.ps1; UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | The source rule holds; F4 concerns the identifiers of a live step |
| S23 | Credentials and configuration | PASS | UxPenpotRunbook.Tests.ps1; branch diff | launcher `pester` suite, final run (read from evidence) | - |
| S24 | Live-check runbook | PASS | UxPenpotRunbook.Tests.ps1; penpot-live-check evidence | launcher `pester` suite, final run (read from evidence) | Live status is `unverified`, prerequisite `owner_authentication` |
| S25 | UX-13 | PASS | UxPreviewTemplates.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S26 | UX-13 | PASS | UxPreviewTemplates.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| S27 | No npm dependency | PASS | UxPreviewTemplates.Tests.ps1; branch diff | launcher `pester` suite, final run (read from evidence) | - |
| S28 | Bundle copies and manifest | UNVERIFIED | UxEvidence.Manifest.Tests.ps1; recursive diff; pytest and Jest gates | launcher `pester` suite, final run (read from evidence) | Local evidence passes; pending integration CI |
| S29 | Coverage | UNVERIFIED | coverage XML: lowest new file 92.00% | launcher `pester` suite, final run (read from evidence) | Local evidence passes; pending integration CI |
| S30 | File size | UNVERIFIED | largest new file 484 lines | launcher `pester` suite, final run (read from evidence) | Local evidence passes; pending integration CI |
| S31 | Toolchain | UNVERIFIED | local-final-qc evidence | launcher `pester` suite, final run (read from evidence) | Local evidence passes; pending integration CI |
| U1 | UX-03 (evidence side) | PASS | UxEvidenceCapture.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U2 | UX-03 (evidence side) | PASS | UxEvidenceCapture.Viewport.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U3 | As the owner, I see a specific failure code (`UX_CAPTURE_NO_OUTPUT`, `UX_CAPTURE_NOT_PNG`, | PASS | UxEvidenceCapture.Tests.ps1; UxChromeResolution.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U4 | Prose is never accepted as evidence | PASS | UxEvidenceCapture.Tests.ps1; UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U5 | Chrome is resolved portably on Windows, macOS, and Linux through an explicit path, `UX_CHR | PASS | UxChromeResolution.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U6 | Unit tests launch no browser, create no temporary files, and set no environment variables; | PASS | suite inspection; UxEvidenceCapture.Contract.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U7 | UX-11 | PASS | UxPenpotObservation.Tests.ps1; UxEvidenceCapture.Contract.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U8 | UX-12 | PASS | UxPenpotObservation.Tests.ps1; UxPenpotJournal.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U9 | UX-12 | PARTIAL | UxPenpotJournal.Tests.ps1; reviewer reproduction | launcher `pester` suite, final run (read from evidence) | F4 and F5: a duplicate write can still be released after an interruption |
| U10 | UX-12 | PASS | UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U11 | Every simulated Penpot response is labeled as a fixture, and the live-check status is `ver | PASS | UxPenpotFixtures.Tests.ps1; UxPenpotObservation.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | See S22 |
| U12 | The live-check runbook exists, and the live check is reported as `unverified`, naming owne | PASS | UxPenpotRunbook.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U13 | No credential is committed and no user configuration (`~/.claude.json`, `~/.codex/config.t | PASS | UxPenpotRunbook.Tests.ps1; branch diff | launcher `pester` suite, final run (read from evidence) | - |
| U14 | UX-13 | PASS | UxPreviewTemplates.Tests.ps1 | launcher `pester` suite, final run (read from evidence) | - |
| U15 | No npm dependency is added to the root `package.json` or `extensions/drm-harness/package.j | PASS | UxPreviewTemplates.Tests.ps1; branch diff | launcher `pester` suite, final run (read from evidence) | - |
| U16 | Every new `.claude/lib/ux-evidence/` file has a byte-identical bundle copy and a `core.jso | UNVERIFIED | UxEvidence.Manifest.Tests.ps1; recursive diff | launcher `pester` suite, final run (read from evidence) | Local evidence passes; pending integration CI |
| U17 | New PowerShell production files each reach line coverage >= 85% (no branch gate for PowerS | UNVERIFIED | coverage XML | launcher `pester` suite, final run (read from evidence) | Local evidence passes; pending integration CI |
| U18 | All new files stay within the 500/700/800 line tiers, with none above 800 lines (pending i | UNVERIFIED | static gate line counts | launcher `pester` suite, final run (read from evidence) | Local evidence passes; pending integration CI |

---

## Summary

**Overall Feature Readiness:** NEEDS REVISION

**Criteria summary:**
- **PASS:** 39 criteria
- **PARTIAL:** 3 criteria
- **UNVERIFIED:** 7 criteria (pending integration CI)
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. S16, S18, and U9: the target comparison accepts an identifier that is an empty list (F4), so a scope is recorded, and a re-dispatch released, without an identified board.
2. S18 and U9: an observation without a tool call closes an open write as `failed` (F5), and the next step is a dispatch without a probe.

**Recommended follow-up verification steps:**

1. Repeat the reproductions of F4 and F5 in `remediation-inputs.2027-01-01T13-13.md` after the fixes.
2. Confirm the seven pending criteria from the integration branch CI.
3. The owner runs the live check after sign-in; it is not required for this review.

---

## Acceptance Criteria Check-off

- No criterion was newly checked; the 39 PASS criteria were already checked.
- "UX-12 idempotent resume" in `spec.md` and "UX-12: writes require explicit file, page, and board targets ..." in `user-story.md` were evaluated again and stay unchecked (PARTIAL).
- The reviewer cleared one box: "UX-12 explicit targets" in `spec.md`, because F4 makes it PARTIAL. No criterion text changed.

### AC Status Summary

- Source: `.dev/active/1329-ux-visual-evidence-and-design-tools/spec.md`, `.dev/active/1329-ux-visual-evidence-and-design-tools/user-story.md`
- Total AC items: 49
- Checked off (delivered): 39
- Remaining (unchecked): 10
- Items remaining: S16, S18, S28, S29, S30, S31, U9, U16, U17, U18 of the inventory above

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|-------------|----------|----------------|-----------|-------|
| `spec.md` | 31 | 25 | 6 | Checkbox-backed |
| `user-story.md` | 18 | 14 | 4 | Checkbox-backed |
