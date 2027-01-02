# Penpot live-check runbook

This runbook verifies the Penpot adapter against the hosted Penpot MCP server. Only the owner can start
it, because it needs the owner's Penpot sign-in. Until the owner has run it, the live check has the status
`unverified` with the missing prerequisite `owner_authentication`. Results from test fixtures never change
that status.

## Scope and safety

- The live check may open or change only the Penpot file `UX workflow test`.
- Use one board of that file as the test board. Do not use a board that holds other work.
- The adapter offers only `create` and `property-change`. It has no delete and no replace.
- Commit no credential, token, or MCP key. Put no secret into an observation or payload file.
- The agent edits no user or project MCP configuration. The owner registers the server with the commands
  below, at user scope.

## 1. Register the server

The owner runs the command for each tool that is used.

Claude Code:

```text
claude mcp add --transport http --scope user penpot https://design.penpot.app/mcp/stream
```

Codex:

```text
codex mcp add penpot --url https://design.penpot.app/mcp/stream
```

## 2. Authenticate

1. Claude Code: run `/mcp`, select `penpot`, and choose Authenticate. Codex: run `codex mcp login penpot`.
2. Sign in to Penpot in the browser.
3. Open the file `UX workflow test`, and start the Penpot MCP plugin in it.
4. Keep that browser tab active. A suspended tab is reported as `PENPOT_DISCONNECTED`.

## 3. Write observations

After each Penpot tool call, the agent writes one JSON observation file. The input-file form is a `.json`
file that holds one JSON object, in a folder under the temporary folder of the operating system, outside
every registered worktree. The scratch rule (#1026) of the preimplementation gate admits such a file with no
checkpoint. The gate refuses it in three cases: with a registered worktree under the temporary folder, on
Codex through `apply_patch`, and in an epic scope. In the first two cases the step then needs a ready
checkpoint of the session's feature. In an epic scope, no checkpoint admits the file, so the step then needs
a session in a feature worktree with a ready checkpoint.

This observation is for a read:

```json
{
  "source": "live",
  "tool": "execute_code",
  "ok": true,
  "error_text": null,
  "session_id": "<Penpot session>",
  "file_id": "<file>",
  "page_id": "<page>",
  "board_id": "<board>",
  "returned_kind": "json"
}
```

- Write `source: live` only for the response of a real call in this check, and never together with
  `fixture`.
- Copy an error text unchanged into `error_text` and set `ok` to `false`.
- `session_id` is the Penpot session id, read with `execute_code` from `penpot.currentUser.sessionId`. It is not
  the `<session>` name that is passed as `-SessionId`.
  An empty value is reported as `PENPOT_DISCONNECTED`.

The adapter is `.claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1`. In the steps below, `<adapter>` is
`pwsh -File .claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1 -WorkflowSlug penpot-live-check`, `<target>`
is `-FileId <file> -PageId <page> -BoardId <board>`, and `<session>` is a name of the agent session.

A confirmed write is never dispatched again, so a second run of this check uses another workflow slug.

## 4. Scoped read

1. Read the identifiers of the file, the page, and the test board with `execute_code`. Write nothing.
2. Run `<adapter> -Action capability -ObservationPath <observation>`. The expected state is `connected`.
3. Run `<adapter> -Action verify-scope -ObservationPath <observation> <target>`. The expected result is
   `recorded: true`.

## 5. One reversible change

The change is a new property value on a shape that this check creates. A later change restores the value.

1. Write a payload file in the input-file form of section 3, for example
   `{ "shapes": [ { "name": "ux-live-check", "properties": { "width": 120 } } ] }`.
2. Run `<adapter> -Action next -SessionId <session> -Kind create -PayloadPath <payload> <target>`. Continue
   only when `next_action` is `dispatch`.
3. Run `<adapter> -Action record -State dispatched` with the same arguments, before the Penpot call.
4. Create the shape with `execute_code` on the test board, and set its plugin data `ux-op-id` to the
   returned `op_id`.
5. Write the observation and run `<adapter> -Action record -State confirmed -ObservationPath <observation>`
   with the same arguments.
6. Repeat steps 1 to 5 with `-Kind property-change` and another value for the same shape, and then once more
   with the first value. This is the reversible change of the check.
7. The owner removes the shape by hand after the check.

## 6. Interrupted write

When a session ends between `dispatched` and `confirmed`, use the `resume` action, also from a new session:

1. Run `<adapter> -Action resume -SessionId <session> -FileId <file>`. It records the write as unknown for
   this session and returns `probe`.
2. Read the plugin data `ux-op-id` of the shapes on the test board. Write the values that you found into the
   observation as the list `marker_op_ids`, and write an empty list when there are none. The list holds only
   the `op_id` values, without the prefix `ux-op-id=` and without null entries.
3. Run `resume` again with `-ObservationPath <observation>`. The result `none` means that the write is
   present and confirmed. The result `dispatch` releases one more attempt.
4. `PENPOT_SCOPE_MISMATCH` means that the observation names another file, page, or board than the open write,
   or leaves one of them out. Nothing is recorded, and the write stays open. Read the board of the open write
   and repeat step 3.
5. `PENPOT_RESUME_BLOCKED` means that the result cannot be decided. Stop. The owner inspects the board, and
   the decision is recorded with `-Action record -State confirmed` or `failed` and `-OwnerDecision <text>`.

Use `resume` also after a disconnect, and after an error that does not show that Penpot refused the write, such
as a time limit. Use `-Action record -State failed -ObservationPath <observation>` only for an error that shows a
refused write, or for a later read that shows the missing shape. The response of the write itself is no basis
for `failed`, because a `failed` record releases the next dispatch without a probe.

## 7. SVG export with hash

1. Call `export_shape` for the test board with `format: "svg"` and without `filePath`.
2. Write the returned text unchanged to `.dev/ux/penpot-live-check/evidence/penpot/<board>.svg`.
3. When the plugin can compute a SHA-256 of the same text, pass it as `-PluginDigest`.
4. Run `<adapter> -Action export -ExportPath <svg file> -ObservationPath <observation> <target>`. The result
   holds the SHA-256 of the stored file.
5. Write a self-contained HTML page that embeds the stored bytes as an image:
   `<!doctype html><html><body><img src="data:image/svg+xml;base64,<base64 of the file>"></body></html>`.
   Do not paste the SVG text into the page. Its namespace names start with `http://`, and the capture
   refuses them.
6. Capture the page to PNG with `.claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1`.

## 8. Confirm the open assumptions

| Assumption | How to confirm it | When it is false |
| --- | --- | --- |
| I1: a PNG export arrives as an image block that the agent cannot store | Call `export_shape` with `format: "png"` once and record the kind of the result | Keep the SVG route; report the difference |
| I2: the SVG text can be stored unchanged | Compare the stored hash with the plugin digest | The adapter reports `PENPOT_EXPORT_DIGEST_MISMATCH`; export again |
| I3: plugin data and a digest inside the plugin are available | Set and read `ux-op-id` in step 5, and compute a digest in step 7 | Use the fallback below |

Observed on 2027-01-01 in Claude Code: I1 does not hold. The PNG export is saved as a file, so the agent can store it. This check keeps the SVG route of section 7. Codex was not observed.

### Fallback for I3

When plugin data is unavailable, add `"tagging": "unavailable"` to the observation and pass it to
`-Action record -State dispatched`. For `resume`, replace `marker_op_ids` with `read_back`, a list of all
shapes on the board in the payload form (`name` and `properties`). Omit `tagging` unless its value is
`unavailable`; any other value makes the observation an unknown error.

| Board contents | Result |
| --- | --- |
| Every item of the payload | Confirmed, with no second attempt |
| No item | One more attempt is released |
| Some items | `PENPOT_RESUME_BLOCKED` |
| Unreadable or absent `read_back` | `PENPOT_RESUME_BLOCKED` |

The digest comparison inside the plugin is then recorded as not performed.

## 9. Read the status

Run `<adapter> -Action live-status`. The status is `verified` only when live records exist for the scoped
read, a confirmed property change, and the export. A confirmation by owner decision does not count. In every
other case the status stays `unverified`.
