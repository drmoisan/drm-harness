# Binding Exit Code: Invoke-FullReleaseFlow.ps1 (P1-T7)

Timestamp: 2027-01-02T14-13
Command: pwsh -NoProfile -File scripts/dev-tools/Invoke-FullReleaseFlow.ps1 -ConfirmToken no -BumpLevel Major
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: the level Major is refused by parameter binding. The exit code is non-zero and is not 2, which stays reserved for a refused confirmation.

Recorded error:

    Invoke-FullReleaseFlow.ps1: Cannot validate argument on parameter 'BumpLevel'. The argument "Major" does not belong to the set "patch,minor,major" specified by the ValidateSet attribute. Supply an argument that is in the set and then try the command again.

- `git status --porcelain` before: empty. After: empty. Equal.
- Current branch before and after: feature/release-flow-selects-major-or-minor-bump-1387. Equal.
