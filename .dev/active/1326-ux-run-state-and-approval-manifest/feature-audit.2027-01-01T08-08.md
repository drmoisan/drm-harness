# Feature Audit: UX run state and approval manifest (#1326)

**Audit Date:** 2027-01-01
**Feature Folder:** `.dev/active/1326-ux-run-state-and-approval-manifest`
**Base Branch:** `epic/ux-gated-workflow-integration`
**Head Branch:** `feature/ux-run-state-and-approval-manifest-1326`
**Work Mode:** `full-feature`
**Audit Type:** Acceptance re-audit after one remediation cycle

---

## Scope and Baseline

- **Base branch:** `origin/epic/ux-gated-workflow-integration` (commit `c5d355656f32fceb72e2393beec6489a30059f7c`)
- **Head branch/commit:** `feature/ux-run-state-and-approval-manifest-1326` (commit `d39c5a51ececfca6322f5be20db20021a87a8803`)
- **Merge base:** `c5d355656f32fceb72e2393beec6489a30059f7c`
- **Evidence sources:**
  - Primary: `artifacts/pr_context.summary.txt` (generated for this head)
  - Secondary baseline diff: `git diff` against the merge base; `artifacts/pr_context.appendix.txt`
  - Feature evidence: `.dev/active/1326-ux-run-state-and-approval-manifest/evidence/`
  - Additional evidence: behavior probes in Appendix B of `policy-audit.2027-01-01T08-08.md`
- **Requirements source:** `spec.md` and `user-story.md`
- **Work mode resolution note:** `issue.md` carries the explicit marker `full-feature`.
- **Scope note:** the audit covers the full branch diff. No pull request exists for this epic child, so criteria that require integration CI stay open.

---

## Acceptance Criteria Inventory

**Authoritative AC source files for this run:**
- `.dev/active/1326-ux-run-state-and-approval-manifest/spec.md` — 26 criteria
- `.dev/active/1326-ux-run-state-and-approval-manifest/user-story.md` — 15 criteria

The criteria are listed by number in file order with an abbreviated label. The source files hold the full text, which this review did not change.

### From spec.md

1. UX-04: `OPTION_MISMATCH` for a revised or combined candidate, including with `candidate_lineage`
2. UX-07: each stated record defect is rejected with its reason code
3. UX-07: a bare `manifest_sha256` is rejected, and a fixture is rejected unless `-AllowFixture` is passed
4. D11: approval consumed before expiry stays valid; `-AtRecordTime` rejects an expired receipt
5. D12: manifest hash and S4 canonical bytes
6. D12: currency codes, with every missing and changed path listed
7. UX-08: invalidation closure, corrections, and staleness
8. D15: a missing preceding gate tag is `RECORD_MALFORMED`
9. UX-09: resumption report
10. UX-10: readiness codes and a non-empty `NextAction`
11. UX-15: matching reuse validates; mismatched hash or missing record is `REUSE_INVALID`; no substitution for the own gate
12. D8: no profile without a selection
13. D8, D14: shipped profiles, overrides, and `PROFILE_UNKNOWN`
14. D14: `PermittedScope` values
15. D13: Python validator, S1 rules, and I1 to I6
16. D13: CLI dispatch
17. D13: TypeScript port and shared corpus parity
18. D13: MCP type lists and definitions
19. D13: checkpoint path in every gate copy
20. Bundle copies, pack manifest, and tier classification
21. Fixture labels; no temporary file or system clock
22. D11 wording in `spec.md` and the module help
23. Coverage, per-file thresholds, and file size
24. No npm dependency, generated file, or parity-matrix change
25. Full toolchain loop on the integration branch (pending integration CI)
26. Workflows on the integration branch for the merge commit (pending integration CI)

### From user-story.md

1. UX-04: approval does not transfer to another candidate
2. UX-07: unacceptable approval data is rejected with a reason code
3. D11: receipt reference confirmed by the lookup and consumed in time
4. D12: binding to hashed evidence, with detection of missing and changed files
5. UX-08: dependent gates reopen and unaffected decisions stay usable
6. UX-09: resumption recovers state and distinguishes waiting from failure
7. UX-10: readiness refusals and the next required action
8. UX-15: reuse of an approved shared visual foundation only through an explicit reference with a matching manifest hash
9. D8, D14: shipped profiles and explicit selection
10. D14: permitted scope by gate
11. D13: `ux-state` validation surfaces and gate path
12. Library mirror, manifest, and tier
13. D11 documentation
14. Coverage with labeled fixtures and no temporary files
15. Full toolchain and CI on the integration branch (pending integration CI)

---

## Acceptance Criteria Evaluation

Pester suites are under `tests/scripts/claude-lib/ux-workflow/`. "Pester", "pytest", and "Jest" name the full final-QC runs through `.claude/skills/test-execution-policy/scripts/run-test-suite.sh` on the tree of `8d28ab1c5`. For `UxApprovalRecord.psm1`, which changed later, the Pester evidence is `evidence/regression-testing/pass-after.remediation-F1.2027-01-01T08-02.md` (530 passed, 0 failed).

### spec.md

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | UX-04 option mismatch | PASS | `UxApprovalRecord.Binding.Tests.ps1`, option rows | Pester | - |
| 2 | UX-07 reason codes | PASS | `UxApprovalRecord.Tests.ps1`, `UxApprovalRecord.Binding.Tests.ps1` | Pester | - |
| 3 | UX-07 bare hash and fixture | PASS | `UxApprovalRecord.Binding.Tests.ps1` | Pester | - |
| 4 | D11 expiry | PASS | `UxApprovalRecord.Binding.Tests.ps1`, expiry rows | Pester | - |
| 5 | D12 hash and bytes | PASS | `UxManifest.Tests.ps1` | Pester | - |
| 6 | D12 currency codes | PASS | `UxManifest.Tests.ps1`, staleness rows | Pester | - |
| 7 | UX-08 invalidation | PASS | `UxGateState.Tests.ps1`, invalidation | Pester | Conforms over supplied records; see F4 |
| 8 | D15 gate tag | PASS | `UxApprovalRecord.Tests.ps1` | Pester | - |
| 9 | UX-09 resumption | PASS | `UxResumption.Tests.ps1` | Pester | See F7 |
| 10 | UX-10 readiness | PASS | `UxGateState.Readiness.Tests.ps1` | Pester | - |
| 11 | UX-15 reuse | PASS | `UxApprovalRecord.Binding.Tests.ps1`, reuse rows | Pester | The cases that the criterion names pass. See F9 and user-story item 8 |
| 12 | D8 selection | PASS | `UxProfile.Tests.ps1`, readiness rows | Pester | - |
| 13 | D8, D14 profiles | PASS | `UxProfile.Tests.ps1` | Pester | - |
| 14 | D14 scope | PASS | `UxGateState.Tests.ps1`, gatestate rows | Pester | See F3 |
| 15 | D13 Python validator | PASS | `test_validate_ux_state.py`, `test_validate_ux_state_types.py` | pytest | See F5 |
| 16 | D13 CLI dispatch | PASS | `test_validate_orchestration_artifacts_ux_dispatch.py` | pytest | - |
| 17 | D13 port and parity | PASS | `test_ux_state_parity.py`, `ux-state-parity.test.ts`, 51 cases | pytest, Jest | - |
| 18 | D13 MCP surfaces | PASS | `mcp-ux-state-validation-definitions.test.ts`, `mcp-tool-inputs-parallel-validation.test.ts` | Jest | - |
| 19 | D13 gate copies | PASS | Diff of the four copies; gate and parity suites | Pester | - |
| 20 | Bundle, manifest, tier | PASS | Byte comparison by this review; pack manifests | `check_quality_tiers.py` | - |
| 21 | Fixture labels | PASS | Fixture factories and label tests read by this review | source inspection | - |
| 22 | D11 wording | PASS | `spec.md` Constraints; help of `UxWorkflow.psm1` | source inspection | - |
| 23 | Coverage and size | PASS | Coverage artifacts and line counts | coverage file parsing | One Warning, `jest.config.cjs` |
| 24 | No dependency or generated file | PASS | Branch diff holds no such path | `git diff --name-only` | - |
| 25 | Toolchain on integration | UNVERIFIED | No run exists | integration CI | Pending integration CI |
| 26 | Integration workflows | UNVERIFIED | No run exists | integration CI | Pending integration CI |

### user-story.md

| # | Criterion | Status | Evidence | Verification command(s) | Notes |
|---|---|---|---|---|---|
| 1 | UX-04 | PASS | spec 1 | Pester | - |
| 2 | UX-07 | PASS | spec 2, 3 | Pester | - |
| 3 | D11 | PASS | spec 4 and the receipt rows | Pester | - |
| 4 | D12 | PASS | spec 5, 6 | Pester | - |
| 5 | UX-08 | PASS | spec 7 | Pester | See F4 |
| 6 | UX-09 | PASS | spec 9 | Pester | - |
| 7 | UX-10 | PASS | spec 10 | Pester | - |
| 8 | UX-15 | PARTIAL | Probes of F9: a foundation record that fails with `RECEIPT_EXPIRED` when checked directly validates through `reuses[]` | behavior probes | Hash matching, current evidence, source, fixture, and own-gate approval work; approval within the receipt period and the file-name gate are not checked |
| 9 | D8, D14 profiles | PASS | spec 12, 13 | Pester | - |
| 10 | D14 scope | PASS | spec 14 | Pester | See F3 |
| 11 | D13 | PASS | spec 15 to 19 | Pester, pytest, Jest | - |
| 12 | Library mirror | PASS | spec 20 | `check_quality_tiers.py` | - |
| 13 | D11 documentation | PASS | spec 22 | source inspection | - |
| 14 | Coverage | PASS | spec 21, 23 | coverage file parsing | - |
| 15 | Toolchain and CI | UNVERIFIED | No run exists | integration CI | Pending integration CI |

---

## Summary

**Overall Feature Readiness:** NEEDS REVISION

**Criteria summary (41):**
- **PASS:** 37 criteria
- **PARTIAL:** 1 criterion (user-story item 8, UX-15)
- **UNVERIFIED:** 3 criteria, because they require integration CI after the merge
- **FAIL:** 0 criteria

**Top gaps preventing PASS:**

1. UX-15: a reused record approved after its receipt expired is accepted (finding F9 in `code-review.2027-01-01T08-08.md`).

**Recommended follow-up verification steps:**

1. Apply the fix of `remediation-inputs.2027-01-01T08-08.md` and re-run the `ux-workflow` Pester suites and the bundle contract tests.
2. Check off the three CI-dependent criteria after integration CI succeeds for the merge commit.

---

## Acceptance Criteria Check-off

- No criterion was newly checked off: every criterion evaluated as PASS was already checked.
- One checkbox was cleared by this review: user-story item 8 (UX-15), which the remediation had checked and which is PARTIAL (F9). Its text is unchanged.

### Acceptance Criteria Status

- Source: `.dev/active/1326-ux-run-state-and-approval-manifest/spec.md`, `.dev/active/1326-ux-run-state-and-approval-manifest/user-story.md`
- Total AC items: 41
- Checked off (delivered): 37
- Remaining (unchecked): 4
- Items remaining: user-story UX-15; spec full toolchain on the integration branch; spec integration workflows; user-story toolchain and CI on the integration branch

| Source File | Total AC | Checked (PASS) | Unchecked | Notes |
|---|---|---|---|---|
| `spec.md` | 26 | 24 | 2 | Both pending integration CI |
| `user-story.md` | 15 | 13 | 2 | UX-15 PARTIAL; one pending integration CI |
