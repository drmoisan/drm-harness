# Task check P1-T1

Timestamp: 2026-12-31T16-21
Command: sh SCRATCH/issue-1288-static-p0.sh (Invoke-Formatter check and PSScriptAnalyzer); sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- Changed files: tests/scripts/claude-lib/blast-radius/BlastRadiusAccess.Tests.ps1.
- Selection rule: the changed file is itself a test file; it is the selection.
- Format check: exit 0, 0 findings. PSScriptAnalyzer: exit 0, 0 findings.
- Pester selection: exit 1 (expected), 49 passed, 10 failed. A first attempt returned 75 (machine lock held by another worktree) and was re-run.
- Expected failures ([expect-fail], each failing with "Expected ..., but got $null"): derives a path cited only in an Update task body; derives a path cited only in plan prose; ends the section at a level-1 heading; keeps a path equal to a write-set entry written; keeps a glob radius entry that overlaps a literal write-set entry written; keeps a literal radius path covered by a glob write-set entry written; never derives the feature-folder glob; ignores a trailing create, modify, or delete parenthetical; parses CRLF plan text the same as LF text; returns write-set paths in RadiusPath order without repeats.
- Passing: the eight falls back to the title heuristic cases and every pre-existing case, including Describe 'Read-only path derivation'.
