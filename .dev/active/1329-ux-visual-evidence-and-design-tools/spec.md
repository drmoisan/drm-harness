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
  1. An explicit viewport list parameter, when supplied. An entry may set `scale`; an omitted `scale`
     is 1. The profile is not read.
  2. Otherwise, the optional application-profile field `evidence_viewports: [{ name, width, height }]`,
     read through `Get-UxApplicationProfile`, when the selected profile declares it. Scale is 1.
  3. Otherwise, the documented defaults at scale 1: the `capture_window_sizes` of the selected profile,
     or, when no profile is selected, `desktop` 1440x900 and `narrow` 390x844. Both shipped profiles
     carry the same two values in `capture_window_sizes`.
- Profile refusals: `PROFILE_NOT_SELECTED` uses the defaults. `SELECTION_MALFORMED`, `PROFILE_UNKNOWN`,
  and `PROFILE_MALFORMED` fail the run with `UX_CAPTURE_INVALID_VIEWPORT` before any process starts,
  and the message carries the wave-0 reason code and next action. A refusal is never silently replaced
  by the defaults.
- Each viewport entry must have a kebab-case `name` that is unique in the list, positive integer
  `width` and `height`, and a positive `scale`; otherwise the run fails with
  `UX_CAPTURE_INVALID_VIEWPORT` before any process starts. An explicit list that is supplied but empty,
  and an entry whose `width*scale` or `height*scale` is not a whole number, fail in the same way; the
  products are computed in decimal arithmetic. The rule applies to every tier, including
  `capture_window_sizes` names, which wave 0 requires only to be non-empty and unique.
- The workflow slug and the alternative identifier must be kebab-case, so no name can leave the
  evidence directory. The run rejects another value with an error that names the parameter, before any
  process starts.
- Two sources that would write the same output path (compared without regard to letter case) fail the
  run with `UX_CAPTURE_NO_OUTPUT` before any process starts, because one of them could have no output
  of its own.
- When a file already exists at the output path of a capture before Chrome starts for it, that capture
  is refused with `UX_CAPTURE_NO_OUTPUT`: Chrome is not started for it, no entry is emitted, and the
  file is neither overwritten nor deleted. The message states that an output from an earlier run exists
  and must be removed, or that a new alternative identifier must be used. Other captures in the run
  continue. A failed Chrome run is therefore never credited with an older PNG, and approved evidence is
  never replaced silently. A PNG that a failed capture left behind is refused in the same way.
- Before capture, each HTML source is checked: an absent file, or a source path that is not
  repository-relative under the wave-0 path rule or holds a `..` segment, fails with
  `UX_CAPTURE_SOURCE_MISSING`; a source that contains an `http://` or `https://` reference fails with `UX_CAPTURE_REMOTE_REFERENCE`
  (evidence HTML must be self-contained, with inline CSS, generic font families, and no animations). The
  scheme is matched without regard to letter case. A file whose extension is not `.html` or `.htm`, or
  whose text holds no `<html` tag, is not an HTML source and fails with `UX_CAPTURE_SOURCE_MISSING`, so a
  prose file is never captured.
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
- Chrome profile directory: each run uses one unique directory below the system temporary directory for
  every capture of that run. Its path comes from an injected `[scriptblock]` parameter with a production
  default. A path that is not absolute, or that is the repository root or below it, is refused before any
  process starts. The run creates the directory directly before its first Chrome start, and the creation
  fails when the directory already exists. At the end of the run, after success and after failure, the
  run removes the directory that it created. A removal failure is a warning in the run result; it changes
  no entry, no failure record, and no exit code. A run that starts no Chrome creates and removes nothing.
- Time limit: `Invoke-UxChromeExe` waits at most 60 seconds by default for Chrome and then ends the
  process tree that it started. The result of that capture is still decided only by the output checks
  below. When they fail, the message of the failure record also states that Chrome was ended at the time
  limit. Later captures of the run continue.
- The browser is started only through the process seam `Invoke-UxChromeExe`. Chrome's exit status is not
  trusted alone. A capture succeeds only when all of the following hold:
  - the output file exists (otherwise `UX_CAPTURE_NO_OUTPUT`);
  - its first bytes are the PNG signature `89 50 4E 47 0D 0A 1A 0A`, the first chunk is `IHDR`, and its
    last 12 bytes are the complete zero-length `IEND` chunk with its CRC,
    `00 00 00 00 49 45 4E 44 AE 42 60 82` (otherwise `UX_CAPTURE_NOT_PNG`). A file that was cut off when
    Chrome was ended at the time limit has a valid header but is not usable evidence;
  - the IHDR width and height equal `width*scale` and `height*scale` (otherwise
    `UX_CAPTURE_SIZE_MISMATCH`).
- A successful capture yields a `png-capture` manifest entry; each source with at least one successful
  capture yields one `html-source` entry, and a source with none yields no entry. The SHA-256 is computed over the exact stored file bytes and rendered as
  lowercase hexadecimal by the wave-0 function `Get-UxByteSha256`; the capture tool keeps no second
  implementation.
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
  `PENPOT_SCOPE_MISMATCH` and blocks writes. The latest `scope_verified` record of the journal decides:
  without one the next action is `verify_scope`, and when it names other identifiers the result is
  `PENPOT_SCOPE_MISMATCH` until `verify-scope` records the target.
- Operation journal: append-only JSONL keyed by a deterministic `op_id` (SHA-256 of workflow slug,
  target IDs, operation kind, and canonical payload, which is JSON with ordinally sorted keys), with states
  `planned -> dispatched -> confirmed | failed | unknown`.
- Serialization: at most one operation per Penpot file may be in `dispatched` or `unknown`. The
  next-action function does not release a new write while one is open. A cross-session lock record
  (session ID and time) in the journal guards concurrent agent sessions; a second session receives
  `PENPOT_WRITE_LOCKED`.
- Lock lifetime: the lock record is the latest journal record of the open operation, so no separate
  record kind exists. The agent appends the `dispatched` record before it calls the `penpot` tool, and
  that record takes the lock for its `session_id`. The `confirmed` or `failed` record of the operation
  releases it. While the operation is open:
  - `next` from another session gives `PENPOT_WRITE_LOCKED`, for the same and for another operation;
  - `next` from the holding session gives `probe` for the open operation, never `dispatch`, or
    `PENPOT_RESUME_BLOCKED` when that operation is `unknown` after its re-dispatch, and
    `PENPOT_WRITE_LOCKED` for another operation on the file;
  - a `dispatched` record for another operation, or from a session that does not hold the lock, is refused
    with `PENPOT_WRITE_LOCKED` and is not appended;
  - a `confirmed` or `failed` record from a session that does not hold the lock is refused in the same
    way, so a session that lost the lock cannot release it; and a `dispatched` record for the open
    operation is accepted from the holder only after an `unknown` record, and with two `dispatched`
    records of the `op_id` it is refused with `PENPOT_RESUME_BLOCKED`.
  The check and the append are one step: the append opens the journal without sharing and appends nothing
  when the line count differs from the count that the check read, or when the file is in use; the result
  is then `PENPOT_WRITE_LOCKED`. A `confirmed` or `failed` record without an open operation of its `op_id`
  is an error. A journal line that is not a JSON object is an error that names the line number, and no
  action is released.
  The lock has no time limit; `resume` is the only way to take it over. It covers the sessions that share
  the journal of one workflow slug.
- Idempotent resume (UX-12): each write's code tags created or modified shapes with plugin data
  `ux-op-id=<op_id>`. On resume, a `dispatched` operation without a terminal record becomes `unknown`,
  and the next action is a read-only probe for shapes carrying that `op_id`. A probe that finds the
  marker records `confirmed` without re-dispatch. A probe that finds no marker releases one re-dispatch;
  a further `unknown` result for the same `op_id` blocks with `PENPOT_RESUME_BLOCKED` and requires the
  owner's decision.
- Resume procedure: the explicit `resume` action may be run from any session and is used when the first
  session has ended.
  - The first call records `unknown` with the `session_id` of the calling session, which then holds the
    lock, and releases only the read-only probe.
  - The next call from that session supplies the probe observation, which is evaluated only when the
    latest record of the operation is an `unknown` record of the same session. In every other case,
    including a call without an observation, the call is a first call, and a supplied observation is not
    used.
  - A permitted re-dispatch belongs to the resuming session, which appends the new `dispatched` record.
  - The re-dispatch limit counts the `dispatched` records of the `op_id` in all sessions: after the second
    one, `resume` records `unknown` and gives `PENPOT_RESUME_BLOCKED` without a probe. A repeated `resume`
    with no re-dispatch in between uses up no attempt.
  - A marker probe that carries an error, no session, or no `marker_op_ids` is not an absent marker, and neither
    is a list with a value that is not an `op_id` (64 lowercase hexadecimal characters). Each gives
    `PENPOT_RESUME_BLOCKED`, confirms nothing, and releases no re-dispatch. An empty list means that no marker was
    found.
  - A probe proves something only for the file, page, and board that it names. A successful marker probe or
    read-back whose identifiers differ from the target of the open write, or are absent, gives
    `PENPOT_SCOPE_MISMATCH` and no record. The write stays open, and a later `resume` with a probe of the
    correct board continues it.
  - `PENPOT_RESUME_BLOCKED` appends no terminal record. The operation stays open until the owner's
    decision is recorded as `confirmed` or `failed` by the session that holds the lock. Another session
    runs `resume` first.
  - `resume` with no open operation on the file gives `none` and records nothing.
- Non-destructive scope: the adapter offers only creation on a designated board and reversible property
  changes on tagged shapes (operation kinds `create` and `property-change`). Delete and replace operations are not offered and are rejected with
  `PENPOT_UNSUPPORTED_OPERATION`.
- Fallback when inference I3 fails (OQ-5): if the live check shows that plugin data tagging or the
  in-plugin digest is unavailable, resume uses journal-only state plus a read-back comparison of the
  target board contents against the journaled payload, and the in-plugin digest comparison is skipped
  and recorded as not performed. The lock, session, and re-dispatch rules above are unchanged. The
  compared items are the name of each shape that the payload creates and each property value that the
  payload sets on its shape; other board contents are ignored. The outcomes are:

  | Read-back | Result |
  | --- | --- |
  | Holds every item | `confirmed` is recorded; no re-dispatch |
  | Holds no item | one re-dispatch is released |
  | Holds some items, not all | `PENPOT_RESUME_BLOCKED` |
  | Unreadable (error, no session, or contents that cannot be parsed) | `PENPOT_RESUME_BLOCKED` |
  | Absent (the probe observation carries no read-back) | `PENPOT_RESUME_BLOCKED` |

- Exports: the recommended route is `export_shape` with `format: "svg"` for the target board. The
  agent writes the returned text to `.dev/ux/<workflow-slug>/evidence/penpot/<board_id>.svg`. The
  adapter hashes the stored bytes, compares with a plugin-side digest when one is supplied (mismatch:
  `PENPOT_EXPORT_DIGEST_MISMATCH`), and emits a `penpot-export` entry, a `penpot-target` entry, and one
  object in the wave-0 `penpot` shape for `New-UxApprovalManifest -Penpot`. The
  SVG is then wrapped in a self-contained HTML page and captured to PNG by the capture tool, so Penpot
  review evidence follows the same hashed PNG path. The page embeds the stored SVG bytes as an image with
  a `data:image/svg+xml;base64,` source, because inline SVG text carries `http://` namespace names that
  the remote-reference check refuses. An empty export or an absent export file yields
  `PENPOT_EXPORT_MISSING` and no entry; the gate stays pending. A stored file that is not a complete,
  well-formed XML document with the root element `svg`, such as an error text or a truncated export, is
  treated in the same way. The document is read without resolving external references.
- Classification: the adapter classifies structured observations (`tool`, `ok`, `error_text`,
  `session_id`, `file_id`, `page_id`, `board_id`, `returned_kind`, `source`, `fixture`). A probe
  observation also carries `marker_op_ids`, the list of `op_id` values found (empty when none), or, under
  the I3 fallback, `read_back`, the list of board shapes with their names and property values. An
  optional field `tagging: unavailable` is copied into the `detail` of the record made from the
  observation, including a `dispatched` record. Only the
  documented phrases are matched literally: "File system access is not enabled on the MCP server!"
  maps to `PENPOT_UNSUPPORTED_OPERATION`, and "appears to be suspended" maps to
  `PENPOT_DISCONNECTED` with reason `tab_suspended`. An observation with no session maps to
  `PENPOT_DISCONNECTED` with reason `no_session`. Every unrecognized error maps to
  `PENPOT_UNKNOWN_ERROR` with the raw text preserved, never to success. A value of the wrong type is never
  read as the documented one: an `error_text` that is neither null nor text is an error, is kept as compact JSON
  text, and is searched for the documented phrases; `source` is `live` only when it is exactly that text; and an
  otherwise successful observation with a `tagging` value other than null and the exact text `unavailable` maps
  to `PENPOT_UNKNOWN_ERROR`.
- Fixture guard: every observation and journal record carries `source` (`live` or `fixture`). An
  observation with `fixture: true` is recorded as `source: fixture` regardless of any other field, and so
  is an observation whose `source` is not exactly `live`. A record made without an observation takes the
  `source` of the latest record of its operation, or, for its first record, of the latest
  `scope_verified` record. The
  live-check status is `verified` only when `source: live` records exist for every live-check step
  (scoped read: `scope_verified`; reversible change: a `confirmed` `property-change`; export:
  `export_verified`). A confirmation by the owner's decision does not count. Otherwise it is `unverified`, with the missing prerequisite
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
  (`desktop` 1440x900 scale 1; `narrow` 390x844 scale 1; taken from `capture_window_sizes` when a
  profile is selected).
- Profile selection `.dev/ux/application-profile.json` and the profile files under
  `.claude/lib/ux-workflow/profiles/`, read only when no explicit viewport list is supplied.
- Environment variables: `UX_CHROME_PATH` (executable override); `CHROME_PATH` (secondary override);
  `UX_CHROME_NO_SANDBOX=1` (explicit `--no-sandbox` opt-in).
- Penpot observation files written by the agent (structured JSON, one per tool call).
- Wave-0 contracts: `.claude/lib/ux-workflow/UxWorkflow.psm1` (`Get-UxApplicationProfile`, and
  `New-UxApprovalManifest` as the consumer of the emitted paths), `.claude/lib/ux-workflow/UxCommon.psm1`
  (`Get-UxByteSha256`, `Test-UxPattern`, `Test-UxRepositoryPath`), and the `.dev/ux/<workflow-slug>/`
  layout.

### Outputs

- PNG captures at `.dev/ux/<workflow-slug>/evidence/<alternative-id>/<source-name>.<viewport-name>.png`,
  below the wave-0 `evidence/` folder. `<source-name>` is the source file name without its extension.
- Penpot SVG exports at `.dev/ux/<workflow-slug>/evidence/penpot/<board_id>.svg` and their PNG
  captures.
- Manifest entries (see `## Data & State`) returned as structured objects and emitted as JSON by the
  entry scripts.
- Per-output failure records with a failure code, the affected source and viewport, and a message.
- Penpot journal at `artifacts/orchestration/ux-penpot/<workflow-slug>.journal.jsonl` (disposable,
  uncommitted run state, OQ-4).
- Run record field `no_sandbox_used` (boolean) for every capture run, and the list `warnings`, which holds
  a message when the Chrome profile directory could not be removed and is otherwise empty.
- Temporary only: the Chrome profile directory of the run, below the system temporary directory, removed
  at the end of the run.

### Compatibility

- The manifest entry shape is reconciled with the merged wave-0 module (OQ-2); the adaptation is
  recorded in `## Contract Changes`. Plan Phase 0 verifies it again before implementation.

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
  defaults, and each injected reader is a `[scriptblock]`-typed parameter.
- `Get-UxChromeArgumentList -SourcePath -OutputPath -Viewport -Platform -UserDataDir -VirtualTimeBudgetMs -AllowNoSandbox`
  — pure; returns the ordered argument list in `## Behavior`.

### `.claude/lib/ux-evidence/UxEvidenceCapture.psm1`

- `Invoke-UxChromeExe -ChromePath -ChromeArgs -TimeoutSeconds -ProcessStarter` — the only process this
  module starts; returns `ExitCode`, `Output`, and `TimedOut`. It starts Chrome through
  `System.Diagnostics.Process`, never through a dynamic call of a path variable, which
  `tests/scripts/claude-runtime/enforcement-hooks-no-python-invocation.Tests.ps1` rejects under
  `.claude/lib`. `-TimeoutSeconds` is an integer from 1 to 3600 with the default 60; the capture run uses
  the default. `-ProcessStarter` is a `[scriptblock]` that receives the `ProcessStartInfo` and returns the
  process; its default is the one start call, and tests supply a fake process. Both output streams are
  redirected and read asynchronously from before the wait, so a full pipe cannot block Chrome. When the
  limit expires, the process tree is ended, `TimedOut` is true, and `ExitCode` is -1; an error while
  ending it is caught and its text is added to `Output`. The waits after the exit or the end of the
  process are bounded at 5 seconds, and a stream that is not complete by then adds nothing to `Output`.
  The process object is disposed on every path.
- `Read-UxEvidenceBytes -Path` — the only file-byte read seam. Returns the raw bytes, an empty byte
  array for an empty file, and null for an absent or unreadable file, which is the wave-0 byte-reader
  contract.
- `Test-UxEvidenceFile -Path` and `New-UxEvidenceOutputDirectory -Path` (`SupportsShouldProcess`) — the
  only file-existence check and the only creation of an output directory.
- `New-UxChromeProfileDirectory -Path` and `Remove-UxChromeProfileDirectory -Path -CreatedPath` (both
  `SupportsShouldProcess`) — the only creation and the only removal of the Chrome profile directory. The
  creation fails when the directory exists. The removal deletes the directory with its contents only when
  `-Path` equals `-CreatedPath`, the path that this run created, and its last segment has the form
  `ux-evidence-chrome-` plus 32 lowercase hexadecimal characters; otherwise it throws and deletes nothing.
- `Get-UxEvidenceSha256 -Bytes` — pure; lowercase 64-character hexadecimal SHA-256, delegated to
  `Get-UxByteSha256` of `UxCommon.psm1`.
- `Get-UxPngDimension -Bytes` — pure; validates the PNG signature, the leading IHDR chunk, and the
  complete IEND chunk in the last 12 bytes, and returns width and height, or a `UX_CAPTURE_NOT_PNG` failure.
- `Resolve-UxEvidenceViewport -Viewport -Profile` — pure; applies the viewport resolution order,
  the profile refusal rule, and validation. `-Profile` takes the result object of
  `Get-UxApplicationProfile` (`Found`, `Profile`, `ReasonCode`, `NextAction`). The parameter is declared as
  `-ProfileLookup` with the alias `-Profile`, because `$Profile` is an automatic variable.
- `New-UxEvidenceManifestEntry -Path -Sha256 -Kind -Viewport` — builds an entry object in the shape of
  `## Data & State`. Wave 0 exports no entry builder.
- `Invoke-UxEvidenceCaptureRun -WorkflowSlug -AlternativeId -SourcePath[] -Viewport[] -ChromePath -AllowNoSandbox -EnvironmentReader -ProfileDirectoryProvider -RepositoryRoot`
  — orchestrates capture; returns `Entries`, `Failures`, `NoSandboxUsed`, and `Warnings`.
  `-EnvironmentReader` is the only environment access and has a production default.
  `-ProfileDirectoryProvider` is called once per run and returns the absolute Chrome profile path; its
  default joins the system temporary directory with `ux-evidence-chrome-` and a new GUID in 32 lowercase
  hexadecimal characters. `-RepositoryRoot` defaults to the current
  location and is joined with the repository-relative paths to form the absolute paths of the Chrome
  arguments and of the file seams; entries keep the repository-relative paths. State-changing functions
  declare `SupportsShouldProcess`. A run-level refusal throws a message that starts with its failure
  code. An output file that exists before its capture starts is a per-output failure record, not a
  run-level refusal.

### `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1`

Thin CLI entry. Example:

```text
pwsh -File .claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1 -WorkflowSlug settings-redesign -AlternativeId g2-option-a -SourcePath .dev/ux/settings-redesign/alternatives/g2-option-a/index.html
```

List arguments: `pwsh -File` passes only strings, so each `-Viewport` and `-SourcePath` argument may
hold several values separated by `;`. A source path that holds `;` cannot be passed. A viewport value is
`name:WIDTHxHEIGHT` or `name:WIDTHxHEIGHT@SCALE`, read with the invariant culture, for example:

```text
-Viewport 'desktop:1440x900;narrow:390x844@2' -SourcePath '.dev/ux/settings-redesign/a.html;.dev/ux/settings-redesign/b.html'
```

A malformed viewport value, including an empty value, is refused with `UX_CAPTURE_INVALID_VIEWPORT`
before any process starts and is reported like every other coded run-level refusal. It is never replaced
by the profile or default viewports.

Output: JSON with `entries`, `failures`, `no_sandbox_used`, and `warnings`; non-zero exit code when any
failure is present. A warning alone does not change the exit code. It is a JSON field and not a
`Write-Warning` call, because `pwsh -File` writes the warning stream to standard output, where it would
break the JSON. A run-level refusal that carries a failure code is written as an empty `entries` list and
one failure record with that code; `no_sandbox_used` is then `false`, because Chrome was not started, and
`warnings` is empty.

### `.claude/lib/ux-evidence/UxPenpotJournal.psm1`

- `Read-UxPenpotJournalLine` and `Add-UxPenpotJournalLine` — the only journal I/O seams. The read returns
  an empty list for an absent journal. The append takes the expected line count, creates a missing folder,
  opens the file without sharing, and returns false without appending when the count differs or the file
  is in use.
- `Read-UxPenpotJournal -WorkflowSlug` — parses the lines of the read seam into records and applies the
  slug rule and the malformed-line error.
- `Get-UxPenpotOperationId -WorkflowSlug -Target -Kind -Payload` — pure, deterministic.
- `Get-UxPenpotNextAction -Journal -Operation -SessionId` — returns the next action (`verify_scope`,
  `dispatch`, `probe`, `none`; `dispatch` and `probe` carry the `op_id` and the plugin data marker
  `ux-op-id=<op_id>`, and a `confirmed` operation gives `none`) or a blocking code (`PENPOT_SCOPE_MISMATCH`, `PENPOT_WRITE_LOCKED`,
  `PENPOT_RESUME_BLOCKED`, `PENPOT_UNSUPPORTED_OPERATION`).
- `Add-UxPenpotJournalRecord` — appends a state transition (`SupportsShouldProcess`), or appends nothing
  and returns `PENPOT_WRITE_LOCKED` or `PENPOT_RESUME_BLOCKED` for a record that the lock rules refuse.
  A record of a write that the adapter does not offer is refused with `PENPOT_UNSUPPORTED_OPERATION`, and a
  `dispatched` record of a `confirmed` operation is an error.
- `Get-UxPenpotRecordSource -Journal -OperationId` — the `source` of a record made without an observation.
- `Resolve-UxPenpotResume -Journal -FileId -SessionId -ProbeObservation` — pure; applies the resume rules
  and the I3 fallback to the open operation of the file. Returns the action (`probe`, `dispatch`, or
  `none`) or `PENPOT_RESUME_BLOCKED`, and the record to append (`unknown`, `confirmed`, or null).
  `-ProbeObservation` is optional. The caller appends the record through `Add-UxPenpotJournalRecord`.

### `.claude/lib/ux-evidence/UxPenpotObservation.psm1`

- `Get-UxPenpotCapability -Observation` — capability report.
- `ConvertTo-UxPenpotClassification -Observation` — classification with fixture guard.
- `Test-UxPenpotScope -Observation -Target` — explicit-target verification.
- `New-UxPenpotExportEntry -ExportPath -Target -PluginDigest` — returns `Entries` (the `penpot-export`
  and `penpot-target` entries), `Penpot` (one object with `file_id`, `page_id`, `board_id`, and
  `export_path` for `New-UxApprovalManifest -Penpot`), and `Failure` (a failure record, or null). On a
  failure `Entries` is empty and `Penpot` is null. `-ExportPath` is normalized to forward slashes, as a
  source path is, and the normalized path is returned. An `-ExportPath` that breaks the wave-0
  repository-path rule or holds a `..` segment is `PENPOT_EXPORT_MISSING`.
- `Test-UxPenpotWrite -Kind -Target` — true only for the kinds `create` and `property-change` on an explicit
  target; the journal module uses it to refuse every other write.
- `Get-UxPenpotLiveCheckStatus -Journal` — `verified` only from `source: live` records for every
  live-check step; otherwise `unverified` with the missing prerequisite.

### `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`

Thin CLI entry with `-Action` values `capability`, `verify-scope`, `next`, `record`, `resume`,
`export`, and `live-status`, plus `-WorkflowSlug`, `-SessionId`, `-ObservationPath`, and the target parameters
`-FileId`, `-PageId`, and `-BoardId`. `next` and `record` take the operation as `-Kind` and `-PayloadPath`, a JSON
file read through `Read-UxEvidenceBytes`. `record` takes `-State` with `planned`, `dispatched`, `confirmed`,
or `failed`; `unknown` is refused, because only `resume` records it. A `confirmed` or `failed` record needs
either an observation or `-OwnerDecision` with the owner's text, which is stored in `detail`; `confirmed`
with an observation that is not classified as success is refused with the code of that classification and
appends nothing. `export` takes `-ExportPath`, `-PluginDigest`, and optionally the observation of the export
call: an observation that is not a success gives its code and no entry, and with a successful one the action
appends an `export_verified` record after the export checks pass.
`confirmed` and `export` with a successful observation need the identifiers of the target in it: when one
differs or is absent, the action gives `PENPOT_SCOPE_MISMATCH`, appends nothing, and returns no entry. `failed` with a
successful observation follows the same rule. `failed` with an error is refused in the same way when the
observation names another file, page, or board, or holds an identifier that is not text; an identifier that is
null or absent in an error is no difference. `failed` with an observation classified as `PENPOT_DISCONNECTED` gives that code
and appends nothing, because the write may have been applied before the disconnect. `PENPOT_NOT_CONFIGURED` is
refused in the same way, because an observation without a tool call says nothing about the dispatched write. So is
an observation that is not a success and shows no outcome of the call, that is, without an error text and with an `ok`
other than the boolean `false`; it gives the code of its classification. The write stays open, and `resume` probes it.
`-SessionId` is required for the actions that read or write the lock: `next`, `record`, and `resume`. When the
observed identifiers equal the target, `verify-scope` appends the `scope_verified` record to the journal;
otherwise it appends nothing. `resume` passes the observation of `-ObservationPath`, when given, to
`Resolve-UxPenpotResume` and appends the record that it returns. Output is JSON; a blocking code produces a non-zero exit code.
Every output holds `action`, `code`, and `message`. `capability` without `-ObservationPath` means that no `penpot`
tool was observed.

### Failure codes

| Code | Meaning |
| --- | --- |
| `UX_CAPTURE_INVALID_VIEWPORT` | Malformed command-line viewport value; or a viewport entry with a missing, non-kebab-case, or repeated name or with non-positive dimensions or scale or a scaled size that is not whole; or a supplied empty list; or a profile lookup refused with a code other than `PROFILE_NOT_SELECTED`. |
| `UX_CAPTURE_SOURCE_MISSING` | HTML source file absent, not an HTML document, or its path not repository-relative. |
| `UX_CAPTURE_REMOTE_REFERENCE` | HTML source references `http://` or `https://` content. |
| `UX_CHROME_NOT_FOUND` | No Chrome executable found; message lists every location tried. |
| `UX_CAPTURE_NO_OUTPUT` | Chrome produced no output file; or a file from an earlier run already exists at the output path, so that capture is refused; or two sources would write the same output path, so the run is refused. |
| `UX_CAPTURE_NOT_PNG` | Output lacks the PNG signature, a leading IHDR chunk, or the complete IEND chunk as its last 12 bytes. |
| `UX_CAPTURE_SIZE_MISMATCH` | IHDR dimensions differ from viewport times scale. |
| `PENPOT_NOT_CONFIGURED` | No `penpot` tools observed. |
| `PENPOT_DISCONNECTED` | No session (`no_session`) or suspended tab (`tab_suspended`). |
| `PENPOT_SCOPE_MISMATCH` | Observed file, page, or board differs from the explicit target. |
| `PENPOT_WRITE_LOCKED` | Another write is open on the file, another session holds the lock, or the journal changed or was in use during the append. |
| `PENPOT_RESUME_BLOCKED` | Re-dispatched operation is again `unknown`; or the probe or read-back is unreadable or absent; or the read-back matches only part of the payload. Owner decision required. |
| `PENPOT_EXPORT_MISSING` | Export text empty or not a complete SVG document, export file absent, or export path not repository-relative. |
| `PENPOT_EXPORT_DIGEST_MISMATCH` | Stored export hash differs from the plugin-side digest. |
| `PENPOT_UNSUPPORTED_OPERATION` | Implicit write target, destructive operation, or documented file-access error. |
| `PENPOT_UNKNOWN_ERROR` | Unrecognized error; raw text preserved. |

The messages of `UX_CAPTURE_NO_OUTPUT`, `UX_CAPTURE_NOT_PNG`, and `UX_CAPTURE_SIZE_MISMATCH` records also
state that Chrome was ended at the time limit when that happened. The time limit has no code of its own.

## Data & State

### Manifest entry shape (reconciled; OQ-2)

This is the entry object that this child emits. `path` and `sha256` are the two fields of a wave-0
manifest `entries` item. `kind` and `viewport` are capture metadata that the wave-0 manifest does not
store. The consumer passes the `path` values of the `html-source` and `png-capture` entries to
`New-UxApprovalManifest -EvidencePaths`, which computes the hashes again from the same bytes.

```json
{ "path": ".dev/ux/<workflow-slug>/evidence/g2-option-a/index.desktop.png",
  "sha256": "<64 lowercase hex>",
  "kind": "png-capture",
  "viewport": { "name": "desktop", "width": 1440, "height": 900, "scale": 1 } }
```

- `path`: repository-relative, forward slashes; satisfies the wave-0 path rule (`Test-UxRepositoryPath`,
  and no backslash).
- `kind`: `html-source`, `png-capture`, `penpot-export`, or `penpot-target`.
- `viewport`: present on `png-capture` entries only, as metadata.
- `penpot-target`: carries `file_id`, `page_id`, and `board_id` and no file hash.
- `penpot-export`: carries the SHA-256 of the export file stored on disk (D12).

The wave-0 manifest stores Penpot data in a separate `penpot` list, not in `entries`. For
`New-UxApprovalManifest -Penpot` the export function also returns one object with exactly `file_id`,
`page_id`, `board_id`, and `export_path`; wave 0 computes `export_sha256`, which equals the `sha256` of
the `penpot-export` entry.

Phase 0 of the plan verifies that `.claude/lib/ux-workflow/UxWorkflow.psm1` exists on
`epic/ux-gated-workflow-integration` and records its exported names and entry shape under
`evidence/other/`. If the module is absent, the plan stops at Phase 0 with status BLOCKED.

### Penpot journal

- Location: `artifacts/orchestration/ux-penpot/<workflow-slug>.journal.jsonl`; disposable and
  uncommitted (D13).
- Record fields: `op_id`, `state`, `kind`, `target` (`file_id`, `page_id`, `board_id`), `session_id`,
  `source`, `recorded_at`, `payload` (the canonical payload that the `op_id` hashes, which a later session
  needs for the read-back comparison), and `detail` (classification code
  and raw error text when present, `tagging: unavailable` when plugin data tagging is unavailable, and
  `digest_comparison: not_performed` under the I3 fallback). A `scope_verified` or `export_verified` record
  has null `op_id`, `kind`, and `payload`, and a null `session_id` when no `-SessionId` is given.
- Payload form: `{ "shapes": [ { "name": "...", "properties": { ... } } ] }`, and `read_back` is a list of
  the same shape objects. The I3 fallback needs one separate board shape for each payload shape; a payload
  without a comparable item is an unreadable comparison.
- Invariants: append-only; at most one open (`dispatched` or `unknown`) operation per file, whose latest
  record names the session that holds the lock; `resume` releases no re-dispatch once the journal holds
  two `dispatched` records of the `op_id`; a write is
  released only after a matching `scope_verified` record; `source: fixture` records never contribute to
  a `verified` live status.

### Durable records

- Captures and exports are committed by the consuming repository under `.dev/ux/<workflow-slug>/`.
- Approval binding uses the stored bytes (D12). A re-capture on another host can produce different PNG
  bytes because of system fonts; it is a new revision that needs review. A re-capture needs a new
  alternative identifier or the removal of the earlier output, because an existing output is refused.

### Migration

None. All files are new.

## Contract Changes

Reconciliation with the merged wave-0 library (ux-run-state-and-approval-manifest, #1326). This child
adapts to the merged contracts and changes none of them:

- Manifest shape. Wave-0 `entries` items hold exactly `path` and `sha256`, and Penpot data is a separate
  `penpot` list. The proposed entry kinds were not adopted. This child keeps `kind` and, on `png-capture`
  only, `viewport` as capture metadata on its own entry objects, and returns one object in the wave-0
  `penpot` shape in addition to the `penpot-export` and `penpot-target` entries. There is no wave-0 entry
  builder; `New-UxApprovalManifest` computes every hash itself.
- Hash function. `UxWorkflow.psm1` exports no byte-hash function. `Get-UxEvidenceSha256` delegates to
  `Get-UxByteSha256`, which `UxCommon.psm1` exports.
- Viewports. Wave 0 adopted the optional field `evidence_viewports` with exactly `name`, `width`, and
  `height`, so the proposed `scale` is dropped from the profile field and is 1 for every profile entry;
  only an explicit viewport may set it. The documented defaults are read from the required field
  `capture_window_sizes` when a profile is selected. `PROFILE_NOT_SELECTED` uses the defaults; every
  other refusal is `UX_CAPTURE_INVALID_VIEWPORT`.
- Path names. Viewport names, the workflow slug, and the alternative identifier use the wave-0 `Slug`
  form (`Test-UxPattern`). A repeated viewport name is `UX_CAPTURE_INVALID_VIEWPORT`, and two sources
  with one output path are `UX_CAPTURE_NO_OUTPUT`.
- Layout. `.dev/ux/<workflow-slug>/evidence/` is the wave-0 evidence folder; this child's sub-paths are
  below it, and no wave-0 path changes.
- Gate readiness: this child relies on the wave-0 readiness query, which reports
  `REVIEW_MATERIAL_MISSING` for a listed file that is absent and for an empty manifest. A failed capture
  returns no entry path, so the consumer compares the returned failures before it builds a manifest.
- Module tier: `quality-tiers.yml` classifies `.claude/lib/ux-evidence` as T3, as rule QT008 requires.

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
- The wave-0 contracts (#1326) are merged into `epic/ux-gated-workflow-integration`, and this spec is
  reconciled with them (`## Contract Changes`); Phase 0 verifies them again or blocks.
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
  synthetic byte arrays built in the test (signature, IHDR with chosen dimensions, and the IEND chunk). Journal I/O runs
  through seams over in-memory string lists.
- Chrome resolution: platform, environment reader, PATH lookup, and file-exists predicate injected;
  table-driven cases for each platform and each resolution tier, including not found. Tests do not read
  `$IsWindows` and do not depend on host path separators.
- Argument building: exact order, Windows-only `--disable-gpu`, opt-in `--no-sandbox`, scale factor,
  and paths with spaces.
- Capture orchestration: success, no output, not PNG, size mismatch, invalid viewport, missing source,
  remote reference, and a multi-viewport run in which one viewport fails while the others produce
  entries.
- Chrome time limit: the real `Invoke-UxChromeExe` runs over a fake process that an injected
  `-ProcessStarter` returns and that records each call, so no test starts a process or waits. Only the
  default starter, one call, is checked as parsed text instead of being run.
- Chrome profile directory: an injected path provider and mocked creation and removal commands; no test
  creates a directory.
- Hashing: known vectors (empty input and `abc`) and lowercase output.
- Manifest entries: shape, forward-slash repository-relative paths, kinds, and no entry for a failed
  capture.
- Penpot: one test per fixture (connected, scope mismatch, disconnected with both reasons, not
  configured, unsupported operation, missing export with both variants, interrupted write with marker
  present and absent, concurrent write, unknown error, fixture guard, digest mismatch, and the I3 fallback
  with a full, empty, partial, unreadable, and absent read-back match). Fixtures live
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

- [x] UX-03 (evidence side): for an alternative with one or more HTML sources, `Invoke-UxEvidenceCaptureRun` produces one `png-capture` entry per source and viewport and one `html-source` entry per source, each with a repository-relative forward-slash path and a SHA-256, verified by Pester tests with a mocked browser seam.
- [x] UX-03 (evidence side): viewports resolve in the order explicit parameter, then profile field `evidence_viewports`, then the documented defaults (`desktop` 1440x900 scale 1; `narrow` 390x844 scale 1), and an invalid viewport fails with `UX_CAPTURE_INVALID_VIEWPORT` before any process start, verified by Pester tests.
- [x] UX-03 (evidence side): an HTML source that is absent fails with `UX_CAPTURE_SOURCE_MISSING`, and a source that references `http://` or `https://` content fails with `UX_CAPTURE_REMOTE_REFERENCE`, each with no entry emitted.
- [x] Process seam: `Invoke-UxChromeExe` is the only function that starts a process and `Read-UxEvidenceBytes` is the only file-byte read; unit tests mock both, launch no browser, create no temporary files, and set no environment variables.
- [x] Portable Chrome resolution: `Resolve-UxChromePath` follows the order explicit parameter, `UX_CHROME_PATH`, `CHROME_PATH`, PATH lookup, platform defaults for Windows, macOS, and Linux, with every host-dependent input injectable; when nothing is found it fails with `UX_CHROME_NOT_FOUND` naming every location tried.
- [x] Chrome arguments: `Get-UxChromeArgumentList` returns the documented ordered list, includes `--disable-gpu` only for Windows, and includes `--no-sandbox` only on explicit opt-in (`-AllowNoSandbox` or `UX_CHROME_NO_SANDBOX=1`), with the run output recording `no_sandbox_used`.
- [x] PNG validation: a capture succeeds only when the output exists, starts with the PNG signature followed by an IHDR chunk, and has IHDR width and height equal to viewport times scale; otherwise it fails with `UX_CAPTURE_NO_OUTPUT`, `UX_CAPTURE_NOT_PNG`, or `UX_CAPTURE_SIZE_MISMATCH`, regardless of Chrome's exit code.
- [x] Hashing: `Get-UxEvidenceSha256` computes SHA-256 over the exact file bytes and returns 64 lowercase hexadecimal characters, verified against the empty-input and `abc` vectors; when wave 0 exports a hash function, the capture tool calls it.
- [x] Failed capture: a capture failure emits no manifest entry for that output and returns a failure record with its code, while other outputs in the same run still produce entries, so the gate stays pending through the wave-0 readiness query.
- [x] Prose never accepted: no code path in the capture tool or the Penpot adapter converts prose, an unknown result, or a failure into a manifest entry.
- [x] Manifest shape: entries match the wave-0 shape recorded at plan Phase 0 (assumed `path`, `sha256`, `kind` in `html-source`, `png-capture`, `penpot-export`, `penpot-target`, `viewport` metadata, and Penpot IDs for `penpot-target`), and Phase 0 records BLOCKED if `.claude/lib/ux-workflow/UxWorkflow.psm1` is absent on the integration branch.
- [x] UX-11: with no `penpot` tools observed, the adapter reports `not_configured` and `PENPOT_NOT_CONFIGURED`, and evidence capture runs with no Penpot input and no dependency on the adapter modules.
- [x] UX-12: a disconnected session is reported as `PENPOT_DISCONNECTED` with reason `no_session`, and the documented "appears to be suspended" text is reported with reason `tab_suspended`, verified against labeled fixtures.
- [x] UX-12: an empty SVG export or an absent export file is reported as `PENPOT_EXPORT_MISSING` with no manifest entry, and a stored export whose hash differs from a supplied plugin-side digest is reported as `PENPOT_EXPORT_DIGEST_MISMATCH`.
- [x] UX-12: a valid SVG export produces a `penpot-export` entry with the SHA-256 of the stored file and a `penpot-target` entry with `file_id`, `page_id`, and `board_id`.
- [x] UX-12 explicit targets: a write without explicit `file_id`, `page_id`, and `board_id` targets, or with an implicit target such as `"selection"`, is rejected; a write is released only after a `scope_verified` record matching its targets, and a mismatch yields `PENPOT_SCOPE_MISMATCH` and blocks writes.
- [x] UX-12 serialization: while an operation on a Penpot file is `dispatched` or `unknown`, `Get-UxPenpotNextAction` releases no further write for that file, and a second session receives `PENPOT_WRITE_LOCKED`.
- [x] UX-12 idempotent resume: an interrupted `dispatched` operation becomes `unknown` and is probed read-only; a probe that finds the `op_id` marker records `confirmed` without re-dispatch; a probe that finds no marker releases one re-dispatch; a further `unknown` for the same `op_id` yields `PENPOT_RESUME_BLOCKED`.
- [x] UX-12 non-destructive scope: delete and replace operations are rejected with `PENPOT_UNSUPPORTED_OPERATION`, and the documented file-access error text maps to `PENPOT_UNSUPPORTED_OPERATION`.
- [x] UX-12 unknown errors: an unrecognized error maps to `PENPOT_UNKNOWN_ERROR` with the raw error text preserved and is never classified as success.
- [x] UX-12 I3 fallback: when the journal records that plugin data tagging is unavailable, `Resolve-UxPenpotResume` resolves an `unknown` operation from journal state plus a read-back comparison of the board contents against the journaled payload, and records the in-plugin digest comparison as not performed, verified by a labeled fixture test and described in the runbook.
- [x] Fixture guard: every committed or inline Penpot fixture carries `"fixture": true` and the label `FIXTURE: synthetic Penpot MCP response; not a live result`; fixture observations are recorded as `source: fixture`; `Get-UxPenpotLiveCheckStatus` returns `verified` only from `source: live` records for every live-check step and returns `unverified` for any fixture-only journal.
- [x] Credentials and configuration: no credential, token, or MCP key is committed, and no code reads or edits `~/.claude.json`, `~/.codex/config.toml`, or the project `.mcp.json`.
- [x] Live-check runbook: `.claude/lib/ux-evidence/penpot-live-check-runbook.md` documents user-scope registration for Claude Code and Codex, owner authentication, a scoped read, one reversible change on a designated test board, an SVG export with hash, and confirmation of inferences I1 to I3; the live check is reported as `unverified`, naming owner authentication as the missing prerequisite, until the owner runs it (D6, D10).
- [x] UX-13: `storybook-story.tsx.template` (CSF3), `msw-handlers.ts.template`, `ipc-mock-adapter.ts.template`, `sidecar-mock-adapter.ts.template`, and `preview-guidance.md` exist under `.claude/lib/ux-evidence/templates/`, contain the required tokens, document their placeholder tokens, and the IPC mock does not expose `ipcRenderer` directly, verified by a read-only Pester contract suite.
- [x] UX-13: every template carries the disclaimer that preview evidence is not validation of native Electron focus, shortcuts, native dialogs, window sizing or scaling, or sidecar lifecycle, and `preview-guidance.md` states that such checks are recorded as not performed until run in the shell.
- [x] No npm dependency: the root `package.json` and `extensions/drm-harness/package.json` declare no `msw`, `storybook`, or `@storybook/*` dependency and no other new dependency, verified by the template contract suite.
- [x] Bundle copies and manifest: every new `.claude/lib/ux-evidence/` file has a byte-identical copy under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/` and a `core.json` entry, and the resource-contract, pack-manifest-completeness, and dependency-closure suites pass (pending integration CI).
- [x] Coverage: each new PowerShell production file under `.claude/lib/ux-evidence/` has line coverage >= 85% (no branch gate applies to PowerShell) (pending integration CI).
- [x] File size: every new production and test file stays at or below 800 lines, with no PowerShell production file above the 500-line guidance tier without a recorded split assessment (pending integration CI).
- [x] Toolchain: formatting, PSScriptAnalyzer linting, and the Pester suites pass in a single clean pass on the integration branch (pending integration CI).
