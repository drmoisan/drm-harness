# Fail-before run (issue #1377)

Timestamp: 2027-01-02T18-01
Head: 52d67e635068e46656c8b93c3e420d234f031033
Command: `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/docs/DocsSurface.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerArchitecture.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerConfigFiles.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerPythonApi.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerPythonCli.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerPythonHttp.Tests.ps1 tests/scripts/claude-lib/docs/DocsAnalyzerRegistry.Tests.ps1 tests/scripts/claude-lib/ux-workflow/UxHandoffDocument.Tests.ps1`
EXIT_CODE: 1
ExpectedExitCode: 1

Output Summary: the run of phase gate P1, before any fix. 210 tests: 196 passed, 14 failed, 0 skipped. Each site of the spec scope table has one failing test below. The other 7 failures are the cases of the missing helper.

## `.claude/lib/docs/DocsAnalyzerArchitecture.psm1`

- Test: `DocsAnalyzerArchitecture.Tests.ps1`, Invoke-DocsAnalyzerPythonArchitecture.returns elements in ordinal path order for inputs in reverse path order
- Message: Expected collections to be the same, but they were different. Collection lengths are both 2. Collections differ at index 0. Expected: @('src/alpha.py|alpha', 'src/beta.py|beta') But was:  @('src/beta.py|beta', 'src/alpha.py|alpha')

## `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1`

- Test: `DocsAnalyzerConfigFiles.Tests.ps1`, Invoke-DocsAnalyzerConfigFiles.returns elements in ordinal path order for inputs in reverse path order
- Message: Expected collections to be the same, but they were different. Collection lengths are both 2. Collections differ at index 0. Expected: @('a/.env.example|ALPHA', 'b/.env.example|BETA') But was:  @('b/.env.example|BETA', 'a/.env.example|ALPHA')

## `.claude/lib/docs/DocsAnalyzerPythonApi.psm1`

- Test: `DocsAnalyzerPythonApi.Tests.ps1`, Invoke-DocsAnalyzerPythonApi.returns elements in ordinal path order for inputs in reverse path order
- Message: Expected collections to be the same, but they were different. Collection lengths are both 2. Collections differ at index 0. Expected: @('src/alpha.py|alpha.first', 'src/beta.py|beta.second') But was:  @('src/beta.py|beta.second', 'src/alpha.py|alpha.first')

## `.claude/lib/docs/DocsAnalyzerPythonCli.psm1`

- Test: `DocsAnalyzerPythonCli.Tests.ps1`, Invoke-DocsAnalyzerPythonCli.binds the first handoff in path order for inputs in reverse path order
- Message: Expected collections to be the same, but they were different. Collection lengths are both 3. Collections differ at index 0. Expected: @('src/tool/alpha.py|alpha', 'src/tool/beta.py|beta', 'src/tool/registration.py|alpha add') But was:  @('src/tool/registration.py|beta add', 'src/tool/beta.py|beta', 'src/tool/alpha.py|alpha')

## `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1`

- Test: `DocsAnalyzerPythonHttp.Tests.ps1`, Invoke-DocsAnalyzerPythonHttp.mounts the first path of a shared dotted module for inputs in reverse path order
- Message: Expected collections to be the same, but they were different. Collection lengths are both 2. Collections differ at index 0. Expected: @('one/routes.py|GET /one/x|True', 'two/routes.py|GET /two/x|False') But was:  @('two/routes.py|GET /two/x|True', 'one/routes.py|GET /one/x|False')

## `.claude/lib/docs/DocsAnalyzerRegistry.psm1`

- Test: `DocsAnalyzerRegistry.Tests.ps1`, Invoke-DocsAnalyzer.returns elements by element_id and diagnostics by id, each with its own fields
- Message: Expected collections to be the same, but they were different. Collection lengths are both 2. Collections differ at index 0. Expected: @('cli-command-5d92cf1f3d50075e67d90af22830503d7c9bb0edebb3e3177c28b00dec4dcf72|tool docs check', 'cli-command-b9cda1283b765831a04bf07223320d70c1f07de9da312b21731f40e8790cf00a|tool docs inventory') But was:  @('cli-command-b9cda1283b765831a04bf07223320d70c1f07de9da312b21731f40e8790cf00a|tool docs inventory', 'cli-command-5d92cf1f3d50075e67d90af22830503d7c9bb0edebb3e3177c28b00dec4dcf72|tool docs check')

## `.claude/lib/ux-workflow/UxHandoffDocument.psm1`

- Test: `UxHandoffDocument.Tests.ps1`, UxHandoffDocument.New-UxHandoffCitationList.sorts boards and a shared foundation with their own hash and approval
- Message: Expected collections to be the same, but they were different. Collection lengths are both 3. Collections differ at index 0. Expected: @('.dev/ux/base/approvals/G2-1.json|hash-foundation|.dev/ux/base/approvals/G2-1.json', 'penpot:file/page/board-1|hash-board-1|.dev/ux/sample/approvals/G2-1.json', 'penpot:file/page/board-2|hash-board-2|.dev/ux/sample/approvals/G2-1.json') But was:  @('penpot:file/page/board-2|hash-board-2|.dev/ux/sample/approvals/G2-1.json', 'penpot:file/page/board-1|hash-board-1|.dev/ux/sample/approvals/G2-1.json', '.dev/ux/base/approvals/G2-1.json|hash-foundation|.dev/ux/base/

## Helper `Get-DocsOrdinalSortedItem` (not yet present)

- `DocsSurface.Tests.ps1`, Get-DocsOrdinalSortedItem.keeps each item with its key in ordinal case order without changing its inputs: CommandNotFoundException: The term 'Get-DocsOrdinalSortedItem' is not recognized as a name of a cmdlet, function, script file, or executable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
- `DocsSurface.Tests.ps1`, Get-DocsOrdinalSortedItem.keeps the input order of items with equal keys: CommandNotFoundException: The term 'Get-DocsOrdinalSortedItem' is not recognized as a name of a cmdlet, function, script file, or executable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
- `DocsSurface.Tests.ps1`, Get-DocsOrdinalSortedItem.returns an array for an empty collection: CommandNotFoundException: The term 'Get-DocsOrdinalSortedItem' is not recognized as a name of a cmdlet, function, script file, or executable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
- `DocsSurface.Tests.ps1`, Get-DocsOrdinalSortedItem.returns an array for one item: CommandNotFoundException: The term 'Get-DocsOrdinalSortedItem' is not recognized as a name of a cmdlet, function, script file, or executable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
- `DocsSurface.Tests.ps1`, Get-DocsOrdinalSortedItem.returns an array for a null item: CommandNotFoundException: The term 'Get-DocsOrdinalSortedItem' is not recognized as a name of a cmdlet, function, script file, or executable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
- `DocsSurface.Tests.ps1`, Get-DocsOrdinalSortedItem.returns an array for an empty key: CommandNotFoundException: The term 'Get-DocsOrdinalSortedItem' is not recognized as a name of a cmdlet, function, script file, or executable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.
- `DocsSurface.Tests.ps1`, Get-DocsOrdinalSortedItem.throws when the item and key counts differ: Expected an exception with message like 'DOCS_IDENTITY_INPUT_INVALID: Key*1*2*' to be thrown, but the message was 'The term 'Get-DocsOrdinalSortedItem' is not recognized as a name of a cmdlet, function, script file, or executable program. Check the spelling of the name, or if a path was included, verify that the path is correct and try again.'.
