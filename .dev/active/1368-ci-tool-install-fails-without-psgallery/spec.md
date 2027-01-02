# ci-tool-install-fails-without-psgallery (Spec)

- **Issue:** #1368
- **Parent (optional):** none
- **Owner:** drmoisan
- **Last Updated:** 2027-01-01T14-28
- **Status:** Draft
- **Version:** 0.1

## Context
- Summary: CI tool installation fails on Windows runners that start without a registered PSGallery repository. There is one trigger and two mechanisms, in two places, each with its own fix:
  1. `Install-PoshQCTool` (`scripts/powershell/PoshQC/PoshQC.psm1`) registers the gallery, a native `nuget.exe` call inside the registration leaves a non-zero `$LASTEXITCODE`, and the `shell: pwsh` step ends with that code although the modules are present.
  2. The `Install Pester and PSScriptAnalyzer` step of `.github/workflows/harness-powershell.yml` never registers the gallery, so it fails with "No repository with the name 'PSGallery' was found."
- Observed environment(s): GitHub-hosted Windows runners (image `windows-2025-vs2026`).
- Impact and severity: Medium. Each occurrence fails a full CI run and delays the merge by one more run.
- First observed: 2027-01-01. Two occurrences are recorded: run 53182208976 (head `a13f4ce3b` of PR #1363; the report on that head is this run, not a separate occurrence) and run 53131826180 (push to `main`).

## Repro & Evidence
- Steps to reproduce:
  1. Start a runner on which `Get-PSRepository -Name PSGallery` returns nothing.
  2. Module path: run `Import-Module scripts/powershell/PoshQC/PoshQC.psm1; Install-PoshQCTools` with `shell: pwsh`.
  3. Workflow path: run the step `Install Pester and PSScriptAnalyzer`.
- Expected vs actual:
  - Expected: the step succeeds when PSScriptAnalyzer and Pester are present in supported versions after the install, and otherwise fails with an error that names the module.
  - Actual, module path: exit code 1 although both modules were present or installed; no test ran.
  - Actual, workflow path: the step failed at `Set-PSRepository`; no registration was attempted.
- Logs: `evidence/regression-testing/ci-log-and-local-reproduction.2027-01-01T19-31.md`. The same file records a local reproduction of the module path with injected seams, both for a registration that leaves a non-zero native code and for a registration that throws.
- Frequency: depends on the runner image state. A runner with a registered PSGallery does not take the failing path.

## Scope & Non-Goals
- In scope:
  - `Install-PoshQCTool` in `scripts/powershell/PoshQC/PoshQC.psm1` and its byte-identical bundle copy `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1`.
  - The `Install Pester and PSScriptAnalyzer` step of `.github/workflows/harness-powershell.yml`.
  - New tests in `tests/scripts/powershell/PoshQC/PoshQC.InstallWithoutGallery.Tests.ps1` and `tests/scripts/workflows/HarnessPowerShellInstallStep.Tests.ps1`.
- Out of scope / non-goals:
  - No retry and no separate post-registration existence check. No recorded case shows a registration without effect: in run 53182208976 the registration took effect despite the NuGet error, and run 53131826180 attempted none. This supersedes the inference and the retry proposal in `issue.md`.
  - No new dependency, action, or package source; no lowered version; no documentation edit unless a statement becomes false.
- Callers and install sites left unchanged:

| Site | Reason |
| --- | --- |
| `.github/workflows/_poshqc.yml`, `Install PoshQC tooling` steps | Fixed through the module they import from the workspace |
| `.vscode/tasks.json`, task running `Install-PoshQCTools` | Calls the fixed function |
| `.devcontainer/post-create.sh` | Already registers when absent; not a GitHub `shell: pwsh` step |
| `.github/codex/codex-web-setup.sh` | Already registers inside `try`; Linux setup script. Its older version pins are a separate matter |
| `scripts/dev-tools/HostBootstrap.psm1`, `Install-HostPowerShellModule` | Interactive host bootstrap; fails explicitly; no CI step depends on it |
| `.devcontainer/codespaces/Dockerfile`, `.devcontainer/local/Dockerfile` | Image builds; no recorded failure |

## Root Cause Analysis
- Confirmed, module path: PowerShellGet's `Register-PSRepository -Default` calls `nuget sources add` with an empty `-source` value when `nuget.exe` is available (read from PowerShellGet 2.2.6; the runner's version is not in the log). `Install-PoshQCTool` neither reads nor writes `$LASTEXITCODE`, and `shell: pwsh` exits with its final value. Two related weaknesses in the same function: the registration call is unguarded under `$ErrorActionPreference = 'Stop'`, and an install error is rethrown before the function checks whether the module is present.
- Confirmed, workflow path: the step assumes PSGallery is registered and verifies nothing after the installs.
- Affected components: `Install-PoshQCTool` (and its bundle copy); job `powershell` of `.github/workflows/harness-powershell.yml`.

## Proposed Fix

### Design summary (what changes where):

Module, `Install-PoshQCTool`:

1. Capture the entry exit code with `Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction Ignore`, cast to `[int]` (unset becomes 0). A direct read fails under strict mode when the variable is unset (verified).
2. Guard the registration with `try`/`catch` and log a warning on failure.
3. Record an install error instead of rethrowing it. The version check after the install decides the outcome. When the module is absent, the thrown message carries the install error. When a supported version is present, log a warning that carries the error text.
4. After the loop has verified both modules, set `$global:LASTEXITCODE` to the entry value.

Limit: a non-zero entry value is preserved. It belongs to the caller, and clearing it could hide an earlier failure.

Workflow step, inline:

1. Register PSGallery when it is absent (best effort, warning on failure).
2. Set it to `Trusted` (best effort, warning on failure).
3. Run both `Install-Module` calls unconditionally with the same pinned versions (Pester 6.2.0, PSScriptAnalyzer 1.25.0), each with `-ErrorAction Stop` and a warning on failure.
4. Verify PSScriptAnalyzer at 1.25.0 or later and Pester at 6.2.0 or later, below 7.0.0; throw an error that names the missing module.
5. Only after both checks pass, set `$global:LASTEXITCODE = 0`. The step contains no `exit` statement.

### Boundaries and invariants to preserve:
- A missing module always fails. An install error followed by a present supported version is success with a warning.
- Signature, seams, and required versions of `Install-PoshQCTool` are unchanged.
- The messages `Failed to install <name> <version>.` and `Failed to install <name> <version>: <error>` are unchanged.
- The root and bundle copies of `PoshQC.psm1` stay byte-identical.

### Dependencies or blocked work:
None. #1307 also changes `PoshQC.psm1`; keeping this edit small limits merge conflicts.

### Implementation strategy (what changes, not sequencing):

#### Files/modules to change:
- `scripts/powershell/PoshQC/PoshQC.psm1`
- `extensions/drm-harness/resources/powershell/PoshQC/PoshQC.psm1`
- `.github/workflows/harness-powershell.yml`
- The two new test files named under In scope.

#### Functions/classes/CLI commands impacted:
`Install-PoshQCTool` (alias `Install-PoshQCTools`).

#### Data flow and validation changes:
Success is decided by module presence in the supported version range, not by the exit code or an error from the registration or install commands.

#### Error handling and logging updates:
New warnings for a failed registration and for an install error with the module present; in the workflow step, also for a failed trust change and each failed install.

#### Rollback/feature-flag considerations (if applicable):
No feature flag. Revert the commit.

### Technical specifications (interfaces/contracts):

#### Inputs/outputs and formats:
No change to parameters or workflow inputs.

#### Required configuration keys and defaults:
Not applicable: no configuration is added.

#### Backward-compatibility expectations:
Existing callers and tests need no change. One behavior change: an install error no longer fails the call when a supported version is present.

#### Performance constraints (latency/throughput/memory):
Not applicable: no loop or retry is added.

## Assumptions, Constraints, Dependencies
- Assumptions: the install still works after the NuGet error, as observed in run 53182208976.
- Constraints: PowerShell 7+; the inline step cannot use PoshQC because it is unavailable in copy mode and reference mode may load an older ref.
- External dependencies: PSGallery and PowerShellGet on the runner.

## Data / API / Config Impact
- User-facing or API changes: destinations that use the reusable workflow receive the new step text.
- Data or migration considerations: none.
- Logging updates: the warnings listed above.
- Compatibility notes: none.
- Accepted tradeoff: an install that errors after writing a module manifest passes the presence check. The warning keeps the error visible.
- Accepted limit: if the Pester 6.2.0 install fails while a later 6.x version is present, the install step succeeds and the copy-mode step then fails on `Import-Module Pester -RequiredVersion 6.2.0`. The failure is still reported.

## Test Strategy
- Tests use mocks and seams only: no network, no install, no temporary file, no started process. A stub simulates a native exit by assigning `$global:LASTEXITCODE`; each test saves and restores that variable.
- Module tests (`PoshQC.InstallWithoutGallery.Tests.ps1`): use the injected seams; one case per behavior in AC-1 to AC-5.
- Workflow tests (`HarnessPowerShellInstallStep.Tests.ps1`): read the step text from the workflow, assert the step was found, run it as a script block with `$ErrorActionPreference = 'Stop'`, and replace `Get-PSRepository`, `Register-PSRepository`, `Set-PSRepository`, `Install-Module`, and `Get-Module` with stubs or mocks.
- Existing tests: no change.
- Coverage: `PoshQC.psm1` line coverage at or above 85 percent with no drop. Inline workflow text is not measured.
- Toolchain: PoshQC format, analyze, and test; Python and Jest parity suites for the bundle copy and workflow push-down.
- Manual validation: none.
- Verification limit: only a Windows runner can confirm that `Register-PSRepository -Default` yields a usable PSGallery despite the NuGet error, that `nuget.exe` discovery reproduces the native exit there, and that the step ends green after the exit code is restored or reset under `pwsh -command`. An ordinary green run takes the registered-gallery path and does not exercise the missing-gallery path. This gap is stated in the pull request and is not an unmet acceptance criterion.

## Acceptance Criteria

Module (`Install-PoshQCTool`):

- [x] AC-1: When the registration leaves a non-zero native exit code and both modules are present, the call succeeds and `$global:LASTEXITCODE` equals its entry value.
- [x] AC-2: On success, the entry value is preserved: a non-zero entry value is unchanged afterwards, and an unset entry value yields 0 without a strict-mode error.
- [x] AC-3: When the registration throws and both modules are present, the call succeeds and logs a warning.
- [x] AC-4: When the install of a module throws and a supported version of it is then present, the call succeeds and logs a warning that contains the error text.
- [x] AC-5: When PSScriptAnalyzer or Pester is still missing after the install attempt, the call throws an error that names that module (with the install error text when the install threw), and the entry exit code is not restored. The existing message formats are unchanged.
- [x] AC-6: The root and bundle copies of `PoshQC.psm1` are byte-identical.

Workflow step (`Install Pester and PSScriptAnalyzer`):

- [x] AC-7: When PSGallery is absent and the registration leaves a non-zero exit code, the step registers it, succeeds with both modules present, and leaves `$global:LASTEXITCODE` at 0.
- [x] AC-8: When the registration throws and both modules are present, the step succeeds with a warning.
- [x] AC-9: When setting the trust policy fails and both modules are present, the step succeeds with a warning.
- [x] AC-10: When an `Install-Module` call throws and that module is present in the supported range, the step succeeds with a warning that contains the error text.
- [x] AC-11: When PSScriptAnalyzer or Pester is missing, the step throws an error that names that module and does not reset the exit code.
- [x] AC-12: When the only Pester present is a 7.x version, the step throws an error that names Pester.
- [x] AC-13: When the only PSScriptAnalyzer present is below 1.25.0, the step throws an error that names PSScriptAnalyzer.
- [x] AC-14: The step text contains no `exit` statement and requests Pester 6.2.0 and PSScriptAnalyzer 1.25.0.

General:

- [x] AC-15: Existing tests are unchanged and pass.
- [x] AC-16: `PoshQC.psm1` line coverage is at or above 85 percent and does not drop from the baseline.
- [x] AC-17: The toolchain (format, analyze, test) completes clean in a single pass.

CI-dependent (verifiable only after the pull request exists):

- [x] AC-18 (CI-dependent): On the pull request head, all Windows jobs of the `poshqc` group and the `harness-self-test` PowerShell jobs `powershell-reference` and `powershell-copy` succeed.

## Risks & Mitigations
- Risk: a new warning path hides a real install failure. Mitigation: success requires the post-install version check (AC-5, AC-11 to AC-13).
- Risk: a green CI run is cited as proof of the fix. Mitigation: cite the fail-before and pass-after unit runs as proof; record CI as showing no regression only.
- Risk: the module restores the entry value while `.claude/rules/ci-workflows.md` describes a reset to 0. Rationale: the rule addresses workflow steps with deliberately failing commands; a reusable function must not clear a caller's failure. The workflow step, which is its own process, resets to 0.
- Rollback: revert the commit.

## Rollout & Follow-up
- Rollout: merge through the normal pull request; no release step.
- Follow-up: watch later Windows CI runs for the registration warning.
- Links: https://github.com/drmoisan/drm-harness/issues/1368; research `research/2027-01-01T19-35-psgallery-install-research.md`.
