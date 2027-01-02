# Remediation Inputs: CI run exceeds fifteen minutes (Issue #1370)

Timestamp: 2027-01-02T00-30
Review-Verdict: REMEDIATION_REQUIRED
Remediation-Path: full
Remediation-Mode: proportionate
Issue: 1370
Base: main
Merge-Base: 33276909de457bf6c5f9412f8905c5af7d8ddaec
Reviewed-Head: a87dd9e94196526c330ae4cdeb58f7829556e7df
Source review artifacts:
- `.dev/active/1370-ci-run-exceeds-fifteen-minutes/policy-audit.2027-01-02T00-30.md`
- `.dev/active/1370-ci-run-exceeds-fifteen-minutes/code-review.2027-01-02T00-30.md`
- `.dev/active/1370-ci-run-exceeds-fifteen-minutes/feature-audit.2027-01-02T00-30.md`

Remediation plan target: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/remediation-plan.2027-01-02T00-30.md` (not yet created; `atomic-planner` authors it)

The path is full because the correction changes the text of an acceptance criterion, and because F2 is not autonomous. No code, test, or workflow changes.

## Finding F1

Severity: Blocking
Remediability: autonomous
Remediability-Evidence: only text in spec.md and the plan of this branch is wrong; the delivered behavior is intended, measured, and tested.
Finding-Scope: contained

- Location: `.dev/active/1370-ci-run-exceeds-fifteen-minutes/spec.md`, section 1 (last bullet) and AC3; `.dev/active/1370-ci-run-exceeds-fifteen-minutes/plan.2027-01-01T15-56.md`, rows R-011, R-012, and R-018.
- Observed: commit `74acabe22` also changed the scoped run (`-TestPath` without the new parameters). It writes `artifacts/pester/parallel/test-files.txt`, and its child command reads that file. The assertions of PS01, CS01, CS04, CS05, and CS09 changed for this.
- Expected: each accepted criterion and each inventory row is true for the delivered change.

Required result:

1. Section 1 and AC3 state that a full run without the new parameters keeps its behavior, child arguments, and assertions. They also state that a scoped run now passes its files through the list file.
2. R-011 has the same limit. R-012 states that the command length does not depend on the number of files and names PS15. R-018 states 3 workers.
3. AC3 is checked again after the correction.

## Finding F2

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: the awaited workflow is ci.yml (CI), including its called workflow _poshqc.yml; it starts when the pull request is opened.
Finding-Scope: contained

- Location: 12 workflow files under `.github/workflows/`.
- Observed: the newest successful run of the changed workflow is 53216604426 at `74acabe22`. Later commits change files outside the feature folder.
- Expected: a successful run for the final head. AC10 to AC14 are measured on the same runs.

## Not part of the remediation

M1 (no changelog entry) is not blocking. It can be added in the same cycle.
