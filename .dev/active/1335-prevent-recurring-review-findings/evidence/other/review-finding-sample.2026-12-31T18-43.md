# Blind sample of review findings

- Seed: 13350
- Size: 40

## S1

- Source: completed/0305-enforce-model-selection-routing/remediation-inputs.2026-07-04T14-34.md
- Title: BLOCKING-2: TypeScript coverage artifact absent (coverage verification not satisfiable)

~~~
### BLOCKING-2: TypeScript coverage artifact absent (coverage verification not satisfiable)

- **Severity:** Blocking
- **Scope:** `extensions/drm-copilot` TypeScript project (changed production files include `src/lib/validate/orchestrator-state-core.ts` +113, `src/repo-automation-service.ts`, `src/lib/validate/orchestration-artifacts.ts`, `src/lib/validate/validate-orchestration-service-call.ts`, `src/mcp-*.ts`).
- **Policy:** Coverage verification is mandatory for every language with changed files (feature-review Coverage Verification; `quality-tiers.md` uniform 85% line / 75% branch; workflow remediation trigger "coverage artifact absent for any language that has changed files").
- **Detail:** No TypeScript coverage artifact exists. Expected `coverage/lcov.info` (or `extensions/drm-copilot/coverage/`) is absent. The extension `package.json` defines only `test` and `test:unit` (both `node run-jest.cjs`); there is no `test:coverage` script and no Jest `collectCoverage`/`coverageThreshold`/lcov reporter configuration. The TS QA evidence (`evidence/qa-gates/typescript-qa.md`) reports format/lint/type/test results only — no coverage numbers. Consequently, changed-line coverage on the new TS logic cannot be measured or verified against the thresholds.
- **Evidence:** artifact search returned ABSENT for `coverage/lcov.info` and `extensions/drm-copilot/coverage/*`; `grep coverage extensions/drm-copilot/package.json` returned no coverage script; `evidence/qa-gates/typescript-qa.md` contains no coverage section.
- **Required remediation:** Wire a Jest coverage script (e.g., `test:coverage` with `--coverage --coverageReporters=lcov`) and a coverage configuration for the extension, run it, and produce the coverage artifact. Confirm ≥85% line and ≥75% branch on the changed TypeScript code (and no regression on changed lines), and record the numeric result in the feature evidence. If any changed TS file falls below threshold, add tests to close the gap.
~~~

## S2

- Source: active/1254-drm-harness-release-and-deprecation/remediation-inputs.2026-12-06T14-47.md
- Title: R1 - Modified release workflows have no green run on the reviewed head (PA-1, code-review Blocker row)

~~~
### R1 - Modified release workflows have no green run on the reviewed head (PA-1, code-review Blocker row)

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: The awaited runs are the pull_request runs of publish-extension.yml, publish-mcp-npm.yml, and verify-published-releases.yml and the CI workflow run on the integration pull request into main; under child_ci integration_only no child pull request exists, so no change on this branch can produce them.
Finding-Scope: contained

**Problem.** The rule requires a run of each affected workflow whose conclusion is success on the branch head, or on a qualifying predecessor head. The latest runs of `publish-extension.yml` and `publish-mcp-npm.yml` are the tag pushes of `v2.0.4` and `mcp-server-v2.0.4` at 2026-12-06T00:09Z, which precede every branch commit; `verify-published-releases.yml` has only scheduled runs on `main`. The coordinator-dispatched `CI` run 47661901917 on head `6082967994cb416b04a4c331604405644e25a2d9` is a different workflow and, at review time, was in progress with failed jobs (`root-typescript-tests`, `drm-copilot-extension-tests`, `quality-checks7` Python shard 2 and 3.12). Those failures are in files owned by other rename surfaces and are not attributable to this branch (policy audit PA-N1), but the run cannot serve as green-run evidence.

**Green-run evidence that clears the finding.**

1. On the integration pull request into `main`, a successful `pull_request` run of each of `publish-extension.yml`, `publish-mcp-npm.yml`, and `verify-published-releases.yml` whose head contains this branch's commits.
2. A successful `CI` run on the same integration head.
3. The orchestrator's S9 CI green gate remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE.

**Do not do.**

- Do not dispatch or run any publish workflow, push a tag, publish, deprecate, or change a token or policy to produce a run (decision D2, epic decision P5).
- Do not change production or test code; no defect was found.
- Do not check off spec item 15 or user-story item 8 until the integration pull request runs are green.
- Do not edit policy documents under `.claude/rules/` or `.github/instructions/`, and do not edit any hook.
~~~

## S3

- Source: completed/0599-remove-remaining-python-invocations/remediation-inputs.2026-08-30T17-17.md
- Title: R-1 — REQUIRED — undeclared parity divergence on a newline-bearing `--edges` value

~~~
## R-1 — REQUIRED — undeclared parity divergence on a newline-bearing `--edges` value

- **Cross-reference:** policy-audit PA-1, code-review CR-1, feature-audit "Gap Against the
  Feature's Own Claim".
- **Severity:** Major. Remediation required before this feature is treated as closed.
- **Blocks merge:** No, on its own. The defect is in documentation completeness and test
  coverage, not in a shipped capability, and the diagnostic is advisory-only.
~~~

## S4

- Source: completed/0173-publish-mcp-server-to-npm/remediation-inputs.2026-05-07T03-30.md
- Title: Fix 1 — Add `cwd` to README.md MCP client configuration snippet

~~~
### Fix 1 — Add `cwd` to README.md MCP client configuration snippet

**File:** `packages/mcp-server/README.md`  
**Section:** MCP Client Configuration  
**Severity:** Major  
**AC blocked:** AC6

**Problem:**  
The MCP client configuration JSON snippet in the README.md does not include a `cwd` field. The spec (`spec.md` API/CLI Surface section, lines 78–87) and user-story (`user-story.md` Scenario: First-Time Setup, lines 34–41) both specify that the published snippet must include `"cwd": "/absolute/path/to/destination/workspace"`. Without this field, consumers following the documented configuration will not set `cwd`, and workspace-relative MCP tool calls will resolve against the wrong directory.

**Expected behavior after fix:**  
The MCP client configuration JSON block in `packages/mcp-server/README.md` must include all three fields: `command`, `args`, and `cwd`. The `cwd` value should be a placeholder (e.g., `"/absolute/path/to/your/workspace"`) with a prose note immediately following or within the block explaining that the value must be set to the consumer's target workspace root.

**Verification command:**  
```
grep -F '"cwd"' packages/mcp-server/README.md
```
Exit code must be 0.

**Canonical reference:**  
`spec.md` lines 78–87 (API/CLI Surface):
```json
{
  "mcpServers": {
    "drm-copilot": {
      "command": "npx",
      "args": ["-y", "@danmoisan/drm-copilot-mcp"],
      "cwd": "/absolute/path/to/destination/workspace"
    }
  }
}
```

---
~~~

## S5

- Source: archive/0953-pester-profiler-coverage/remediation-inputs.2026-10-16T10-17.md
- Title: PA-3 - Bash coverage artifact absent for the two changed shell scripts

~~~
### PA-3 - Bash coverage artifact absent for the two changed shell scripts

- Severity: Blocking
- Remediability: awaiting_ci
- Remediability-Evidence: `ci.yml` calls `_shell-coverage.yml` on every PR and uploads the `shell-coverage` kcov artifact; no kcov run exists for this head and `artifacts/pester/kcov/` is absent locally.
- Action at S9: confirm the `shell-coverage` artifact reports repo-wide bash line coverage at or above 85%. The two changed scripts (`.devcontainer/post-create.sh`, `.github/codex/codex-web-setup.sh`) are outside the kcov include roots, so per-file figures will not appear; see PA-N4.
~~~

## S6

- Source: completed/portable-orchestrator-state-preflight/remediation-inputs.2026-07-06T10-56.md
- Title: R-1 — File exceeds the 500-line hard limit

~~~
### R-1 — File exceeds the 500-line hard limit

- **Severity:** Blocking
- **Policy:** `.claude/rules/general-code-change.md` — File Size Limit ("No production code, test code, or reusable script file may exceed 500 lines").
- **File:** `.claude/hooks/enforce-pr-author-skill.ps1`
- **Observed:** 553 lines. Baseline (`75eac1a`) was 508 lines (already over the limit); this change added net +45 lines (numstat `50 5`), worsening the overage.
- **Required action:** Reduce the file below 500 lines. Recommended approach that also resolves R-2: extract the shared capability-detection probe `Test-PythonOrchestratorValidatorAvailable` (and, if further reduction is needed, the preflight helper block) into `.claude/lib/orchestrator-state/OrchestratorState.psm1` (or a small shared lib module) and import it in the hook. The extracted module must remain listed in `core.json` so push-down still ships it.
- **Constraints:** Preserve the injectable `$Invoker` seam, the fail-closed contract, and the exact block-reason string `ORCHESTRATOR_STATE_PREFLIGHT_FAILED`. Re-run the PowerShell toolchain (format → analyze → Pester with coverage) and confirm no coverage regression on the changed files.
- **Acceptance criterion affected:** AC7 (feature-review clean of blocking findings) — currently FAIL.
~~~

## S7

- Source: archive/0896-subagentstop-envelope-feature-review-coverage/remediation-inputs.2026-10-12T11-25.md
- Title: R-1 (PA-1): Python coverage artifact absent for a language with changed files

~~~
### R-1 (PA-1): Python coverage artifact absent for a language with changed files

- Severity: Blocking (FAIL)
- Remediability: autonomous
- Finding: the branch changes one Python file, `tests/scripts/dev_tools/test_push_down_issue_824_follow_ups.py` (test-only; no Python production file changed). `artifacts/python/lcov.info` does not exist in the worktree, and no Python coverage measurement (baseline or post-change) is recorded under `docs/features/active/subagentstop-envelope-feature-review-coverage-896/evidence/`. The coverage rule requires an explicit PASS or FAIL backed by a coverage artifact for every language with changed files.
- Expected result after remediation:
  1. A Python coverage run on the branch head produces `artifacts/python/lcov.info` through the repository configuration (`poetry run pytest --cov`).
  2. An evidence file `docs/features/active/subagentstop-envelope-feature-review-coverage-896/evidence/qa-gates/python-coverage.<timestamp>.md` records the command, exit code, repo-wide Python line and branch percentages, and the pass/fail counts.
  3. A baseline Python figure is recorded for comparison: either a run on `origin/epic/subagentstop-envelope-integration` production files recorded under `evidence/baseline/python-coverage.<timestamp>.md`, or a statement with `git diff --name-only origin/epic/subagentstop-envelope-integration...HEAD -- '*.py'` output showing that only the test file changed, so the production denominator is unchanged.
  4. Repo-wide Python line coverage is >= 85% and branch coverage is >= 75%; any figure below a threshold is reported as FAIL, not suppressed.
- Verification commands:
  - `poetry run pytest --cov` (full suite; repository coverage configuration writes `artifacts/python/lcov.info`).
  - Parse LF/LH and BRF/BRH totals from `artifacts/python/lcov.info` and record the percentages.
  - `poetry run python scripts/dev_tools/validate_evidence_locations.py --root .` (exit 0).
- Files expected to change: evidence files only, under the feature folder's `evidence/`. No production or test code change is required.
~~~

## S8

- Source: active/1272-privacy-followups/remediation-inputs.2026-12-05T07-21.md
- Title: F3 - PD5 NFC step depends on each runtime's Unicode normalization data

~~~
### F3 - PD5 NFC step depends on each runtime's Unicode normalization data

Severity: Blocking

Files: `extensions/drm-copilot/src/lib/push-down/push-down-privacy-guard.ts` (`normalizePrivacyComparableText`, the `trimmed.normalize("NFC")` call), `scripts/ci/PushDownPrivacyScan.psm1` (`ConvertTo-PushDownPrivacyComparableText`, the `Normalize(FormC)` call), `config/push-down-privacy-patterns.json` (PD5 `normalization` text), `tests/fixtures/push-down-privacy/vectors.json`.

Defect: cycle 1 removed the runtime dependence of the lowering, but NFC still uses the runtime's normalization data. Node 26.13.0 (Unicode 17.0) and .NET 10.0.15 on the review host disagree for characters added in Unicode 16 and 17. Node composes 22 code points from their NFD sequences and .NET leaves them decomposed: U+105C9, U+105E4 (Todhri); U+11383, U+11385, U+1138E, U+11391, U+113C5, U+113C7, U+113C8 (Tulu-Tigalari); U+16121 to U+16128 (Gurung Khema); U+16D68 to U+16D6A (Kirat Rai). The runtimes also order combining marks with combining classes added in Unicode 16 and 17 differently (U+0897 to U+089B, U+1AC1 to U+1ADD, U+1E5EE, U+1E5EF). Reproduction through the shipped functions: name `Example ` U+105C9 `x`, text `written by example ` U+105D2 U+0307 `x`; TypeScript returns PD5, PowerShell returns no finding. The same split occurs for name `Example ` U+16D68 `x` against text `written by example ` U+16D67 U+16D67 `x`. The ASCII control gives PD5 in both. The previous review's NFC sweep passed single code points only, so it could not see composition or reordering differences. The extension's own result also depends on the Node or Electron version that hosts it.

Required fix (recommended option first):
1. Skip NFC in both guards for text holding any code point from a pinned list of code points whose canonical decomposition, composition, or combining class was added after a stated baseline Unicode version (for example 15.0). Generate the list with the existing TypeScript generator under the same version pin, store it in the tracked data file or beside it, validate it in both parsers, and extend `NFC_SKIPPED` and `Test-PushDownPrivacyNfcSkipped` to use it. Keep the generator out of Python.
2. Alternative: pin the Unicode 17.0 canonical data (decompositions, combining classes, composition exclusions) and implement NFC from it in both guards.
3. Alternative, if the owner chooses to keep runtime NFC data: record that decision in the feature folder, and narrow the PD5 `normalization` text, the module and TSDoc text, and the spec's expected result 3 to text whose normalization data both runtimes share.
4. In every option, add to the shared corpus a normalization vector and a PD5 vector with a Unicode 16 composition (for example U+105D2 U+0307 against U+105C9) and one with a reordered Unicode 16 or 17 mark, run by both suites, and record a fail-before for the PowerShell suite. Update the config `normalization` text, the module help, and the TSDoc. Re-run the task checks and one remediation gate over the selection.

Remediability: autonomous
Remediability-Evidence: every option is a change on this branch with no external service, and the run's autonomous mode allows the executor to take the recommended option and record the decision.
Finding-Scope: design
~~~

## S9

- Source: active/1001-merge-gate-epic-mode-string-false-treated-as-true/remediation-inputs.2026-10-31T06-56.md
- Title: F1 (PA-1) - Repo-wide PowerShell line coverage not established from a full-suite run

~~~
### F1 (PA-1) - Repo-wide PowerShell line coverage not established from a full-suite run

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: Closing the item needs only a local full-suite Pester run with coverage in this worktree and one evidence file; no source change, external system, policy decision, or CI run is involved.

Policy: `.claude/rules/general-unit-test.md` Coverage Requirements (repo-wide line coverage at or above 85%; root `CLAUDE.md` states no threshold, so the default governs) and the feature-review coverage verification procedure.

Current state: the only PowerShell coverage artifact, `artifacts/pester/powershell-coverage.xml` (report generated 2026-10-31 06:30:44), was produced by `Invoke-PoshQCTest -ScanFolders tests/scripts/claude-hooks`. Its report-level LINE counter is 10717 covered / 11598 missed = 48.03% across the full `config/poshqc-coverage.json` population (22315 lines). The fresh full `tests/scripts` run (`evidence/regression-testing/single-process-tests-scripts.2026-10-31T06-50.md`) ran without coverage, so no repo-wide figure from the full suite is recorded.

Fix:
1. On the current head, run `Import-Module ./scripts/powershell/PoshQC/PoshQC.psd1; Invoke-PoshQCTest -Root <worktree> -ScanFolders tests/scripts` with coverage enabled (the default PoshQC coverage configuration from `config/poshqc-coverage.json`; do not edit it).
2. Read the report-level LINE counter and the per-file LINE counters of `.claude/hooks/enforce-epic-merge-gate.ps1`, `.claude/hooks/enforce-pr-author-skill.epic-base-branch.ps1`, and `.claude/hooks/enforce-model-routing-receipt.ps1` from the regenerated `artifacts/pester/powershell-coverage.xml`, and the JUnit totals from `artifacts/pester/pester-junit.xml`.
3. Write `<FEATURE>/evidence/qa-gates/pester-coverage-full.<UTC timestamp>.md` with `Timestamp`, `Command`, `EXIT_CODE`, the JUnit totals, the repo-wide covered/missed/percent, the three per-file figures, and an `Output Summary`. Use repository-relative paths only.
4. Leave `artifacts/pester/powershell-coverage.xml` in place as the full-suite artifact for the re-review.

Verification:
- The run reports 0 failures.
- Repo-wide PowerShell line coverage is at or above 85%. If it is below 85%, record the figure and the per-file list of the largest uncovered files, and report it; do not add coverage exclusions.
- The three hooks remain at 100.00%, 93.55%, and 96.43% (or higher).
~~~

## S10

- Source: completed/0362-legacy-discovery-init-templates/remediation-inputs.2026-07-18T13-00.md
- Title: R2 — Domain-profile template does not parse under the real, already-merged feature-#360 loader

~~~
### R2 — Domain-profile template does not parse under the real, already-merged feature-#360 loader

- **Root cause:** the template (`docs/discovery/templates/domain-profile/domain-profile.yaml`) was authored as a flat `key: value` document based on the plan's premise that feature 9001's parser decision was "unresolved." Feature 9001 (#360) had already been merged into this feature's own merge-base with a concrete, nested, nested-dataclass loader (`scripts/dev_tools/discovery/domain_profile.py`) before this feature's plan was authored.
- **Evidence:** `parse_domain_profile_text` against the template's text raises `DomainProfileError: 8 profile error(s)` — unknown top-level keys `legacy_source_path`/`target_path`/`artifact_output_dir`; missing required `profile_version`/`legacy_source`/`target`/`artifacts`; `technology_stack` present as a string where the loader requires a mapping with a `legacy` list.
- **Required fix:** rewrite the template to the real nested shape:
  ```yaml
  profile_version: 1
  legacy_source:
    root: "<legacy-source-path>"
  target:
    root: "<target-path>"
  technology_stack:
    legacy:
      - "<technology-stack>"
  artifacts:
    root: "<artifact-output-dir>"
  ```
  (illustrative; confirm exact optional fields against `domain_profile_models.py` before finalizing). Add a unit test that calls the real `parse_domain_profile_text` against the rendered template output and asserts it succeeds — this closes the gap that let the divergence go undetected (no existing test exercises the real loader against this feature's template).
- **Verification after fix:** `poetry run python -c "from scripts.dev_tools.discovery.domain_profile import parse_domain_profile_text; from pathlib import Path; parse_domain_profile_text(Path('docs/discovery/templates/domain-profile/domain-profile.yaml').read_text())"` must not raise.
~~~

## S11

- Source: active/1024-docs-reference-generator/remediation-inputs.2026-11-04T14-03.md
- Title: F2 - CI-dependent acceptance criterion AC-27 unchecked

~~~
### F2 - CI-dependent acceptance criterion AC-27 unchecked

- Severity: Blocking
- Remediability: awaiting_ci
- Remediability-Evidence: Awaited workflow `.github/workflows/ci.yml`, checks `poshqc / PowerShell QC`, `poshqc / PowerShell QC static` and `quality-checks7 / Code Quality & Tests (3.11)`, `(3.12)`, `(3.13)` for the PR head; no pull request exists for head `5eda92c12` (`gh pr list` returns none). The reviewer Pester run reports 1373 of 1373 and the push-down pytest 34 of 34; only CI on the PR head can satisfy the criterion.
- Criteria: `spec.md` line 828 (AC-27).
- Evidence: `evidence/qa-gates/ci-pending.2026-11-04T04-33.md`; `evidence/qa-gates/pester-final.2026-11-04T04-00.md`.
- Required change: no code change. Open the PR into the epic integration branch (dispatch `ci.yml` manually if no checks start, since it triggers only on PRs into `main` or `development`). The item's own orchestrator run checks off AC-27 at S9 after a green conclusion, together with AC-24 and US-17 from F1, then re-runs the CI gate on the new head.
~~~

## S12

- Source: completed/0191-bump-and-publish-task/remediation-inputs.2026-06-17T00-18.md
- Title: F1 — BLOCKING: satisfy `modified-workflow-needs-green-run`

~~~
### F1 — BLOCKING: satisfy `modified-workflow-needs-green-run`

- **File / path:** `.github/workflows/publish-mcp-npm.yml`
- **Finding:** The branch diff modifies a path under `.github/workflows/**`. The `modified-workflow-needs-green-run` policy (`.claude/skills/feature-review-workflow/SKILL.md`) requires evidence of a green workflow run whose head SHA equals the current branch head before merge. No such evidence exists; the branch head is not pushed to any remote (`git branch -r --contains 62e7f29` returns empty), so no PR-context or `workflow_dispatch` run against the head can be present.
- **Expected behavior:** A green workflow run against branch head `62e7f29...` (or the head SHA current at remediation time) is recorded as remediation evidence. A green `workflow_dispatch` run against the branch head satisfies the rule, addressing the chicken-and-egg case where the tag-triggered publish workflow cannot run in PR context.
- **Required actions:**
  1. Push branch `feature/bump-and-publish-task-191` to origin.
  2. Trigger or obtain a green run of the affected workflow against the branch head. Because `publish-mcp-npm.yml` triggers only on `push` of `mcp-server-v*` tags, either (a) add a `workflow_dispatch` trigger for verification and run it against the branch head, or (b) obtain an equivalent green run exercising the changed steps (provenance publish path / id-token permission) against the head SHA.
  3. Record the run in remediation evidence under `<FEATURE>/evidence/qa-gates/` including the workflow name, head SHA, run URL, and `conclusion: success`.
- **Verification commands / checks:**
  - `actionlint .github/workflows/publish-mcp-npm.yml` (must remain EXIT 0).
  - Confirm recorded green-run evidence head SHA matches the branch head reported by `git rev-parse HEAD`.
- **Validator:** `scripts/feature-review/Test-ModifiedWorkflowNeedsGreenRun.ps1` implements the trigger-path and evidence-presence logic; the green-run evidence must make this validator pass.
~~~

## S13

- Source: completed/0367-legacy-discovery-skills/remediation-inputs.2026-07-18T21-40.md
- Title: Finding (Blocking)

~~~
## Finding (Blocking)

The jest suite `extensions/drm-copilot/test/lib/push-down/claude-pack-manifest-completeness.test.ts`
asserts that every bundled `.claude` skill/agent/hook file is listed in at least one
`pack-manifests/*.json` `paths` array. The seven new bundled discovery skills are absent
from every pack manifest, so `missing` is non-empty and the test fails:

```
FAIL test/lib/push-down/claude-pack-manifest-completeness.test.ts
  expect(missing).toEqual([])
  + ".claude/skills/discovery-behavior-reconciliation/SKILL.md"
  + ".claude/skills/discovery-coverage-ledger/SKILL.md"
  + ".claude/skills/discovery-parity-matrix/SKILL.md"
  + ".claude/skills/discovery-repo-inventory/SKILL.md"
  + ".claude/skills/discovery-runtime-characterization/SKILL.md"
  + ".claude/skills/discovery-validate-artifacts/SKILL.md"
  + ".claude/skills/discovery-workflow/SKILL.md"
Tests: 1 failed, 1885 passed, 1886 total
```

Why the local toolchain missed it: the completeness check is a TypeScript/jest extension
test executed only in CI (`Extension Tests` workflow). The feature plan scoped the Python
toolchain and the Python push-down parity gate
(`tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py`), which verifies
`.claude/**` -> `resources/.../.claude/**` byte-parity but does NOT verify pack-manifest
registration. Both checks are required; only the Python one was in local scope.
~~~

## S14

- Source: active/1050-push-down-ci-workflows-per-ecosystem-pack/remediation-inputs.2026-11-19T14-16.md
- Title: CI-1 — harness-python.yml coverage threshold step cannot parse the coverage.py JSON report

~~~
### CI-1 — harness-python.yml coverage threshold step cannot parse the coverage.py JSON report

- Severity: Blocking
- Remediability: autonomous
- Finding-Scope: contained
- Failing check: `Python / Python QC`, step `Check coverage thresholds`
- Failing job URL: https://github.com/drmoisan/drm-copilot/actions/runs/44541154665
- Evidence: Black, Ruff, Pyright and pytest passed (3 passed) and the JSON report was written; the next step failed with `ConvertFrom-Json: The provided JSON includes a property whose name is an empty string, this is only supported using the -AsHashTable switch.` The coverage.py JSON report of the installed coverage 7.17.3 carries an empty-string key (per-file region maps), so the inline `pwsh` step in `.github/workflows/harness-python.yml` (and its byte-identical bundle copy `extensions/drm-copilot/resources/ci-workflows/workflows/harness-python.yml`) fails in every destination whose report carries such a key.
- Required change: parse the report with `ConvertFrom-Json -AsHashtable` and read the totals through hashtable access (`totals`, `num_statements`, `covered_lines`, `num_branches`, `covered_branches`), keeping the threshold logic, messages, and exit behavior; keep the bundle copy byte-identical; add a contract assertion in `extensions/drm-copilot/test/lib/push-down/push-down-ci-contract.test.ts` (or its helper) that the Python harness threshold step uses `-AsHashtable`, with a negative in-memory variant that omits it; run actionlint 1.7.12 over the four harness workflows.
- Classification: proportionate (no acceptance criterion, public interface, or file-inventory change beyond files already in the branch diff plus their tests and mirrors).
~~~

## S15

- Source: active/1013-parallel-scheduling-balance-speed-against-integration-cost/remediation-inputs.2026-10-31T17-21.md
- Title: F-1 BLOCKING: TypeScript coverage artifact absent

~~~
### F-1 BLOCKING: TypeScript coverage artifact absent

Remediability: autonomous
Remediability-Evidence: The fix is to run the existing repository coverage script and record its output; it needs no external system, policy decision, or human input.

- Policy: mandatory coverage verification for every language with changed files on the branch (`.claude/rules/general-unit-test.md`; feature-review coverage procedure).
- Observation: four TypeScript test files changed (`extensions/drm-copilot/test/lib/push-down/blast-radius-default-tolerance.test.ts`, `blast-radius-derive-tolerance-keys.test.ts`, `config-carriage.test-helpers.ts`, `extensions/drm-copilot/test/lib/validate/parallel-state-tolerated-edge-fields.test.ts`). `coverage/lcov.info` and `extensions/drm-copilot/coverage/lcov.info` do not exist; `evidence/qa-gates/typescript.2026-10-31T16-01.md` shows every Jest run omitted `--coverage`.
- Expected behavior: a TypeScript coverage artifact exists at `coverage/lcov.info`, and repository-wide TypeScript coverage is line >= 85% and branch >= 75%.
- Fix:
  1. Run `npm run test:unit:coverage` at the repository root (produces `coverage/lcov.info`). If the extension package is measured separately, also run its Jest with `--coverage` (`extensions/drm-copilot/coverage/lcov.info`).
  2. Parse LF/LH and BRF/BRH totals and record them in `docs/features/active/2026-10-30-parallel-scheduling-balance-speed-against-integration-cost-1013/evidence/qa-gates/typescript-coverage.<timestamp>.md` with Command, EXIT_CODE, and Output Summary.
  3. If either figure is below threshold, stop and report; do not lower thresholds or add exclusions.
- Verification: `coverage/lcov.info` exists; the evidence file records line >= 85% and branch >= 75%.
~~~

## S16

- Source: archive/0776-blast-radius-overlap-perf/remediation-inputs.2026-09-29T20-15.md
- Title: F-1 — Severity: Blocking — AC-2 timing threshold not met

~~~
### F-1 — Severity: Blocking — AC-2 timing threshold not met

- Evidence: `evidence/qa-gates/timing-comparison.2026-09-29T19-50.md` records `RATIO=2.60` against the plan's threshold of 4.00.
- Baseline median (P0-T10): 213.12 s (runs 214.04, 213.12, 213.02).
- Post-change median (P2-T5): 82.05 s (runs 82.05, 82.86, 69.8). The threshold requires a median of 53.28 s or less.
~~~

## S17

- Source: active/1074-ci-single-required-gate-docs-only-skip/remediation-inputs.2026-11-04T16-00.md
- Title: Finding F2: PowerShell coverage cannot be re-read from the artifact at HEAD

~~~
## Finding F2: PowerShell coverage cannot be re-read from the artifact at HEAD

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: evidence/qa-gates/pester-coverage.2026-11-04T15-49.md records CiRequiredGate.psm1 at 100% (90 of 90) and Invoke-CiRequiredGate.ps1 at 90% (27 of 30) from a run after the last production commit, but artifacts/pester/powershell-coverage.xml was rewritten at 15:53 UTC by a 40-test run and now reports 0 of 90 for CiRequiredGate.psm1; no repo-wide PowerShell figure exists for the branch. The windows-latest poshqc / PowerShell QC job of the pull-request run merges shard coverage for the full population and uploads it as an artifact.

Affected files: scripts/ci/CiRequiredGate.psm1, scripts/ci/Invoke-CiRequiredGate.ps1.

Required outcome: read the per-file and repo-wide LINE counters from the merged coverage artifact of the pull-request run; confirm each new file is at or above 85% and repo-wide is at or above 85%; then check off spec.md AC-28 (line coverage per new file) at S9.
~~~

## S18

- Source: active/1286-move-mcp-package-to-dmoisan-npm-scope/remediation-inputs.2026-12-10T18-20.md
- Title: Finding R2 (code review CR-2)

~~~
## Finding R2 (code review CR-2)

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: the correction rewrites one bullet of a tracked runbook on this branch to match the existing owner step 4 text, so it needs no external dependency or owner input.
Finding-Scope: contained

- Location: release runbook, `## Ordered procedure` step 4, `Fallback` bullet.
- Observed: "the owner performs a manual first publish of the packaged extension with an interactive publisher login, then creates the policy before the next release." `### Owner step 4` creates the policy first (items 3 to 5) and uploads manually only when the step 6 extension publish fails with an authorization error; "Later releases use the policy."
- Required: the bullet states the owner step 4 order: the policy is created in this step; if the step 6 extension publish job fails with an authorization error, the owner uploads the packaged extension manually (`### Owner step 4`), and later releases use the existing policy.
~~~

## S19

- Source: completed/portable-orchestrator-state-preflight/remediation-inputs.2026-07-06T10-56.md
- Title: R-1b — Bundle snapshot not mirrored; push-down still ships the broken/old hooks (orchestrator-discovered)

~~~
### R-1b — Bundle snapshot not mirrored; push-down still ships the broken/old hooks (orchestrator-discovered)

- **Severity:** Blocking
- **Policy / contract:** `tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py::test_bundled_claude_payload_contains_all_repo_runtime_contracts` requires byte-identical parity between repo-root `.claude/**` and the bundled snapshot `extensions/drm-copilot/resources/claude-customizations/.claude/**` (agent-memory and the legacy variant subtree excepted).
- **Discovered by:** orchestrator, during R1 planning (planner Open Question #1), confirmed by running the test.
- **Observed:** This feature modified `.claude/hooks/enforce-pr-author-skill.ps1` and `.claude/hooks/validate-orchestrator-output.ps1` and added `.claude/lib/orchestrator-state/OrchestratorState.psm1` and `OrchestratorStateCompletion.psm1`, but did NOT mirror them into the bundle. The bundled `enforce-pr-author-skill.ps1` is still the old 508-line version and the new `.claude/lib/orchestrator-state/` module is absent from the bundle. `poetry run pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` FAILS (`Bundle content differs from repo for: .claude\hooks\enforce-pr-author-skill.ps1`).
- **Impact (root of the original problem):** The VS Code extension's push-down command ships from the bundled snapshot, so consumer repos (e.g. TaskMaster) would continue to receive the broken, non-portable hooks even after this fix — the feature does not achieve its purpose until the bundle is mirrored.
- **Required action:** After the R-1 file-size fix is finalized on the live `.claude/`, mirror the FINAL content of the two hooks and the two new `.claude/lib/orchestrator-state/*.psm1` modules byte-identically into `extensions/drm-copilot/resources/claude-customizations/.claude/**`. Confirm `poetry run pytest tests/scripts/dev_tools/test_push_down_claude_resource_contracts.py` passes and the PowerShell toolchain remains green.
- **Process note:** the cycle-0 feature-review scoped to PowerShell for the hook changes and did not run the Python resource-contract parity test that governs `.claude/**` changes; the re-audit must include it.
~~~

## S20

- Source: archive/0935-hook-test-isolation-737-remainder/remediation-inputs.2026-10-16T07-55.md
- Title: BLOCKING COV-1: PR CI line coverage below the baseline and below main at the same merge-base

~~~
## BLOCKING COV-1: PR CI line coverage below the baseline and below main at the same merge-base

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: CI coverage file `powershell-coverage.xml` from artifact `poshqc-test-results` of run 38868578476 (job `poshqc / PowerShell QC`, https://github.com/drmoisan/drm-copilot/actions/runs/38868578476/job/116867037235).

Observed (D-COV, root `report` LINE counter):
- PR head da4ccf4f0: covered 16395, missed 1767, total 18162, 90.27%.
- Baseline (P7-T1, main adb9aa5f0, run 38730332356): covered 16381, missed 1735, total 18116, 90.42%.
- main at the current merge-base b6be46b5e (run 38864801904): covered 16425, missed 1737, total 18162, 90.44%.

Attribution (per-file LINE diff of main-at-merge-base vs PR head): exactly one file differs.
- `.claude/lib/worktree-resolution/WorktreeResolution.psm1`: covered 142 / missed 2 on main (identical at adb9aa5f0 and b6be46b5e) versus covered 112 / missed 32 on the PR head.
- Lines recorded covered on main and uncovered on the PR head: 79, 144, 150, 247, 254, 255, 284, 318, 319, 321, 322, 323, 325, 326, 327, 328, 329, 331, 363, 376, 377, 378, 379, 382, 383, 384, 446, 453, 454, 460 (the `.git`-file branch of `Get-WorktreeResolutionGitEntryKind`, `ConvertTo-WorktreeResolutionNormalizedPath`, `Test-WorktreeResolutionRootMarker`, `Find-WorktreeResolutionRoot`, `Get-WorktreeResolutionCommonGitDirectory`, `Get-WorktreeResolutionWorktreeRoot`, `ConvertTo-WorktreeResolutionRepoRelativePath`).
- The suites that exercise these functions ran with identical testcase counts and all passed in both runs: `tests/scripts/claude-lib/worktree-resolution/WorktreeResolution.Tests.ps1` (48), `WorktreeTargetResolution.Tests.ps1` (51), `EpicScopeResolution.Tests.ps1` (24), `tests/scripts/codex-hooks/enforce-orchestration-preimplementation-gate-epic-resolution.Tests.ps1` (49), `tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Tests.ps1` (25).
- Interpretation (unverified): the lines most likely still execute but are not attributed under Pester breakpoint coverage, for example because a suite added or reordered by this item (the four new suite files change the run order) causes `WorktreeResolution.psm1` to be loaded first through a path whose breakpoint binding differs, or replaces the module instance on which the breakpoints are set. Main recently merged #936 (hook coverage attribution gaps), which addresses a related mechanism.
- A rerun of job `poshqc / PowerShell QC` on the same head was requested at 2026-10-16T07:55Z to separate run-to-run variance from a repeatable effect; the orchestrator supplies its result to the planner.

Expected: post-change line coverage not lower than the baseline and not lower than main at the same merge-base (AC-24), with no production file excluded and no coverage configuration changed. Pester stays on breakpoint coverage (coordinator decision).
~~~

## S21

- Source: active/1024-docs-reference-generator/remediation-inputs.2026-11-04T15-39.md
- Title: F3 - Repo-wide PowerShell line coverage not determinable from the local artifact

~~~
### F3 - Repo-wide PowerShell line coverage not determinable from the local artifact

- Severity: Blocking
- Remediability: awaiting_ci
- Remediability-Evidence: Awaited workflow `.github/workflows/ci.yml`, check `poshqc / PowerShell QC` (three Pester shards on windows-latest with a merged coverage report) for the PR head. The local artifact is docs-scoped: its root LINE counter (6196 of 28894, 21.44%) keeps the full configured denominator but counts only the docs suites. The branch adds 723 lines, all covered, so it cannot lower the repo-wide ratio. Carried forward from the repo-wide row of the previous F1; not introduced by cycle 1.
- File: `artifacts/pester/powershell-coverage.xml` (gitignored; not in the branch diff)
- Rule: feature-review Coverage Verification (repo-wide figure per language); `.claude/rules/general-unit-test.md` coverage requirements.
- Required change: no code change. At S9, read the root LINE figure of the merged PowerShell coverage report for the PR head and confirm it is at or above 85%. If it is below 85%, record whether the shortfall lies outside the files of this diff before deciding the next step.
~~~

## S22

- Source: completed/0369-legacy-discovery-dotnet-vsto-analyzers/remediation-inputs.2026-07-19T04-15.md
- Title: Finding 1 — BLOCKING: bundled hooks not registered in any pack manifest

~~~
## Finding 1 — BLOCKING: bundled hooks not registered in any pack manifest

Severity: Blocking (synthetic finding from failed required CI check)

The extension jest suite `test/lib/push-down/claude-pack-manifest-completeness.test.ts`
("claude pack manifest completeness (real filesystem) › lists every bundled .claude agent,
skill, and hook file in some pack manifest") fails:

```
expect(missing).toEqual([]);
Expected: []
Received: [ ".claude/hooks/enforce-discovery-artifact-gate.ps1", ".claude/hooks/validate-discovery-artifact-gate.ps1" ]
```

The test requires every bundled `.claude` agent/skill/hook file under
`extensions/drm-copilot/resources/claude-customizations/.claude/` to be listed in the
`paths` array of at least one `resources/claude-customizations/pack-manifests/*.json`
manifest (minus three documented pre-existing exceptions). The two discovery-artifact-gate
hooks that cycle 2 pushed down into the bundle are not registered in any pack manifest.
~~~

## S23

- Source: completed/0554-preimplementation-gate-blocks-epic-execution/remediation-inputs.2026-08-27T22-47.md
- Title: R4 — Cover the classifier's non-orchestrator allow branch on the Claude surface (Blocking, B4)

~~~
## R4 — Cover the classifier's non-orchestrator allow branch on the Claude surface (Blocking, B4)

**File to edit:** `tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.Tests.ps1`

Line 210 of `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`:

```powershell
    if ($subagentType -ne 'orchestrator') {
        return $false
    }
```

This is the one uncovered added line the executor's four-group characterization does not account for.
It is an **allow** branch — `$false` means "not an implementation delegation", so the gate permits the
operation — inside the newly written classifier, on the only surface where the `Agent` transport is
reachable. The equivalent branch is covered on the Codex copy (`task-researcher` ⇒ `$false`), so the
behaviour is verified on a byte-identical algorithm but not on the shipped, reachable path.

**Action.** Add an `It` passing a tool input whose `subagent_type` is a non-allow-listed,
non-orchestrator agent (for example `task-researcher`) with a prompt containing both legacy free-text
tokens, and assert `Test-ImplementationDelegation` returns `$false`. Including the legacy tokens in
the prompt also documents the Fault-1 fix in the widening direction.

Recommended companion (Non-blocking, closes finding N4's gap): add a decision-level case asserting
that the same payload receives an **allow** decision against an unready single-feature checkpoint, so
the spec-sanctioned permissive widening is asserted explicitly rather than left implicit.

**Acceptance:** line 210 reports as covered.
~~~

## S24

- Source: active/1158-test-execution-policy-machine-lock/remediation-inputs.2026-11-14T11-44.md
- Title: F2 — User-story AC4 registration criterion not aligned with spec D31

~~~
### F2 — User-story AC4 registration criterion not aligned with spec D31

- Severity: Blocking
- Remediability: autonomous
- Remediability-Evidence: spec decision D31 already records the registration design and spec AC4 already carries the alternative; a planner revision inside the item can align the user-story text without a new owner decision.
- Finding-Scope: design
- Location: `docs/features/active/2026-11-09-test-execution-policy-machine-lock-1158/user-story.md` line 66.
- Evidence: the criterion requires standalone entries in the Bash and MCP groups of `.claude/settings.json` and `.codex/config.toml`. After #1159 merged, the hook is a member of the four `pretooluse-dispatch.json` registries, and the Codex dispatcher timeout rose from 690 to 720; `test-execution-policy.Registration.Tests.ps1` (19 cases) and the guard-completeness and no-Python suites pass. The executor left the item unchecked for this reason (`evidence/qa-gates/self-review.2026-11-14T11-28.md`).
- Required: an atomic-planner revision rewrites the criterion to match spec D31 branch B (registry membership for the three tool names, Codex dispatcher timeout equal to the member sum), and in the same revision corrects spec line 343 from `0011-local-lane-exclusion.md` to `0012-local-lane-exclusion.md`; then check the criterion off against the existing Registration test evidence.
~~~

## S25

- Source: completed/0187-propagate-claude-ecosystem-hardening/remediation-inputs.2026-06-16T15-30.md
- Title: F1 — Major: production file exceeds 500-line hard limit

~~~
### F1 — Major: production file exceeds 500-line hard limit

- **File:** `scripts/dev_tools/validate_orchestrator_state.py` (currently 505 lines; base was 416, +89 added by this feature).
- **Policy violated:** `.claude/rules/general-code-change.md` line 49 — "No production code, test code, or reusable script file may exceed 500 lines."
- **Expected behavior after fix:** the file is < 500 lines and `validate_orchestrator_state_text(text, *, require_complete=False) -> list[str]` retains its exact public signature and behavior (no functional change). Extract one cohesive validator group into a sibling module — preferred: move `_validate_human_interaction` plus its four module constants (`HUMAN_INTERACTION_KEY`, `HUMAN_INTERACTION_REQUIREMENTS_KEY`, `HUMAN_INTERACTION_RESPONSE_ENUM`, `HUMAN_INTERACTION_EXCEPTION_RESPONSE`) into a new module (for example `scripts/dev_tools/_orchestrator_state_human_interaction.py`) and import the helper into `validate_orchestrator_state.py`. Alternatively extract the remediation-cycle helpers. Keep all error strings byte-identical.
- **Verification commands:**
  - `wc -l scripts/dev_tools/validate_orchestrator_state.py` (and any new sibling module) — each must be < 500.
  - `poetry run black --check scripts/dev_tools/ tests/scripts/dev_tools/`
  - `poetry run ruff check scripts/dev_tools/ tests/scripts/dev_tools/`
  - `poetry run pyright scripts/dev_tools/validate_orchestrator_state.py`
  - `poetry run pytest tests/scripts/dev_tools/test_validate_orchestrator_state.py tests/scripts/dev_tools/test_validate_orchestrator_state_remediation_loop.py tests/scripts/dev_tools/test_validate_orchestrator_state_human_interaction.py --cov=scripts.dev_tools.validate_orchestrator_state --cov-branch --cov-report=term-missing` — 25 pass, module line >= 85%, branch >= 75%.
~~~

## S26

- Source: completed/0269-codex-push-down-language-packs/remediation-inputs.2026-07-02T14-06.md
- Title: R5 - TypeScript New-File Coverage Below 90%

~~~
### R5 - TypeScript New-File Coverage Below 90%

- Severity: Major
- Finding: `extensions/drm-copilot/src/lib/push-down/codex-pack-selection.ts` has 170/199 covered lines, 85.43%, in `extensions/drm-copilot/coverage/lcov.info`.
- Expected behavior: New TypeScript files have at least 90% line coverage.
- Files to update:
  - `extensions/drm-copilot/test/lib/push-down/codex-pack-selection.test.ts`
  - Implementation only if uncovered branches reveal incorrect behavior
- Verification command: `npm run test:unit -- --coverage` from `extensions/drm-copilot`
~~~

## S27

- Source: active/1158-test-execution-policy-machine-lock/remediation-inputs.2026-11-14T11-44.md
- Title: F1 — Agent and skill instructions still direct pytest without the launcher

~~~
### F1 — Agent and skill instructions still direct pytest without the launcher

- Severity: Blocking
- Remediability: autonomous
- Remediability-Evidence: the fix is a text change in files on the branch plus mirror, Codex-variant and ledger regeneration with repository tools; no external party or owner decision is needed.
- Finding-Scope: design
- Location: `.claude/agents/atomic-executor.md` line 81 and its bundle copy `extensions/drm-copilot/resources/claude-customizations/.claude/agents/atomic-executor.md` line 81; `.codex/agents/atomic-executor.toml` and the five `atomic-executor-c*.toml` variants line 92; `.claude/skills/python-qa-gate/SKILL.md` line 33, `.agents/skills/python-qa-gate/SKILL.md` line 33 and their bundle copies.
- Evidence: the `## Toolchain Commands` Python line lists `poetry run pytest -n auto`, and `python-qa-gate` step 4 reads `poetry run pytest -n auto --cov-branch --cov-report=term-missing --cov`. The branch removed `Bash(poetry run pytest *)` from the executor allowlist, moved the TypeScript line of the same list to the launcher, and added a `python-qa-gate` paragraph (line 81) saying the pytest gate runs through the launcher. A real-process probe of the branch hook denies `env -u VIRTUAL_ENV poetry -C /abs/wt run pytest -n auto` and `poetry run python -m pytest -q` with `TEST_EXECUTION_POLICY_BLOCKED`. Both stale lines also appear in `docs/engineering/process-reductions/patches/0001-parallel-only-test-gates.patch`.
- Required: replace both commands with the launcher form (`env -u VIRTUAL_ENV sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pytest`, with the coverage extras for step 4) in every copy; regenerate the Codex variants (generator `--check` must pass); regenerate the ledger records whose regions contain these lines under the D29 rule; consider a `parallel-gate-wording.Tests.ps1` row forbidding the direct form in these sections. Rerun the wording, brief, push-down contract and ledger chain suites through the launcher and record new evidence.
~~~

## S28

- Source: archive/0929-subagentstop-artifact-gates-review-notes/remediation-inputs.2026-10-16T05-25.md
- Title: F1 (PA-1 / CR-2 / FA-1): repo-wide PowerShell coverage not evidenced

~~~
### F1 (PA-1 / CR-2 / FA-1): repo-wide PowerShell coverage not evidenced

- Severity: Blocking
- Remediability: autonomous
- Remediability-Evidence: A full self-hosted PoshQC test run is a local command available to the executor; it needs no external service, CI result, or operator decision.
- Related: yes (evidence gap of this item; PowerShell is the only changed language)
- Location: `artifacts/pester/powershell-coverage.xml` report-level `LINE` counter; `docs/features/active/subagentstop-artifact-gates-review-notes-929/evidence/qa-gates/final-pester-selfhosted.2026-10-16T05-12.md` (command used `-ScanFolders @('tests/scripts/claude-hooks','tests/scripts/claude-runtime')`).
- Problem: the only PowerShell coverage artifact is from a scoped run. It reports `LINE missed="9492" covered="8623"` (47.60%) across the 203 files in the roots of `config/poshqc-coverage.json`; packages outside the scoped test folders report 0% (for example `scripts/dev-tools` 0/1745, `.claude/lib/blast-radius` 0/845). No artifact records a full-suite repo-wide figure, so the 85% repo-wide line threshold is not demonstrated.
- Required fix: run `Import-Module ./scripts/powershell/PoshQC/PoshQC.psd1 -Force; Invoke-PoshQCTest -Root <worktree root>` without `-ScanFolders` (the command the CI `PowerShell QC` job runs, `.github/workflows/_poshqc.yml:42`). Record in a new `evidence/qa-gates/coverage-repo-wide.<timestamp>.md`: the command, exit code, the pass/fail summary line, the report-level `<counter type="LINE" ... />` element verbatim from `artifacts/pester/powershell-coverage.xml`, the computed percentage, and the per-file `LINE` counter for `.claude/hooks/validate-task-researcher-output.ps1` (must still be `missed="2"`). If the repo-wide figure is below 85%, record whether `origin/main` (merge base `5bc97774b`) is also below 85% so the reviewer can classify the shortfall as pre-existing.
- No production or test file change is expected.
~~~

## S29

- Source: active/1296-records-only-changes-blocked-by-gates/remediation-inputs.2026-12-10T19-51.md
- Title: Finding F1 (policy audit section 8)

~~~
## Finding F1 (policy audit section 8)

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: the full suites and the repository-wide coverage figure are produced only by CI on PR #1300 at head c622404267e2a65a3b315f648962cf474dfa3b02 under owner directive OD-4; the poshqc shards, the Linux hook suites, and the Python jobs were pending when read with gh pr checks 1300.
Finding-Scope: contained

- Observed: final-pester.2026-12-10T19-30.md and final-pytest.2026-12-10T19-30.md record targeted runs (7765 + 442 Pester tests, 54 pytest tests, 0 failures) and state that the full suite was skipped by OD-1296-3 and that CI runs the full suite.
- Required to close: `poshqc / PowerShell QC shard 1` to `6`, `poshqc / PowerShell hook suites (Linux)`, `poshqc / PowerShell QC static`, and the `quality-checks7` Python jobs pass at the head, and the CI PowerShell coverage total is at or above 85% lines (baseline 97.05%).
- If CI fails: re-review the failing node; a real test or coverage failure becomes an autonomous finding.
~~~

## S30

- Source: active/1033-docs-surface-analyzers-typescript-dotnet/remediation-inputs.2026-11-04T14-15.md
- Title: F1 - Two docs Pester tests fail at HEAD after the integration merge

~~~
### F1 - Two docs Pester tests fail at HEAD after the integration merge

- Severity: Blocking
- Remediability: autonomous
- Remediability-Evidence: The failure is reproduced locally (reviewer run 1666 of 1668) and the fix is a test-assertion change inside this branch's worktree; no external system, owner decision or CI result is needed to make it.
- File: `tests/scripts/claude-lib/docs/DocsInventory.Tests.ps1` line 110; `tests/scripts/claude-lib/docs/DocsInventorySnapshot.Tests.ps1` line 132
- Symbol: `It 'exits 0 with a dry-run snapshot, no finding, no WriteText call, revision null and the fixed clock'`; `It 'validates against surface-inventory-snapshot through Test-DocsArtifactText with no finding and carries the header fields'`
- Rule: `.claude/rules/general-code-change.md` `## Mandatory Toolchain Loop` (unit tests must pass in a single clean pass); `spec.md` `## Decisions Later Children Must Honor` and C6 (registry-dependent suites assert membership only, never the committed table).
- Evidence: reviewer `Invoke-Pester` over `tests/scripts/claude-lib/docs` at `4bbba7c70`: Total 1668, Passed 1666, Failed 2; messages "Expected @('config-files', 'python-architecture', 'python-cli', 'python-http', 'python-public-api'), but got @('config-files', 'dotnet-config', 'dotnet-http', 'dotnet-public-api', 'extension-import', ...)" and the same for the `id:method:version` list. Executor record `evidence/regression-testing/post-integration-merge.2026-11-04T14-05.md` (untracked) shows the same two failures.
- Required change: replace each exact-list assertion with membership assertions for the five 1022 entries (for example, each expected entry is contained in the list, and the list equals its ordinal sort), leaving the element-level assertions unchanged. Commit the post-merge evidence file, re-run the docs folder and the toolchain loop, and record the passing run under `evidence/regression-testing/`.
~~~

## S31

- Source: active/1097-reduce-feature-cycle-time-with-revertible-ledger/remediation-inputs.2026-11-07T15-37.md
- Title: F1 — The Codex executor family lacks the stage E2 comparison sentence

~~~
### F1 — The Codex executor family lacks the stage E2 comparison sentence

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: The fix copies one existing sentence into a hand-edited Codex profile, regenerates its variants and bundles with the repository generator, adds a token to three existing test rows, and updates ledger entry 0006; no owner decision, external system, or CI result is needed.
Finding-Scope: contained

- Files: `.codex/agents/atomic-executor.toml`; generated variants `.codex/agents/atomic-executor-c1.toml`, `-c2.toml`, `-c3.toml`, `-c3-elevated.toml`, `-c4.toml`; their six bundle copies under `extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/agents/`; `tests/scripts/claude-runtime/parallel-gate-wording.Tests.ps1`; `docs/engineering/process-reductions/0006-test-suite-baseline-restored.md` and `docs/engineering/process-reductions/patches/0006-test-suite-baseline-restored.patch`.
- Problem: stage E2 added to `.claude/agents/atomic-executor.md` `## Toolchain Commands` the sentence "The Phase 0 baseline and the final gate are each one run of these gates, and the final gate is compared with the `Phase 0 baseline`: no new failing test and no per-file or repo-wide coverage drop." The Codex base has the same section, identical apart from that sentence, and was not changed. The E2 plan's B9 row names Codex bases and generated variants. The test rows `EXEC-CLAUDE` and `EXEC-CODEX` are a pinned pair, but neither requires `Phase 0 baseline`, so the gap passes every gate.
- Required change: see `## Light Fix Tasks`. All of it in one commit whose subject carries `reduction: 0006`.
- Verification required: the `## Toolchain Commands` sections of `.claude/agents/atomic-executor.md` and `.codex/agents/atomic-executor.toml` are identical; `generate_codex_agent_variants --check` exits 0; each bundle equals its source; `Test-ProcessReductionLedger` valid; `git apply -R --check` of the regenerated `0006` patch exits 0; one `Invoke-PoshQCParallelTest` run with 0 failures, compared with `evidence/baseline/stage-e2-powershell-test-baseline.2026-11-07T14-22.md`; one `pytest -n auto` run with coverage, 0 failures, compared with `evidence/baseline/stage-e2-python-test-baseline.2026-11-07T14-25.md` (the Codex generator and bundle contract tests are Python); re-review.
~~~

## S32

- Source: active/1250-drm-harness-rename-tool-and-guard/remediation-inputs.2026-12-06T07-51.md
- Title: PA-B1 - modified workflows have no green run at the head

~~~
### PA-B1 - modified workflows have no green run at the head

- Severity: Blocking
- Remediability: awaiting_ci
- Remediability-Evidence: the branch changes `.github/workflows/ci.yml`, `.github/workflows/_product-rename-guard.yml`, and `.github/workflows/README.md`, and `gh run list --branch feature/drm-harness-rename-tool-and-guard-1250` returns no run; under `child_ci: integration_only` the awaited workflow is `ci.yml` on the integration PR (or a `workflow_dispatch` of `ci.yml` at this head), and no code change on the branch can produce that result.
- Finding-Scope: contained
- File/location: `.github/workflows/ci.yml` (job `product-rename-guard`, `ci-required-gate` `needs:`), `.github/workflows/_product-rename-guard.yml`.
- Action (owning orchestrator run): wait for the integration PR CI run that contains this child's head, or dispatch `ci.yml` against this branch head; confirm `product-rename-guard / Product Rename Guard` and `CI Required Gate` conclude `success`.
- Verification: a `ci.yml` run whose head SHA equals the final head, or satisfies the predecessor-head conditions of `modified-workflow-needs-green-run`, with conclusion `success`. The orchestrator's S9 CI green gate remains responsible for `ci_gate.conclusion == "success"` with `ci_gate.head_sha` equal to the final PR head before DONE.
~~~

## S33

- Source: active/1080-epic-progress-report-script/remediation-inputs.2026-11-06T00-11.md
- Title: CR-1 (Blocking, code review severity Major): kickoff parser returns phantom feature rows from non-feature tables

~~~
### CR-1 (Blocking, code review severity Major): kickoff parser returns phantom feature rows from non-feature tables

Remediability: autonomous
Remediability-Evidence: The fix is confined to one function in a change-set file plus tests in the mirrored test file; no external system, policy decision, or owner input is needed.

- File: `scripts/dev-tools/Get-EpicProgressReport.Logic.ps1`, `ConvertFrom-EpicProgressKickoffRow` (lines 29-57; match at line 49).
- Defect: every Markdown table row whose first cell is numeric, in any table of the kickoff, is returned as a feature. The wave-summary table (`| wave | features | width |`) yields features `#0`, `#1`, `#2` with the `width` cell read as the wave and an empty plan path. Present in 3 of 9 repository kickoff files: `docs/features/epics/cleanup-merged-worktrees-hardening/epic-kickoff.md`, `docs/features/epics/orchestrator-state-contract-correctness/epic-kickoff.md`, `docs/features/epics/worktree-scoped-state-resolution/epic-kickoff.md`. Pre-existing at `52224c60c`.
- Impact (stubbed run on `cleanup-merged-worktrees-hardening`): TL;DR reports 11 features instead of 8; State table lists phantom Pending `#0`, `#1`, `#2`; Wave table gains a wave-4 row; wave-parallel estimate is 8 h 45 min instead of 7 h 30 min. Since cycle 1, a numeric-first-cell row in another table with a non-digit fourth cell would also abort the report with the new wave-cell error.
- Required:
  1. Parse only the feature-summary table: find its header row (first cell `issue_num` or `Issue`, case-insensitive), skip the separator row, and read rows until the first line that is not a table row. Ignore all other tables. Keep the existing whitespace tolerance and the clear non-numeric wave error for rows inside the feature table. Update the function help to describe the table it reads.
  2. Add a logic test whose kickoff fixture contains the feature table followed by a `| wave | features | width |` table with numeric first cells; assert only the feature rows are returned.
  3. Add a test that a numeric-first-cell row with a non-digit fourth cell in a non-feature table does not throw.
  4. Update existing fixtures if they rely on a header the new rule does not recognize (the logic fixture header is `| Issue | Title | Wave | Band | Plan |`; the repository kickoffs use `| issue_num | feature_folder | wave | complexity | plan-path |`); cover both header spellings.
  5. Verify by re-running the parser over every `docs/features/epics/*/epic-kickoff.md` and recording that no returned row has an empty plan path; record a mutant that removes the table restriction and show the new test fails.
~~~

## S34

- Source: active/1094-parallel-only-test-gates-and-leak-scan/remediation-inputs.2026-11-07T03-22.md
- Title: RF-3: no contract test covers the TypeScript policy-audit validator

~~~
## RF-3: no contract test covers the TypeScript policy-audit validator

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: A test-only addition to an existing Jest file; the validator source stays unchanged, as the spec requires.

Criterion affected: 9.

File: `extensions/drm-copilot/test/lib/validate/policy-audit-artifact.test.ts`.

Expected behavior: mirror the two Python tests. One case passes an audit filled in with `N/A - no pre-change run` through `validatePolicyAuditSubstantiveRequirements` and asserts no errors. One case pins that the comparison line is accepted only through the later `Post-change:` percentage. The file `extensions/drm-copilot/src/lib/validate/policy-audit-artifact.ts` is not edited.

Note: this makes TypeScript a changed language, so the next audit requires `coverage/lcov.info` from `npm run test:unit:coverage`.
~~~

## S35

- Source: completed/0554-preimplementation-gate-blocks-epic-execution/remediation-inputs.2026-08-27T22-47.md
- Title: R2 — Close the ten-line regression from the orphaned `Test-PreparationModeDelegation` (Blocking, B2)

~~~
## R2 — Close the ten-line regression from the orphaned `Test-PreparationModeDelegation` (Blocking, B2)

**Current state:** `Test-PreparationModeDelegation` in
`.claude/hooks/enforce-orchestration-preimplementation-gate.ps1` (lines 153-186) has **no remaining
production call site**. Its only caller was the pre-change `Test-ImplementationDelegation`, which
this branch replaced. On the Claude surface it also has no test caller, so lines 170-185 — ten
measurable lines that were covered at the merge base — are now uncovered.

This is a genuine coverage regression on pre-existing lines, prohibited by
`.claude/rules/general-unit-test.md` ("Code changes or refactors must not reduce coverage for the
lines that were changed"), and it is not disclosed in `evidence/qa-gates/coverage-delta.2026-08-27T22-36.md`.
It is the population that artifact refers to as "up to 9 [unattributed] misses".

The Codex copy of the same function retains coverage only because
`tests/scripts/codex-hooks/legacy-codex-hook-contracts.Tests.ps1` lines 249-250 call it directly.
That asymmetry confirms the diagnosis.

**Recommended action (test-only).** Add a `Context` to
`tests/scripts/claude-hooks/enforce-orchestration-preimplementation-gate-mode-resolution.Tests.ps1`
calling `Test-PreparationModeDelegation` directly, mirroring the Codex legacy-contract cases and
covering all three conjuncts:

- `-ToolInput $null` returns false (the null-tolerance contract `spec.md` §D2 pins).
- A non-`orchestrator` `subagent_type` returns false.
- An `orchestrator` with only one preparation marker returns false.
- An `orchestrator` with both preparation markers returns true.

**Alternative (production-side, not recommended for this branch).** Remove the orphaned function and
`$script:PreparationModeMarkers` from all four hook copies. This is larger, touches a function
`spec.md` §"Files and functions impacted" lists under **Not modified**, and would break the passing
Codex legacy-contract test. If preferred, file it as a follow-up refactor rather than folding it into
this bug fix.

**Secondary concern to record either way.** Leaving the function in place means the preparation-marker
rule now has two independent implementations in the same file —
`$script:PreparationModeMarkers` and `$script:OrchestrationDelegationModeTable`'s preparation row —
with nothing enforcing that they stay in step. If R2 is resolved by the recommended test-only option,
add a one-line assertion that the two marker sets are equal, or record the duplication as a known
condition.

**Acceptance:** lines 170-185 of `.claude/hooks/enforce-orchestration-preimplementation-gate.ps1`
report as covered, and the file's line coverage rises from 80.67% toward 88%.
~~~

## S36

- Source: completed/0673-false-approval-elimination-pr-author-model-routing/remediation-inputs.2026-09-19T18-20.md
- Title: F4 — [P9-T5] step 6 contradicts the task's own protected-row guarantee

~~~
### F4 — [P9-T5] step 6 contradicts the task's own protected-row guarantee

Step 6 requires every `New-ModelledTarget` call site to pass a branch name in place of a folder or file path, while the same task's acceptance states the surviving row `denies with the ambiguity reason when the folder is absent from the target root` is unedited, and §2.7.4 states the row is not among [P9-T5]'s edits.

There are eleven `New-ModelledTarget` call sites: `:250`, `:316`, `:332`, `:346`, `:358`, `:375`, `:393`, `:430`, `:450`, `:472`, `:488`. The call at `:488-489` lies inside that row and passes a composed folder path. The row's closing brace is `:497`, not `:496`.

Fix: exempt `:488` from step 6 by name, stating the reason (after DD-7 the gate reads no `SignalValue`, so a folder-shaped value there is inert), and correct the cited span to `:481-497`.
~~~

## S37

- Source: archive/0938-test-support-hygiene-793-skipif/remediation-inputs.2026-10-16T02-07.md
- Title: RI-2: Dispatch test imports shared builders from two modules

~~~
### RI-2: Dispatch test imports shared builders from two modules

Remediability: autonomous
Remediability-Evidence: Test-only import consolidation inside a file this item already edits; no production code, no external dependency, no policy hold.

File: `tests/scripts/dev_tools/test_validate_orchestration_artifacts_dispatch.py`

Required outcome: the file imports every shared builder only from `tests/scripts/dev_tools/validate_orchestration_artifacts_test_support.py` (module path `tests.scripts.dev_tools.validate_orchestration_artifacts_test_support`), with no import from `tests.scripts.dev_tools.test_validate_orchestration_artifacts`.
~~~

## S38

- Source: archive/0798-orchestration-validator-last-updated-undocumented-and-file-path-invocation-fails/remediation-inputs.2026-10-09T03-29.md
- Title: PA-1 - Python coverage artifact absent at review time (Blocking)

~~~
### PA-1 - Python coverage artifact absent at review time (Blocking)

- Remediability: autonomous
- Finding: `artifacts/python/lcov.info` does not exist in the worktree. Coverage verification is mandatory for every language with changed files, and Python has 3 changed files (`scripts/dev_tools/validate_orchestration_artifacts.py`, two new test modules).
- Context: the executor's run recorded in `evidence/qa-gates/pytest-full-coverage.2026-10-09T03-10.md` would have written the artifact through `pyproject.toml` `addopts = "-ra --cov-report=lcov:artifacts/python/lcov.info"`. The `artifacts/` directory was recreated at 03:25 and contains only `orchestration/` and the PR-context files. Recorded values meet every threshold (dispatcher 97.99% lines / 92.86% branches; scripts.dev_tools 93.68% / 87.09%; changed lines 16-19 covered).
- Required fix:
  1. From the worktree root, run `poetry run pytest --cov=scripts.dev_tools --cov-branch --cov-report=term-missing`. Do not pass a `.py` file path to `--cov`.
  2. Confirm `artifacts/python/lcov.info` exists after the run and is not cleaned up before the reaudit.
  3. Record `<FEATURE>/evidence/qa-gates/python-coverage-artifact.<yyyy-MM-ddTHH-mm>.md` with the command, EXIT_CODE, the verbatim dispatcher row and TOTAL row, the artifact path and size, and the dispatcher file line and branch percentages.
- Expected result: exit 0; dispatcher line coverage >= 85% and branch coverage >= 75%; no uncovered line among dispatcher lines 16-19; artifact present.
- Verification commands:
  - `poetry run pytest --cov=scripts.dev_tools --cov-branch --cov-report=term-missing`
  - `ls -la artifacts/python/lcov.info`
  - `poetry run python -S -m scripts.dev_tools.validate_evidence_locations --root .`
~~~

## S39

- Source: active/0980-legacy-discovery-and-parity/remediation-inputs.2026-10-29T13-16.md
- Title: R4 — No production supplier of the trusted agent identity

~~~
### R4 — No production supplier of the trusted agent identity

Remediability: human_decision_required
Remediability-Evidence: Choosing how an unmodified Claude Code, Codex or Copilot host conveys the specialist identity to hook and MCP processes is an architectural choice; the user must select the mechanism before a plan can implement it.

- Files: `.claude/lib/discovery-validation/DiscoveryPayload.psm1:200-280`, `DiscoveryAuthorization.psm1:385-389`, `DiscoveryStart.psm1:285-293`, `DiscoveryStop.psm1:280`; `extensions/drm-copilot/src/discovery-authority-provider.ts:56-65, 110-130`; `extensions/drm-copilot/src/mcp-discovery-authorization-gate.ts:132-135`; `extensions/drm-copilot/src/repo-automation-service-discovery-identity.ts:56-61`; `extensions/drm-copilot/src/discovery-invocation.ts:171`; `docs/engineering/legacy-discovery-and-parity/enforcement.md`; `handoff.md`; `completion-report.md`.
- Problem: Every native control reads the host, session and agent identity only from `DRM_DISCOVERY_*` process environment values, and no file in the repository sets them. The P12-T12 proof exported them from SCRATCH launcher scripts.
- Failure scenario on an unmodified host: `prepare_discovery_agent` refuses; the specialist start is denied `IDENTITY`; if the host still runs the specialist, its tool gate returns `allow` for every call, and its MCP calls without `invocation_ref` run as `local-user` in structural mode with `human` attribution.
- Decision needed: the identity source for hook processes (for example the envelope's agent fields) and for the MCP gate (for example a per-agent launch or a host-provided caller identity). After the decision, implement it, document it in `enforcement.md`, and repeat the installed-host smoke inside unmodified host sessions. Until then, qualify the `handoff.md` and `completion-report.md` statements "observed on Claude Code, Codex and the Copilot Local harness" as harness-simulated host events.
~~~

## S40

- Source: completed/0500-blast-radius-bundled-config-stale-skeleton/2026-08-22T00-52-remediation/remediation-inputs.2026-08-22T00-52.md
- Title: R2 — Blocking. Correct the AC10 criterion text the same way

~~~
### R2 — Blocking. Correct the AC10 criterion text the same way

**File:** the same `spec.md`, the tenth checkbox item, currently beginning:

```
- [ ] The same file asserts that neither copy declares any of the five disqualified umbrella module
```

**Observed defect:** the criterion says "the same file" and "the same pytest invocation", inheriting both errors from AC9. The three assertions it names all exist and pass, in the sibling module.

**Expected behavior after the fix:** the criterion's "same file" and "same pytest invocation" references resolve to `tests/scripts/dev_tools/test_blast_radius_config_parity.py` and `poetry run pytest tests/scripts/dev_tools/test_blast_radius_config_parity.py` after R1 lands. If R1 is written so that "the same file" no longer resolves correctly, restate the file name explicitly in AC10 rather than relying on the anaphor. The checkbox is then set to `[x]`.

**Verification commands:**

```bash
poetry run pytest tests/scripts/dev_tools/test_blast_radius_config_parity.py
# expect exit 0 and "14 passed"; this selection contains the umbrella-denylist,
# separator-free, and non-vacuity cases the criterion names
```

---
~~~
