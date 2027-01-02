# ci-tool-install-fails-without-psgallery (Issue #1368)

- Date captured: 2027-01-01
- Author: repository owner
- Status: Promoted -> .dev/active/1368-ci-tool-install-fails-without-psgallery/ (Issue #1368)

> Automation note: Keep the section headings below unchanged; the promotion tooling maps each of them into the GitHub bug issue template.

- Issue: #1368
- Issue URL: https://github.com/drmoisan/drm-harness/issues/1368
- Last Updated: 2027-01-01
## Summary

The CI step "Install PoshQC tooling" fails on some Windows runners that start without a registered PSGallery repository. In the recorded case both modules were installed, and the step failed only because of an exit code left by a native NuGet call.

## Environment

- OS/version: GitHub-hosted Windows runner
- Python version: not applicable
- Command/flags used: `Import-Module scripts/powershell/PoshQC/PoshQC.psm1; Install-PoshQCTools` with `shell: pwsh`
- Data source or fixture: CI runs 53182208976 (job 164688442245) and 53131826180

## Steps to Reproduce

1. Start a runner on which `Get-PSRepository -Name PSGallery` returns nothing.
2. Run the step "Install PoshQC tooling".
3. `Register-PSRepository -Default` runs `nuget.exe` with an empty `-source` value, which exits with a non-zero code.

## Expected Behavior

The step succeeds when PSScriptAnalyzer and Pester are present in the required versions after the install. When they are not, it fails with an error that names the module.

## Actual Behavior

- Run 53182208976, shard 2: the modules were present or installed, and the step ended with exit code 1. No test ran.
- Run 53131826180 (main): a Windows job failed in setup with "No repository with the name 'PSGallery' was found."

## Logs / Screenshots

- [x] Attached minimal logs or screenshot
- Snippet:

```text
PSGallery not found; registering.
Missing option value for: '-source'
NuGet.Commands.CommandException: Missing option value for: '-source'
PSScriptAnalyzer 1.25.0 already present.
Installing Pester 6.2.0 (CurrentUser scope)...
Pester 6.2.0 installed.
##[error]Process completed with exit code 1.
```

## Impact / Severity

- [ ] Blocker
- [ ] High
- [x] Medium
- [ ] Low

It occurred twice on 2027-01-01. Each occurrence fails a full CI run and delays the merge by one more run.

## Suspected Cause / Notes

- `shell: pwsh` ends a step with the last native exit code. `Install-PoshQCTool` in `scripts/powershell/PoshQC/PoshQC.psm1` does not clear or check `$LASTEXITCODE` after the registration. This is inferred from the log and not yet reproduced.
- The second case has a different message, so the registration can also have no effect. The function does not check that PSGallery exists after it registers it, and it does not try again.
- The PoshQC module has a bundle copy under `extensions/drm-harness/resources/`.

## Proposed Fix / Validation Ideas

- [ ] After the registration, check that PSGallery exists, with a small fixed number of further attempts, and fail with a clear error when it does not
- [ ] Clear the native exit code of the registration only after the required module versions are confirmed
- [ ] Unit coverage areas: registration that leaves a non-zero native exit code, registration without effect, success on a later attempt, and a module that is still missing (must fail)
- [ ] Do not hide a real install failure

## Next Step

- [ ] Promote to GitHub issue (bug-report template)
- [ ] Move to active fix folder / branch
