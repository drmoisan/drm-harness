# docs-analyzers-leave-inputs-unsorted (Issue #1377)

- Date captured: 2027-01-01
- Author: repository owner
- Status: Promoted -> .dev/active/1377-docs-analyzers-leave-inputs-unsorted/ (Issue #1377)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1377
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1377
- Last Updated: 2027-01-02
- Work Mode: full-bug

## Summary

Six documentation analyzer modules sort a list of names but leave the list of inputs that belongs to it unsorted. No error is reported, so the output order depends on the order of the inputs.

## Environment

- OS/version: Debian, PowerShell 7
- Python version: not applicable
- Command/flags used: `[Array]::Sort($keys, $items, [System.StringComparer]::Ordinal)` with `[string[]]` keys and `[object[]]` items
- Data source or fixture: `main` at `8ae47115e`

## Steps to Reproduce

1. `$k = [string[]]@('c','a','b'); $i = [object[]]@('C','A','B')`
2. `[Array]::Sort($k, $i, [StringComparer]::Ordinal)`
3. Print both arrays.

## Expected Behavior

Both arrays are sorted: `a b c` and `A B C`.

## Actual Behavior

Only the keys are sorted: `a b c` and `C A B`. When both arrays have the same declared type, both are sorted.

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet: `string[] keys, object[] items: a b c | C A B`

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

## Suspected Cause / Notes

PowerShell probably selects the generic overload and passes a converted copy of the second array, so the sort does not reach the original. The result was confirmed by a test; the overload was not inspected.

Affected calls in `.claude/lib/docs/`: `DocsAnalyzerArchitecture.psm1:144`, `DocsAnalyzerConfigFiles.psm1:265`, `DocsAnalyzerPythonApi.psm1:213`, `DocsAnalyzerPythonCli.psm1:249`, `DocsAnalyzerPythonHttp.psm1:167`, `DocsAnalyzerRegistry.psm1:373`. Mirrored copies have the same code. The effect on real analyzer output was not measured: callers may pass inputs that are already sorted. Found during #1307, where the same form had removed a guard check.

## Proposed Fix / Validation Ideas

- [ ] Unit coverage areas: each analyzer returns the same output for the same inputs in a different order
- [ ] Use one shared helper that sorts items by key, so that the form does not return
- [ ] Consider a static check that refuses the two-array form with different types
- [ ] Manual verification notes: compare generated reference output before and after

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
