# Fail-before: observation-class

Timestamp: 2027-01-01T14-04
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/ux-evidence/UxPenpotObservation.Tests.ps1 tests/scripts/claude-lib/ux-evidence/UxPenpotJournal.Tests.ps1 tests/scripts/claude-lib/ux-evidence/Invoke-UxPenpotAdapter.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 271 passed, 31 failed, 0 skipped, run against the production code before the fix. Every failure is a new case of this task. All observations are labeled synthetic fixtures.

Failing cases:

- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from an error object with the suspended phrase
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from an error with the correct file_id in a list
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from an error with the correct page_id in a list
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from an error with the correct board_id in a list
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from a success with a null board_id
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from a success without a board_id
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from a tool without ok
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from a tool with a null ok
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from a tool with the text false as ok
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from a tool with a list as ok
- Invoke-UxPenpotAdapter.write.keeps the write open for a failed record from a success with the tagging Unavailable
- Invoke-UxPenpotAdapter.resume.gives the code "PENPOT_SCOPE_MISMATCH" and 0 new lines for failed with a missing board
- Invoke-UxPenpotAdapter.resume.gives the code "PENPOT_UNKNOWN_ERROR" and 0 new lines for failed with no outcome of a call
- UxPenpotJournal.resume.blocks on a marker list with null and accepts the correct probe afterwards
- UxPenpotJournal.resume.blocks on a marker list with a number and accepts the correct probe afterwards
- UxPenpotJournal.resume.blocks on a marker list with true and accepts the correct probe afterwards
- UxPenpotJournal.resume.blocks on a marker list with an object and accepts the correct probe afterwards
- UxPenpotJournal.resume.blocks on a marker list with the prefixed marker and accepts the correct probe afterwards
- UxPenpotJournal.resume.blocks on a marker list with the op_id and null and accepts the correct probe afterwards
- UxPenpotJournal.resume.blocks on an empty marker list and the tagging Unavailable and accepts the correct probe afterwards
- ConvertTo-UxPenpotClassification.treats an error_text that is an empty list as an error and keeps it as JSON text
- ConvertTo-UxPenpotClassification.treats an error_text that is a list with null as an error and keeps it as JSON text
- ConvertTo-UxPenpotClassification.treats an error_text that is an object as an error and keeps it as JSON text
- ConvertTo-UxPenpotClassification.treats an error_text that is an object with the suspended phrase as an error and keeps it as JSON text
- ConvertTo-UxPenpotClassification.treats an error_text that is a list with the suspended phrase as an error and keeps it as JSON text
- ConvertTo-UxPenpotClassification.does not accept a tagging value that is a list with unavailable as a success
- ConvertTo-UxPenpotClassification.does not accept a tagging value that is true as a success
- ConvertTo-UxPenpotClassification.does not accept a tagging value that is an empty list as a success
- ConvertTo-UxPenpotClassification.does not accept a tagging value that is Unavailable in another letter case as a success
- ConvertTo-UxPenpotClassification.source.gives fixture for a list with live
- ConvertTo-UxPenpotClassification.source.gives fixture for the source true

Pinned behavior (new cases that pass before the fix): 43 of the 45 cases of the code and action table, `failed` from a successful read and from an error text without `ok`, the null `tagging` value, and the release after the marker of another write. They are not reported as failing first.

Queue timeouts: none.
