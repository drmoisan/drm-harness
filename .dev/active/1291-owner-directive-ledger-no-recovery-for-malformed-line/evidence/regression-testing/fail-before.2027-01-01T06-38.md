Timestamp: 2027-01-01T06-38
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/validate-orchestrator-output.OwnerDirectiveLedgerWarning.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Tree: HOOK unchanged; NEW-TESTS created with the stub writer. 31 tests: 24 failed, 7 passed; exit code 1, as expected.
- Each of the 24 expected failures of [P1-T1] fails, and each of the 7 guard tests passes.
- The repro test fails because the decision message begins `OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID:`.
- Results read from `artifacts/pester/parallel/shard-1/pester-junit.xml`; messages are truncated.
- Queue timeouts (exit 75) before this run: 6; each was re-run.

| Result | Test | Message |
|---|---|---|
| fail | `invalid ledger lines are warned about and do not block (issue #1291).allows the issue repro item stop and warns about ledger lines #1 and #2` | Expected $null or empty, because an invalid ledger line does not block the stop, but got 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: item-ledger: Ledger line #1 id must match OD-<positive integer>.; item-ledger: Ledg |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).blocks an item checkpoint lacking OD-1 with OWNER_DIRECTIVE_RELAY_MISSING after writing the warning` | Expected like wildcard 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: *lacks OD-1*' to match 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: item-ledger: Ledger line #1 id must match OD-<positive integer>.; ite |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).allows the epic parent with an invalid ledger line when every running child holds the valid entry` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).allows the parallel parent with an invalid ledger line when every running child holds the valid entry` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).blocks the epic parent with an invalid ledger line when a running child lacks the valid entry` | Expected like wildcard 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: *child #1291*OD-1*' to match 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: parent-ledger: Ledger line #1 id must match OD-<positive intege |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).blocks the parallel parent with an invalid ledger line when a running child lacks the valid entry` | Expected like wildcard 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: *child #1291*OD-1*' to match 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: parent-ledger: Ledger line #1 id must match OD-<positive intege |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that is not a JSON object and allows the stop` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns about a corrected line that reuses an invalid line's id as a B4 duplicate` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B2 and allows the stop` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B3 and allows the stop` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B5 and allows the stop` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B6 and allows the stop` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B7 and allows the stop` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns about a ledger line that fails B8 and allows the stop` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns and allows when every item-ledger line is invalid and no other source holds an entry` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).warns and allows when every parent-ledger line is invalid and no other source holds an entry` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).reports an invalid parent ledger line of a linked item through the item decision` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).keeps the item-ledger and parent-ledger prefixes in one warning` | Expected $null or empty, but got System.Collections.Hashtable. |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).still blocks a conflict between sources when the ledger also holds an invalid line` | Expected like wildcard 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_RELAY_MISSING: OD-1 in parent-ledger has a different text_sha256 than in item-checkpoint*' to match 'OWNER_DIRECTIVE_BLOCKED: OWNER_DIRECTIVE_LEDGER_INVALID: parent- |
| fail | `invalid ledger lines are warned about and do not block (issue #1291).formats the warning as the pinned OWNER_DIRECTIVE_LEDGER_INVALID line` | Expected 1, but got 0. |
| pass | `invalid ledger lines are warned about and do not block (issue #1291).writes no warning for a valid-only ledger (item allow)` |  |
| pass | `invalid ledger lines are warned about and do not block (issue #1291).writes no warning for a valid-only ledger (item block)` |  |
| pass | `invalid ledger lines are warned about and do not block (issue #1291).writes no warning for a valid-only ledger (parent allow)` |  |
| pass | `invalid ledger lines are warned about and do not block (issue #1291).writes no warning for a valid-only ledger (parent block)` |  |
| pass | `invalid ledger lines are warned about and do not block (issue #1291).does not route item-checkpoint errors to the ledger warning` |  |
| pass | `invalid ledger lines are warned about and do not block (issue #1291).does not route parent-checkpoint errors to the ledger warning` |  |
| fail | `warning writer and hook help (issue #1291).writes the message as one line to a supplied StringWriter` | Expected strings to be the same, but they were different. |
| fail | `warning writer and hook help (issue #1291).declares [Console]::Error as the default Writer` | Expected a value, because the hook sibling defines the writer, but got $null or empty. |
| fail | `warning writer and hook help (issue #1291).describes an invalid ledger line as a non-blocking warning in the file help` | Expected like wildcard '*non-blocking*OWNER_DIRECTIVE_LEDGER_INVALID:*' to match '<# .SYNOPSIS Owner-directive relay check of the orchestrator stop hook (issue #1157). .DESCRIPTION Dot-sourced by validate-orchestrator-output.ps1 u |
| fail | `warning writer and hook help (issue #1291).names only OWNER_DIRECTIVE_RELAY_MISSING in the Code parameter help` | Expected strings to be the same, but they were different. |
| pass | `warning writer and hook help (issue #1291).adds no Import-Module command to the hook sibling` |  |
