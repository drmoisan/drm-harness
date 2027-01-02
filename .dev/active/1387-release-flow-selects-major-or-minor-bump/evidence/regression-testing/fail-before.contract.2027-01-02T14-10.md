# Fail-Before Evidence: Contract Tests (P1-T2)

Timestamp: 2027-01-02T14-10
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/workflows/ReleaseBumpLevel.Contract.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: 2 passed, 13 failed, before any change to the tasks file or the documents. The two passing cases are the two rows of "<Label> takes no bump level", the only test that may pass before the change.

## Failing tests

- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.VS Code tasks.ReleaseBumpLevel input offers patch minor and major with patch as default  :: Expected 1, but got 0.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.VS Code tasks.Release: Open Full Version-Bump PR passes the ReleaseBumpLevel input  :: Expected 1, but got 0.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.VS Code tasks.Release: Automate Full Release Flow passes the ReleaseBumpLevel input  :: Expected 1, but got 0.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.VS Code tasks.Release: Open Full Version-Bump PR detail describes the selected level  :: Expected regular expression 'selected level \(patch, minor, or major\)' to match 'Patch-bumps both package manifests on a release branch, commits, and
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.VS Code tasks.Release: Automate Full Release Flow detail describes the selected level  :: Expected regular expression 'selected level \(patch, minor, or major\)' to match 'Automates the guarded full release flow: verifies clean up-to-date m
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.README.md describes the bump level  :: Expected regular expression '`-BumpLevel` is `patch`, `minor`, or `major`' to match <empty>, but it did not match.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.extensions/drm-harness/PUBLISHING.md describes the bump level  :: Expected regular expression '`-BumpLevel` is `patch`, `minor`, or `major`' to match <empty>, but it did not match.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.README.md states both recovery cases  :: Expected regular expression 'After the release PR has merged, recover with `[^`]*Invoke-ReleaseTagPush\.ps1`' to match <empty>, but it did not match.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.extensions/drm-harness/PUBLISHING.md states both recovery cases  :: Expected regular expression 'After the release PR has merged, recover with `[^`]*Invoke-ReleaseTagPush\.ps1`' to match <empty>, but it did not match.
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.README.md states the consumed version exception  :: Expected regular expression 'Invoke-ReleaseTagPush\.ps1` reports `VERSION_CONSUMED_ELSEWHERE`, a new bump is needed, normally at `patch`' to match <em
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.extensions/drm-harness/PUBLISHING.md states the consumed version exception  :: Expected regular expression 'Invoke-ReleaseTagPush\.ps1` reports `VERSION_CONSUMED_ELSEWHERE`, a new bump is needed, normally at `patch`' to match <em
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.PUBLISHING.md names no removed publish option  :: Expected regular expression '(?<![\w-])-(Publish|VersionBump|Tag)(?![\w-])' to not case sensitively match '# Publishing the drm-harness Extension This
- FAIL ReleaseBumpLevel.Contract.Tests.ps1 | Release bump level contract.release documents.PUBLISHING.md drops the manual tag steps and keeps the immutable version note  :: Expected regular expression 'git push origin v' to not match '# Publishing the drm-harness Extension This runbook covers building, validating, and pub
