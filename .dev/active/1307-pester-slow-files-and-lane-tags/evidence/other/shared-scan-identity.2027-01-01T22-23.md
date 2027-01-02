Timestamp: 2027-01-01T22-23
Command: a SCRATCH script that dot-sources the guard helpers and runs the setup code of the suites over the repository, before and after the edit, and compares the two outputs byte for byte
EXIT_CODE: 0
Output Summary: the two outputs are byte-identical (5200 lines each, sha256 62ad5b75977fcc9e6c61df2d0e3a2d8a9c50c11a0130ace65cbc023cc2a6aa05). The five guards read the same files and obtain the same edges, handlers, call sites, and findings.

| Item | Guard | Lines before | Lines after |
|---|---|---|---|
| registration | no-stdout and guard-completeness: registered hooks of both roots | 134 | 134 |
| closure-stdout | hook-imported-modules-no-stdout: closure edges with runtime targets | 1954 | 1954 |
| closure-guard | hook-dependency-guard-completeness: closure edges | 1886 | 1886 |
| handler-file | hook-import-failure-exemptions.Guard: hook files read | 454 | 454 |
| handler | hook-import-failure-exemptions.Guard: scoped handlers found | 24 | 24 |
| no-python-file | enforcement-hooks-no-python-invocation: guarded files | 417 | 417 |
| no-python-finding | enforcement-hooks-no-python-invocation: findings before the allowlist | 3 | 3 |
| checkpoint-file | enforcement-hooks-checkpoint-path-explicit: production files parsed | 322 | 322 |
| checkpoint-call | enforcement-hooks-checkpoint-path-explicit: call sites of the six commands | 6 | 6 |
