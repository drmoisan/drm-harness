# Preflight fixes (issue #1368)

Timestamp: 2027-01-01T19-45
Plan: .dev/active/1368-ci-tool-install-fails-without-psgallery/plan.2027-01-01T14-28.md

- Scope and Constraints, workflow test selection, and P3-T2 | incomplete test selection | Added `tests/scripts/dev_tools/test_workflow_npm_token_guard.py`, which reads every YAML file under `.github` and so reads the changed workflow; P3-T2 runs it with the module pytest files.
- Scope and Constraints | tool route | Stated that `npm ci` runs for `extensions/drm-harness` when its `node_modules` folder is absent, which is the current state of the worktree.
- P1-T1 IG02 | test precondition | Stated that the registration seam leaves a non-zero code different from the entry value; without it the case passes before the fix.
- P1-T1 IG03 | test precondition | Stated that the global variable is removed and that no seam assigns it.
- P1-T1 IG04 | missing assertion | Added one gallery query, so a separate post-registration check would fail the case (inventory row R-025).
- P1-T2 WF05 | missing test condition | The case runs with the gallery present, so moving the trust change inside the absent-gallery branch fails it (row PF-001).
- P1-T2 present-module fixtures | missing boundary test | Present modules are reported at exactly the pinned versions, so a strict greater-than check fails (row PF-002).
- Requirement Test Inventory | missing row | Added PF-003 for unchanged workflow inputs, naming an existing suite that is already in the workflow selection.
- P3-T4 | CI-dependent criterion owner | Stated that the orchestrator checks AC-16 at S9 when the comparison passes.
