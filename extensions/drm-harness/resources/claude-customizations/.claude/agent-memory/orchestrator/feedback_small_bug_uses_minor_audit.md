---
name: small-bug-uses-minor-audit
description: A bug fix that the risk rule of Route Decision and Small Path in the orchestrate skill routes to the small path uses Work Mode minor-audit, not full-bug; requirements and acceptance criteria live in issue.md.
metadata:
  type: feedback
  scope: general
---

Select the small path by the risk rule of `## Route Decision and Small Path` in the `orchestrate` skill. A bug fix that the rule routes to the small path must be delivered with Work Mode `minor-audit`, not `full-bug`. On the small path there is no `spec.md`; requirements (summary, repro, scope, test strategy, and acceptance criteria) live in `issue.md`. The feature-review agent in minor-audit mode reads the `## Acceptance Criteria` section of `issue.md` as the AC source.

**Why:** Using the full-bug path for a small change requires `spec.md`, adds unnecessary overhead, and risks marking a change done without on-disk audit artifacts.

**How to apply:** At route selection, apply the risk rule of `## Route Decision and Small Path` in the `orchestrate` skill to the bug; when it selects the small path, use small path + minor-audit. Confirm `issue.md` carries an explicit `## Acceptance Criteria` section before delegating to feature-review. Do not create `spec.md` for small-path bugs.
