# Task check P1-T7 (AC6 protected span and guard)

Timestamp: 2026-12-17T02-26
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/product-rename; pwsh -NoProfile -File scripts/product-rename/Invoke-ProductRenameGuard.ps1; sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest-extension "--testPathPatterns=(legacy-name-mapping|integration-legacy-names)"
EXIT_CODE: 0
Output Summary: Pester selection (whole tests/scripts/product-rename folder) 479 tests, 0 failures, exit 0. Guard run exit 0 with output PRODUCT_RENAME_GUARD_PASS (enforced surfaces extension, harness, push-down, python, release, residual; full=true), 0 findings. The diff of rename-mapping.json from the merge base changes one line: the span value drmoisan/drm-copilot now carries paths [.dev/**, extensions/*/test/**, tests/**]; no other span changed. The repeat of the P1-T4 check after this task (legacy-name-mapping and integration-legacy-names) passed: 2 suites, 46 tests, 0 failed.

Changed files: scripts/product-rename/rename-mapping.json and the four Pester files, already committed in the pause commit 3838d3b9f. The task commit carries only the plan check-off and this file; no empty commit is created.
Selection rule: the whole product-rename folder (the four asserting files plus every file that might read the span; the old slug appears in the other files only as unrelated drm-copilot path fixtures). No defect found.
