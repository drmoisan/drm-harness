---
parallel: payload-default-concurrency
mode: closed
created_at: "2026-08-10T00:00:00Z"
items:
  - issue_num: 101
    feature_folder: docs/features/active/alpha-101
    kind: feature
    state: proposed
    blast_radius:
      paths:
        - src/alpha.ts
      modules: []
      shared_surfaces: []
      contracts: []
      source: declared
      computed_at: "2026-08-10T00:00:00Z"
  - issue_num: 202
    feature_folder: docs/features/active/beta-202
    kind: bug
    state: admitted
    blast_radius:
      paths:
        - src/beta.ts
      modules:
        - core
      shared_surfaces: []
      contracts: []
      source: declared
      computed_at: "2026-08-10T00:00:00Z"
---

# Parallel Run — payload-default-concurrency

Checked-in fixture manifest used by the shell test suites (issue #1294). It is
a valid manifest that omits `max_concurrency`, so the accessor and
`--print-max-concurrency` resolve the documented default of 32.
