# Policy Compliance Audit: UX skills and agents (#1328)

**Audit Date:** 2027-01-02 (UTC)
**Code Under Test:** merge base `128a6b99208422720a4fca8f44d0ac510fab9cb9` of `origin/epic/ux-gated-workflow-integration` and reviewed head `93046839de58e1340dbcc6d9c4ee3b7fbef8380c`; the diff between them lists the changed files (158 files in total; 110 files outside `.dev/`, 5,661 insertions, 30 deletions). This is the first review.

Evidence file names below are relative to `.dev/active/1328-ux-skills-and-agents/evidence/`, in `baseline/`, `qa-gates/`, or `other/`.

**Coverage Metrics by Language:**

| Language | Files Changed | Tests | Test Result | Baseline Coverage | Post-Change Coverage | New Code Coverage |
|----------|--------------|-------|-------------|-------------------|---------------------|-------------------|
| PowerShell | 13 files (bundle copies and tests included) | 44337 tests | ✅ 44324 pass, 0 fail, 13 skipped | 97.31% lines (58586 of 60205) | 97.31% lines (58670 of 60289) | 100.00% lines (84 of 84, the new hook) |
| Python | 6 files | 18125 tests | ✅ 18118 pass, 0 fail, 7 skipped | 98.04% lines, 95.60% branches | 98.04% lines, 95.60% branches | 95.28% lines, 90.91% branches (lowest changed production file) |
| TypeScript | 5 files | 7929 tests | ✅ 7928 pass, 0 fail, 1 skipped | 97.79% lines, 95.41% branches | 97.79% lines, 95.41% branches | 95.73% lines, 94.35% branches (lowest changed production file) |

The remaining files are Markdown, TOML, and JSON, which have no coverage measurement.

**Coverage Evidence Checklist:**

- PowerShell baseline coverage artifact: `baseline/phase0-baseline.pester.2027-01-02T07-10.md`
- PowerShell post-change coverage artifact: `qa-gates/final-qc.pester.2027-01-02T08-21.md` and `artifacts/pester/powershell-coverage.xml` of that full run (parsed in this review)
- Python baseline coverage artifact: `baseline/phase0-baseline.pytest.2027-01-02T07-10.md`
- Python post-change coverage artifact: `qa-gates/final-qc.pytest.2027-01-02T08-21.md` and `artifacts/python/lcov.info` of that full run (parsed in this review)
- TypeScript baseline coverage artifact: `baseline/phase0-baseline.jest-extension.2027-01-02T07-10.md`
- TypeScript post-change coverage artifact: `qa-gates/final-qc.jest-extension.2027-01-02T08-21.md` and `coverage/lcov.info` (written by the selection run of this review; per-file figures only)
- Per-language comparison summary: section 1.2.1 of this audit and `qa-gates/coverage-comparison.2027-01-02T08-21.md`

---

## Executive Summary

The branch adds four skills (`ux-orchestrate`, `ux-brief`, `ux-design`, `ux-review`), three agents (`ux-brief-facilitator`, `ux-designer`, `ux-reviewer`) with their Codex base files and variants, the model-routing entries, the parity-matrix and pack-manifest entries, and one Claude PreToolUse hook that limits the writes of the three agents.

This review tested the two parts that carry behavior. The hook was probed in memory with 36 synthetic calls, and five calls were passed through the real dispatcher. The approval procedure that the coordinator skill describes was executed step by step in memory, with the run-state template taken from the skill text. All four gates recorded a valid approval, a second use of a receipt was refused, the run state passed the `ux-state` validator, and the resumption and invalidation results matched the text.

No blocking finding was found. Five non-blocking observations are in the code review: literal spellings of a protected path that rule U4 does not read (F1), a project memory setting of `ux-reviewer` that its own write scope makes unusable (F2), a path through the process file system that rule U3 does not resolve (F3), a working-directory dependence of rule U2 (F4), and the TypeScript coverage report that the executor left outside its canonical location (F5).

The toolchain, coverage, file-size, evidence-location, mirror, and generation policies are met.

**Policy documents evaluated:**
- ✅ `.claude/rules/general-code-change.md`
- ✅ `.claude/rules/general-unit-test.md`
- ✅ `.claude/rules/quality-tiers.md`, `.claude/rules/tonality.md`, `.claude/rules/bash-command-shape.md`

**Language-specific policies evaluated:**
- ✅ `.claude/rules/powershell.md`
- ✅ `.claude/rules/python.md`, `.claude/rules/python-suppressions.md`, `.claude/rules/self-explanatory-code-commenting.md`
- ✅ `.claude/rules/typescript.md`, `.claude/rules/typescript-suppressions.md`
- N/A Bash, C#, and GitHub Actions: no changed file in the diff against the merge base

**Review method:** the scope is the full diff against the merge base. The hook, its suite, the production diffs of the three languages, the four Claude skill copies, the three Claude agents, and the library modules that the coordinator skill calls were read. Mirrors, matrix entries, coverage, line counts, and the Requirement Test Inventory were checked by script. The executor's self-review was not used as evidence.

**Template source note:** the template resolver tool was not offered to this review session. The structure was taken from the validated review of stamp `2027-01-02T06-32` in the folder of #1327.

**Assumptions:** the review artifact set uses the stamp `2027-01-02T08-31`, read from the host clock with `date -u`.

## Rejected Scope Narrowing

None. The caller stated that scope determination belongs to this review. One working rule asked that a scoped test run omit coverage, because a coverage run overwrites the gate reports. No TypeScript coverage file existed below the worktree, and the workflow contract requires one, so this review ran the two changed Jest suites with coverage through the launcher. That run wrote `coverage/lcov.info`, which did not exist before, and overwrote no gate report.

## Evidence Location Compliance

PASS. `python3 -m scripts.dev_tools.validate_evidence_locations --root .`, run from the worktree root, exited 0. The branch diff holds no file under `artifacts/`; all committed evidence is under the feature folder's `evidence/`.

---

## 1. General Unit Test Policy Compliance

### 1.1 Core Principles

| Requirement | Status | Evidence |
|---|---|---|
| Independence | ✅ PASS | Each row builds its own payload; console streams, the input variable, and the failure list are restored in `finally` |
| Isolation | ✅ PASS | One rule, one label group, or one family per case |
| Fast execution | ✅ PASS | In-memory payloads and repository reads only; the full Pester run took 451 s for 44337 tests |
| Determinism | ✅ PASS | Synthetic root and injected profile resolver; no clock, network, or random value |
| Readability | ✅ PASS | Case names state the rule identifier or the section and label |

### 1.2 Coverage and Scenarios

| Requirement | Status | Evidence |
|---|---|---|
| Baseline coverage documented | ✅ PASS | Three Phase 0 runs under `baseline/` |
| No regression on changed lines | ✅ PASS | `qa-gates/coverage-comparison.2027-01-02T08-21.md`; final figures confirmed from the reports |
| Modified files at or above 85% line and 75% branch | ✅ PASS | Lowest line 95.28% and lowest branch 90.91%, both `generate_codex_agent_variants.py` |
| New files at or above 85% line | ✅ PASS | The hook has 84 of 84 lines; PowerShell has no branch gate |
| Repo-wide thresholds | ✅ PASS | PowerShell 97.31% line; Python 98.04% line and 95.60% branch; TypeScript 97.79% line and 95.41% branch |
| Coverage exclusions | ✅ PASS | No coverage configuration, `.push-down-manifest.json`, or exemption file is in the diff |
| Scenario completeness | ✅ PASS | Allow and deny cases for each rule, missing target, malformed envelope, empty input, resolver that throws or returns nothing, failed imports, failed guard |

### 1.2.1 Per-Language Coverage Comparison

- PowerShell: Baseline: 97.31% lines -> Post-change: 97.31% lines. Change: +0.00 points (97.311% to 97.315%). New/changed-code coverage: 100.00% lines for the hook (84 of 84) and for `CodexDeployment.psm1` (68 of 68). Disposition: PASS. Evidence: `qa-gates/final-qc.pester.2027-01-02T08-21.md`, confirmed from `artifacts/pester/powershell-coverage.xml` (58670 of 60289 lines).
- Python: Baseline: 98.04% lines, 95.60% branches -> Post-change: 98.04% lines, 95.60% branches. Change: 0.00 points. New/changed-code coverage: 100.00% lines and branches for `resolve_codex_deployment.py`; 95.28% lines and 90.91% branches for `generate_codex_agent_variants.py`. Disposition: PASS. Evidence: `qa-gates/final-qc.pytest.2027-01-02T08-21.md`, confirmed from `artifacts/python/lcov.info` (36156 of 36880 lines, 13440 of 14058 branches).
- TypeScript: Baseline: 97.79% lines, 95.41% branches -> Post-change: 97.79% lines, 95.41% branches. Change: 0.00 points. New/changed-code coverage: 100.00% lines and branches for `write-scopes.ts`; 95.73% lines (471 of 492) and 94.35% branches (117 of 124) for `orchestrator-state-codex-model-routing.ts`. Disposition: PASS. Evidence: `qa-gates/final-qc.jest-extension.2027-01-02T08-21.md`, confirmed from the JSON summary of that run; `coverage/lcov.info` of the two-suite selection gives 100.00% and 92.68% lines for the two files.

### 1.3 Test Structure and Diagnostics

| Requirement | Status | Evidence |
|---|---|---|
| Clear failure messages | ✅ PASS | `-Because` texts name the file, the label, or the reason |
| Arrange, Act, Assert | ✅ PASS | Table rows hold the arranged input; short cases in three steps |
| Documented intent | ✅ PASS | Help block in both new suites; docstrings in the new Python tests |

### 1.4 External Dependencies and Environment

| Requirement | Status | Evidence |
|---|---|---|
| No external service or process | ✅ PASS | No process start in the new suites |
| No temporary file | ✅ PASS | The leak scan reports 0 failures; none seen in the suites |
| Test location | ✅ PASS | The new suites are under `tests/scripts/claude-hooks/` and `tests/scripts/claude-runtime/` |
| Fixture labeling | ✅ PASS | Fixture names and synthetic paths only |

### 1.5 Policy Audit Requirement

| Requirement | Status | Evidence |
|---|---|---|
| Pre-submission review | ✅ PASS | This audit |
| Requirement Test Inventory | ✅ PASS | 126 distinct test names were read from `## Spec Rule Test Inventory` of the plan. Each exists in the test tree. The suites that hold them report 0 failures in the JUnit file of the final run: hook 86, contract 385, registration 21, deployment parity 29, delegation model 26, matrix gate 7, generation gate 3, name matchers 47. There is no `NO-TEST:` row; the two CI rows are pending |

---

## 2. General Code Change Policy Compliance

### 2.1 Before Making Changes

| Requirement | Status | Evidence |
|---|---|---|
| Objective and plan documented | ✅ PASS | `issue.md`, `spec.md` version 0.3, `user-story.md`, and the plan; all 25 tasks are checked |
| Upstream contracts verified | ✅ PASS | `other/upstream-contracts.2027-01-02T06-54.md`; the names were confirmed against the modules in this review |

### 2.2 Design Principles

| Requirement | Status | Evidence |
|---|---|---|
| Simplicity | ✅ PASS | One function per hook rule |
| Reusability | ✅ PASS | The hook uses the shared envelope reader, the dependency guard, and the store-root function of #1327 |
| Extensibility | ✅ PASS | The TypeScript write-scope table and the family lists are extended in place |
| Separation of concerns | ✅ PASS | Rule functions return decisions; only the entry tail reads and writes streams |

### 2.3 Module & File Structure

| Requirement | Status | Evidence |
|---|---|---|
| Hard limit of 800 lines | ✅ PASS | Largest covered file in the diff is 541 logical lines; `config/file-size-baseline.json` is unchanged |
| Advisory tier of 700 lines | ✅ PASS | No covered file is at or above 700 lines |
| Bundle mirrors | ✅ PASS | Every changed file under `.claude/`, `.agents/`, and `.codex/` has the same SHA-256 as its bundle copy; the three routing configurations are identical, and so are the three `CodexDeployment.psm1` copies |
| Generated files | ✅ PASS | Harness generation check and variant check report no drift (`qa-gates/final-qc.static.powershell.2027-01-02T08-21.md`, `qa-gates/final-qc.static.python.2027-01-02T08-21.md`) |
| Parity matrix | ✅ PASS | 30 entries added, 0 removed, 0 existing entries changed, ordinal order kept |
| Tier classification | ✅ PASS | The tier check reports 45 entries for 45 projects; no project is added |

### 2.4 Naming, Docs, and Comments

| Requirement | Status | Evidence |
|---|---|---|
| Names and help | ✅ PASS | Approved verbs, comment-based help, comments that state reasons |
| Limit statements | ⚠️ Noted (non-blocking) | The hook help states that U4 reads literal text only and names variables and run-time paths. It does not name relative spellings after a directory change, globs, brace lists, or backslash escapes (F1) |

### 2.5 After Making Changes - Toolchain Execution

| Requirement | Status | Evidence |
|---|---|---|
| Format, lint, type check | ✅ PASS | The three `qa-gates/final-qc.static.*.2027-01-02T08-21.md` records. Files below dot folders, which the PoshQC enumeration omits on Linux, were checked directly: 989 files, 0 drift, 0 findings |
| Unit tests | ✅ PASS | Full Pester, pytest, and Jest runs, 0 failures |
| Contract checks | ✅ PASS | Generation, variant, tier, and matrix gates |
| Integration stage | N/A locally | Runs in integration CI |
| Tested tree equals reviewed head | ✅ PASS | The diff `ed9410edc..HEAD` lists 12 paths, all inside the feature folder |

### 2.6 Summarize and Document

| Requirement | Status | Evidence |
|---|---|---|
| Changes recorded | ✅ PASS | One commit per task, task checks, two gate records, final records |
| Requirement changes | ✅ PASS | `spec.md` 0.3 replaces planned names by delivered names and adds the replay, readiness, and ordering rules. The branch weakens no criterion |
| Process-reduction ledger | N/A | The diff reduces no evidence, plan task, gate, or review process |
| Documentation surface | N/A | `docs/documentation-estate/docs-profile.json` is absent on the branch head |
| Workflow green-run rule | N/A | No workflow, action, or benchmark path changed |
| Push-down manifest | N/A | No `.push-down-manifest.json` changed |

---

## 3. Language-Specific Code Change Policy Compliance

### Section 3A: PowerShell Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Formatter and analyzer | ✅ PASS | 0 findings, dot folders included |
| Suppressions | ✅ PASS | None added |
| Advanced functions and seams | ✅ PASS | `CmdletBinding`, typed parameters, `OutputType`, injectable profile resolver |
| Error handling | ✅ PASS | Every evaluation error of a UX agent call gives a denial; the inner `catch` of the store-root function returns null, which the callers turn into a denial |
| Change budget | ✅ PASS | The change is on the epic route |

### Section 3B: Python Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Black, Ruff, Pyright | ✅ PASS | 0 findings |
| Typing and suppressions | ✅ PASS | New tests are annotated; no suppression added |

### Section 3C: TypeScript Code Change Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Prettier, ESLint, tsc | ✅ PASS | 0 findings |
| Typing and suppressions | ✅ PASS | The area union gains one member; the switch keeps its failing default; no suppression added |
| Dependencies | ✅ PASS | No `package.json` or lock file change |

### Section 3D: Configuration Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| Pack manifests | ✅ PASS | The three manifests list the new files; the libraries that the hook imports are in the same Claude pack |
| Registration | ✅ PASS | One entry, last in the existing write and Bash group; no existing matrix pointer changed |

---

## 4. Language-Specific Unit Test Policy Compliance

| Requirement | Status | Evidence |
|---|---|---|
| PowerShell: Pester, `*.Tests.ps1`, mirrored location | ✅ PASS | Two new suites, six edited files |
| Python: pytest, mirrored location | ✅ PASS | Four edited files |
| TypeScript: Jest, mirrored location | ✅ PASS | Three edited files |
| Changed expectations justified | ✅ PASS | The order assertion of the #1327 suite still fixes both positions; the routed-file count moves from 98 to 116, which is 3 families times 6 files |

---

## 5. Test Coverage Detail

| File | Line | Branch |
|---|---|---|
| `.claude/hooks/enforce-ux-agent-write-scope.ps1` | 100.00% (84 of 84) | not measured by Pester |
| `.claude/lib/codex-routing/CodexDeployment.psm1` | 100.00% (68 of 68) | not measured by Pester |
| `scripts/dev_tools/resolve_codex_deployment.py` | 100.00% (83 of 83) | 100.00% (18 of 18) |
| `scripts/dev_tools/generate_codex_agent_variants.py` | 95.28% (121 of 127) | 90.91% (40 of 44) |
| `write-scopes.ts` | 100.00% (269 of 269) | 100.00% (26 of 26) |
| `orchestrator-state-codex-model-routing.ts` | 95.73% (471 of 492) | 94.35% (117 of 124) |

Verdicts: PowerShell PASS, Python PASS, TypeScript PASS.

## 6. Test Execution Metrics

| Suite | Passed | Failed | Skipped | Duration |
|---|---|---|---|---|
| Pester, full | 44324 | 0 | 13 | 451 s |
| pytest, full | 18118 | 0 | 7 | 136 s |
| Jest extension, full | 7928 | 0 | 1 | 42 s |
| Jest, three changed files (this review) | 90 | 0 | 0 | 1 s |

## 7. Code Quality Checks

| Check | Result | Source |
|---|---|---|
| PoshQC format, PSScriptAnalyzer, leak scan | 0 failures | `qa-gates/final-qc.static.powershell.2027-01-02T08-21.md` |
| Black, Ruff, Pyright, tier check, variant check | 0 findings | `qa-gates/final-qc.static.python.2027-01-02T08-21.md` |
| Prettier, ESLint, tsc | 0 findings | `qa-gates/final-qc.static.typescript.2027-01-02T08-21.md` |
| Harness generation check | no drift | `qa-gates/final-qc.static.powershell.2027-01-02T08-21.md` |

---

## CI Cross-check

This fast-mode epic child opens no pull request and has no child CI run, so no CI result exists for this head. The rows are claims from the committed local evidence, summarized in `qa-gates/local-final-qc.2027-01-02T08-23.md`. Integration CI verifies them after the merge. `Enforce Python coverage thresholds` has no CI result for this head; the Python total comes from the full-suite final-QC artifact.

| Check | Claimed outcome | Claimed figure | Head | Source |
|-------|-----------------|----------------|------|--------|
| `poshqc / PowerShell QC static` | pass | 0 findings, 0 leak-scan failures | `93046839de58e1340dbcc6d9c4ee3b7fbef8380c` | `qa-gates/final-qc.static.powershell.2027-01-02T08-21.md` |
| `poshqc / PowerShell QC` | pass | 97.31% line, 0 failed of 44337 | `93046839de58e1340dbcc6d9c4ee3b7fbef8380c` | `qa-gates/final-qc.pester.2027-01-02T08-21.md` |
| `poshqc / PowerShell hook suites (Linux)` | pass | 0 failed in the hook suites of the full run | `93046839de58e1340dbcc6d9c4ee3b7fbef8380c` | `qa-gates/final-qc.pester.2027-01-02T08-21.md` |
| `quality-checks7 / Python 3.13 static` | pass | 0 findings | `93046839de58e1340dbcc6d9c4ee3b7fbef8380c` | `qa-gates/final-qc.static.python.2027-01-02T08-21.md` |
| `quality-checks7 / Code Quality & Tests (3.13)` | pass | 98.04% line, 95.60% branch | `93046839de58e1340dbcc6d9c4ee3b7fbef8380c` | `qa-gates/final-qc.pytest.2027-01-02T08-21.md` |
| `drm-harness-extension-tests / drm-harness Extension Tests` (static and Jest) | pass | 97.79% line, 95.41% branch | `93046839de58e1340dbcc6d9c4ee3b7fbef8380c` | `qa-gates/final-qc.static.typescript.2027-01-02T08-21.md`, `qa-gates/final-qc.jest-extension.2027-01-02T08-21.md` |

---

## 8. Gaps and Exceptions

### Identified Gaps

- F1 to F5 (non-blocking): see `code-review.2027-01-02T08-31.md`.
- Three criteria of `spec.md` and two of `user-story.md` are pending integration CI.
- No live session was run. An isolated subagent runs the hook scripts of the default branch, so the hook limits such an agent only after the integration pull request is merged. The full UX-01 to UX-16 run belongs to the wave-3 child.
- The commit step of the durable records (D13) is an open epic decision, which `spec.md` states under `## Open Question`.
- Not probed: Windows path handling of the hook beyond one drive-letter case, and the capture command with a real browser.

### Approved Exceptions

None granted by this review.

### Removed/Skipped Tests

None. Skipped counts equal the Phase 0 baselines (13 Pester, 7 pytest, 1 Jest).

## 9. Summary of Changes

Four skills in four copies each, three Claude agents, 18 Codex agent files with bundle copies, one Claude hook with its registration, three agent families in every routing authority, 30 parity-matrix entries, three pack manifests, one TypeScript write-scope area, two statements of the execution-environment brief, two new Pester suites, and extended routing tests in three languages.

## 10. Compliance Verdict

### Overall Status: ✅ COMPLIANT, with recorded non-blocking observations

| Area | Result |
|---|---|
| General code change policy | PASS |
| General unit test policy | PASS |
| PowerShell, Python, TypeScript policies | PASS |
| Coverage, all languages | PASS |
| File size | PASS, no Warning |
| Evidence locations | PASS |
| Distribution and parity | PASS |

### Recommendation

Verdict: PASS. The branch is ready for the merge into the integration branch. The five CI-dependent criteria stay pending until integration CI has run.

## Appendix A: Test Inventory

- New: `enforce-ux-agent-write-scope.Tests.ps1` (86 tests), `ux-skills-and-agents-contract.Tests.ps1` (385 tests).
- Edited Pester files: `ux-hooks.Registration`, `hook-dependency-failure.Claude`, `cleanup-merged-worktrees-workflow.EndToEnd`, `PreToolUseDispatch.ParityCorpus.Claude`, `CodexDeployment.Parity`, `Resolve-DelegationModel`.
- Edited pytest files: `test_codex_agent_role_schema.py`, `test_codex_full_migration_inventory.py`, `test_resolve_codex_deployment.py`, `test_resolve_delegation_model.py`.
- Edited Jest files: `write-scopes.contract.test.ts`, `write-scopes.test.ts`, `orchestrator-state-codex-model-routing.test.ts`.

## Appendix B: Toolchain Commands Reference

```text
git diff --stat 128a6b992..HEAD ; git diff --shortstat 128a6b992..HEAD -- . ':!.dev' ; git diff --stat ed9410edc..HEAD
python3 -I SCRATCH/review/check.py          # inventory names, JUnit, coverage files, line counts, mirrors, matrix
nice -n 15 pwsh -NoProfile -File SCRATCH/review/probe.ps1    # hook decisions, in memory
nice -n 15 pwsh -NoProfile -File SCRATCH/review/flow.ps1     # approval procedure, in memory
sh SCRATCH/review/more.sh                   # evidence locations, ux-state validation, five dispatcher calls
env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh jest extensions/drm-harness/test/lib/development-docs/write-scopes extensions/drm-harness/test/lib/validate/orchestrator-state-codex-model-routing --coverage
```

No command of this review was refused by a hook.

### Hook probes

Synthetic root `/fixture/repository`, synthetic profile `/fixture/profile`. 36 calls of `Invoke-UxAgentWriteScopeDecision`.

| Group | Calls | Result |
|---|---|---|
| Bash text with a visible protected path: attached and appending redirection, long option value, `..` and `.` segments, a list separator, `$HOME`, `~/`, a part in quotes | 10 | Denied by U4 in each |
| Bash text with a protected path in another literal spelling | 8 | No denial: a final dot after the folder name, a backslash inside a name (2), `ux-state.jso?`, `artifacts/orchestration/{ux-state.json,b}`, a directory change followed by `ux-state.json` or by `approvals/G1-1.json`, and `git -C .dev/ux/w checkout approvals/G1-1.json` (F1) |
| Bash text that must pass: the capture command with one and with two sources, a look-alike folder | 3 | No output |
| File target that is protected: parent-relative store path, `~/` store path, run state relative to its own folder, a path through the working-directory link of the process file system | 4 | Denied by U3 in each |
| Store path through the root link of the process file system | 1 | No denial for `ux-designer` (F3) |
| Designer and facilitator writes of their own material | 2 | No output |
| Reviewer writes outside the findings path: memory folder, `~/`, a leading `./`, the folder itself, a slug named `approvals` | 5 | Denied by U2 or U3 in each |
| Reviewer writes inside the findings path: absolute, and absolute with backslashes | 2 | No output |
| Reviewer write inside the findings path while the working directory is a subfolder | 1 | Denied by U2 (F4) |

Dispatcher calls: a reviewer finding, a designer HTML file, the capture command, and the facilitator brief were allowed; a reviewer memory edit was denied with rule U2.

### Approval procedure

The JSON template of `### Start` was filled with synthetic values, and each step of `## Readiness` and `## Approval Recording` was executed against an in-memory file table and an in-memory receipt store.

| Step | Result |
|---|---|
| G1, G2, G3, G4: readiness, lookup before the receipt, lookup after it, record check at record time, lookup with the used hash | `Ready` true, `Missing`, `Found`, `Valid` true, `Replayed`, for each gate |
| Start template and final run state in the `ux-state` validator | valid, exit 0 for both |
| Resumption report with four approved gates | no stale gate, four valid decisions |
| Changed input tag of G2 and an unlisted path | G2, G3, and G4 reopened; the path is a correction |
| Changed evidence file of G2 | G2 stale, the file listed as changed |
