Timestamp: 2027-01-01T04-01
Command: sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/claude-lib/parallel-admission/Invoke-ParallelAdmission.FreshStart.Tests.ps1
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary:
- script under test: unfixed .claude/lib/parallel-admission/Invoke-ParallelAdmission.ps1; run targeted this worktree
- Tests Passed: 0, Failed: 2, Skipped: 0
- FAIL "guard-run reads the checkpoint of an open run": ExitCode 1, "PARALLEL_ADMISSION_REJECTED: run_closed: checkpoint state.json could not be read (The term 'ConvertFrom-ParallelAdmissionJson' is not recognized ...)"
- FAIL "resolves every Verb-Noun command the script names": unresolved ConvertFrom-ParallelAdmissionJson, ConvertTo-ParallelAdmissionJson (2)

## Why the existing tests passed

Invoke-PoshQCTest starts Pester from inside the PoshQC module (the comment on the InvokePester seam in scripts/powershell/PoshQC/PoshQC.Testing.psm1), so a dot-source in a test imports into that module's session state. The nested -Force reload in ParallelSchedulingInput.psm1 does not remove the functions from a third module's session state.

Two-way measurement (pwsh -NoProfile -NonInteractive -File SCRATCH/issue-1354-hosting.ps1 -HostedIn <Module|Global>, both exit 0, unfixed script):
- dot-source hosted in Module session state: ConvertFrom-ParallelAdmissionJson resolves = True
- dot-source hosted in Global session state: ConvertFrom-ParallelAdmissionJson resolves = False
