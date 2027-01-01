Timestamp: 2027-01-01T10-02
Command: sh SCRATCH/issue-1336-patch.sh (git diff --binary --no-renames 7f04459d6 over the 128 paths of `## Files Changed`; git apply -R --check); launcher suite pester -TestPath tests/scripts/dev-tools/ProcessReductionChain.Ledger.Tests.ps1; git commit -F SCRATCH/issue-1336-commit1.txt
EXIT_CODE: 0
Output Summary:
- Changed file: `.dev/engineering/process-reductions/patches/0020-risk-scaled-small-path.patch`. It is not a formatter, linter, or type-checker input.
- Selection rule: the test that reads the stored patch.
- Before the rewrite, the same derivation from `HEAD` reproduced the committed patch byte for byte.
- `git apply -R --check` of the new patch exit 0.
- `ProcessReductionChain.Ledger.Tests.ps1`: exit 0.
- Commit `8f7255434`; its subject contains `reduction: 0020`.
