# Fail-before: handoff document (F1, F2, F4; issue #1330)

Timestamp: 2027-01-02T11-36
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1 tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Refusal.Tests.ps1 tests/scripts/claude-lib/ux-workflow/UxImplementationHandoff.Render.Tests.ps1`; then `... pytest tests/scripts/dev_tools/test_ux_handoff_potential_consumability.py --no-cov`
EXIT_CODE: 1
ExpectedExitCode: 1
Run at: 2027-01-02T11-35, against the unchanged modules of `HEAD` with the new and the changed tests
Output Summary: Pester 174 run, 144 passed, 30 failed, each of them a new or a changed test; pytest 5 passed (exit 0). At least one test fails for F1, for F2 with each reader, for F4, and for the evidence file called `Keys`.

| Test | Finding | Result against the unchanged modules |
| --- | --- | --- |
| `renders an object with a member named Keys` | F1 | failed |
| `renders an object with members named Values and Count` | F1 | passed (guard) |
| `MANIFEST_HASH_MISMATCH names an evidence file called Keys (fixture)` | F1 class, evidence file `Keys` | failed |
| `renders a multi-line list item with an indent` (changed) | F2 | failed |
| `renders a heading marker with a tab` | F2 | failed |
| `renders a heading marker alone on a line` | F2 | failed |
| `renders a heading marker after a blank or a tab` | F2 | failed |
| `renders a heading marker in a nested object value` | F2 | failed |
| `renders a heading marker as the first line of a list item` | F2 | failed |
| `renders a level-three heading, a marker without white space, and a marker after a list marker as written` | F2 | passed (guard) |
| `heading guard escapes an unfenced heading (fixture)` (changed) | F2 | failed |
| `heading guard escapes a fenced heading (fixture)` (changed) | F2 | failed |
| `heading guard escapes a heading marker with a tab (fixture)` | F2 | failed |
| `heading guard escapes a heading marker alone on a line (fixture)` | F2 | failed |
| `writer output holds no CR for CRLF input (fixture)` (changed) | F2 | failed |
| `input text in the mapping text starts no section for the promotion reader (fixture)` | F2, promotion reader | failed |
| `input text in the mapping text starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in the component text starts no section for the promotion reader (fixture)` | F2, promotion reader | failed |
| `input text in the component text starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in a platform boundary text starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in a platform boundary text starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in the first slice starts no section for the promotion reader (fixture)` | F2, promotion reader | failed |
| `input text in the first slice starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in an exclusion item starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in an exclusion item starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in an object key starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in an object key starts no section for the folder reader (fixture)` | F2, folder reader | passed (guard) |
| `input text in an object value starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in an object value starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in a criterion starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in a criterion starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in an evidence text starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in an evidence text starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in an accepted uncertainty starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in an accepted uncertainty starts no section for the folder reader (fixture)` | F2, folder reader | failed |
| `input text in a gate option starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in a gate option starts no section for the folder reader (fixture)` | F2, folder reader | passed (guard) |
| `input text in an input tag starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in an input tag starts no section for the folder reader (fixture)` | F2, folder reader | passed (guard) |
| `input text in the path of a cited file starts no section for the promotion reader (fixture)` | F2, promotion reader | passed (guard) |
| `input text in the path of a cited file starts no section for the folder reader (fixture)` | F2, folder reader | passed (guard) |
| `reads an object of blank members as $false` | F4 | failed |
| `reads a nested object of blank members as $false` | F4 | failed |
| `reads an object with a blank member named Values as $false` | F4 | failed |
| `reads an object with one filled member beside an empty list as $true` | F4 | passed (guard) |
| `reads an object with a filled member named Values as $true` | F4 | passed (guard) |
| `reads an object whose only member is the boolean false as $true` | F4 | passed (guard) |
| `refuses an input whose member screen_state_transition_mapping is a list with an object of blank members (fixture)` | F4 | failed |
| `refuses evidence that is an object of blank members (fixture)` | F4 | failed |
| `accepts a mapping object with one filled member and an empty list (fixture)` | F4 | passed (guard) |
| `test_escaped_markers_start_no_section[promotion]` | F2, real section function | passed (guard, literal text) |
| `test_escaped_markers_start_no_section[folder]` | F2, real section function | passed (guard, literal text) |
| `test_blank_before_a_marker_ends_a_section_for_the_folder_reader` | F2, reason for the backslash | passed (guard, literal text) |

A guard holds behavior that was already correct. The Python tests read literal rendered lines and do not call the PowerShell modules.
