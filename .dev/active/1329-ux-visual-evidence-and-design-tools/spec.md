# ux-visual-evidence-and-design-tools — Spec

- **Issue:** #1329
- **Parent (optional):** epic #1325 (ux-gated-workflow), wave 1 child; depends on ux-run-state-and-approval-manifest (wave 0)
- **Owner:** drmoisan
- **Last Updated:** 2026-12-31
- **Status:** Draft
- **Version:** 0.2
- **Design source:** `research/research.2026-12-31T01-40.md` (Recommendations), `.dev/epics/ux-gated-workflow/epic.md`, `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D1 to D16, which take precedence over the intake handoff)

## Overview

The gated UX workflow (epic #1325) needs reviewable visual evidence for gates G2 and G3, an optional
richer design canvas, and preview guidance for consuming applications. This child delivers three
capabilities in a new PowerShell library folder `.claude/lib/ux-evidence/`:

1. Visual evidence capture (D5): self-contained HTML/CSS wireframes and screens are captured to PNG by
   headless Chrome at defined viewports. Each output is validated, hashed with SHA-256 over its file
   bytes, and emitted as an approval-manifest entry in the wave-0 format. Prose is never accepted as
   visual evidence; a failed or missing capture produces no entry, so the gate stays pending.
2. Penpot adapter (D6): an optional, agent-driven state machine with an operation journal for the
   hosted MCP endpoint `https://design.penpot.app/mcp/stream` (server name `penpot`). It verifies
   connection and explicit file, page, and board targets before any write, serializes writes, resumes
   without duplicate or destructive changes, classifies failures with specific codes, and records Penpot
   IDs and export hashes as manifest entries. It is built and tested against labeled synthetic fixtures;
   the live check is documented in a runbook and reported as unverified until the owner authenticates.
3. Preview templates and guidance (D7): Storybook CSF3 story, MSW HTTP handler, and IPC and sidecar
   mock-adapter templates, shipped as non-compilable `.template` files with a UX-13 disclaimer. No npm
   dependency is added to the harness.

Acceptance scenarios owned by this child (from `epic.md` `## Acceptance Scenario Ownership`): UX-03
(evidence side; skill behavior belongs to ux-skills-and-agents), UX-11, UX-12 (live portion may remain
unverified per D6 and D10), and UX-13.

## Behavior

### Evidence capture

- The capture tool accepts one or more self-contained HTML source files, a workflow slug, an
  alternative identifier, and a viewport list.
- Viewport resolution order (OQ-1 resolution):
  1. An explicit viewport list parameter, when supplied.
  2. Otherwise, the optional application-profile field `evidence_viewports: [{ name, width, height, scale }]`,
     read through the wave-0 profile-read function, when the profile declares it.
  3. Otherwise, documented defaults: `desktop` 1440x900 at scale 1 and `narrow` 390x844 at scale 1.
  The tool works without the profile field; the field is proposed to the wave-0 owner in
  `## Contract Changes`.
- Each viewport entry must have a non-empty `name`, positive integer `width` and `height`, and a
  positive `scale`; otherwise the run fails with `UX_CAPTURE_INVALID_VIEWPORT` before any process
  starts.
- Before capture, each HTML source is checked: an absent file fails with `UX_CAPTURE_SOURCE_MISSING`;
  a source that contains an `http://` or `https://` reference fails with `UX_CAPTURE_REMOTE_REFERENCE`
  (evidence HTML must be self-contained, with inline CSS, generic font families, and no animations).
- The Chrome executable is resolved portably (see `## API / CLI Surface`). When no executable is found,
  the run fails with `UX_CHROME_NOT_FOUND`, naming every location tried; no entry and no prose
  substitute is produced.
- For each source and viewport, a pure function builds the Chrome argument list:
  `--headless`, `--disable-gpu` (Windows only), `--hide-scrollbars`,
  `--force-device-scale-factor=<scale>`, `--window-size=<W>,<H>`,
  `--default-background-color=ffffffff`, `--virtual-time-budget=<ms>` (default 2000),
  `--user-data-dir=<run-scoped profile directory>`, `--no-first-run`,
  `--screenshot=<absolute output path>`, and the `file:///` URL of the source.
  `--no-sandbox` is added only when the caller opts in explicitly (parameter `-AllowNoSandbox` or
  environment variable `UX_CHROME_NO_SANDBOX=1`), and the run output records that it was used.
- The browser is started only through the process seam `Invoke-UxChromeExe`. Chrome's exit status is not
  trusted alone. A capture succeeds only when all of the following hold:
  - the output file exists (otherwise `UX_CAPTURE_NO_OUTPUT`);
  - its first bytes are the PNG signature `89 50 4E 47 0D 0A 1A 0A` and the first chunk is `IHDR`
    (otherwise `UX_CAPTURE_NOT_PNG`);
  - the IHDR width and height equal `width*scale` and `height*scale` (otherwise
    `UX_CAPTURE_SIZE_MISMATCH`).
- A successful capture yields a `png-capture` manifest entry; each captured source yields one
  `html-source` entry. The SHA-256 is computed over the exact stored file bytes and rendered as
  lowercase hexadecimal, following the pr-body receipt pattern in
  `.claude/hooks/enforce-pr-author-skill-helpers.ps1`. If wave 0 exports a hash function, the capture
  tool calls it instead of keeping a second implementation.
- A failed capture emits no manifest entry for that output and returns a per-output failure record with
  its code. Other viewports and sources in the same run still produce their entries. Gate state is
  derived by wave 0; an expected-but-absent entry leaves the gate pending.
- No code path converts prose, a failure, or an unknown result into an entry.

### Penpot adapter

PowerShell cannot call the `penpot` MCP server, because the server is reached only through the agent's
MCP client with tokens held by Claude Code or Codex. The adapter is therefore a state machine plus an
operation journal. The agent asks the adapter for the next action, invokes the `penpot` tool itself,
writes a structured observation file, and passes the file to the adapter, which classifies it and
advances the journal.

- Capability report (UX-11): states `not_configured` (no `penpot` tools observed),
  `configured_unauthenticated`, `connected` (session, file, and page IDs known), `disconnected`
  (no session, or suspended tab), and `unverified` (never checked live). When Penpot is not configured,
  the adapter reports `PENPOT_NOT_CONFIGURED`; evidence capture and the other stages do not depend on
  the adapter and continue.
- Target scope: every write names explicit `file_id`, `page_id`, and `board_id` targets. Implicit
  targets (`"selection"`, page focus, or the current browser focus) are rejected for writes with
  `PENPOT_UNSUPPORTED_OPERATION`. Before a write is released, the journal must hold a `scope_verified`
  record whose observed file, page, and board IDs equal the operation's targets; a mismatch yields
  `PENPOT_SCOPE_MISMATCH` and blocks writes.
- Operation journal: append-only JSONL keyed by a deterministic `op_id` (SHA-256 of workflow slug,
  target IDs, operation kind, and canonical payload), with states
  `planned -> dispatched -> confirmed | failed | unknown`.
- Serialization: at most one operation per Penpot file may be in `dispatched` or `unknown`. The
  next-action function does not release a new write while one is open. A cross-session lock record
  (session ID and time) in the journal guards concurrent agent sessions; a second session receives
  `PENPOT_WRITE_LOCKED`.
- Idempotent resume (UX-12): each write's code tags created or modified shapes with plugin data
  `ux-op-id=<op_id>`. On resume, a `dispatched` operation without a terminal record becomes `unknown`,
  and the next action is a read-only probe for shapes carrying that `op_id`. A probe that finds the
  marker records `confirmed` without re-dispatch. A probe that finds no marker releases one re-dispatch;
  a further `unknown` result for the same `op_id` blocks with `PENPOT_RESUME_BLOCKED` and requires the
  owner's decision.
- Non-destructive scope: the adapter offers only creation on a designated board and reversible property
  changes on tagged shapes. Delete and replace operations are not offered and are rejected with
  `PENPOT_UNSUPPORTED_OPERATION`.
- Fallback when inference I3 fails (OQ-5): if the live check shows that plugin data tagging or the
  in-plugin digest is unavailable, resume uses journal-only state plus a read-back comparison of the
  target board contents against the journaled payload, and the in-plugin digest comparison is skipped
  and recorded as not performed.
- Exports: the recommended route is `export_shape` with `format: "svg"` for the target board. The
  agent writes the returned text to `.dev/ux/<workflow-slug>/evidence/penpot/<board_id>.svg`. The
  adapter hashes the stored bytes, compares with a plugin-side digest when one is supplied (mismatch:
  `PENPOT_EXPORT_DIGEST_MISMATCH`), and emits a `penpot-export` entry and a `penpot-target` entry. The
  SVG is then wrapped in a self-contained HTML page and captured to PNG by the capture tool, so Penpot
  review evidence follows the same hashed PNG path. An empty export or an absent export file yields
  `PENPOT_EXPORT_MISSING` and no entry; the gate stays pending.
- Classification: the adapter classifies structured observations (`tool`, `ok`, `error_text`,
  `session_id`, `file_id`, `page_id`, `board_id`, `returned_kind`, `source`, `fixture`). Only the
  documented phrases are matched literally: "File system access is not enabled on the MCP server!"
  maps to `PENPOT_UNSUPPORTED_OPERATION`, and "appears to be suspended" maps to
  `PENPOT_DISCONNECTED` with reason `tab_suspended`. An observation with no session maps to
  `PENPOT_DISCONNECTED` with reason `no_session`. Every unrecognized error maps to
  `PENPOT_UNKNOWN_ERROR` with the raw text preserved, never to success.
- Fixture guard: every observation and journal record carries `source` (`live` or `fixture`). An
  observation with `fixture: true` is recorded as `source: fixture` regardless of any other field. The
  live-check status is `verified` only when `source: live` records exist for every live-check step
  (scoped read, reversible change, export). Otherwise it is `unverified`, with the missing prerequisite
  named (owner authentication). Fixture success is never reported as a live result.
- Credentials and configuration: the repository documents registration in the runbook. It never commits
  credentials and never reads or edits `~/.claude.json`, `~/.codex/config.toml`, or the project
  `.mcp.json`.

### Preview templates and guidance

- Templates under `.claude/lib/ux-evidence/templates/`: `storybook-story.tsx.template` (CSF3, with a
  note on the CSF4 equivalent), `msw-handlers.ts.template` (HTTP handlers with both the `'msw'` and
  `'msw/http'` import forms documented), `ipc-mock-adapter.ts.template` (mock of a typed
  `ElectronApi` interface installed on `window.electronAPI` or injected through a React context;
  no direct `ipcRenderer` exposure), `sidecar-mock-adapter.ts.template` (MSW for the sidecar HTTP
  boundary plus start, ready, and crash lifecycle through the same interface), and
  `preview-guidance.md`.
- Every template begins with the UX-13 disclaimer: preview evidence covers only the behavior it
  exercises and is not validation of native Electron focus, shortcuts, native dialogs, window sizing or
  scaling, or sidecar lifecycle; those checks are recorded as not performed until run in the shell.
- Placeholder tokens (`__COMPONENT__`, `__ENDPOINT__`) are present and documented in
  `preview-guidance.md`.
- The `.template` suffix keeps the files outside the root TypeScript, ESLint, Prettier, and Jest
  globs. Nothing is installed into an application unless that application's UX run adopts it.

## Inputs / Outputs

### Inputs

- HTML/CSS source files under `.dev/ux/<workflow-slug>/` in the consuming repository.
- Viewport list: explicit parameter, else profile field `evidence_viewports`, else defaults
  (`desktop` 1440x900 scale 1; `narrow` 390x844 scale 1).
- Environment variables: `UX_CHROME_PATH` (executable override); `CHROME_PATH` (secondary override);
  `UX_CHROME_NO_SANDBOX=1` (explicit `--no-sandbox` opt-in).
- Penpot observation files written by the agent (structured JSON, one per tool call).
- Wave-0 contracts: `.claude/lib/ux-workflow/UxWorkflow.psm1` (manifest entry or build function,
  profile-read function, optional hash function) and the `.dev/ux/<workflow-slug>/` layout.

### Outputs

- PNG captures, proposed path `.dev/ux/<workflow-slug>/evidence/<alternative-id>/<source-name>.<viewport-name>.png`
  (reconciled with the wave-0 layout at plan Phase 0).
- Penpot SVG exports at `.dev/ux/<workflow-slug>/evidence/penpot/<board_id>.svg` and their PNG
  captures.
- Manifest entries (see `## Data & State`) returned as structured objects and emitted as JSON by the
  entry scripts.
- Per-output failure records with a failure code, the affected source and viewport, and a message.
- Penpot journal at `artifacts/orchestration/ux-penpot/<workflow-slug>.journal.jsonl` (disposable,
  uncommitted run state, OQ-4).
- Run record field `no_sandbox_used` (boolean) for every capture run.

### Compatibility

- The manifest entry shape is an assumption until reconciled with the merged wave-0 module at plan
  Phase 0 (OQ-2). A difference is resolved by adapting this child's emitter and recording the change in
  this spec.

## API / CLI Surface

Module and function names are the planned names; the plan may refine them and records any change here.

### `.claude/lib/ux-evidence/UxChromeResolution.psm1`

- `Resolve-UxChromePath -ChromePath <string> -Platform <Windows|MacOS|Linux> -EnvironmentReader <scriptblock> -PathLookup <scriptblock> -FileExists <scriptblock>`
  — resolution order: explicit parameter; `UX_CHROME_PATH`; `CHROME_PATH`; PATH lookup of
  `google-chrome`, `google-chrome-stable`, `chromium`, `chromium-browser`, `chrome` (and `chrome.exe`
  on Windows); platform defaults (macOS `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome`
  and `/Applications/Chromium.app/Contents/MacOS/Chromium`; Windows `%ProgramFiles%`,
  `%ProgramFiles(x86)%`, and `%LOCALAPPDATA%` `Google\Chrome\Application\chrome.exe`; Linux
  `/usr/bin/google-chrome` and `/usr/bin/chromium`). Returns the path and the list of locations tried,
  or fails with `UX_CHROME_NOT_FOUND`. All host-dependent inputs are injectable with production
  defaults.
- `Get-UxChromeArgumentList -SourcePath -OutputPath -Viewport -Platform -UserDataDir -VirtualTimeBudgetMs -AllowNoSandbox`
  — pure; returns the ordered argument list in `## Behavior`.

### `.claude/lib/ux-evidence/UxEvidenceCapture.psm1`

- `Invoke-UxChromeExe -ChromePath -ChromeArgs` — the only process this module starts; returns
  `ExitCode` and `Output`.
- `Read-UxEvidenceBytes -Path` — the only file-byte read seam.
- `Get-UxEvidenceSha256 -Bytes` — pure; lowercase 64-character hexadecimal SHA-256.
- `Get-UxPngDimension -Bytes` — pure; validates the PNG signature and IHDR chunk and returns width and
  height, or a `UX_CAPTURE_NOT_PNG` failure.
- `Resolve-UxEvidenceViewport -Viewport -Profile` — applies the viewport resolution order and
  validation.
- `New-UxEvidenceManifestEntry -Path -Sha256 -Kind -Viewport` — builds an entry in the wave-0 shape, or
  delegates to the wave-0 entry builder when one is exported.
- `Invoke-UxEvidenceCaptureRun -WorkflowSlug -AlternativeId -SourcePath[] -Viewport[] -ChromePath -AllowNoSandbox`
  — orchestrates capture; returns `Entries`, `Failures`, and `NoSandboxUsed`. State-changing functions
  declare `SupportsShouldProcess`.

### `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1`

Thin CLI entry. Example:

```text
pwsh -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 -WorkflowSlug settings-redesign -AlternativeId g2-option-a -SourcePath .dev/ux/settings-redesign/alternatives/g2-option-a/index.html
```

Output: JSON with `entries`, `failures`, and `no_sandbox_used`; non-zero exit code when any failure
is present.

### `.claude/lib/ux-evidence/UxPenpotJournal.psm1`

- `Read-UxPenpotJournalLine` and `Add-UxPenpotJournalLine` — the only journal I/O seams.
- `Get-UxPenpotOperationId -WorkflowSlug -Target -Kind -Payload` — pure, deterministic.
- `Get-UxPenpotNextAction -Journal -Operation -SessionId` — returns the next action (`verify_scope`,
  `dispatch`, `probe`, `none`) or a blocking code (`PENPOT_SCOPE_MISMATCH`, `PENPOT_WRITE_LOCKED`,
  `PENPOT_RESUME_BLOCKED`).
- `Add-UxPenpotJournalRecord` — appends a state transition (`SupportsShouldProcess`).
- `Resolve-UxPenpotResume -Journal -ProbeObservation` — applies the resume rules.

### `.claude/lib/ux-evidence/UxPenpotObservation.psm1`

- `Get-UxPenpotCapability -Observation` — capability report.
- `ConvertTo-UxPenpotClassification -Observation` — classification with fixture guard.
- `Test-UxPenpotScope -Observation -Target` — explicit-target verification.
- `New-UxPenpotExportEntry -ExportPath -Target -PluginDigest` — `penpot-export` and `penpot-target`
  entries.
- `Get-UxPenpotLiveCheckStatus -Journal` — `verified` only from `source: live` records for every
  live-check step; otherwise `unverified` with the missing prerequisite.

### `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`

Thin CLI entry with `-Action` values `capability`, `verify-scope`, `next`, `record`, `resume`,
`export`, and `live-status`, plus `-WorkflowSlug`, `-ObservationPath`, and target parameters. Output is
JSON; a blocking code produces a non-zero exit code.

### Failure codes

| Code | Meaning |
| --- | --- |
| `UX_CAPTURE_INVALID_VIEWPORT` | Viewport entry missing a name or with non-positive dimensions or scale. |
| `UX_CAPTURE_SOURCE_MISSING` | HTML source file absent. |
| `UX_CAPTURE_REMOTE_REFERENCE` | HTML source references `http://` or `https://` content. |
| `UX_CHROME_NOT_FOUND` | No Chrome executable found; message lists every location tried. |
| `UX_CAPTURE_NO_OUTPUT` | Chrome produced no output file. |
| `UX_CAPTURE_NOT_PNG` | Output lacks the PNG signature or a leading IHDR chunk. |
| `UX_CAPTURE_SIZE_MISMATCH` | IHDR dimensions differ from viewport times scale. |
| `PENPOT_NOT_CONFIGURED` | No `penpot` tools observed. |
| `PENPOT_DISCONNECTED` | No session (`no_session`) or suspended tab (`tab_suspended`). |
| `PENPOT_SCOPE_MISMATCH` | Observed file, page, or board differs from the explicit target. |
| `PENPOT_WRITE_LOCKED` | Another write is open on the file, or another session holds the lock. |
| `PENPOT_RESUME_BLOCKED` | Re-dispatched operation is again `unknown`; owner decision required. |
| `PENPOT_EXPORT_MISSING` | Export text empty or export file absent. |
| `PENPOT_EXPORT_DIGEST_MISMATCH` | Stored export hash differs from the plugin-side digest. |
| `PENPOT_UNSUPPORTED_OPERATION` | Implicit write target, destructive operation, or documented file-access error. |
| `PENPOT_UNKNOWN_ERROR` | Unrecognized error; raw text preserved. |

## Data & State

### Manifest entry shape (assumed; OQ-2)

From research section A; reconciled at plan Phase 0 against the merged wave-0 module. If wave 0 exports
a hash or entry-builder function, this child calls it.

```json
{ "path": ".dev/ux/<workflow-slug>/evidence/g2-option-a/index.desktop.png",
  "sha256": "<64 lowercase hex>",
  "kind": "png-capture",
  "viewport": { "name": "desktop", "width": 1440, "height": 900, "scale": 1 } }
```

- `path`: repository-relative, forward slashes.
- `kind`: `html-source`, `png-capture`, `penpot-export`, or `penpot-target`.
- `viewport`: present on `png-capture` entries only, as metadata.
- `penpot-target`: carries `file_id`, `page_id`, and `board_id` and no file hash.
- `penpot-export`: carries the SHA-256 of the export file stored on disk (D12).

Phase 0 of the plan verifies that `.claude/lib/ux-workflow/UxWorkflow.psm1` exists on
`epic/ux-gated-workflow-integration` and records its exported names and entry shape under
`evidence/other/`. If the module is absent, the plan stops at Phase 0 with status BLOCKED.

### Penpot journal

- Location: `artifacts/orchestration/ux-penpot/<workflow-slug>.journal.jsonl`; disposable and
  uncommitted (D13).
- Record fields: `op_id`, `state`, `kind`, `target` (`file_id`, `page_id`, `board_id`), `session_id`,
  `source`, `recorded_at`, and `detail` (classification code and raw error text when present).
- Invariants: append-only; at most one open (`dispatched` or `unknown`) operation per file; a write is
  released only after a matching `scope_verified` record; `source: fixture` records never contribute to
  a `verified` live status.

### Durable records

- Captures and exports are committed by the consuming repository under `.dev/ux/<workflow-slug>/`.
- Approval binding uses the stored bytes (D12). A re-capture on another host can produce different PNG
  bytes because of system fonts; it is a new revision that needs review.

### Migration

None. All files are new.

## Contract Changes

Addressed to the wave-0 owner (ux-run-state-and-approval-manifest):

- Proposed optional application-profile field `evidence_viewports: [{ name, width, height, scale }]`.
  This child works without it: the explicit viewport parameter and the documented defaults apply when
  the field is absent.
- Proposed manifest entry kinds `html-source`, `png-capture`, `penpot-export`, and `penpot-target`,
  with the entry shape in `## Data & State`. If the merged wave-0 shape differs, this child adapts its
  emitter and records the difference here.
- Gate readiness: this child relies on the wave-0 gate-readiness query treating an expected-but-absent
  entry as pending.

Scope note (OQ-3): every new `.claude/lib/ux-evidence/` file, including templates and Markdown, is listed
in `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json` and receives a
byte-identical bundle copy under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/`
in this child, because the existing contract suites require it. Codex and `.agents` copies, dedicated
packs, and parity entries remain with ux-engineering-handoff-and-distribution.

## Constraints & Risks

- Synthetic fixtures only; every simulated Penpot response carries `"fixture": true` and the label
  `FIXTURE: synthetic Penpot MCP response; not a live result`, with synthetic IDs such as
  `fixture-file-0001`.
- No npm dependencies added; no credentials committed; no user configuration edited.
- Wave-0 contracts are prepared concurrently and are not yet merged; Phase 0 reconciles or blocks.
- Inferences I1 (PNG export arrives as an image block the agent cannot persist), I2 (SVG export text can
  be written verbatim), and I3 (plugin data tagging and in-plugin digest are available) remain
  unverified until the live check.
- Fonts and PNG ancillary chunks can differ across hosts; this affects reproducibility only, not
  staleness detection.
- Fast mode: this child opens no pull request and merges directly into the integration branch; CI-
  dependent criteria are pending integration CI.

## Non-Goals / Out of Scope

- Skills and agents that drive capture and the adapter (`ux-design`, `ux-designer`); owned by
  ux-skills-and-agents.
- Codex and `.agents` copies, dedicated pack manifests, parity-matrix entries, and the end-to-end UX-01
  to UX-16 suite; owned by ux-engineering-handoff-and-distribution.
- Manifest build, recompute, staleness, gate-readiness, and profile schema; owned by wave 0.
- Calling the Penpot MCP endpoint from PowerShell, handling OAuth tokens, or editing MCP registration.
- Destructive Penpot operations (delete, replace) and PNG export through `export_shape` `filePath`.
- Puppeteer, a DevTools Protocol client, or any npm dependency.
- Installing Storybook, MSW, or other preview tooling into the harness or an application.
- Running the live Penpot check; it requires owner authentication.

## Testing Strategy

- Framework: Pester 6 under `tests/scripts/claude-lib/ux-evidence/`, importing modules by
  repository-relative path.
- No browser launch, no network, no temporary files, and no environment-variable mutation in tests.
  `Invoke-UxChromeExe` and `Read-UxEvidenceBytes` are mocked with `Mock -ModuleName`; PNG inputs are
  synthetic byte arrays built in the test (signature plus IHDR with chosen dimensions). Journal I/O runs
  through seams over in-memory string lists.
- Chrome resolution: platform, environment reader, PATH lookup, and file-exists predicate injected;
  table-driven cases for each platform and each resolution tier, including not found. Tests do not read
  `$IsWindows` and do not depend on host path separators.
- Argument building: exact order, Windows-only `--disable-gpu`, opt-in `--no-sandbox`, scale factor,
  and paths with spaces.
- Capture orchestration: success, no output, not PNG, size mismatch, invalid viewport, missing source,
  remote reference, and a multi-viewport run in which one viewport fails while the others produce
  entries.
- Hashing: known vectors (empty input and `abc`) and lowercase output.
- Manifest entries: shape, forward-slash repository-relative paths, kinds, and no entry for a failed
  capture.
- Penpot: one test per fixture (connected, scope mismatch, disconnected with both reasons, not
  configured, unsupported operation, missing export with both variants, interrupted write with marker
  present and absent, concurrent write, unknown error, fixture guard, and digest mismatch). Fixtures live
  under `tests/fixtures/ux-penpot/` or inline in the tests.
- Templates: a read-only Pester contract suite asserts required tokens (`satisfies Meta<`, `StoryObj`,
  `http.get(`, `HttpResponse.json(`, `exposeInMainWorld`, `ipcRenderer.invoke`), absence of direct
  `ipcRenderer` exposure in the mock adapter, the UX-13 disclaimer in every template, documented
  placeholder tokens, and no `msw`, `storybook`, or `@storybook/*` dependency in the root
  `package.json` or `extensions/drm-harness/package.json`.
- Entry scripts: argument validation and dispatch to mocked module functions.
- Bundle and manifest: `test_push_down_claude_resource_contracts.py`,
  `claude-pack-manifest-completeness.test.ts`, and
  `test_push_down_pack_manifest_dependency_closure.py`.
- Cadence: full suites at the Phase 0 baseline and the final QA loop; task checks run their selections.
- Optional non-gate smoke capture with the host Chrome, recorded under `evidence/other/`.

## Acceptance Criteria

- [ ] UX-03 (evidence side): for an alternative with one or more HTML sources, `Invoke-UxEvidenceCaptureRun` produces one `png-capture` entry per source and viewport and one `html-source` entry per source, each with a repository-relative forward-slash path and a SHA-256, verified by Pester tests with a mocked browser seam.
- [ ] UX-03 (evidence side): viewports resolve in the order explicit parameter, then profile field `evidence_viewports`, then the documented defaults (`desktop` 1440x900 scale 1; `narrow` 390x844 scale 1), and an invalid viewport fails with `UX_CAPTURE_INVALID_VIEWPORT` before any process start, verified by Pester tests.
- [ ] UX-03 (evidence side): an HTML source that is absent fails with `UX_CAPTURE_SOURCE_MISSING`, and a source that references `http://` or `https://` content fails with `UX_CAPTURE_REMOTE_REFERENCE`, each with no entry emitted.
- [ ] Process seam: `Invoke-UxChromeExe` is the only function that starts a process and `Read-UxEvidenceBytes` is the only file-byte read; unit tests mock both, launch no browser, create no temporary files, and set no environment variables.
- [ ] Portable Chrome resolution: `Resolve-UxChromePath` follows the order explicit parameter, `UX_CHROME_PATH`, `CHROME_PATH`, PATH lookup, platform defaults for Windows, macOS, and Linux, with every host-dependent input injectable; when nothing is found it fails with `UX_CHROME_NOT_FOUND` naming every location tried.
- [ ] Chrome arguments: `Get-UxChromeArgumentList` returns the documented ordered list, includes `--disable-gpu` only for Windows, and includes `--no-sandbox` only on explicit opt-in (`-AllowNoSandbox` or `UX_CHROME_NO_SANDBOX=1`), with the run output recording `no_sandbox_used`.
- [ ] PNG validation: a capture succeeds only when the output exists, starts with the PNG signature followed by an IHDR chunk, and has IHDR width and height equal to viewport times scale; otherwise it fails with `UX_CAPTURE_NO_OUTPUT`, `UX_CAPTURE_NOT_PNG`, or `UX_CAPTURE_SIZE_MISMATCH`, regardless of Chrome's exit code.
- [ ] Hashing: `Get-UxEvidenceSha256` computes SHA-256 over the exact file bytes and returns 64 lowercase hexadecimal characters, verified against the empty-input and `abc` vectors; when wave 0 exports a hash function, the capture tool calls it.
- [ ] Failed capture: a capture failure emits no manifest entry for that output and returns a failure record with its code, while other outputs in the same run still produce entries, so the gate stays pending through the wave-0 readiness query.
- [ ] Prose never accepted: no code path in the capture tool or the Penpot adapter converts prose, an unknown result, or a failure into a manifest entry.
- [ ] Manifest shape: entries match the wave-0 shape recorded at plan Phase 0 (assumed `path`, `sha256`, `kind` in `html-source`, `png-capture`, `penpot-export`, `penpot-target`, `viewport` metadata, and Penpot IDs for `penpot-target`), and Phase 0 records BLOCKED if `.claude/lib/ux-workflow/UxWorkflow.psm1` is absent on the integration branch.
- [ ] UX-11: with no `penpot` tools observed, the adapter reports `not_configured` and `PENPOT_NOT_CONFIGURED`, and evidence capture runs with no Penpot input and no dependency on the adapter modules.
- [ ] UX-12: a disconnected session is reported as `PENPOT_DISCONNECTED` with reason `no_session`, and the documented "appears to be suspended" text is reported with reason `tab_suspended`, verified against labeled fixtures.
- [ ] UX-12: an empty SVG export or an absent export file is reported as `PENPOT_EXPORT_MISSING` with no manifest entry, and a stored export whose hash differs from a supplied plugin-side digest is reported as `PENPOT_EXPORT_DIGEST_MISMATCH`.
- [ ] UX-12: a valid SVG export produces a `penpot-export` entry with the SHA-256 of the stored file and a `penpot-target` entry with `file_id`, `page_id`, and `board_id`.
- [ ] UX-12 explicit targets: a write without explicit `file_id`, `page_id`, and `board_id` targets, or with an implicit target such as `"selection"`, is rejected; a write is released only after a `scope_verified` record matching its targets, and a mismatch yields `PENPOT_SCOPE_MISMATCH` and blocks writes.
- [ ] UX-12 serialization: while an operation on a Penpot file is `dispatched` or `unknown`, `Get-UxPenpotNextAction` releases no further write for that file, and a second session receives `PENPOT_WRITE_LOCKED`.
- [ ] UX-12 idempotent resume: an interrupted `dispatched` operation becomes `unknown` and is probed read-only; a probe that finds the `op_id` marker records `confirmed` without re-dispatch; a probe that finds no marker releases one re-dispatch; a further `unknown` for the same `op_id` yields `PENPOT_RESUME_BLOCKED`.
- [ ] UX-12 non-destructive scope: delete and replace operations are rejected with `PENPOT_UNSUPPORTED_OPERATION`, and the documented file-access error text maps to `PENPOT_UNSUPPORTED_OPERATION`.
- [ ] UX-12 unknown errors: an unrecognized error maps to `PENPOT_UNKNOWN_ERROR` with the raw error text preserved and is never classified as success.
- [ ] UX-12 I3 fallback: when the journal records that plugin data tagging is unavailable, `Resolve-UxPenpotResume` resolves an `unknown` operation from journal state plus a read-back comparison of the board contents against the journaled payload, and records the in-plugin digest comparison as not performed, verified by a labeled fixture test and described in the runbook.
- [ ] Fixture guard: every committed or inline Penpot fixture carries `"fixture": true` and the label `FIXTURE: synthetic Penpot MCP response; not a live result`; fixture observations are recorded as `source: fixture`; `Get-UxPenpotLiveCheckStatus` returns `verified` only from `source: live` records for every live-check step and returns `unverified` for any fixture-only journal.
- [ ] Credentials and configuration: no credential, token, or MCP key is committed, and no code reads or edits `~/.claude.json`, `~/.codex/config.toml`, or the project `.mcp.json`.
- [ ] Live-check runbook: `.claude/lib/ux-evidence/penpot-live-check-runbook.md` documents user-scope registration for Claude Code and Codex, owner authentication, a scoped read, one reversible change on a designated test board, an SVG export with hash, and confirmation of inferences I1 to I3; the live check is reported as `unverified`, naming owner authentication as the missing prerequisite, until the owner runs it (D6, D10).
- [ ] UX-13: `storybook-story.tsx.template` (CSF3), `msw-handlers.ts.template`, `ipc-mock-adapter.ts.template`, `sidecar-mock-adapter.ts.template`, and `preview-guidance.md` exist under `.claude/lib/ux-evidence/templates/`, contain the required tokens, document their placeholder tokens, and the IPC mock does not expose `ipcRenderer` directly, verified by a read-only Pester contract suite.
- [ ] UX-13: every template carries the disclaimer that preview evidence is not validation of native Electron focus, shortcuts, native dialogs, window sizing or scaling, or sidecar lifecycle, and `preview-guidance.md` states that such checks are recorded as not performed until run in the shell.
- [ ] No npm dependency: the root `package.json` and `extensions/drm-harness/package.json` declare no `msw`, `storybook`, or `@storybook/*` dependency and no other new dependency, verified by the template contract suite.
- [ ] Bundle copies and manifest: every new `.claude/lib/ux-evidence/` file has a byte-identical copy under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/` and a `core.json` entry, and the resource-contract, pack-manifest-completeness, and dependency-closure suites pass (pending integration CI).
- [ ] Coverage: each new PowerShell production file under `.claude/lib/ux-evidence/` has line coverage >= 85% (no branch gate applies to PowerShell) (pending integration CI).
- [ ] File size: every new production and test file stays at or below 800 lines, with no PowerShell production file above the 500-line guidance tier without a recorded split assessment (pending integration CI).
- [ ] Toolchain: formatting, PSScriptAnalyzer linting, and the Pester suites pass in a single clean pass on the integration branch (pending integration CI).
