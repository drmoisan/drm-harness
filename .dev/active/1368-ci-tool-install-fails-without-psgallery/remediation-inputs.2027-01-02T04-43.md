# Remediation Inputs: CI tool install fails without PSGallery (#1368)

Review-Verdict: AWAITING_CI
Remediation-Path: full

No code change is required. This file records one wait condition, and no remediation plan target is created.

Audit artifacts, all in `.dev/active/1368-ci-tool-install-fails-without-psgallery/`:

- `policy-audit.2027-01-02T04-43.md`
- `code-review.2027-01-02T04-43.md`
- `feature-audit.2027-01-02T04-43.md`

## Finding 1: modified-workflow-needs-green-run (Blocking)

The branch modifies `.github/workflows/harness-powershell.yml`, and no workflow run exists for head `69268597486a01efa37abf88c97fe80b803ed18f`.

Remediability: awaiting_ci
Remediability-Evidence: the awaited workflow is the pull request run of ci.yml, whose harness-self-test job calls _harness-self-test.yml and runs powershell-reference and powershell-copy against the changed harness-powershell.yml; the head is pushed and no pull request or run exists yet.
Finding-Scope: contained

Resolution: open the pull request, wait for the run to conclude with success, and confirm that `powershell-reference` and `powershell-copy` ran. AC-18, and then AC-17 after `poshqc / PowerShell QC static` succeeds, can be checked off in `spec.md` at that point.
