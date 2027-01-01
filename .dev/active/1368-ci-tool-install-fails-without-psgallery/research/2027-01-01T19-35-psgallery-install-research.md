# Research: CI tool install without a registered PSGallery (issue #1368)

Inputs: `issue.md`, `evidence/regression-testing/ci-log-and-local-reproduction.2027-01-01T19-31.md`, and the tree of branch `bug/ci-tool-install-fails-without-psgallery-1368`. `spec.md` and `plan.2027-01-01T14-28.md` are still unfilled templates. No command was run; findings come from reading and searching files.

## 1. Current State

- `Install-PoshQCTool` (`scripts/powershell/PoshQC/PoshQC.psm1`) has injectable seams `SetTls`, `GetRepository`, `RegisterRepository`, `SetRepository`, `FindModule`, `InstallModule`, `Logger`.
  - `& $RegisterRepository` is unguarded under `$ErrorActionPreference = 'Stop'`.
  - The `InstallModule` catch rethrows immediately, so a present module after an install error is never checked.
  - Nothing reads or writes `$global:LASTEXITCODE`.
- Step `Install Pester and PSScriptAnalyzer` (`.github/workflows/harness-powershell.yml`, job `powershell`) runs `Set-PSRepository`, then two `Install-Module` calls. It never registers the gallery and verifies nothing.
- The later step `Run Pester tests with coverage` (copy mode) runs `Import-Module Pester -RequiredVersion 6.2.0`.

### Contradictions with `issue.md`

- `## Suspected Cause / Notes` infers from the second run that "the registration can also have no effect". The evidence file shows run 53131826180 attempted no registration (its step has only inline commands). No recorded case shows a registration without effect.
- The checklist item "a small fixed number of further attempts" rests on that inference.
- `## Environment` and `## Steps to Reproduce` name only `Install-PoshQCTools`; the second run failed in the harness step.

No contradiction was found between the evidence file and the source files.

## 2. Callers and Install Sites

| Site | Affected by the defect | Change | Reason |
| --- | --- | --- | --- |
| `.github/workflows/_poshqc.yml`, step `Install PoshQC tooling` in jobs `poshqc-static`, `poshqc-shard` (matrix of six), `poshqc`, `poshqc-linux-hooks` | Yes on Windows jobs. The Linux job calls the same function; no failure there is recorded | No | Fixed through the module they import from the workspace |
| `.github/workflows/harness-powershell.yml`, step `Install Pester and PSScriptAnalyzer` | Yes, missing registration | Yes | Copy mode has no PoshQC; reference mode may use an older ref |
| `.vscode/tasks.json`, the task running `Install-PoshQCTools` | Benefits from the module fix | No | Calls the function |
| `.devcontainer/post-create.sh` (inline registration and `Install-Module`) | No recorded failure | No | Already registers when absent. Runs `pwsh -Command -` in a Linux container, not a GitHub `shell: pwsh` step, so the appended `exit $LASTEXITCODE` does not apply |
| `.github/codex/codex-web-setup.sh` | No recorded failure | No | Already registers with `SilentlyContinue` inside `try`; Linux setup script, not a CI step. Separate observation: it pins PSScriptAnalyzer 1.22.0 and Pester 5.9.0, which differ from 1.25.0 and 6.2.0; out of scope |
| `scripts/dev-tools/HostBootstrap.psm1`, `Install-HostPowerShellModule` | Only as a developer host without PSGallery would be | No | Interactive host bootstrap; fails explicitly; no CI step depends on it |
| `.devcontainer/codespaces/Dockerfile`, `.devcontainer/local/Dockerfile` (`Set-PSRepository`, `Install-Module`) | Not a Windows runner | No | Image build; no recorded failure |
| `.devcontainer/TROUBLESHOOTING.md`, README files, `powershell` rule source and its generated copies | Documentation | No | See section 7 |

The search for `Install-PoshQCTool`, `Install-Module`, `Register-PSRepository`, `Set-PSRepository`, `Install-PSResource`, and `Save-Module` outside `.dev/`, `docs/`, and `artifacts/` found no other install site. `extensions/drm-harness/src/` only mentions the module path in a comment (`poshqc-folder-picker.ts`).

## 3. Recommended Edit to `Install-PoshQCTool`

Four changes; no signature, seam, or version change.

1. After `$ErrorActionPreference = 'Stop'`, capture the entry value. The variable can be unset in a fresh process, and `[int]` of no value is 0:

```powershell
$entryExitCode = [int] (Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction Ignore)
```

2. Guard the registration, matching the existing `SetRepository` guard:

```powershell
try {
    & $RegisterRepository
} catch {
    & $Logger "Could not register PSGallery: $($_.Exception.Message)" 'Warning'
}
```

3. Let the post-install check decide the outcome of an install error:

```powershell
$installError = ''
try {
    & $InstallModule $module.Name $module.Version
} catch {
    $installError = ": $($_.Exception.Message)"
}
if (-not (<existing FindModule and $isSupportedVersion pipeline>)) {
    throw "Failed to install $($module.Name) $($module.Version)$(if ($installError) { $installError } else { '.' })"
}
if ($installError) { & $Logger "$($module.Name) is present although the install reported an error$installError" 'Warning' }
```

This keeps both messages that tests assert: `Failed to install PSScriptAnalyzer 1.25.0.` (exact match, `MC04`) and `Failed to install PSScriptAnalyzer 1.25.0: boom`.

4. After the `foreach` loop: `$global:LASTEXITCODE = $entryExitCode`. Every failure path throws before this line, so it runs only after both modules are verified.

### Restore versus plain reset

- GitHub's `shell: pwsh` suffix exits with the final `$LASTEXITCODE`. If an earlier native command in the same step left 3 and no later native command ran, a plain reset to 0 inside the function would change the step from failing to succeeding. That hides a failure that has nothing to do with the install.
- Restoring the entry value removes only what the function itself introduced. In the four `_poshqc.yml` steps nothing native runs first, so the restored value is 0.
- Recommendation: restore. The requirement "reset only after the installed versions are verified" is met.
- Limit: a caller that already holds a non-zero value still sees it after a successful install. That is the caller's own state.

The evidence file records that PSScriptAnalyzer 1.25.0 with the PoshQC settings accepts `$global:LASTEXITCODE = 0`.

### Retry

No evidence supports a retry. In run 53182208976 the registration took effect despite the NuGet error: Pester was then installed from the gallery. Run 53131826180 attempted no registration. If a registration has no effect, `Install-Module` fails and the error names the module. Recommendation: no retry and no separate post-registration existence check.

### Tradeoff to record

An install that errors after writing a module manifest would pass the `Get-Module -ListAvailable` check. This follows directly from the "succeeds if and only if present" requirement, and the warning keeps the error visible.

Bundle copy `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1` takes the identical edit. The file is about 170 lines, well within size limits.

## 4. Recommended Edit to the `harness-powershell.yml` Step

The step is its own process, so no earlier command can be hidden and a plain reset is sufficient; it also matches `.claude/rules/ci-workflows.md`. `$global:` is required so that a test running the text as a script block observes the reset. No `exit`.

```powershell
if (-not (Get-PSRepository -Name PSGallery -ErrorAction SilentlyContinue)) {
  try { Register-PSRepository -Default } catch { Write-Warning "Could not register PSGallery: $($_.Exception.Message)" }
}
try { Set-PSRepository -Name PSGallery -InstallationPolicy Trusted -ErrorAction Stop } catch { Write-Warning "Could not trust PSGallery: $($_.Exception.Message)" }
try { Install-Module -Name Pester -RequiredVersion 6.2.0 -Scope CurrentUser -Force -SkipPublisherCheck -ErrorAction Stop } catch { Write-Warning "Install-Module Pester failed: $($_.Exception.Message)" }
try { Install-Module -Name PSScriptAnalyzer -RequiredVersion 1.25.0 -Scope CurrentUser -Force -ErrorAction Stop } catch { Write-Warning "Install-Module PSScriptAnalyzer failed: $($_.Exception.Message)" }
if (-not (Get-Module -ListAvailable -Name PSScriptAnalyzer | Where-Object { $_.Version -ge [version]'1.25.0' })) {
  throw 'PSScriptAnalyzer 1.25.0 or later is not installed.'
}
if (-not (Get-Module -ListAvailable -Name Pester | Where-Object { $_.Version -ge [version]'6.2.0' -and $_.Version -lt [version]'7.0.0' })) {
  throw 'Pester 6.2.0 or later, below 7.0.0, is not installed.'
}
$global:LASTEXITCODE = 0
```

The installs stay unconditional, as today, so the exact pinned versions are still requested.

Open point for the planner: the verification follows the stated range, but the copy-mode step imports `-RequiredVersion 6.2.0`. If the 6.2.0 install failed while a later 6.x was present, the install step would succeed and the copy-mode step would then fail with an import error that names Pester. This fails closed. Recommendation: accept it and do not widen the edit.

## 5. Behavior Semantics and Rejected Alternatives

| Condition | Result |
| --- | --- |
| Gallery absent, registration leaves a non-zero native code, modules present or installed | Success |
| Registration or trust change throws, modules present | Success with warning |
| `Install-Module` throws, supported version present | Success with warning |
| A module absent after the attempt (including a registration without effect) | Failure naming the module; exit code not reset |
| Only Pester 7.x present and install fails | Failure naming Pester |
| Entry `$LASTEXITCODE` non-zero, function succeeds | Entry value preserved (module function only) |

Rejected alternatives:

- Plain reset in the module function: can hide an earlier failure.
- `$global:LASTEXITCODE = 0` or `exit 0` in the `_poshqc.yml` steps: four edits, and leaves other callers unfixed.
- Bounded registration retry: no evidence; larger edit to a file that #1307 also changes.
- Calling PoshQC from the harness step: unavailable in copy mode and dependent on the caller's ref.
- `exit` in the harness step: terminates the test host when run as a script block.

## 6. Existing Tests

All paths under `tests/scripts/powershell/PoshQC/` unless stated.

| Test | Disposition |
| --- | --- |
| `PoshQC.Tests.ps1`, `Describe 'Install-PoshQCTool'` (4 cases: register when absent, trust warning, skip when present, `... : boom` on install failure) | Unchanged |
| `PoshQC.ModuleCoverage.Tests.ps1`, `MC01` to `MC05` | Unchanged; `MC04` requires the no-error message with its period |
| `PoshQC.EntryPoints.Tests.ps1`, `Describe 'Install-PoshQCTool'` | Unchanged |
| `PoshQC.RunSettings.Tests.ps1`, `RS03`, `RS05` (installer), `RS09`, `RS10` (`Run Install-PoshQCTool` message in `PoshQC.Testing.psm1`) | Unchanged |
| `PoshQC.Comprehensive.Tests.ps1`, `Describe 'Install-PoshQCTool'` (skipped cases) | Unchanged |
| `tests/scripts/workflows/PoshQcWorkflow.Tests.ps1` | Unchanged; `_poshqc.yml` is not edited |
| `tests/scripts/dev_tools/test_poshqc_bundled_parity.py` | Unchanged; passes only with the identical bundle edit |
| `tests/scripts/ci/HarnessSelfTest.Tests.ps1` (names the workflow path only) | Unchanged |
| `tests/scripts/workflows/HarnessSelfTestWorkflow.Tests.ps1` (pins `_harness-self-test.yml`, the caller job, packaging steps) | Unchanged |
| `extensions/drm-harness/test/lib/push-down/push-down-ci-contract.test.ts` with `findPowerShellHarnessViolations` in `push-down-ci-contract.test-helpers.ts` | Unchanged; it checks the inputs, checkout, guard, import order, and the two test steps, none of the install step text |
| `.../push-down-ci-harness-inputs.test.ts` (table I) | Unchanged; no input or upload step changes |
| `.../push-down-ci-bundle-sync.test.ts`, case "derived bundle files present on disk equal their sources and no other file is present" | Unchanged. A local derived folder that is stale will fail it until `sync:ci-workflows` runs. The folder is gitignored and nothing in it is committed |
| Other push-down Jest suites that list `ci-workflows/workflows/harness-powershell.yml` (`push-down-harness.ci-workflows`, `push-down-integration-needed`, `push-down-legacy-conversion`) | Unchanged; they use the file name, not the install text |
| `tests/scripts/product-rename/` gates (scan workflow text) | Unchanged, provided the new text adds no legacy product name |

No test asserts the current text of the install step. The search covered `tests/` and `extensions/drm-harness/test/` for the function name, seam names, messages, the step name, and the workflow file name.

## 7. New Tests (mocks only)

### Module: new file `tests/scripts/powershell/PoshQC/PoshQC.InstallWithoutGallery.Tests.ps1`

A new file avoids overlap with other work on the existing suites. All cases use the injected seams, so neither `Register-PSRepository` nor `Install-Module` is mocked. Cases:

- Registration seam sets `$global:LASTEXITCODE = 1`, modules present: value afterwards equals the entry value 0.
- Entry value 3, same registration: value afterwards is 3.
- Entry value unset or 0: result 0.
- Registration seam throws, modules present: no throw, one warning.
- Install seam throws but `FindModule` then reports the version: no throw.
- Install seam sets a non-zero code and leaves the module absent: throws naming the module, value not reset.

### Workflow step: new file `tests/scripts/workflows/HarnessPowerShellInstallStep.Tests.ps1`

Dot-source `HarnessSelfTestWorkflow.Helpers.ps1`, read `harness-powershell.yml` into a line array, then: `Get-HstwJob -Job 'powershell'`, `Get-HstwStep`, select the step by name, `Get-HstwRunLine`, join with newlines, `[scriptblock]::Create`. Assert that the step was found, so a rename cannot make the test pass on empty text.

- Define stub functions in the test script scope for `Get-PSRepository`, `Register-PSRepository`, `Set-PSRepository`, and `Install-Module`, each with `[CmdletBinding()]` and an explicit `param` block. A function takes precedence over the PowerShellGet command, so Pester never builds metadata from the real command and its dynamic parameters (the problem noted in `PoshQC.Comprehensive.Tests.ps1`). The stubs can then be mocked with `Mock` for `Should -Invoke`. Analyzer findings on stubs (unused parameter, state-changing verb, built-in overwrite) need to be checked when written.
- `Mock Get-Module` returns objects with a `Version` per `-Name` (precedent: `RS06` in `PoshQC.RunSettings.Tests.ps1`).
- Set `$ErrorActionPreference = 'Stop'` around the invocation to match the runner. Strict mode from the test file applies to the block.
- Cases: gallery absent and registration leaves 1 (succeeds, value 0); registration throws with modules present; `Set-PSRepository` throws; each install throws with the module present; each module absent (throws naming it, value not reset); Pester 7.0.0 only (throws); the text contains no `exit` statement.

### `$global:LASTEXITCODE` and the leak scan

`config/poshqc-leak-allowlist.json` lists `LASTEXITCODE` under `exemptGlobalVariables`, so `Invoke-PoshQCLeakScan` does not report writes to it and no new entry is needed. Still save and restore it for independence, using the existing pattern of `tests/scripts/ci/New-FileSizeBaseline.Tests.ps1`: save in `BeforeEach` (`Get-Variable ... -ErrorAction Ignore`), assign the saved value in `AfterEach`. A stub simulates a native exit by assigning `$global:LASTEXITCODE`, so no process starts. Use no `function global:` definitions and no `$env:` writes.

Toolchain note: `config/poshqc-coverage.json` measures `scripts/`, so the new module lines need coverage; workflow inline text is not measured.

## 8. CI Exercise and Windows-Only Facts

| Changed path | Jobs on the pull request's own run |
| --- | --- |
| `PoshQC.psm1` | `poshqc / PowerShell QC static`, shards 1 to 6, `PowerShell QC`, `hook suites (Linux)`; each imports the branch module and calls `Install-PoshQCTools` |
| `harness-powershell.yml` | `harness-self-test` calls `powershell-reference` and `powershell-copy`. `Get-HarnessSelfTestSelection` (`scripts/ci/HarnessSelfTest.psm1`) selects stem `powershell` because the workflow path changed; `_harness-self-test.yml` uses it through `scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode Select` |
| Both | `drm-harness-extension-tests` (bundle sync; packaged workflow comparison), `quality-checks7` (bundle parity) |

The change is not docs-only, so all these jobs run. `harness-self-test` is not a ruleset context; it reaches merge protection through `CI Required Gate`, so its two PowerShell jobs should be checked explicitly.

Only a Windows runner can confirm:

- that `Register-PSRepository -Default` without `-InstallationPolicy` or with it yields a usable PSGallery despite the NuGet error;
- that `nuget.exe` discovery reproduces the native exit (the runner's PowerShellGet version is not in the log);
- that the step ends green after the restore or reset under `pwsh -command ". '{0}'"`.

A green run on an ordinary runner exercises only the registered-gallery path. It does not prove the fix. No workflow input can force a runner without PSGallery. A temporary commit adding a step that runs `Unregister-PSRepository -Name PSGallery` before the install step would approximate it; whether that reproduces the runner state is unverified, and such a step should not merge. Recommendation: rely on the unit tests and the local reproduction, and state this limit in the pull request.

## 9. Documentation

| File | Becomes false | Recommendation |
| --- | --- | --- |
| `.github/workflows/README.md`, `harness-powershell.yml` row | No | No edit |
| `scripts/powershell/PoshQC/README.md` and bundle copy | No ("installed automatically via the helper if missing" holds) | No edit |
| Comment-based help of `Install-PoshQCTool` | No material change; trust was already best effort | No edit |
| Root `README.md`, `powershell` rule source | No | No edit |
| `extensions/drm-harness/CHANGELOG.md` | No | No edit required. It has an `[Unreleased]` section if the owner wants an entry for destination-visible workflow changes |
| `execution-environment` skill | No job, context, route, or budget rule changes | No edit |

## 10. Requirements Mapping (files)

- `scripts/powershell/PoshQC/PoshQC.psm1` and its bundle copy.
- `.github/workflows/harness-powershell.yml` (one step).
- Two new test files (section 7).

## Numeric Derivation Evidence

Not applicable: no numeric count or population is proposed for a `spec.md` acceptance criterion.

## Pre-Mortem

- Review checklists: a reviewer could report that a new warning path swallows a failure, that `.claude/rules/ci-workflows.md` expects `$LASTEXITCODE = 0` where the module restores, or that `modified-workflow-needs-green-run` is unmet. Mitigation: post-condition tests for each module, the restore rationale in the spec, and a green branch-head run showing both PowerShell self-test jobs.
- Coverage: the new catch blocks in `PoshQC.psm1` could be uncovered, and the workflow step has no coverage measurement. Mitigation: one case per branch in section 7.
- Mirror parity: editing only the root `PoshQC.psm1` fails `test_poshqc_bundled_parity.py`; a stale local derived workflow folder fails the bundle sync Jest case. Mitigation: edit both copies in one task and run `sync:ci-workflows` before Jest; commit nothing under the derived folder.
- File size: not applicable; all touched and new files are far below 500 lines.
- Test isolation: leftover `$global:LASTEXITCODE`, script-scope stubs, or the `Get-Module` mock could affect other files in a shard. Mitigation: save and restore, no global functions, stubs defined inside the test file's blocks, run the leak scan.
- CI-only behavior: strict mode or an unset `$LASTEXITCODE` could behave differently in a fresh runner process, and the gallery-absent path is not exercised on ordinary runners. Mitigation: `Get-Variable` capture instead of a direct read, forward-slash `Join-Path` in tests, a Linux-safe workflow test, and a stated verification limit.
- Evidence: a green run could be cited as proof of the fix. Mitigation: cite the fail-before and pass-after unit runs as proof, record CI as proof of no regression only, and write all artifacts under the feature `evidence/` folders.
