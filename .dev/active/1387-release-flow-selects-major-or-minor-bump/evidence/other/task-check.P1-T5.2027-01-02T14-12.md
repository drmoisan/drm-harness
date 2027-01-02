# Task Check P1-T5

Timestamp: 2027-01-02T14-12
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1 tests/scripts/workflows/VsCodeQualityTasks.Tests.ps1 tests/scripts/claude-runtime/policy-toolchain-naming.Tests.ps1 tests/scripts/claude-runtime/copilot-layer-retirement.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: passed 64 failed 8. All task tests of the contract suite and all tests of the other three suites pass. The failing tests are the document tests of P1-T2 that P1-T6 makes pass.

- Changed file: .vscode/tasks.json. No PowerShell file changed, so no format or analyzer step applies.
- Selection rule: the contract tests that read the changed path.

## Expected failures

- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.README.md describes the bump level  :: Expected regular expression '`-BumpLevel` is `patch`, `minor`, or `major`' to match <empty>, but it did not match.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.extensions/drm-harness/PUBLISHING.md describes the bump level  :: Expected regular expression '`-BumpLevel` is `patch`, `minor`, or `major`' to match <empty>, but it did not match.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.README.md states both recovery cases  :: Expected regular expression 'After the release PR has merged, recover with `[^`]*Invoke-ReleaseTagPush\.ps1`' to match <empty>, but it did not match.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.extensions/drm-harness/PUBLISHING.md states both recovery cases  :: Expected regular expression 'After the release PR has merged, recover with `[^`]*Invoke-ReleaseTagPush\.ps1`' to match <empty>, but it did not match.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.README.md states the consumed version exception  :: Expected regular expression 'Invoke-ReleaseTagPush\.ps1` reports `VERSION_CONSUMED_ELSEWHERE`, a new bump is needed, normally at `patch`' to match <em
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.extensions/drm-harness/PUBLISHING.md states the consumed version exception  :: Expected regular expression 'Invoke-ReleaseTagPush\.ps1` reports `VERSION_CONSUMED_ELSEWHERE`, a new bump is needed, normally at `patch`' to match <em
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.PUBLISHING.md names no removed publish option  :: Expected regular expression '(?<![\w-])-(Publish|VersionBump|Tag)(?![\w-])' to not case sensitively match '# Publishing the drm-harness Extension This
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.PUBLISHING.md drops the manual tag steps and keeps the immutable version note  :: Expected regular expression 'git push origin v' to not match '# Publishing the drm-harness Extension This runbook covers building, validating, and pub
