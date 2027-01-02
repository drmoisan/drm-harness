Timestamp: 2027-01-02T02-50
Command: SCRATCH/c2/issue-1307-gen.py (seed 1307), then SCRATCH/c2/issue-1307-snap2.ps1 twice for the merge-base guard helpers (git show 245f8a0f1548d5aa8d77c482fc7d5117ca318ae1:<path>) and twice for the helpers of commit aa285e946, and SCRATCH/c2/issue-1307-cmp.py
EXIT_CODE: 0
Output Summary: 456 committed suites: 0 differences. 2811 generated suites: 507 differ, 61 of them with the CR-10 exception and the others with the CR-8 order. Two runs of each side give equal SHA-256 values.

The snapshots were taken before any correction and before any merge.

### Inputs

| Input | Count | SHA-256 |
|---|---|---|
| Saved list of committed hook suites of both surfaces | 456 | `996f2978e1afb64f5a774813c501746157b3e914f9759822983381e4bad04878` |
| Generated suites with an in-memory reader | 2811 | `d57e512109106edd950b3fb0ed53d6b9d1c3e694b57b8822891bcd5df9c4ec63` |

Generated suites by form: 210 with each order of two and three named blocks in `BeforeAll` and each distribution of the hook load, imports, and mocks; 379 with two `BeforeAll` in a `trap`, `try`, `catch`, `finally`, `switch`, `if`, or side by side, with and without a finding; 6 with file-level named blocks; 216 with load positions (`ArgumentList.Add` with no, one, and two arguments, `FileName` assignments beside commands, quoted and recased member names, one-item and empty bindings, null values); 2000 random compositions.

### Output per suite, in returned order

Compliance, probe seams, probe findings, process-spawning report, variable-load report, census line, closure paths, census records, hook literals, requirements, findings per requirement and for all together, forms F2 and F3, hook references, outermost blocks, and for each block its direct commands, anchor, helper seams, and load state. For the merge-base helpers, which have no block context, the block facts are computed with the statements of the merge-base `Get-EpicStateIsolationFinding`. An exception counts as an output.

### Results

| Snapshot | Suites | Output lines | Exceptions | SHA-256, run 1 and run 2 |
|---|---|---|---|---|
| Merge base, committed | 456 | 25866 | 0 | `14a093364f26eb97aaddbf1c0d714b077d6e5089fc8401a7361921ff4d7f0b6e`, equal |
| aa285e946, committed | 456 | 25866 | 0 | `14a093364f26eb97aaddbf1c0d714b077d6e5089fc8401a7361921ff4d7f0b6e`, equal |
| Merge base, generated | 2811 | 172265 | 0 | `2a7a2ce5214271169e0e0c0868e1dd7b155734fdf0cba9cae8efd045390fe651`, equal |
| aa285e946, generated | 2811 | 172332 | 215 | `3ca6b7f4be65ef1427e8c53c3781b7b9598097af19a980b77e2da013c1f7eb0e`, equal |

| Comparison with the merge base | Different suites | Form |
|---|---|---|
| Committed suites | 0 | none |
| Generated, CR-8 | 446 | the block commands or blocks are in tree order; 3 of the 507 suites also change a finding of a fixed requirement, and 49 change their compliance lines |
| Generated, CR-10 | 61 | `ArgumentList.Add()` without an argument: `Exception calling "TryGetValue" with "2" argument(s): "Value cannot be null. (Parameter 'key')"` |
