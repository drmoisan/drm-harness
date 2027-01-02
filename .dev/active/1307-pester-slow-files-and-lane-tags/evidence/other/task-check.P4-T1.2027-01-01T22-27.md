Timestamp: 2027-01-01T22-27
Command: the launcher pester run over the four new suites, and the static stages
EXIT_CODE: 0
Output Summary: Static stages clean. The selection exits 1 with exactly the expected failures (fail-before-caches); the EXIT_CODE field is that of the static stages. A first run also failed NWP-WINDOW, because the test built an input with a trailing newline that the lexer normalizes away; the test input was corrected.

## Static stages

```text
FORMAT tree unchanged: True
PSScriptAnalyzer passed: no findings under .
ANALYZE exit 0
Leak scan: 1058 files, 82 findings, 80 exempt, 2 allowlisted, 0 failures.
LEAKSCAN exit 0
== exit 0: pwsh -NoProfile -File SCRATCH/x-static.ps1
All done!
1086 files would be left unchanged.
== exit 0: env -u VIRTUAL_ENV poetry run black --check .
All checks passed!
== exit 0: env -u VIRTUAL_ENV poetry run ruff check .
== exit 0: env -u VIRTUAL_ENV poetry run pyright
harness-generation: no drift
== exit 0: pwsh -NoProfile -File scripts/harness-generation/Invoke-HarnessGeneration.ps1 -Check
== exit 0: env -u VIRTUAL_ENV poetry run python -m scripts.dev_tools.generate_codex_agent_variants --check
2027-01-01T22-27
```

## Selection (testsuite: cases, failures, seconds)

```text
10 2 0.838 claude-lib/blast-radius/BlastRadiusConflict.MergeableMemo.Tests.ps1
  FAIL Test-MergeablePath verdict memo (issue #1307).MPM-SECOND-CALL evaluates equal content once for a $true verdict
  FAIL Test-MergeablePath verdict memo (issue #1307).MPM-SECOND-CALL evaluates equal content once for a $false verdict
23 0 1.016 claude-lib/discovery-validation/DiscoveryEncoding.StringEscape.Tests.ps1
14 0 1.210 claude-lib/docs/DocsPythonTokens.NameWhitespacePosition.Tests.ps1
7 1 0.891 claude-lib/docs/DocsSchema.Cache.Tests.ps1
  FAIL Get-DocsComposedSchemaSet cache (issue #1307).DSC-SAME-TEXT returns the cached set for equal texts without a second composition
total 54 failed 3 skipped 0
```
