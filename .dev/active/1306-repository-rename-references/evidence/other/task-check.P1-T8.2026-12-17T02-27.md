# Task check P1-T8 (AC7 changelog)

Timestamp: 2026-12-17T02-27
Command: git grep -c -e "Repository rename: the source repository is now" -- extensions/drm-harness/CHANGELOG.md
EXIT_CODE: 0
Output Summary: the search reports 1 match in extensions/drm-harness/CHANGELOG.md. The entry names the change (live references now name drmoisan/drm-harness; reference-mode callers call drmoisan/drm-harness/.github/workflows/harness-<pack>.yml; the legacy-name scan reports a managed file that still names the old repository) and the destination action (re-run the push-down; an unedited caller is rewritten, an edited caller needs its uses: lines and harness_repository input changed by hand). No release, tag, or version bump was added. Format, lint, and type check do not apply (Markdown only).

Changed files: extensions/drm-harness/CHANGELOG.md, already committed in the pause commit 3838d3b9f. The task commit carries only the plan check-off and this file; no empty commit is created.
Selection rule: no test reads the changelog entry; the contract is the search above. No defect found.
