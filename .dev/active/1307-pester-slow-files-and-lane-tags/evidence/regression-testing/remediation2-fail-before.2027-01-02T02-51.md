Timestamp: 2027-01-02T02-51
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1 tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 59 cases, 4 failed, 0 skipped. The out-of-order row, BC-END-BEFORE-BEGIN, BC-TRAP-ORDER, and the F-3 case fail for the reasons in CR-8 and CR-10. The other 55 cases pass.

The helpers are those of aa285e946, without a correction.

| Case | Failure message |
|---|---|
| BC-ORDERED-COMMAND, commands given as C, A, B | Expected: 'Get-A, Get-B, Get-C' But was: 'Get-C, Get-A, Get-B' |
| BC-END-BEFORE-BEGIN | Expected: 'hook dot-source, Import-Module, Mock order violated' But was: '' |
| BC-TRAP-ORDER | Expected the actual value to be less than 35, but got 173. |
| F-3 skips an ArgumentList.Add call without arguments | Exception calling "TryGetValue" with "2" argument(s): "Value cannot be null. (Parameter 'key')" |

The rows of BC-ORDERED-COMMAND for an ordered list, one command, and no command pass, as expected: the defect does not change them.
