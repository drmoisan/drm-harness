# CI job durations before the change

Timestamp: 2027-01-01T21-05
Command: gh api repos/drmoisan/drm-harness/actions/runs/<run>/jobs (five full runs)
EXIT_CODE: 0
Output Summary: span is the time from the first job start to the last job end; q is the queue time of a job; all figures are minutes.

```text
53187705660 245f8a0f1 jobs 38 span min 25.8
  docs-validation / Documentation Validation                                  q   0.0 start   0.0 dur   0.3 success
  Change scope                                                                q   0.2 start   0.2 dur   0.5 success
  product-rename-guard / Product Rename Guard                                 q   0.3 start   0.3 dur   0.5 success
  quality-checks7 / Python 3.13 coverage shard 2                              q   0.0 start   0.7 dur   4.4 success
  CI full run                                                                 q   0.0 start   0.7 dur   0.1 success
  build-check / Build Package                                                 q   0.0 start   0.7 dur   0.9 success
  quality-checks7 / Python 3.13 coverage shard 1                              q   0.0 start   0.7 dur   8.0 success
  quality-checks7 / Code Quality & Tests (3.11)                               q   0.0 start   0.7 dur   6.3 success
  drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest)   q   0.0 start   0.7 dur   1.2 success
  quality-checks7 / Code Quality & Tests (3.12)                               q   0.0 start   0.7 dur   8.0 success
  security-scan / Security Scanning                                           q   0.0 start   0.7 dur   0.9 success
  root-typescript-tests / Root TypeScript Tests (windows-latest)              q   0.1 start   0.8 dur   1.4 success
  quality-checks7 / Python 3.13 static                                        q   0.1 start   0.8 dur   2.2 success
  harness-self-test / select                                                  q   0.1 start   0.8 dur   0.2 success
  poshqc / PowerShell hook suites (Linux)                                     q   0.2 start   0.8 dur   9.7 success
  root-typescript-tests / Root TypeScript Tests (ubuntu-latest)               q   0.4 start   1.1 dur   0.7 success
  harness-self-test / powershell-copy / PowerShell QC                         q   0.6 start   1.6 dur   0.8 success
  harness-self-test / powershell-reference / PowerShell QC                    q   0.6 start   1.6 dur   1.0 success
  shell-coverage / Shell Coverage (Bats + kcov)                               q   1.1 start   1.8 dur   9.8 success
  poshqc / PowerShell QC shard 5                                              q   1.3 start   1.9 dur  17.2 success
  harness-self-test / dotnet-legacy / .NET QC (legacy)                        q   1.1 start   2.1 dur   2.4 success
  drm-harness-extension-tests / drm-harness Extension Tests (windows-latest)  q   1.8 start   2.4 dur   1.3 success
  poshqc / PowerShell QC shard 4                                              q   2.1 start   2.7 dur  10.8 success
  harness-self-test / python / Python QC                                      q   1.8 start   2.8 dur   0.6 success
  NPM Audit Gate / npm audit (extensions/drm-harness)                         q   2.5 start   3.1 dur   0.6 success
  NPM Audit Gate / npm audit (.)                                              q   2.8 start   3.4 dur   0.5 success
  poshqc / PowerShell QC shard 3                                              q   3.1 start   3.7 dur  11.9 success
  poshqc / PowerShell QC shard 1                                              q   3.1 start   3.8 dur  13.6 success
  poshqc / PowerShell QC shard 2                                              q   3.3 start   4.0 dur  17.6 success
  poshqc / PowerShell QC static                                               q   3.9 start   4.5 dur   4.7 success
  poshqc / PowerShell QC shard 6                                              q   4.0 start   4.7 dur  18.4 success
  NPM Audit Gate / npm audit (packages/mcp-server)                            q   4.3 start   5.0 dur   0.4 success
  harness-self-test / typescript / TypeScript QC                              q   4.1 start   5.1 dur   0.5 success
  harness-self-test / dotnet-modern / .NET QC (modern)                        q   4.2 start   5.2 dur   0.7 success
  harness-self-test / verify                                                  q   0.2 start   6.0 dur   0.4 success
  quality-checks7 / Code Quality & Tests (3.13)                               q   0.0 start   8.7 dur   1.2 success
  poshqc / PowerShell QC                                                      q   0.0 start  23.2 dur   2.0 success
  CI Required Gate                                                            q   0.3 start  25.5 dur   0.3 success
53186836659 587957258 jobs 38 span min 76.8
  Change scope                                                                q   0.0 start   0.0 dur   0.4 success
  product-rename-guard / Product Rename Guard                                 q   0.0 start   0.0 dur   0.3 success
  docs-validation / Documentation Validation                                  q   0.1 start   0.0 dur   0.4 success
  build-check / Build Package                                                 q   0.0 start   0.5 dur   1.1 success
  poshqc / PowerShell hook suites (Linux)                                     q   0.0 start   0.5 dur  11.6 success
  quality-checks7 / Python 3.13 coverage shard 2                              q   0.0 start   0.5 dur   5.5 success
  security-scan / Security Scanning                                           q   0.0 start   0.5 dur   0.8 success
  quality-checks7 / Python 3.13 coverage shard 1                              q   0.0 start   0.5 dur   9.4 success
  poshqc / PowerShell QC shard 2                                              q   0.0 start   0.5 dur  13.5 success
  poshqc / PowerShell QC static                                               q   0.0 start   0.5 dur   6.1 success
  NPM Audit Gate / npm audit (.)                                              q   0.0 start   0.5 dur   0.5 success
  drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest)   q   0.0 start   0.5 dur   1.1 success
  NPM Audit Gate / npm audit (extensions/drm-harness)                         q   0.0 start   0.5 dur   0.6 success
  drm-harness-extension-tests / drm-harness Extension Tests (windows-latest)  q   0.0 start   0.5 dur   1.8 success
  root-typescript-tests / Root TypeScript Tests (ubuntu-latest)               q   0.0 start   0.5 dur   0.9 success
  shell-coverage / Shell Coverage (Bats + kcov)                               q   0.0 start   0.5 dur   9.8 success
  quality-checks7 / Code Quality & Tests (3.12)                               q   0.0 start   0.5 dur   6.7 success
  quality-checks7 / Python 3.13 static                                        q   0.0 start   0.5 dur   1.7 success
  poshqc / PowerShell QC shard 6                                              q   0.1 start   0.5 dur  11.8 success
  quality-checks7 / Code Quality & Tests (3.11)                               q   0.1 start   0.5 dur   4.8 success
  NPM Audit Gate / npm audit (packages/mcp-server)                            q   0.2 start   0.6 dur   0.3 success
  harness-self-test / select                                                  q   0.3 start   0.7 dur   0.3 success
  CI full run                                                                 q   0.3 start   0.7 dur   0.1 success
  poshqc / PowerShell QC shard 1                                              q   0.4 start   0.8 dur  12.7 success
  poshqc / PowerShell QC shard 4                                              q   0.5 start   0.9 dur  18.6 success
  root-typescript-tests / Root TypeScript Tests (windows-latest)              q   0.6 start   1.0 dur   2.1 success
  poshqc / PowerShell QC shard 3                                              q   0.6 start   1.0 dur  16.9 success
  harness-self-test / typescript / TypeScript QC                              q   0.1 start   1.1 dur   0.3 success
  poshqc / PowerShell QC shard 5                                              q   0.8 start   1.3 dur  73.1 success
  harness-self-test / powershell-reference / PowerShell QC                    q   0.3 start   1.3 dur   1.4 success
  harness-self-test / powershell-copy / PowerShell QC                         q   0.5 start   1.4 dur   1.0 success
  harness-self-test / python / Python QC                                      q   0.5 start   1.5 dur   0.7 success
  harness-self-test / dotnet-modern / .NET QC (modern)                        q   0.6 start   1.6 dur   0.8 success
  harness-self-test / dotnet-legacy / .NET QC (legacy)                        q   1.2 start   2.2 dur   2.0 success
  harness-self-test / verify                                                  q   0.0 start   4.2 dur   0.4 success
  quality-checks7 / Code Quality & Tests (3.13)                               q   0.3 start  10.1 dur   1.7 success
  poshqc / PowerShell QC                                                      q   0.0 start  74.4 dur   2.1 success
  CI Required Gate                                                            q   0.0 start  76.5 dur   0.3 success
53183236543 225f5c646 jobs 32 span min 29.1
  Change scope                                                                q   0.3 start   0.0 dur   0.3 success
  poshqc / PowerShell QC shard 1                                              q   1.2 start   1.5 dur  15.9 success
  shell-coverage / Shell Coverage (Bats + kcov)                               q   1.6 start   1.9 dur   6.4 success
  product-rename-guard / Product Rename Guard                                 q   2.9 start   2.6 dur   0.3 success
  drm-harness-extension-tests / drm-harness Extension Tests (windows-latest)  q   2.4 start   2.8 dur   1.2 success
  poshqc / PowerShell QC static                                               q   3.2 start   3.5 dur   4.5 success
  poshqc / PowerShell hook suites (Linux)                                     q   5.0 start   5.3 dur  12.7 success
  CI full run                                                                 q   5.0 start   5.4 dur   0.1 success
  docs-validation / Documentation Validation                                  q   5.8 start   5.4 dur   0.3 success
  quality-checks7 / Code Quality & Tests (3.12)                               q   5.1 start   5.5 dur   7.7 success
  quality-checks7 / Code Quality & Tests (3.11)                               q   5.4 start   5.7 dur   3.7 success
  root-typescript-tests / Root TypeScript Tests (ubuntu-latest)               q   5.4 start   5.8 dur   0.7 success
  poshqc / PowerShell QC shard 4                                              q   5.5 start   5.8 dur  20.9 success
  drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest)   q   5.6 start   6.0 dur   1.0 success
  NPM Audit Gate / npm audit (.)                                              q   5.8 start   6.1 dur   0.5 success
  quality-checks7 / Python 3.13 coverage shard 2                              q   6.2 start   6.5 dur   8.0 success
  poshqc / PowerShell QC shard 5                                              q   6.4 start   6.8 dur  11.7 success
  poshqc / PowerShell QC shard 3                                              q   6.7 start   7.0 dur  16.9 success
  harness-self-test / select                                                  q   7.7 start   8.0 dur   0.4 success
  build-check / Build Package                                                 q   7.8 start   8.1 dur   0.9 success
  security-scan / Security Scanning                                           q   8.0 start   8.3 dur   0.8 success
  quality-checks7 / Python 3.13 coverage shard 1                              q   8.1 start   8.4 dur  10.9 success
  root-typescript-tests / Root TypeScript Tests (windows-latest)              q   8.1 start   8.4 dur   1.6 success
  harness-self-test / verify                                                  q   0.4 start   8.8 dur   0.3 success
  NPM Audit Gate / npm audit (packages/mcp-server)                            q   8.6 start   8.9 dur   0.5 success
  poshqc / PowerShell QC shard 2                                              q   8.8 start   9.1 dur  12.5 success
  NPM Audit Gate / npm audit (extensions/drm-harness)                         q   8.8 start   9.1 dur   0.4 success
  poshqc / PowerShell QC shard 6                                              q   8.9 start   9.2 dur  13.8 success
  quality-checks7 / Python 3.13 static                                        q   9.1 start   9.4 dur   1.6 success
  quality-checks7 / Code Quality & Tests (3.13)                               q   0.0 start  19.4 dur   1.5 success
  poshqc / PowerShell QC                                                      q   0.0 start  26.8 dur   1.9 success
  CI Required Gate                                                            q   0.0 start  28.7 dur   0.3 success
53182870088 cb052939b jobs 32 span min 28.4
  docs-validation / Documentation Validation                                  q   0.0 start   0.0 dur   0.3 success
  Change scope                                                                q   0.0 start   0.0 dur   0.4 success
  product-rename-guard / Product Rename Guard                                 q   0.3 start   0.3 dur   0.5 success
  security-scan / Security Scanning                                           q   0.0 start   0.4 dur   0.7 success
  quality-checks7 / Python 3.13 static                                        q   0.0 start   0.4 dur   1.5 success
  poshqc / PowerShell hook suites (Linux)                                     q   0.0 start   0.4 dur  11.7 success
  quality-checks7 / Python 3.13 coverage shard 2                              q   0.0 start   0.4 dur   5.7 success
  quality-checks7 / Python 3.13 coverage shard 1                              q   0.0 start   0.4 dur   9.0 success
  quality-checks7 / Code Quality & Tests (3.11)                               q   0.2 start   0.6 dur   4.2 success
  drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest)   q   0.4 start   0.8 dur   1.4 success
  drm-harness-extension-tests / drm-harness Extension Tests (windows-latest)  q   0.4 start   0.8 dur   1.4 success
  root-typescript-tests / Root TypeScript Tests (windows-latest)              q   0.5 start   0.9 dur   1.5 success
  poshqc / PowerShell QC static                                               q   0.7 start   1.1 dur   5.8 success
  harness-self-test / select                                                  q   1.2 start   1.6 dur   0.3 success
  build-check / Build Package                                                 q   1.3 start   1.6 dur   0.8 success
  shell-coverage / Shell Coverage (Bats + kcov)                               q   1.5 start   1.9 dur   9.9 success
  root-typescript-tests / Root TypeScript Tests (ubuntu-latest)               q   1.6 start   1.9 dur   0.7 success
  harness-self-test / verify                                                  q   0.2 start   2.0 dur   0.3 success
  quality-checks7 / Code Quality & Tests (3.12)                               q   1.8 start   2.2 dur   6.5 success
  CI full run                                                                 q   1.9 start   2.2 dur   0.1 success
  NPM Audit Gate / npm audit (packages/mcp-server)                            q   1.9 start   2.3 dur   0.4 success
  poshqc / PowerShell QC shard 6                                              q   2.0 start   2.4 dur  13.8 success
  poshqc / PowerShell QC shard 4                                              q   2.1 start   2.5 dur  11.7 success
  NPM Audit Gate / npm audit (extensions/drm-harness)                         q   2.3 start   2.7 dur   0.5 success
  NPM Audit Gate / npm audit (.)                                              q   2.4 start   2.7 dur   0.6 success
  poshqc / PowerShell QC shard 5                                              q   2.5 start   2.8 dur  13.7 success
  poshqc / PowerShell QC shard 3                                              q   2.6 start   3.0 dur   9.6 success
  poshqc / PowerShell QC shard 2                                              q   3.3 start   3.7 dur  16.7 success
  poshqc / PowerShell QC shard 1                                              q   4.1 start   4.5 dur  21.3 success
  quality-checks7 / Code Quality & Tests (3.13)                               q   0.6 start  10.0 dur   1.7 success
  poshqc / PowerShell QC                                                      q   0.0 start  25.8 dur   2.1 success
  CI Required Gate                                                            q   0.0 start  28.0 dur   0.4 success
53180129551 c4c80d2b8 jobs 38 span min 34.6
  Change scope                                                                q   0.0 start   0.0 dur   0.4 success
  product-rename-guard / Product Rename Guard                                 q   0.0 start   0.0 dur   0.4 success
  docs-validation / Documentation Validation                                  q   0.0 start   0.0 dur   0.2 success
  CI full run                                                                 q   0.0 start   0.4 dur   0.1 success
  quality-checks7 / Python 3.13 coverage shard 1                              q   0.0 start   0.4 dur   7.0 success
  quality-checks7 / Code Quality & Tests (3.12)                               q   0.0 start   0.4 dur   5.8 success
  shell-coverage / Shell Coverage (Bats + kcov)                               q   0.0 start   0.4 dur   6.5 success
  drm-harness-extension-tests / drm-harness Extension Tests (ubuntu-latest)   q   0.0 start   0.4 dur   1.0 success
  quality-checks7 / Python 3.13 static                                        q   0.0 start   0.4 dur   1.9 success
  harness-self-test / select                                                  q   0.0 start   0.4 dur   0.4 success
  build-check / Build Package                                                 q   0.1 start   0.5 dur   0.9 success
  quality-checks7 / Code Quality & Tests (3.11)                               q   0.2 start   0.6 dur   5.0 success
  poshqc / PowerShell hook suites (Linux)                                     q   0.2 start   0.6 dur   8.8 success
  NPM Audit Gate / npm audit (extensions/drm-harness)                         q   0.5 start   0.8 dur   0.4 success
  harness-self-test / powershell-reference / PowerShell QC                    q   0.4 start   1.3 dur   1.4 success
  harness-self-test / dotnet-legacy / .NET QC (legacy)                        q   0.6 start   1.4 dur   2.2 success
  root-typescript-tests / Root TypeScript Tests (ubuntu-latest)               q   1.1 start   1.5 dur   0.9 success
  harness-self-test / python / Python QC                                      q   0.7 start   1.6 dur   0.7 success
  security-scan / Security Scanning                                           q   1.2 start   1.6 dur   0.7 success
  NPM Audit Gate / npm audit (packages/mcp-server)                            q   1.9 start   2.3 dur   0.4 success
  root-typescript-tests / Root TypeScript Tests (windows-latest)              q   1.9 start   2.3 dur   1.3 success
  quality-checks7 / Python 3.13 coverage shard 2                              q   2.0 start   2.4 dur   8.1 success
  harness-self-test / dotnet-modern / .NET QC (modern)                        q   1.8 start   2.6 dur   0.8 success
  NPM Audit Gate / npm audit (.)                                              q   2.3 start   2.7 dur   0.6 success
  poshqc / PowerShell QC static                                               q   2.3 start   2.7 dur   5.7 success
  harness-self-test / typescript / TypeScript QC                              q   2.4 start   3.2 dur   0.4 success
  poshqc / PowerShell QC shard 1                                              q   2.9 start   3.3 dur  21.9 success
  poshqc / PowerShell QC shard 4                                              q   3.2 start   3.6 dur  17.8 success
  poshqc / PowerShell QC shard 3                                              q   3.2 start   3.6 dur  10.8 success
  drm-harness-extension-tests / drm-harness Extension Tests (windows-latest)  q   3.3 start   3.7 dur   1.6 success
  poshqc / PowerShell QC shard 2                                              q   4.0 start   4.4 dur  17.1 success
  poshqc / PowerShell QC shard 5                                              q   4.4 start   4.8 dur  10.7 success
  poshqc / PowerShell QC shard 6                                              q   4.9 start   5.3 dur  17.4 success
  harness-self-test / powershell-copy / PowerShell QC                         q   4.5 start   5.3 dur   0.8 success
  harness-self-test / verify                                                  q   0.0 start   6.2 dur   0.4 success
  quality-checks7 / Code Quality & Tests (3.13)                               q   0.0 start  10.5 dur   1.9 success
  poshqc / PowerShell QC                                                      q   3.5 start  28.7 dur   2.1 success
  CI Required Gate                                                            q   3.5 start  34.3 dur   0.3 success
```
