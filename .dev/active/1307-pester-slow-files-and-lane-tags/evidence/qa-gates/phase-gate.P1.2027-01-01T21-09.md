Timestamp: 2027-01-01T21-09
Command: pwsh -NoProfile -File .claude/skills/test-execution-policy/scripts/Invoke-PhaseGate.ps1 run 1 2621b4456fd8a9990956b3cd05d60bae9ee1a6dc --suite pester -TestPath <the eight epic-state guard suites>
EXIT_CODE: 0
Output Summary: passed at 2621b4456fd8a9990956b3cd05d60bae9ee1a6dc; pester: 1060 cases, 0 failed, 0 skipped; Invoke-PhaseGate.ps1 check exits 0; static stages, leak scan, and contract checks exit 0.

```text
Invoke-PoshQCParallelTest: workers=4; wall-clock=46.43s; exit code=0
phase-gate run: P1 passed at 2621b4456fd8a9990956b3cd05d60bae9ee1a6dc (artifacts/phase-gates/phase-gate.P1.2027-01-01T21-02-27-524.json)
phase-gate check: P1 passed at 2621b4456fd8a9990956b3cd05d60bae9ee1a6dc (phase-gate.P1.2027-01-01T21-02-27-524.json)
```

Result file (not committed):

```json
{
  "schema_version": 1,
  "phase": 1,
  "commit": "2621b4456fd8a9990956b3cd05d60bae9ee1a6dc",
  "status": "passed",
  "started_utc": "2027-01-01T21:02:27.5240246Z",
  "ended_utc": "2027-01-01T21:08:16.8298864Z",
  "total_seconds": 349,
  "suites": [
    {
      "suite": "pester",
      "arguments": [
        "-TestPath",
        "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Discovery.Tests.ps1",
        "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.BlockContext.Tests.ps1",
        "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Memo.Tests.ps1",
        "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.HookReference.Tests.ps1",
        "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Branches.Tests.ps1",
        "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Predicate.Tests.ps1",
        "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Probe.Tests.ps1",
        "tests/scripts/claude-hooks/enforce-gate-suites.EpicStateIsolation.Tests.ps1"
      ],
      "exit_code": 0,
      "attempts": 4,
      "run_seconds": 48,
      "queue_seconds": 301
    }
  ]
}
```

## Static stages at the gate commit

```text
FORMAT tree unchanged: True
PSScriptAnalyzer passed: no findings under .
Leak scan: 1046 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.
== exit 0: pwsh -NoProfile -File SCRATCH/x-static.ps1
== exit 0: env -u VIRTUAL_ENV poetry run black --check .
== exit 0: env -u VIRTUAL_ENV poetry run ruff check .
== exit 0: env -u VIRTUAL_ENV poetry run pyright
== exit 0: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
== exit 0: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
```
