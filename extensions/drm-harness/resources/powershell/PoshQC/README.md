# PoshQC

PoshQC is a lightweight PowerShell quality gate that wraps Invoke-Formatter, PSScriptAnalyzer, and Pester with repo-safe defaults. It targets both Windows PowerShell 5.1 and PowerShell 7.6+.

## What it does

- Formats PowerShell code with consistent indentation and pipeline alignment.
- Lints with PSScriptAnalyzer using a strict, dual-runtime ruleset.
- Runs Pester tests with code coverage (JaCoCo output), plus an optional Koverage-friendly copy.
- Provides a single suite entry point that can format, analyze, and test a selected workspace scope.
- Provides a one-time dependency installer for PSScriptAnalyzer and Pester.

## Requirements

- PowerShell 5.1 or 7.6+
- Modules: PSScriptAnalyzer 1.25.0, Pester 6.2.0 or later, below 7.0 (installed automatically via the helper if missing)

## Getting started

1) Install dependencies (CurrentUser scope):

   ```powershell
   Import-Module ./PoshQC.psm1
   Install-PoshQCTool  # alias: Install-PoshQCTools
   ```
2) Format everything under the repo root:

   ```powershell
   Import-Module ./PoshQC.psm1
   Invoke-PoshQCFormat -Root .
   ```
3) Lint with PSScriptAnalyzer:

   ```powershell
   Invoke-PoshQCAnalyze -Root .
   ```
4) Test with Pester + coverage:

   ```powershell
   Invoke-PoshQCTest -Root .
   ```

5) Run the full suite against a selected scope:

   ```powershell
   Import-Module ./PoshQC.psm1
   Invoke-PoshQCSuite -Root . -ScanFolders @('scripts', 'tests/powershell')
   ```

   - Writes JUnit XML to `artifacts/pester/pester-junit.xml`.
   - Writes JaCoCo XML to `artifacts/pester/powershell-coverage.xml`.
   - Also emits `*.koverage.xml` (relative paths) for VS Code Coverage Gutters and Koverage. Disable with `-DisableKoverageCopy` or override the path with `-KoverageOutputPath`.

## Functions

- `Install-PoshQCTool` / `Install-PoshQCTools`: install required modules.
- `Invoke-PoshQCFormat`: run Invoke-Formatter across the repo, honoring exclusions.
- `Invoke-PoshQCAnalyze`: run PSScriptAnalyzer with the bundled settings.
- `Invoke-PoshQCSuite`: run format, analyze, and test in one pass, optionally narrowing the scan scope with `-ScanFolders`.
- `Invoke-PoshQCTest`: run Pester using the bundled runsettings, including coverage and optional Koverage copy.
- `Convert-PoshQCCoverageToRelative`: utility to strip repo-root prefixes and write a `.koverage.xml` copy (used internally by `Invoke-PoshQCTest`).
- `Get-PoshQCShardSlice`: select one shard's test files; with `-Weight` (non-negative values, for example text sizes in bytes) the heaviest files are assigned first to the least-loaded shard, and a negative weight is rejected.
- `New-PoshQCShardManifest`: build the in-memory shard manifest (`shardIndex`, `shardCount`, `all`, `selected`, `selectedFullPath`).
- `Test-PoshQCShardCompleteness`: throw unless a set of shard manifests selects every test file exactly once.
- `Test-PoshQCShardTestCount`: throw unless the shard test counts sum to a discovery-pass test count.
- `Select-PoshQCLaneIncludedTestFile`: keep only the test files whose name ends with a lane suffix; throw when none does (issue #1307).
- `New-PoshQCLaneManifest`: build the in-memory manifest of a lane run (`all`, `selected`).
- `Test-PoshQCLaneCompleteness`: throw unless the shard manifests and the lane manifest together select every test file exactly once.
- `Merge-PoshQCCoverageReport`: merge the JaCoCo XML texts of the shards at LINE granularity (no file I/O, no threshold).
- `Get-PoshQCCoverageLineSummary`: return covered, missed, total, and percent from a report's LINE counter.
- `Invoke-PoshQCParallelTest`: run the Pester suite, a selection, or one outer shard as concurrent shard processes on one machine and merge the results (see Concurrent runs below).
- `Get-PoshQCParallelWorkerCount`: return the default worker count, half the logical processors, at least 1 and at most 8.
- `Merge-PoshQCJunitReport`: merge the JUnit XML texts of the shards into one report (no file I/O).
- `ConvertTo-PoshQCShardWeight` / `Export-PoshQCShardWeight`: build the measured shard-weights document from JUnit reports, and write it to a file.
- `Get-PoshQCVendoredCoverageStatus`: classify each `.push-down-manifest.json` entry and each coverage candidate as `exempt`, `modified`, `missing`, or `unlisted` (issue #1049; see Vendored push-down exemption below).
- `Invoke-PoshQCLeakScan`: statically scan the Pester test files and `.ps1` helpers under `tests/` for environment, global variable, global function, location, and process-directory changes that no restore pairs with (issue #1096). It runs no test. Findings are compared with `config/poshqc-leak-allowlist.json`, whose entries each carry a reason; an absent allowlist is empty. An unallowlisted finding, a stale allowlist entry, an invalid allowlist, a file read failure (kind `read-error`), or a parse failure (kind `parse-error`) is logged as one `path | line | kind | name` message and ends in a throw. A file that cannot be read is not parsed. Default folders are the configured test scan folders under `tests/`.

## Configuration

- PSScriptAnalyzer settings: `./settings/pssa.settings.psd1`
   - Enforces compatible syntax for 5.1 and 7.6, 4-space indentation, ShouldProcess for state-changing functions, and safety guards (no Invoke-Expression, no global vars, etc.).
- Pester settings: `./settings/pester.runsettings.psd1`
  - Runs tests under `scripts` and `tests/powershell`, outputs JUnit XML and JaCoCo coverage, and enables coverage. The shipped runsettings carry no `CodeCoverage.Path` list; `Invoke-PoshQCTest` derives the coverage population from the workspace (see Coverage population below).
  - Coverage uses Pester's profiler-based mode (`CodeCoverage.UseBreakpoints = $false`, issue #953), which needs Pester 6.2 or later and is faster than breakpoint mode on the same coverage population. The PoshQC suites target PowerShell 7; profiler mode under Windows PowerShell 5.1 is not exercised in CI. To use breakpoint mode, pass a settings file with `UseBreakpoints = $true` through `-SettingsPath`.
  - When `-ScanFolders` is supplied to `Invoke-PoshQCSuite` or the lower-level commands, the suite narrows discovery to those workspace-relative or workspace-contained folders.
- Coverage population (issue #527): `Invoke-PoshQCTest` measures the same file set for the same workspace whichever module copy is loaded.
  - Workspace configuration: `config/poshqc-coverage.json` with the schema `{"version": 1, "roots": [...]}`. Each root is a workspace-relative folder. The file is validated fail-fast, and every error names `config/poshqc-coverage.json`: empty content, invalid JSON, a `version` other than 1, a missing or non-array `roots`, and a blank, absolute, or `..`-segment entry are rejected. An empty `roots` array yields an empty population.
  - Precedence, reported as the source name: (1) `settings` - a caller-supplied settings file (`-SettingsPath` other than the module's own `settings/pester.runsettings.psd1`) with a non-empty `CodeCoverage.Path` is honored, and each entry that does not exist is pruned and logged; a `CodeCoverage.Path` list in the module's own settings file is ignored and the ignore is logged. (2) `config` - `config/poshqc-coverage.json` exists. (3) `fallback` - the effective test scan folders: explicit `-ScanFolders`, else `config/poshqc-scan.json`, else the settings `Run.Path`.
  - Built-in exclusions: `.ps1` and `.psm1` files only; files named `*.Tests.ps1` are excluded, as are files whose first root-relative segment is `tests` and files under any root-relative directory named in `DefaultExcludedDirs` (for example `node_modules`, `artifacts`, `.venv`). A nonexistent root is skipped with a warning.
  - An empty population disables coverage for that invocation, logs `Code coverage disabled for this invocation`, and still runs the tests.
  - Each run logs `Code coverage population: source=<source>; files=<count>` before Pester starts.
- Sharded runs (issue #953): `Invoke-PoshQCTest -ShardIndex <n> -ShardCount <N>` runs only shard n of N.
  - Test files are weighted by measured duration first (issue #1048): when `config/poshqc-shard-weights.json` exists at the workspace root, a listed file weighs its milliseconds and a file without an entry weighs the median of all listed values, so bytes and milliseconds are never mixed. Without the weights file, test files are weighted by the UTF-8 size in bytes of their text with CRLF line endings counted as LF, so runners whose checkouts differ only in line-ending conversion compute the same assignment. Files are assigned heaviest first to the shard with the least assigned weight (ties: fewer files, then the lower shard index; equal weights are taken in ordinal path order).
  - Weights file format: `{"version": 1, "unit": "ms", "files": {"<repository-relative forward-slash path>": <non-negative integer milliseconds>}}`. A document with another `version`, another `unit`, an empty `files` map, a non-relative key, or a negative or non-integer value is rejected with an error that names `poshqc-shard-weights.json`. Entries for files that no longer exist are ignored. The file is committed, so every CI shard computes the same assignment; stale or missing entries affect wall-clock time only, because the completeness and test-count checks still guard that every file runs once.
  - Regenerate the weights from the shard JUnit files of several normal full CI runs, not from a local run (local durations differ from the runner's). Each value is the per-file median over the runs (issue #1370), because the time of one file differs between runs by a factor of up to about two. `ConvertTo-PoshQCShardWeight` maps each JUnit `testsuite` name, an absolute path on the runner, to the path from its first `tests` or `scripts` segment, sums seconds per file, and returns integer milliseconds with sorted keys. Call it once per run, because it adds the times of all reports that it receives. Keep only the files of the newest run; for an even number of values use the mean of the two middle values. List the newest run first:

    ```powershell
    Import-Module ./scripts/powershell/PoshQC/PoshQC.psd1
    $runs = @(foreach ($id in '<newest run id>', '<run id>', '<run id>') {
            gh run download $id --pattern 'poshqc-test-results-shard-*' --dir "<download dir>/$id"
            $reports = @(Get-ChildItem -LiteralPath "<download dir>/$id" -Recurse -Filter pester-junit.xml | ForEach-Object { Get-Content -Raw -LiteralPath $_.FullName })
            (ConvertTo-PoshQCShardWeight -JunitText $reports).files
        })
    $files = [ordered]@{}
    foreach ($path in $runs[0].Keys) {
        [long[]] $values = @($runs | Where-Object { $_.Contains($path) } | ForEach-Object { $_[$path] } | Sort-Object)
        $low = $values[[int] [math]::Floor(($values.Count - 1) / 2)]
        $high = $values[[int] [math]::Floor($values.Count / 2)]
        $files[$path] = [long] [math]::Round(($low + $high) / 2, [MidpointRounding]::AwayFromZero)
    }
    [ordered]@{ version = 1; unit = 'ms'; files = $files } | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath config/poshqc-shard-weights.json -Encoding utf8
    ```

    `Export-PoshQCShardWeight` writes the weights of one run.
  - `-ShardFileListPath <path>` writes the shard manifest (`shardIndex`, `shardCount`, `all`, `selected`) as JSON through the `-WriteShardFileList` seam.
  - A shard that selects no test file (more shards than test files) stops with an error before Pester runs.
  - `Merge-PoshQCCoverageReport` merges the shard reports with `ci = max(ci)` per line and recomputes the LINE and INSTRUCTION counters, so the merged LINE figures are exact. It omits `class` and `method` elements and METHOD and CLASS counters, because those cannot be recomputed from line hits.
- Output-path parameters (issue #1048): `Invoke-PoshQCTest -TestResultPath <path> -CoverageOutputPath <path>` replace the JUnit and coverage output paths of the settings file for one invocation; a relative path is resolved against `-Root`. When a parameter is omitted or blank, the settings value is used.
- Concurrent runs (issue #1048): `Invoke-PoshQCParallelTest -Root . [-WorkerCount <n>]` runs the suite as concurrent shard processes on one machine. Each shard runs Pester 6 in a separate `pwsh` process; the VS Code task `PoshQC: 4 test (Pester, parallel)` runs it.
  - The worker count defaults to half the logical processor count, at least 1 and at most 8 (`Get-PoshQCParallelWorkerCount`); `-WorkerCount` overrides it. No more workers run than the run has test files.
  - Batches (issue #1364): the files are divided into batches of about 50, in a multiple of the worker count, and never fewer than the workers. Each batch is one shard in its own process, so the memory of a finished batch is released. Batches start in index order, each when a worker is free. `-FilesPerBatch` (50, issue #1370) sets the batch size: a larger batch has fewer cold starts and needs more memory.
  - Limits (issue #1364): a run ends its shard processes and returns `ExitCode` 1 without a merged artifact after `-DurationLimitMinutes` (20), or after `-ProgressLimitMinutes` (10) in which no shard log grew and no batch finished. The log names the limit with its parameter, the elapsed time, and the unfinished batches. The duration limit does not depend on the worker count, so a machine with fewer workers may need a higher `-DurationLimitMinutes` for a full run.
  - Memory (issue #1364): while another batch runs, a further batch starts only when at least 2 GB is available. Each running batch that started less than 30 seconds ago counts as 1 GB that is not yet visible in the available memory. With no batch running it starts anyway and logs a warning. An unreadable value is ignored.
  - Each shard runs `Invoke-PoshQCTest -ShardIndex <i> -ShardCount <N>` with its JUnit and manifest files and its console log (`shard.log`, standard error in `shard.log.err`) under `artifacts/pester/parallel/shard-<i>/`.
  - After every shard has exited, the runner checks the manifests with `Test-PoshQCShardCompleteness`, merges the JUnit reports with `Merge-PoshQCJunitReport`, and writes `artifacts/pester/pester-junit.xml`. A run with coverage also writes `artifacts/pester/powershell-coverage.xml` and the `powershell-coverage.koverage.xml` copy.
  - Coverage (issue #1364): a full run always measures coverage; a scoped run only with `-Coverage`. The runner prepares the coverage points once and writes them to `artifacts/pester/parallel/coverage-points.tsv`. Each shard runs `Invoke-PoshQCTest` with `-DisableCoverage`, traces those points, and writes the executed ones to `coverage-hits.tsv` in its folder; the runner unites them and writes one report with the lines that Pester's own report has. The preparation uses internal functions of Pester 6. When one is missing, the run returns `ExitCode` 1, names it, and starts no shard.
  - Outer shard (issue #1370): `-ShardIndex <i> -ShardCount <N> -ShardFileListPath <path>` limits the run to the files of shard i of N, for example one CI job, and divides only those files among the child processes. The three parameters are given together and never with `-TestPath`; any other combination, a blank path, or an index outside 1 to N throws before any work. Coverage is always measured. The manifest of the outer shard (`shardIndex`, `shardCount`, `all`, `selected`) is written unchanged to `-ShardFileListPath`, relative to `-Root`, before the first child starts, so `Test-PoshQCShardCompleteness` can check the outer shards together. When the preparation fails, no manifest is written and `ExitCode` is 1.
  - Explicit file list (issue #1370): an outer shard or a scoped run writes its files once, one path per line, to `artifacts/pester/parallel/test-files.txt` before the first child starts, and every child reads the list from that file. The child command has no file names, so its length does not depend on the number of files. PowerShell and Pester process the command text again and again while tests run, so a long list in the command made every test slower.
  - The merged JUnit root carries the summed `tests`, `errors`, `failures`, and `disabled` counts, every shard's `testsuite` elements with `id` renumbered from 0, and a root `time` equal to the longest shard's root `time`: the shards run at the same time, so the longest shard is the wall-clock time of the run, not the sum of test time.
  - The runner returns an object with `ExitCode`, `WorkerCount` (concurrent shard processes), `WallClockSeconds`, and per-shard exit codes and log paths. `ExitCode` is 0 only when every shard exited 0, wrote its outputs (JUnit, manifest, and, in a run with coverage, hits), passed the completeness check, and merged; otherwise it is 1 and no merged artifact is written, so a partial result never replaces a full one. The runner never calls `exit`; the VS Code task exits with the returned `ExitCode`.
- Lane exclusions (issue #1158): `Invoke-PoshQCTest`, `Invoke-PoshQCSuite`, and `Invoke-PoshQCParallelTest` accept `-ExcludeTag <string[]>` and `-ExcludeTestFileSuffix <string[]>`, both empty by default. Tags are appended to the settings `Filter.ExcludeTag`. Suffixes remove every enumerated test file whose name ends with one of them (case-insensitive) before sharding; on an unsharded run that removes a file, `Run.Path` becomes the kept file list. `Invoke-PoshQCParallelTest` writes each non-empty parameter into the shard command text as an `@(...)` array of single-quoted values. The test-execution launcher (`.claude/skills/test-execution-policy/`) passes the configured integration and golden lanes through these parameters; omitting both keeps today's behavior.
- Lane runs (issue #1307): `Invoke-PoshQCTest -IncludeTestFileSuffix <string[]>` runs only the enumerated test files whose name ends with one of the suffixes (case-insensitive), with coverage as configured, and throws before Pester starts when none does. `-LaneFileListPath <path>` also writes the lane manifest (`all`, `selected`) as JSON through the `-WriteShardFileList` seam. Both are empty by default, which keeps today's behavior; the concurrent runner passes neither. The CI job `poshqc / PowerShell QC integration lane` uses them, and `Test-PoshQCLaneCompleteness` checks its manifest together with those of the shards.
- Scoped runs (issue #1158): `Invoke-PoshQCParallelTest -TestPath <string[]>` runs only the given test files and folders. The `-ResolveTestFile` seam (default `Resolve-PoshQCParallelTestFile`) resolves each path against `-Root`: a `*.Tests.ps1` file counts as itself, a folder yields its `*.Tests.ps1` files recursively, an absent path yields none, and a file whose name ends with an `-ExcludeTestFileSuffix` value is dropped; the result is root-relative with forward slashes, sorted, and unique. When no file remains, the runner logs the given paths and returns `ExitCode` 1 without starting a shard. Above 200 files it logs a message that asks for only the files that the change affects (issue #1364). Every shard receives the resolved list as `-ScanFolders`. The merged files then cover the selection only and are not gate evidence. A scoped run first deletes the merged coverage files of earlier runs; with `-Coverage` it writes new ones from the hits of its selection. The launcher `pester` suite passes `-TestPath` through, for example `sh .claude/skills/test-execution-policy/scripts/run-test-suite.sh pester -TestPath tests/scripts/powershell/PoshQC`. Omitting `-TestPath` keeps today's behavior.
- Vendored push-down exemption (issue #1049): a destination repository that receives pushed-down files can exempt each pushed-down file that is still unchanged from its coverage population.
  - Opt-in: `"exempt_unchanged_push_down_files": true` in `config/poshqc-coverage.json` (boolean; `version` stays 1). Absent or `false` keeps today's behavior and writes no report; any other value is rejected with an error that names `config/poshqc-coverage.json`.
  - Scope: the opt-in applies to the `config` source only; the `settings` and `fallback` sources are unchanged.
  - Status vocabulary, from `.push-down-manifest.json` at the destination root, matched ordinally and case-sensitively: `exempt` (listed, present, a regular file, and its canonical hash equals the recorded `sha256`), `modified` (listed and the hash differs, or the path is a symbolic link or other reparse point), `missing` (listed and absent), and `unlisted` (in the population and not listed). Only `exempt` files leave the population; a file the destination adds, for example a hook under `.claude/hooks/`, is `unlisted` and stays covered. The canonical hash is the lowercase hex SHA-256 of the raw bytes after CR LF and then lone CR become LF.
  - Report: each opted-in run writes `vendored-coverage-exemptions.json` beside the coverage output file (`artifacts/pester/` by default and in an `Invoke-PoshQCParallelTest` run with coverage, and `artifacts/pester/` when the run has no coverage output path). It holds `{"entries": [...]}` with `path`, `status`, `manifest_sha256`, and `actual_sha256` per record, sorted ordinally by `path`, with no timestamp and no absolute path. PoshQC MCP results carry no output, so the report is the record of what was exempted.
  - Fail-closed behaviors: an invalid manifest (invalid JSON, a missing or non-semver `schema_version`, a major version other than 1, a missing `files` object, a malformed `sha256`, or an absolute, drive-letter, UNC, backslash, or `..` path) fails the run before Pester starts, with an error that names `.push-down-manifest.json`; an absent manifest exempts nothing and logs exactly one warning.
  - Ownership policy: pushed-down code is tested upstream, in the repository that publishes it. A modified copy is owned and tested by the destination, and it stays in the population until it is reverted or deleted and pushed down again. A destination may remove its recreated duplicate tests of unmodified pushed-down files; the report shows which files they covered.

## Typical workflow

- Day-to-day: run `Invoke-PoshQCFormat`, `Invoke-PoshQCAnalyze`, then `Invoke-PoshQCTest` before committing.
- Bundled / scoped: run `Invoke-PoshQCSuite -Root . -ScanFolders @('scripts', 'tests/powershell')` when you want the suite to focus on selected workspace folders.
- CI: call `Invoke-PoshQCParallelTest`, with the outer-shard parameters when several jobs divide the suite, exit with the returned `ExitCode`, and consume the JUnit/JaCoCo artifacts. This repository does so in `.github/workflows/_poshqc.yml`: the shard jobs pass `-ExcludeTestFileSuffix` with the lane suffixes, and the integration lane job runs the excluded files with `Invoke-PoshQCTest -IncludeTestFileSuffix` (issue #1307). `Invoke-PoshQCTest` runs the same tests in one process.

## Notes for standalone use

- Place `PoshQC.psm1`, `PoshQC.psd1`, and the `settings/` folder together; import the module from that directory.
- Adjust `settings/pester.runsettings.psd1` and `settings/pssa.settings.psd1` to match your repo paths and policies. Declare coverage roots in `config/poshqc-coverage.json` at the workspace root rather than in the runsettings.
