# Observation class check (#1329, remediation cycle 2)

Timestamp: 2027-01-01T14-14
Command: read of `UxPenpotObservation.psm1`, `UxPenpotJournal.psm1`, and `Invoke-UxPenpotAdapter.ps1` after the fixes, and the Pester run of `pass-after.observation-class.*.md`
EXIT_CODE: 0
Output Summary: every comparison of an observation value and every pair of a classification code and a journal action has the required result. No case outside F4, F5, and M1 to M7 was found that records success, closes a write, or releases a dispatch. All observations are labeled synthetic fixtures.

Suites: O is `UxPenpotObservation.Tests.ps1`, J is `UxPenpotJournal.Tests.ps1`, A is `Invoke-UxPenpotAdapter.Tests.ps1`. "Code" names the statement that makes a cell impossible.

## Comparisons, state after the fixes

| Comparison | null or absent | `[]` | `[null]` | list with the correct text | other non-text | Proof |
| --- | --- | --- | --- | --- | --- | --- |
| `Test-UxPenpotScope`, three identifiers | different | different | different | different | different | O "refuses a <Field> that is <Name> and names it" (12 cases); null: J "refuses a probe with a null board", A table row "a missing board". Objects: code, `Test-UxNonEmptyString` accepts a string only |
| `Get-UxObservationRefusal`, `failed` with an error | no difference | different | different | different | different | null: A "records a failed write whose observation names no identifier"; list: A "keeps the write open for a failed record from an error with the correct ... in a list". `[]`, `[null]`, other types: code, `-isnot [string]` is a difference |
| `Get-UxObservationRefusal`, `failed` with a success | different | different | different | different | different | A "... a success with a null board_id", "... a success without a board_id"; other columns: code, the same call of `Test-UxPenpotScope` as for `confirmed` |
| Classifier, `tool` | not configured | not configured | not configured | not configured | not configured | O "classifies the fixture not-configured"; other columns: code, `Test-UxNonEmptyString` |
| Classifier, `session_id` | no session | no session | no session | no session | no session | O "classifies the fixture disconnected-no-session"; other columns: code, `Test-UxNonEmptyString` |
| Classifier, `error_text` | no error | error | error | phrase is found | error; a phrase in it is found | O "treats an error_text that is <Name> as an error and keeps it as JSON text" (5 cases); null: O "classifies the fixture connected" |
| Classifier, `ok` | unknown error | unknown error | unknown error | unknown error | unknown error | O "does not accept an absent ok / ok as text as a success"; lists: A "... a tool with a list as ok"; other types: code, `-is [bool]` |
| `Get-UxObservationRefusal`, `ok` for `failed` without an error text | refused | refused | refused | refused | refused | A "... a tool without ok", "with a null ok", "with the text false as ok", "with a list as ok"; other types: code, `-is [bool]` |
| Classifier, `fixture` | absent: not marked; null: fixture | fixture | fixture | fixture | fixture | O "gives <Expected> for <Name>" (text flag, `false`); other columns: code, only the boolean `false` or an absent field is unmarked |
| Classifier, `source` | fixture | fixture | fixture | fixture | fixture | O "gives fixture for an absent source / the source LIVE / a list with live / the source true"; `[]`, `[null]`: code, `-is [string]` |
| Classifier, `tagging` | not given | unknown error | unknown error | unknown error | unknown error | O "does not accept a tagging value that is <Name> as a success" (4 cases), "accepts a null tagging value"; `[null]`: code, `-is [string]` |
| Resume, `tagging` of the probe | not given | blocked | blocked | blocked | blocked | J "blocks on an empty marker list and the tagging Unavailable"; other columns: code, the comparisons run only when the classifier reports a success |
| Capability, `returned_kind` | no match | no match | no match | match | `true` matches | Kept: the action only reports; code, the `capability` branch calls no journal function |
| Capability, `file_id` and `page_id` | not connected | not connected | not connected | not connected | not connected | O "does not report connected without a <_>"; other columns: code, `Test-UxNonEmptyString` |
| Resume, `marker_op_ids` | blocked | no marker | blocked | marker found | blocked | null: J "blocks on a probe without a marker list"; `[]`: J "releases one re-dispatch for the fixture without a marker"; correct text: J "confirms the fixture whose marker is found"; J "blocks on a marker list with ..." (6 cases); another `op_id`: J "releases the re-dispatch when only the marker of another write is found" |
| Resume, `read_back` list, shape `name`, shape `properties` | blocked | no item | blocked | n/a | blocked | J "gives <Expected> for the fixture fallback-absent / fallback-unreadable", "a board without any shape", "a board shape without a name"; other columns: code, the shape check of `Compare-UxPenpotReadBack` |
| Resume, `read_back` property values | other value | other value | other value | other value | other value | J "a property change with one new value", "a created shape with other values"; types: code, both sides become canonical JSON, which keeps the type |

## Classification codes and journal actions

Each cell is one case of A "gives the code "<Code>" and <Added> new lines for <Step> with <Name>" (45 cases, with the write in the state `unknown`). After each refusal the case also asserts `probe` from `next`.

| Classification (case name) | `verify-scope` | `record` confirmed | `record` failed | `resume`, evaluated probe | `export` |
| --- | --- | --- | --- | --- | --- |
| Success, whole target | recorded | closes the write | closes the write (accepted, F5 item 2) | marker found: confirmed | recorded |
| Success, another board | `PENPOT_SCOPE_MISMATCH` | same | same | same | same |
| Success, a missing board | `PENPOT_SCOPE_MISMATCH` | same | same (M6) | same | same |
| No tool call, `PENPOT_NOT_CONFIGURED` | refused | refused | refused (F5) | `PENPOT_RESUME_BLOCKED` | refused |
| Suspended tab, `PENPOT_DISCONNECTED` | refused | refused | refused | `PENPOT_RESUME_BLOCKED` | refused |
| No session, `PENPOT_DISCONNECTED` | refused | refused | refused | `PENPOT_RESUME_BLOCKED` | refused |
| `PENPOT_UNSUPPORTED_OPERATION` | refused | refused | closes the write (accepted, F5 item 2) | `PENPOT_RESUME_BLOCKED` | refused |
| `PENPOT_UNKNOWN_ERROR`, error that a call returned | refused | refused | closes the write (accepted, F5 item 2) | `PENPOT_RESUME_BLOCKED` | refused |
| `PENPOT_UNKNOWN_ERROR`, no outcome of a call | refused | refused | refused (M7) | `PENPOT_RESUME_BLOCKED` | refused |

The other two results of an evaluated probe (an empty list gives one dispatch, a malformed list is blocked) are proven by the suite J, as the first table states. `capability`, `next`, and `live-status` append nothing in any case; `next` and `live-status` read no observation value.

## M7 and the existing requirements

No existing test contradicts M7: each test that accepts a `failed` record from an observation uses `ok: false`. `spec.md` states that an unrecognized error maps to `PENPOT_UNKNOWN_ERROR`; M7 keeps that classification and adds no failure code. An observation with an error text and without `ok` stays accepted (A "records a failed write from an error text without ok of the correct target").

## Kept behavior

- `planned` and `dispatched` records store the facts of an observation and use it as no proof, also when the observation is malformed.
- A `dispatched` record copies `tagging` from `["unavailable"]` or `true` as `unavailable`. This selects the stricter read-back comparison later and releases nothing.
- `returned_kind` is used by `capability` only. An observation with `ok: true`, a session, the whole target, and `returned_kind: auth_required` contradicts itself and is classified as a success.
