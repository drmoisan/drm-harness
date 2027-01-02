# Remediation Inputs: CI run exceeds fifteen minutes (Issue #1370)

Timestamp: 2027-01-02T00-55
Review-Verdict: AWAITING_CI
Remediation-Path: full
Issue: 1370
Base: main
Merge-Base: 33276909de457bf6c5f9412f8905c5af7d8ddaec
Reviewed-Head: 77cd42e769ffaefcea4eb64c25a07173cda5c8fd
Source review artifacts:
- `.dev/active/1370-ci-run-exceeds-fifteen-minutes/policy-audit.2027-01-02T00-55.md`
- `.dev/active/1370-ci-run-exceeds-fifteen-minutes/code-review.2027-01-02T00-55.md`
- `.dev/active/1370-ci-run-exceeds-fifteen-minutes/feature-audit.2027-01-02T00-55.md`

No remediation plan is needed, because the only open finding waits for a CI result. F1 and M1 of the review with the stamp 2027-01-02T00-30 are resolved.

## Finding F2

Severity: Blocking
Remediability: awaiting_ci
Remediability-Evidence: the awaited workflow is ci.yml (CI), including its called workflow _poshqc.yml; it starts only when the pull request is opened, and the login cannot dispatch runs.
Finding-Scope: contained

- Location: 12 workflow files under `.github/workflows/`.
- Observed: no `CI` run exists for the reviewed head. The newest successful run of the changed `_poshqc.yml` is 53216604426 at `74acabe22`, started by the removed probe workflow. Later commits change files outside the feature folder.
- Expected: a successful `ci.yml` run for the final head. AC10 to AC14 are measured on the pull request runs; AC13 needs two full runs.
- Next step: push the reviewed head (the remote branch is at `9e36f6868`), open the pull request, and wait for CI.
