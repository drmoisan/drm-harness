# Scope, parity, and size (issue #1377)

Timestamp: 2027-01-02T18-34
Command: `git diff --name-status origin/main...HEAD`, `git status --porcelain`, `grep -rniE 'Sort\(\$\w+, *\$' .claude/lib`, `sha256sum`, and the mirror contract set
EXIT_CODE: 0
Head: 183f0226b; merge base 9d5094026

Output Summary: PASS for every item.

## Mirror contract set

| Suite | EXIT_CODE | Result |
| --- | --- | --- |
| `pytest`, five files | 0 | 40 passed, 0 failed (first try: launcher exit 75, a queue timeout) |
| `jest-extension`, two files | 0 | 12 passed, 0 failed |

| Canonical module | SHA-256 | Copies |
| --- | --- | --- |
| `.claude/lib/docs/DocsSurface.psm1` | `b9be2dad786310f25781dd110a84022ecf33a30fa8171eba191d96866be3d7fa` | equal |
| `.claude/lib/docs/DocsAnalyzerArchitecture.psm1` | `3601326bf4ededbe08350ad13b1396ce34ce36f6e89c3d42108d8b606759cfc0` | equal |
| `.claude/lib/docs/DocsAnalyzerConfigFiles.psm1` | `6d7181c58837a132e141910039f159e6343d3d31a61c858298415d1ed2f880c8` | equal |
| `.claude/lib/docs/DocsAnalyzerPythonApi.psm1` | `bc0ea15c77afdfddb356197d79bc75b7c56f3091fc738d751fb562dd15972af5` | equal |
| `.claude/lib/docs/DocsAnalyzerPythonCli.psm1` | `42a71e4089f7e50220ded41ae4393742ecde0c5a47b869ec38213e4abf71553d` | equal |
| `.claude/lib/docs/DocsAnalyzerPythonHttp.psm1` | `a894c6204371cf397dbc47a467a5b6f4813ad8f6291ed496eac80bb71585cc3f` | equal |
| `.claude/lib/docs/DocsAnalyzerRegistry.psm1` | `85112de17d622d1c9a496b4e26b619036c88d96cbfafa96bc0e8428abc686e95` | equal |
| `.claude/lib/ux-workflow/UxHandoffDocument.psm1` | `62fc5b66d8a84f20007a4e63713cc38807cb8ff4684da516332150eadf508e11` | equal, equal |

## Search for the uncast two-array sort

- The search of `.claude/lib` finds no match (`grep` exit 1).
- Each of the six docs modules calls `Get-DocsOrdinalSortedItem` once: Architecture line 144, ConfigFiles 265, PythonApi 213, PythonCli 249, PythonHttp 167, Registry 373.
- `UxHandoffDocument.psm1` uses the `[array]` and `IComparer` casts, with a comment that gives the reason.

## Changed paths

- 25 Write Set paths: 8 canonical modules, 9 copies, and 8 test files.
- Paths in the feature folder.
- `extensions/drm-harness/CHANGELOG.md`: the caller's addition to the plan, in the commit of P2-T4.
- No golden file, fixture, pack manifest, `DocsLedgerCommands*`, or `DocsPythonTokens*` file changes.

## Test diff against the merge base

- 135 lines added and 0 removed in the eight test files, so no existing case or assertion changes.
- No added line contains a skip.

| Changed test file | Lines | Local JUnit time |
| --- | --- | --- |
| `docs/DocsSurface.Tests.ps1` | 496 | 0.85 s |
| `docs/DocsAnalyzerArchitecture.Tests.ps1` | 235 | 4.56 s |
| `docs/DocsAnalyzerConfigFiles.Tests.ps1` | 335 | 3.81 s |
| `docs/DocsAnalyzerPythonApi.Tests.ps1` | 224 | 2.16 s |
| `docs/DocsAnalyzerPythonCli.Tests.ps1` | 222 | 3.29 s |
| `docs/DocsAnalyzerPythonHttp.Tests.ps1` | 207 | 2.61 s |
| `docs/DocsAnalyzerRegistry.Tests.ps1` | 394 | 0.32 s |
| `ux-workflow/UxHandoffDocument.Tests.ps1` | 138 | 0.16 s |

The paths are relative to `tests/scripts/claude-lib/`. The times come from the final full run.
