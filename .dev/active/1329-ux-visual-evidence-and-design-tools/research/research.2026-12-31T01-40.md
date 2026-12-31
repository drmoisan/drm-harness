# Research: ux-visual-evidence-and-design-tools (Issue #1329)

- Epic: ux-gated-workflow (#1325), wave 1 child; depends on ux-run-state-and-approval-manifest (wave 0).
- Mode: preparation research for the planner.
- Timestamp note: the `task-researcher` route has no Bash and no clock tool, so the filename stamp
  `2026-12-31T01-40` could not be read from the host clock. It was chosen after the latest
  clock-read stamp present in this folder (`evidence/baseline/test-cadence-tier.2026-12-31T01-20.md`).
  The orchestrator may rename the file to a clock-read stamp.
- Evidence convention: every external fact below cites its source URL; items marked **Inference**
  were not stated by a source and must be confirmed by the planner, by Phase 0, or by the live
  check. No line numbers or commit identifiers are cited.

## Sources Read

Repository (all paths relative to the worktree root):

- `.dev/epics/ux-gated-workflow/epic.md` (Scope, Shared Design, Planned Contract Names, Acceptance Scenario Ownership).
- `.dev/epics/ux-gated-workflow/intake/aligned-design-decisions.md` (D1 to D16).
- `.dev/epics/ux-gated-workflow/intake/drm-harness-ux-handoff.md` sections 5, 6, and 8.
- `.dev/active/1329-ux-visual-evidence-and-design-tools/issue.md`, `spec.md` (template-level draft), `user-story.md`, `plan.2026-12-30T20-19.md` (template skeleton), `evidence/baseline/test-cadence-tier.2026-12-31T01-20.md`.
- `.claude/skills/execution-environment/SKILL.md`, `.claude/skills/evidence-and-timestamp-conventions/SKILL.md`.
- `.claude/hooks/enforce-pr-author-skill-helpers.ps1` (`Test-PrAuthorReceiptVerification`).
- `.claude/lib/epic-wave/EpicCrossDependency.psm1` (`Invoke-EpicCrossGhExe`, `Invoke-EpicCrossGitExe`).
- `tests/scripts/claude-lib/agent-memory/AgentMemoryCommit.Tests.ps1` (module import pattern).
- `config/poshqc-coverage.json`, `config/poshqc-scan.json`.
- `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`, `tests/scripts/dev_tools/claude_payload_scope_test_support.py`, `tests/scripts/dev_tools/test_push_down_claude_pack_manifest_completeness.py`.
- `extensions/drm-harness/test/lib/push-down/claude-pack-manifest-completeness.test.ts`.
- `extensions/drm-harness/resources/claude-customizations/pack-manifests/core.json`.
- `scripts/harness/HarnessInventory.psm1` (`$script:ExcludedPrefixes`), `config/harness-parity-matrix.json`.
- Root `tsconfig.json`, `eslint.config.mjs`, `jest.config.cjs`, `.prettierignore`, `package.json` scripts `format`, `lint`, `test:unit`.

External:

- Chrome headless: https://developer.chrome.com/docs/chromium/headless and https://developer.chrome.com/blog/chrome-headless-shell.
- Chromium switch sources: `components/headless/command_handler/headless_command_switches.cc`, `content/public/common/content_switches.cc`, `ui/display/display_switches.cc` (raw files on github.com/chromium/chromium, branch `main`).
- Penpot: https://help.penpot.dev/mcp/, https://raw.githubusercontent.com/penpot/penpot/main/mcp/README.md, `mcp/packages/server/src/tools/` directory listing, `ExportShapeTool.ts`, `ExecuteCodeTool.ts`.
- Claude Code MCP: https://code.claude.com/docs/en/mcp. Codex MCP: https://learn.chatgpt.com/docs/extend/mcp?surface=cli.
- Storybook: https://storybook.js.org/docs/writing-stories, https://storybook.js.org/docs/api/csf (both show "Version 11.1").
- MSW: https://mswjs.io/docs/quick-start, https://mswjs.io/docs/integrations/browser.
- Electron: https://www.electronjs.org/docs/latest/tutorial/ipc.

## A. Upstream Contract (Wave 0)

### Current state (verified)

- `.claude/lib/` on this branch contains no `ux-workflow/` folder; a glob of `.claude/lib/**/*.psm1` lists no `UxWorkflow.psm1`. This matches the orchestrator's observation.
- No wave-0 feature folder (`.dev/active/*ux-run-state*`) exists in this worktree, so the wave-0 spec is not readable here.

### Planned Contract Names this feature consumes (from `epic.md` `## Planned Contract Names`)

| Contract | Owner | How this feature uses it |
| --- | --- | --- |
| Shared PowerShell library `.claude/lib/ux-workflow/` (module `UxWorkflow.psm1`): approval-manifest build and recompute, staleness check, application-profile read | wave 0 | Emits manifest entries in the wave-0 format; reads the application profile to get capture window sizes. |
| Application profile, `electron-react-sidecar` and `web-react`, each declaring `production_paths` and `preview_paths` | wave 0 | Reads capture window sizes (see the gap below) and the preview paths the templates target. |
| Durable record layout `.dev/ux/<workflow-slug>/` (brief, alternatives, evidence, approval records, handoff) | wave 0 | Writes captured PNGs, source HTML, and Penpot exports under the evidence area. |
| Approval record field `manifest_sha256` | wave 0 | Not written here; this feature only produces the entries that the manifest hash covers. |
| Evidence capture; Penpot adapter | this feature | Produced here. |

### Assumptions this feature must make

1. Manifest entry shape (assumed; wave 0 fixes the final form): one object per evidence file with a
   repository-relative forward-slash `path`, a `sha256` of 64 lowercase hexadecimal characters, and a
   `kind`. This feature proposes the kinds `html-source`, `png-capture`, `penpot-export`, and
   `penpot-target`. A `penpot-target` entry carries `file_id`, `page_id`, and `board_id` and no file
   hash; a `penpot-export` entry carries the hash of the exported file written to disk (D12).
   Capture entries additionally carry `viewport` (`name`, `width`, `height`, `scale`) as metadata.
2. Hash function: SHA-256 over the exact file bytes, lowercase hex (the pr-body receipt pattern below).
   If wave 0 exports a hashing function, this feature calls it rather than keeping a second copy.
3. Window sizes: the planned profile contract names only `production_paths` and `preview_paths`.
   No viewport field is named. This is a contract gap (Open Question OQ-1).
4. Missing evidence: when a capture fails, this feature emits no entry for that file and returns a
   per-file failure record; the gate state is derived by wave 0, so "missing evidence leaves the gate
   pending" holds if wave 0's gate-readiness query treats an expected-but-absent entry as pending.

### Pattern to model: pr-body receipt hashing

`Test-PrAuthorReceiptVerification` in `.claude/hooks/enforce-pr-author-skill-helpers.ps1`:

- Reads the body bytes through an injectable seam (`Get-PrBodyFileBytes`), never directly.
- Computes the hash inline with `[System.Security.Cryptography.SHA256]::Create()`, `ComputeHash`
  in a `try`/`finally` that disposes the hasher, then
  `([System.BitConverter]::ToString($hashBytes) -replace '-', '').ToLowerInvariant()`.
- Compares against the stored value after `ToLowerInvariant()`; a null byte read is reported as a
  specific failure code rather than a mismatch-by-accident.
- Its own documentation states it is "a policy-level integrity check, not a cryptographic control".

The capture tool reuses this shape: a byte-reading seam, a pure `Get-...Sha256 -Bytes` function over
in-memory bytes, and a lowercase-hex output. Unit tests pass synthetic byte arrays, so no file is read
or created.

### Reconciliation for the downstream plan

- Phase 0 task: verify on the integration branch (`epic/ux-gated-workflow-integration`) that
  `.claude/lib/ux-workflow/UxWorkflow.psm1` exists and exports (a) a manifest build or entry function,
  (b) a profile read function, and (c) optionally a hash function. Record the exported names and the
  entry shape in `evidence/other/`.
- If the module is absent, the plan stops at Phase 0 with status BLOCKED (fast-mode wave ordering
  means wave 0 must have merged before wave 1 executes).
- If the entry shape or names differ from the assumptions above, the plan adapts the emitter to the
  merged shape and records the change in `spec.md`, as `epic.md` requires for contract changes.

## B. Implementation Language and Placement

### Evidence

- `.claude/lib/` holds PowerShell modules only (`*.psm1` plus `Invoke-*.ps1` entry scripts), grouped
  per capability folder (for example `agent-memory/`, `blast-radius/`, `review-verdict/`).
- Process seams follow the wrapper pattern of `.claude/rules/powershell.md`: for example
  `Invoke-EpicCrossGhExe -GhArgs` and `Invoke-EpicCrossGitExe -GitArgs` in
  `EpicCrossDependency.psm1`, each "the only ... process this module starts", returning `ExitCode`
  and `Output`.
- Tests for `.claude/lib/<folder>/` live in `tests/scripts/claude-lib/<folder>/` and import the module
  by repository-relative path (`AgentMemoryCommit.Tests.ps1` resolves the repo root four levels up
  and calls `Import-Module ... -Force`).
- `config/poshqc-coverage.json` lists `.claude/lib` as a coverage root, so a new subfolder is in the
  coverage population with no registration. `config/poshqc-scan.json` scans `tests/scripts`, so a
  new test folder under `tests/scripts/claude-lib/` is discovered and sharded with no registration.

### Recommendation

- Language: PowerShell 7 modules (harness convention; runs on Claude and Codex without the installed
  extension; Pester-testable with seams).
- Placement: a new folder `.claude/lib/ux-evidence/`, not files inside `.claude/lib/ux-workflow/`.
  Wave 0 owns `ux-workflow/`; editing it concurrently in fast mode risks merge conflicts and blurs
  ownership. The new modules import `UxWorkflow.psm1` by `$PSScriptRoot`-relative path.
- Tests: `tests/scripts/claude-lib/ux-evidence/`.

### Bundle mirror and manifest obligations (verified; these fall on this child, not only on distribution)

- `test_bundled_claude_payload_contains_all_repo_runtime_contracts` in
  `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` walks every file under the
  repository `.claude/` (excluding only `agent-memory`, `state`, `worktrees`, and
  `settings.local.json`) and requires a byte-identical copy under
  `extensions/drm-harness/resources/claude-customizations/.claude/`. A new `.claude/lib/ux-evidence/`
  file without a bundle copy therefore fails pytest.
- The TypeScript twin `claude-pack-manifest-completeness.test.ts` (issue #462 extension) walks the
  bundled `.claude/lib/` tree recursively, with no extension filter, and requires every file to appear
  in some `pack-manifests/*.json` `paths` array. A bundled lib file absent from every manifest fails
  Jest. The Python twin enumerates only agents, hooks, and skills, so it does not catch this.
- Existing lib files are listed in `core.json` (for example
  `.claude/lib/agent-memory/AgentMemoryCommit.psm1`).
- `test_push_down_pack_manifest_dependency_closure.py` requires each `$PSScriptRoot` dependency of a
  manifested PowerShell file to be in core plus the owning pack, so the `ux-evidence` modules and the
  `ux-workflow` module they import must sit in packs that satisfy closure.
- `scripts/harness/HarnessInventory.psm1` lists `.claude/lib/` in `$script:ExcludedPrefixes`, so the
  parity matrix does not inventory lib files; no parity-matrix entry is needed for this child.

Consequence: this child must add the bundle copy of every new `.claude/lib/ux-evidence/` file
(including templates and Markdown) and list each in a pack manifest in the same change. The
recommended minimal step is a `core.json` listing (matching existing lib practice); the distribution
child may later move the entries to a dedicated pack. This is a scope adjustment to the orchestrator's
statement that pack manifests belong to ux-engineering-handoff-and-distribution; record it in the spec.
Codex distribution (`.codex/` or `.agents/` copies for UX-16) stays with the distribution child.

## C. Headless Chrome Capture

### Documented facts

- `--headless` starts Chrome without visible UI; the new headless mode shipped in Chrome 112
  (`--headless=new`), and since Chrome 132.0.6793.0 the old implementation exists only as the separate
  `chrome-headless-shell` binary (developer.chrome.com headless page and blog post).
- `--screenshot` saves a screenshot of the loaded page; without a path the output is `screenshot.png`
  in the current working directory. `--window-size=W,H` sets the captured size (blog example
  `--window-size=1280,1696`).
- `--disable-gpu`: "Only on Windows. Other platforms no longer require it." (blog FAQ).
- `--no-sandbox` "is not needed if you properly setup a user in the container" (blog).
- `headless_command_switches.cc` defines `screenshot`, `default-background-color` (hex RGB or RGBA for
  pages that set no background), `virtual-time-budget` (virtual-time wait before the page counts as
  ready; timers fast-forward), `timeout`, `dump-dom`, and `print-to-pdf`.
- `content_switches.cc` defines `hide-scrollbars` ("for capturing consistent screenshots") and
  `disable-gpu`.
- `display_switches.cc` defines `force-device-scale-factor` (scale for browser UI and page content).

### Recommended argument list (pure function, built per HTML file and viewport)

```text
--headless
--disable-gpu                       (Windows only, per the blog FAQ)
--hide-scrollbars
--force-device-scale-factor=<scale> (default 1)
--window-size=<W>,<H>
--default-background-color=ffffffff
--virtual-time-budget=<ms>          (default 2000; lets CSS and fonts settle deterministically)
--user-data-dir=<run-scoped profile dir>   (Inference: keeps the owner's Chrome profile untouched)
--no-first-run                      (Inference: not confirmed in the fetched sources)
--screenshot=<absolute output path>
file:///<absolute html path>
```

- `--headless` without `=new`: on Chrome 132 and later the `chrome` binary has only the new mode, so
  the bare flag selects it. `--headless=new` remains accepted on 112 to 131 (Inference for the
  acceptance of the value on 132+; use the bare flag to avoid the question).
- `--no-sandbox`: not set by default. It is added only through an explicit opt-in (environment
  variable such as `UX_CHROME_NO_SANDBOX=1`) for root-run containers, and the run records that it was
  used.
- `--screenshot` captures the viewport, not the full page. Wireframes must fit the declared viewport,
  or the profile declares a taller capture height; the guidance must say so.
- Exit code: the tool must not trust Chrome's exit status alone. Success is defined as: output file
  exists, begins with the PNG signature `89 50 4E 47 0D 0A 1A 0A`, and its IHDR width and height equal
  `W*scale` and `H*scale`. Any other result is a capture failure with a specific code
  (`UX_CAPTURE_NO_OUTPUT`, `UX_CAPTURE_NOT_PNG`, `UX_CAPTURE_SIZE_MISMATCH`).

### Portable executable resolution order

1. Explicit parameter (`-ChromePath`).
2. Environment override (proposed name `UX_CHROME_PATH`; `CHROME_PATH` as a secondary, widely used
   convention, Inference).
3. PATH lookup of `google-chrome`, `google-chrome-stable`, `chromium`, `chromium-browser`, `chrome`
   (on Windows also `chrome.exe`).
4. Platform defaults: macOS `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome` and
   `/Applications/Chromium.app/Contents/MacOS/Chromium`; Windows
   `%ProgramFiles%\Google\Chrome\Application\chrome.exe`,
   `%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe`,
   `%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe`; Linux `/usr/bin/google-chrome` (D5 host
   path) and `/usr/bin/chromium`.
5. Not found: `UX_CHROME_NOT_FOUND` naming every location tried. The gate stays pending; no prose
   substitute is produced.

The resolver takes the platform, an environment reader, a PATH lookup, and a file-exists predicate as
parameters with production defaults, so tests exercise all three platforms on any runner.

### Determinism caveats

- Fonts: system fonts differ across hosts, so the same HTML can produce different PNG bytes on two
  machines. This is acceptable because the approval binds to the stored PNG bytes (D12 recomputes the
  hash of the stored file, not a re-capture). A re-capture on another host is a new revision that
  needs review. Guidance: wireframe HTML uses generic font families and no web fonts from the network.
- Network: HTML must be self-contained (inline CSS, no remote assets); the capture tool should reject
  or warn on `http(s)://` references found in the source (static text check).
- PNG metadata: whether Chrome writes time-dependent ancillary chunks (for example `tIME`) is not
  stated in the fetched sources (Inference: Skia's encoder does not write `tIME`). Because hashes bind
  stored bytes, this affects reproducibility only, not staleness detection. The plan can add an
  optional check that lists ancillary chunk types in the IHDR/IDAT reader for the record.
- Animations and timers: `--virtual-time-budget` bounds settling time; guidance forbids animations in
  evidence HTML.

## D. Penpot MCP

### Documented facts (help.penpot.dev/mcp and the Penpot repository)

- Hosted endpoint: `https://<your-penpot-domain>/mcp/stream`; for SaaS the domain is
  `design.penpot.app`, giving `https://design.penpot.app/mcp/stream` (matches D6). A key variant
  `...?userToken=YOUR_MCP_KEY` exists. Local server default `http://localhost:4401/mcp`.
- Transport: the server README states Streamable HTTP is the default and that "The legacy `/sse` and
  `/messages` endpoints are no longer supported."
- Authentication: remote OAuth sign-in in the browser ("Allow access"), after which the client stores
  the MCP key; alternatively a personal, non-recoverable MCP key, one per user.
- Claude Code registration (help page, verbatim): `claude mcp add --transport http penpot https://<your-penpot-domain>/mcp/stream`, then `/mcp`, select `penpot`, choose Authenticate. Claude Code
  documentation adds `--scope user` for user scope, stored in `~/.claude.json`; `claude mcp login <name>` is the shell alternative to `/mcp`.
- Codex registration (help page, verbatim): `codex mcp add penpot --url https://<your-penpot-domain>/mcp/stream`, then `codex mcp login penpot`. Codex documentation: config lives in
  `~/.codex/config.toml` as a `[mcp_servers.<name>]` table with `url = "..."`.
- Plugin requirement: the server talks to Penpot through the Penpot MCP Plugin inside a browser tab over
  WebSocket; the plugin UI must stay open. Each connected tab is a session with a short session ID.
  With exactly one session the server selects it automatically; with several, the agent must name one.
- Limitations: a suspended tab cannot run tasks ("the MCP server reports that the Penpot tab appears
  to be suspended"); an unloaded tab disconnects its session; switching browser focus does not change
  a session's file; the hosted remote mode has no local file-system access (`import_image` from local
  paths unavailable, `export_shape` "limited compared to local mode", no direct export to local file
  paths). Penpot recommends starting with read-only actions because agents can write.
- Tools (server source directory `mcp/packages/server/src/tools/`): `execute_code`,
  `export_shape`, `high_level_overview`, `import_image`, `penpot_api_info`, `submit_feedback`
  (the last only when `PENPOT_MCP_BACKEND_URI` is set). The help page lists the same names for local
  mode and does not list remote tool names. Exposed to Claude Code they would appear as
  `mcp__penpot__<tool>` (Inference from Claude Code's MCP naming).
- `export_shape` (source): parameters `shapeId` (required; `"selection"`, `"page"`, or a shape ID),
  `format` (`png` default or `svg`), `mode` (`shape` default or `fill`), optional `filePath`
  (removed from the schema when file-system access is disabled), optional `sessionId`. Without
  `filePath`, PNG output returns a `PNGResponse` with the image bytes (wire encoding not shown in that
  file) and SVG output returns the SVG markup as text. A `filePath` request with file access disabled
  throws "File system access is not enabled on the MCP server!".
- `execute_code` (source): runs a JavaScript function body in the plugin context with `penpot`,
  `penpotMgmt` (null when file management is unavailable), `penpotUtils`, and a persistent `storage`
  object; a returned value comes back as pretty-printed JSON text; exceptions return their message.

### Inferences that the live check must confirm

- I1: On the hosted endpoint, a PNG export reaches the agent as an MCP image content block. An agent
  cannot write the bytes of an image block to disk with its file tools, so a PNG export cannot become a
  hashed file in the repository by that route.
- I2: An SVG export returns text that the agent can write verbatim with its Write tool; that file can
  be hashed. A transcription error by the model would change the bytes; a plugin-side digest (I3)
  detects this.
- I3: `execute_code` can tag shapes with plugin data (Penpot plugin API `setPluginData`/
  `getPluginData`) and can compute a digest of the SVG text inside the plugin (for example
  `crypto.subtle.digest`), returning both as JSON text. Neither capability is stated in the fetched
  sources.

### What the adapter is (recommended design)

PowerShell cannot call the `penpot` MCP server: the server is reached only through the agent's MCP
client, with OAuth tokens held by Claude Code or Codex. The adapter is therefore a PowerShell state
machine plus an operation journal, which the `ux-designer` agent (wave 2) drives through a small CLI:
the agent asks the adapter what to do next, invokes the `penpot` tool itself, writes the raw tool
response to a file, and hands the file to the adapter, which classifies it and advances the journal.

Components:

1. Capability report (UX-11). Inputs observed by the agent: whether `penpot` tools are present in its
   tool list, the response of a read-only call (`high_level_overview` or a scoped `execute_code`
   read). Output states: `not_configured` (no tools), `configured_unauthenticated`,
   `connected` (session ID, file ID, page ID known), `disconnected` (no session or suspended tab),
   `unverified` (never checked live). The repository never reads or edits `~/.claude.json` or
   `~/.codex/config.toml`; registration is the owner's step described in the runbook.
2. Target-scope verification. Before any write, the journal requires a `scope_verified` record whose
   observed file, page, and board IDs equal the explicit targets of the operation. A mismatch yields
   `PENPOT_SCOPE_MISMATCH` and blocks writes; no implicit `"selection"` or focus-based target is
   accepted for writes.
3. Operation journal: append-only JSONL, one record per state change, keyed by `op_id`
   (deterministic: SHA-256 of workflow slug, target IDs, operation kind, and canonical payload) with
   states `planned -> dispatched -> confirmed | failed | unknown`. Location:
   `artifacts/orchestration/ux-penpot/<workflow-slug>.journal.jsonl` (disposable run state, consistent
   with D13; gitignored).
4. Serialization: at most one operation per Penpot file in `dispatched` or `unknown`. `Get-...Next`
   refuses to release a new write while one is open, so writes to a shared target are strictly
   sequential. A cross-session lock record (session ID and time) in the same journal guards two
   concurrent agent sessions; a second session receives `PENPOT_WRITE_LOCKED`.
5. Idempotent resume (UX-12). Every write's code tags created or modified shapes with plugin data
   `ux-op-id=<op_id>` (I3). On resume, an operation found in `dispatched` without a terminal record
   becomes `unknown`; the adapter's next action is a read-only probe for shapes carrying that `op_id`.
   Probe finds the marker: record `confirmed` without re-dispatch (no duplicate). Probe finds nothing:
   one re-dispatch is allowed. Destructive operations (delete, replace) are not offered by the adapter;
   only create-on-designated-board and reversible property changes on tagged shapes are in scope, so a
   retry cannot destroy owner content.
6. Exports and manifest entries. Recommended route: `export_shape` with `format: "svg"` for the
   target board; the agent writes the returned text to
   `.dev/ux/<workflow-slug>/evidence/penpot/<board_id>.svg`; the adapter hashes the file bytes, compares
   with the plugin-side digest when supplied (I3), and emits a `penpot-export` entry plus a
   `penpot-target` entry. The SVG is then wrapped in a self-contained HTML page and captured to PNG by
   the capture tool, so Penpot review evidence goes through the same hashed PNG path. An empty or
   absent export yields `PENPOT_EXPORT_MISSING`, and the gate stays pending.
7. Response classification: the adapter classifies structured observations written by the agent
   (`tool`, `ok`, `error_text`, `session_id`, `file_id`, `returned_kind`, `fixture`), not free text
   alone. Only two error phrases are documented and may be matched literally: "File system access is
   not enabled on the MCP server!" (-> `PENPOT_UNSUPPORTED_OPERATION`) and "appears to be suspended"
   (-> `PENPOT_DISCONNECTED`, reason `tab_suspended`). Absence of the tool maps to
   `PENPOT_NOT_CONFIGURED`; every unrecognized error maps to `PENPOT_UNKNOWN_ERROR` with the raw text
   preserved, never to success.
8. Fixture guard: every observation carries `source` (`live` or `fixture`). An observation with
   `fixture: true` is recorded with `source: fixture`; the live-check status reported by the adapter
   is `verified` only from `source: live` records of all three live-check steps. Fixture success can
   therefore never be reported as a live result.

### Fixture design (labeled, synthetic)

Fixtures live as committed JSON files under `tests/fixtures/ux-penpot/` (already excluded from
Prettier by `.prettierignore`) or inline here-strings in the tests. Each fixture carries
`"fixture": true` and `"label": "FIXTURE: synthetic Penpot MCP response; not a live result"`, and
uses obviously synthetic IDs (for example `fixture-file-0001`).

| Fixture | Content | Expected classification |
| --- | --- | --- |
| connected | read observation with one session, file, page, and board IDs equal to the targets | `connected`, `scope_verified` |
| scope mismatch | connected, but file ID differs from the target | `PENPOT_SCOPE_MISMATCH`, writes blocked |
| disconnected | observation with no session; variant with the documented "appears to be suspended" text | `PENPOT_DISCONNECTED` (`no_session` / `tab_suspended`) |
| not configured | tool-presence observation `false` | `PENPOT_NOT_CONFIGURED`; capture and other stages continue (UX-11) |
| unsupported operation | `export_shape` with `filePath` and the documented file-access error | `PENPOT_UNSUPPORTED_OPERATION` |
| missing export | `export_shape` SVG returning empty text; variant where the expected file is absent | `PENPOT_EXPORT_MISSING`, gate pending |
| interrupted write, marker present | journal with `dispatched` and no terminal record; probe returns the `op_id` marker | `confirmed`, no re-dispatch |
| interrupted write, marker absent | same journal; probe returns no marker | one re-dispatch released; a second unknown blocks |
| concurrent write | two `dispatched` attempts on one file | second refused with `PENPOT_WRITE_LOCKED` |

### Live-check runbook (content outline)

Location proposal: `.claude/lib/ux-evidence/penpot-live-check-runbook.md`. Steps: (1) owner registers
`penpot` at user scope (`claude mcp add --transport http --scope user penpot https://design.penpot.app/mcp/stream`; `codex mcp add penpot --url https://design.penpot.app/mcp/stream`), (2) owner
authenticates (`/mcp` or `claude mcp login penpot`; `codex mcp login penpot`), opens the designated
test file and the MCP plugin, (3) scoped read of the designated test board, (4) one reversible change
(create one tagged rectangle on the test board, then remove the same tagged shape), (5) SVG export
and hash, (6) confirm inferences I1 to I3 and record results with `source: live`. Credentials are
never written to the repository; `.mcp.json` (project scope) is not changed.

## E. Preview Templates (D7)

### Documented shapes

- Storybook: the current documentation is "Version 11.1" and shows CSF 4 (`preview.meta`,
  `meta.story`). The CSF API page states "Storybook will continue to support CSF 1, CSF 2, and CSF 3
  for the foreseeable future" and that formats must not be mixed in one file. The fetched pages did not
  show the CSF 3 `Meta`/`StoryObj` import package, so the template names the framework package as a
  placeholder (`@storybook/<framework>`), which is the documented convention in earlier versions
  (Inference). Recommendation: ship a CSF 3 template (widest compatibility) and note the CSF 4
  equivalent in guidance.
- MSW: quick start imports `{ http, HttpResponse }` from `'msw/http'`, uses
  `http.get(url, () => HttpResponse.json(...))`, `setupServer` from `'msw/node'`, and `setupWorker`
  from `'msw/browser'` with `npx msw init <PUBLIC_DIR> --save`. The documented major version was not
  stated; MSW 2 releases import `http` from `'msw'` (Inference). The template states both import forms
  and tells the adopter to match the installed version.
- Electron IPC: preload exposes narrow functions with
  `contextBridge.exposeInMainWorld('electronAPI', { openFile: () => ipcRenderer.invoke('dialog:openFile') })`;
  main registers `ipcMain.handle(...)`; the renderer awaits `window.electronAPI.openFile()`. The
  documentation warns against exposing `ipcRenderer` directly. Mock pattern: the renderer depends on a
  typed `ElectronApi` interface; previews install a mock object implementing that interface on
  `window.electronAPI` (or inject it through a React context), with representative responses and error
  cases. A sidecar variant mocks the HTTP boundary to the sidecar with MSW and the lifecycle (start,
  ready, crash) through the same interface.

### Placement and toolchain isolation (verified)

- Root `tsconfig.json` includes only `src/**/*.ts` and `tests/**/*.ts`; root `jest.config.cjs`
  matches only `**/tests/unit/**/*.test.ts` and `**/extensions/drm-harness/test/**/*.test.ts`;
  root `eslint.config.mjs` applies to `**/*.ts`, and the `lint` script targets `src tests`; the
  `format` script targets `src/**` and `tests/**` patterns.
- Recommended location: `.claude/lib/ux-evidence/templates/` with non-compilable extensions
  `storybook-story.tsx.template`, `msw-handlers.ts.template`, `ipc-mock-adapter.ts.template`, and
  `sidecar-mock-adapter.ts.template`, plus `preview-guidance.md`. The `.template` suffix keeps them out
  of `**/*.ts` globs even if a future config widens its roots. They ship through the same bundle and
  `core.json` obligations as the modules.
- Each template carries a header stating: preview evidence covers only the behavior it exercises; it
  is not validation of native Electron focus, shortcuts, native dialogs, window sizing or scaling, or
  sidecar lifecycle (UX-13); those checks are recorded as not performed until run in the shell.

### Contract testing without npm dependencies

A Pester contract suite reads the committed template files (read-only, no temporary files) and asserts:
required tokens per template (`satisfies Meta<`, `StoryObj`, `http.get(`, `HttpResponse.json(`,
`exposeInMainWorld`, `ipcRenderer.invoke`), absence of direct `ipcRenderer` exposure in the mock, the
UX-13 disclaimer marker in every template, placeholder tokens (`__COMPONENT__`, `__ENDPOINT__`)
present and documented, and that the root `package.json` and `extensions/drm-harness/package.json`
declare no `msw` or `storybook`/`@storybook/*` dependency (D7).

## F. Test Strategy

All tests are Pester 6 under `tests/scripts/claude-lib/ux-evidence/`; no browser launch, no network,
no temporary files.

- Chrome resolution: platform, environment reader, PATH lookup, and file-exists predicate injected;
  table-driven cases per platform and per resolution tier, including not found.
- Argument building: pure; asserts exact argument order, Windows-only `--disable-gpu`, opt-in
  `--no-sandbox`, scale factor, and quoting of paths with spaces.
- Capture orchestration: `Invoke-UxChromeExe` (the only process start) mocked with
  `Mock -ModuleName`; `Read-UxEvidenceBytes` mocked to return synthetic PNG byte arrays built in the
  test (signature plus IHDR with chosen dimensions). Cases: success, no output, not PNG, size mismatch,
  one of several viewports failing (others still produce entries; the failure is reported).
- Hashing: `Get-UxEvidenceSha256 -Bytes` against known vectors (empty input
  `e3b0c442...b855`, and `abc`), lowercase output.
- Manifest-entry emission: shape, forward-slash repository-relative paths, kinds, and that a failed
  capture emits no entry (gate remains pending through wave 0's readiness query).
- Penpot classifier and journal: the fixture table in section D, each fixture one `It`; journal
  reads and appends through seams operating on in-memory string lists.
- Entry scripts: kept thin; tests invoke them with arguments that exercise argument validation and the
  dispatch to mocked module functions, so per-file line coverage reaches 85%.
- Templates: the contract suite in section E.
- UX-12 mapping: disconnect -> disconnected fixtures; missing export -> missing-export fixtures;
  interrupted write and no duplicates -> both interrupted-write fixtures and the concurrent-write
  fixture; scope preservation -> scope-mismatch fixture. The live portion stays unverified (D6, D10).
- Test cadence: the effective cadence for `pester` and `pytest` is CURRENT (the baseline evidence above),
  so the Phase 0 baseline and the final QA loop run full suites, and task checks run selections.

## G. File Size and Batch Budget

### Production files (estimates)

| File | Purpose | Estimated lines |
| --- | --- | --- |
| `.claude/lib/ux-evidence/UxChromeResolution.psm1` | executable resolution, argument building | 200 |
| `.claude/lib/ux-evidence/UxEvidenceCapture.psm1` | capture loop, PNG validation, hashing, entry emission | 350 |
| `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1` | CLI entry | 80 |
| `.claude/lib/ux-evidence/UxPenpotJournal.psm1` | journal, states, serialization, resume | 380 |
| `.claude/lib/ux-evidence/UxPenpotObservation.psm1` | capability report, classifier, fixture guard, export entries | 300 |
| `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1` | CLI entry | 100 |
| `.claude/lib/ux-evidence/templates/*.template` and `preview-guidance.md` | templates and guidance | under 120 each |
| `.claude/lib/ux-evidence/penpot-live-check-runbook.md` | runbook | Markdown (exempt) |

Every PowerShell file stays under the 500-line guidance tier. Each file has a bundle copy under
`extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/` and a `core.json`
entry.

### Batch budget

Six PowerShell production files plus six bundle copies are twelve distinct production PowerShell files,
far above the direct-mode cap of three. Bundle copies count. The executor must run with the item
checkpoint selecting the `large` route in the worktree that holds the edits; an isolated subagent
worktree has no checkpoint and would be denied at the fourth file. Bundle copies may be produced by a
`sh` copy script under `SCRATCH` to guarantee byte identity (the budget hooks do not see Bash writes),
but the route must still be `large` for the Write/Edit calls on the source files.

## Numeric Derivation Evidence

No numeric count, enumeration size, or population is proposed for any `spec.md` acceptance criterion.
The fixture set and file list above are design enumerations, not acceptance-criterion counts. A plan
that turns either into a numeric acceptance criterion must first add the primary and cross-check
records this section requires.

## Requirements Mapping

| Scenario | Design element | Verification |
| --- | --- | --- |
| UX-03 (evidence side) | Capture tool produces PNGs per alternative and viewport, plus `html-source` and `png-capture` entries with SHA-256 | Capture and emission tests; a synthetic HTML example in guidance |
| UX-11 | Capability report `not_configured`; capture has no Penpot dependency | Not-configured fixture; capture tests run with no Penpot input |
| UX-12 | Journal states, scope verification, serialization, marker-based resume, export classification | Fixture table; live portion unverified per D6/D10 with runbook |
| UX-13 | Templates for HTTP (MSW), IPC and sidecar mocks; UX-13 disclaimer | Template contract suite |

Failure semantics: every failure is a specific code; no code path converts an unknown or fixture
result into success; missing evidence produces no manifest entry.

## Rejected Alternatives

- Python or TypeScript implementation: Python is not used in `.claude/lib/`; a TypeScript MCP tool
  would run from the installed extension and need a release before use. Both are rejected.
- Puppeteer or a DevTools Protocol client: adds an npm dependency (D7) or a large custom client;
  the Chrome CLI is sufficient.
- Calling the Penpot MCP endpoint from PowerShell over HTTP: requires handling the owner's OAuth
  token, which conflicts with D6 (credentials stay in host configuration).
- Placing modules in `.claude/lib/ux-workflow/`: wave-0 ownership and fast-mode merge conflicts.
- PNG export through `export_shape` or `filePath`: `filePath` is removed in remote mode (source), and
  image content blocks cannot be persisted by the agent (I1).

## Automation Feasibility

- Human interaction required: the live Penpot check needs the owner to create a Penpot account,
  register `penpot` at user scope in Claude Code and Codex, complete OAuth sign-in, and keep a Penpot
  tab with the MCP plugin open. An agent cannot perform these steps without the owner's credentials,
  and D6 forbids the repository from editing user configuration.
- Recommended response: record a documented exception for the live portion of UX-12, ship the runbook,
  and report the live check as `unverified` with the missing prerequisite named (owner sign-in) until
  the owner runs it (D6, D10). Fixture results are never reported as live.
- Everything else is automatable: capture logic, resolution, hashing, manifest emission, journal,
  classifier, templates, and all tests run without a browser, network, or owner action. An optional
  local smoke capture with the host's `/usr/bin/google-chrome` can be run by the executor through a
  `sh` launcher as non-gate evidence under `evidence/other/`; it is not a unit test.

## Pre-Mortem

- Review checklists: reviewers may flag a missing `ShouldProcess` on state-changing functions
  (journal append, capture writes) or numbered notes and missing loop or branch comments; the plan
  must add `SupportsShouldProcess` to writing functions and require comment coverage per the
  PowerShell and commenting rules.
- Coverage: thin entry scripts and process-wrapper seams can fall below 85% per-file line coverage;
  the plan must test entry scripts through argument-validation and dispatch paths and keep wrappers to
  a few lines.
- Mirror parity: every new `.claude/lib/ux-evidence/` file needs a byte-identical bundle copy
  (`test_push_down_claude_resource_contracts.py`) and a pack-manifest entry
  (`claude-pack-manifest-completeness.test.ts`), and `$PSScriptRoot` imports must satisfy
  `test_push_down_pack_manifest_dependency_closure.py`; the plan must carry a mirror-and-manifest task
  after the last edit of each file and run those three suites. No fact in the execution-environment
  brief changes, so no brief-update task is required.
- File size: the journal and capture modules are the largest; the plan must keep each under 500 lines
  and split further if an estimate grows.
- Test isolation: tests must not set environment variables or create files; the resolver takes an
  environment reader and predicates as parameters, journal I/O goes through in-memory seams, and the
  leak scan must stay clean with no allowlist entry.
- CI-only behavior: PowerShell shards run on `windows-latest` and hook suites on Linux; resolution
  tests must inject the platform rather than read `$IsWindows`, build expected paths without
  `Join-Path` separators that differ by host, and avoid drive-letter assumptions in pure functions.
  Fast mode means child acceptance that depends on CI is pending integration CI.
- Evidence: the live Penpot check cannot run; the plan must record it as `unverified` with the
  prerequisite in `evidence/other/`, and Phase 0 must record the wave-0 contract verification (or the
  BLOCKED result) before any implementation task.

## Open Questions

- OQ-1: The planned profile contract names no viewport or window-size field. Does wave 0 add one (for
  example `evidence_viewports: [{ name, width, height, scale }]`), or does this child define defaults
  plus an explicit parameter and record the contract addition in its spec?
- OQ-2: Exact manifest-entry shape, kind names, and whether wave 0 exports a hashing function this
  child must call.
- OQ-3: Pack placement: `core.json` now (as recommended) versus a new UX pack created by the
  distribution child; the completeness tests require some listing in this child's change.
- OQ-4: Journal location: `artifacts/orchestration/ux-penpot/` (disposable) versus a field inside
  `ux-state.json` owned by wave 0.
- OQ-5: Confirmation of inferences I1 to I3 (image-block persistence, SVG fidelity, plugin data and
  in-plugin digest) during the live check; if I3 fails, resume falls back to journal-only state and a
  read-back comparison of board contents.
- OQ-6: Name of the Chrome override environment variable (`UX_CHROME_PATH` proposed).

## Recommendations

1. Implement two PowerShell module pairs in a new `.claude/lib/ux-evidence/` folder (capture and
   Penpot), each with a thin `Invoke-*.ps1` entry, tests in `tests/scripts/claude-lib/ux-evidence/`.
2. Capture with the Chrome CLI argument list in section C; validate output by PNG signature and IHDR
   dimensions; hash stored bytes with the pr-body receipt pattern; emit wave-0 manifest entries.
3. Build the Penpot adapter as a journaled state machine driven by the agent, with explicit target
   verification, one-open-write serialization, marker-based idempotent resume, SVG exports hashed and
   recaptured to PNG, and a fixture guard that keeps fixture results out of live status.
4. Ship CSF 3, MSW, IPC, and sidecar templates as `.template` files plus guidance with the UX-13
   disclaimer; contract-test them with Pester and assert no npm dependency was added.
5. Add bundle copies and `core.json` entries for every new lib file in this child's change; leave
   Codex surfaces, skills, agents, and parity entries to the downstream children.
6. Phase 0: verify the merged wave-0 module and profile on the integration branch; BLOCKED if absent;
   reconcile OQ-1 and OQ-2 before Phase 1.
7. Run the plan on the `large` route in the item worktree.
