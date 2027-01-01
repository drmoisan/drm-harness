# Research: numeric tolerance in the Penpot read-back comparison (Issue #1369)

Basis: reading of the sources listed below. No test was run and no Penpot tool was called.

- `.claude/lib/ux-evidence/UxPenpotJournal.psm1`, `UxPenpotObservation.psm1`, `Invoke-UxPenpotAdapter.ps1`, `penpot-live-check-runbook.md`
- `.claude/lib/ux-workflow/UxCommon.psm1`
- `tests/scripts/claude-lib/ux-evidence/` (journal tests, fixtures helper, runbook tests)
- The live check record `penpot-live-check.2027-01-01T19-12.md` of issue #1329 (not edited)

## 1. Design: a separate value comparison

`Compare-UxPenpotReadBack` compares each property by the canonical JSON text of both values. `ConvertTo-UxPenpotCanonicalJson` also produces the `op_id` hash input and each journal line, so it must not change. Do not round values inside it or before journaling.

Add one private (not exported) function in `UxPenpotJournal.psm1` and call it from the `$held` filter in place of the text comparison:

```
Test-UxPenpotValueMatch -Expected <payload value> -Actual <read-back value>   -> [bool]
  1. canonical text of both is equal (-ceq)  -> true
  2. both are numbers                        -> |expected - actual| <= tolerance
  3. both are lists                          -> same count, and every index matches (recurse)
  4. both are objects                        -> same key count, every expected key present (case-sensitive), values match (recurse)
  5. otherwise                               -> false
```

- Step 1 keeps every result that is a match today, so the change only adds matches, and only for numbers.
- "Number" means `-is [int]`, `[long]`, `[double]`, or `[decimal]`, the same set as `Test-UxInteger`.
- Parameters need `[AllowNull()]`, `[AllowEmptyString()]`, and `[AllowEmptyCollection()]`, as the canonical function has.
- Read keys as the canonical function does (`PSBase.Keys` or `PSObject.Properties`), and test and read them with `Test-UxField` and `Get-UxField`. `Get-UxField` keeps empty and one-element lists intact.
- The module is 442 lines; the function keeps it under or near 500.
- `Get-UxPenpotOperationId`, `Add-UxPenpotJournalRecord`, and `Resolve-UxPenpotResume` need no change.
- Update the `.DESCRIPTION` of `Compare-UxPenpotReadBack` to state the tolerance.

Rejected alternatives: rounding inside the canonical JSON (changes `op_id` and the journal format); rounding both values before a text comparison (two values that differ by very little can round to different results); relative tolerance (see section 2).

## 2. Tolerance

Decision: absolute, inclusive, `$script:ReadBackNumberTolerance = 0.001`, declared beside `$script:DispatchLimit` with a comment. Match condition: `[Math]::Abs([double] $Expected - [double] $Actual) -le $script:ReadBackNumberTolerance`.

- Observed deviations from 120 are 0.0000048 and 0.0000024 (reported, not re-measured). Both are far below 0.001.
- Single-precision spacing grows with magnitude: about 0.0000076 at 120, 0.00012 at 1024 to 2048, and 0.00098 at 8192 to 16384. An absolute 0.001 therefore covers one unit of single-precision spacing for magnitudes below 16384. Beyond that, noise can exceed it. The failure is then the current behavior (a mismatch), not a new one.
- The origin of the noise is not established. If Penpot derives a width from coordinates, the error would follow the coordinate magnitude rather than the width. A tolerance relative to the property value would not track that, which is a further reason against the relative form.
- A relative form also needs an absolute floor for values near 0, adds a second constant, and becomes large for large values (1e-6 relative is 1 unit at 1,000,000).
- Consequence to document: a property change smaller than or equal to 0.001 cannot be told apart from the old value, so the fallback would treat it as applied. The assumption that design changes are larger than this is a judgment and was not verified against Penpot's precision.

Boundary behavior: a difference equal to the tolerance matches. Binary floating point makes `120.001 - 120` not exactly 0.001, so do not place an exact-boundary test at 120. Use:

- both sides: payload 120 with read-back 120.0009 (match) and 120.0011 (no match), and the mirrored values below 120;
- exact boundary, if wanted: payload 0 with read-back 0.001 (match).

## 3. Nested values

Decision: apply the same tolerance to numbers at any depth inside object and array properties.

Reason: a property value may be an array or object that carries numbers (for example fills, strokes, or shadows). The comparison serializes the whole value, so noise in one nested number would make the whole property a mismatch and lead to the same wrong result as finding 1. Noise was observed only on a top-level width; that nested numbers show it too is an inference. The first acceptance criterion says "numeric property values", so the plan should state that it reads this as including nested numbers, and add one test for it.

## 4. Numeric types and edge cases

Types from `ConvertFrom-UxJsonByte`: an integral number within the 32-bit range becomes `[int]` (so `120.0` becomes `120`); every other number becomes `[double]`. The parser never produces `long`, `decimal`, or `BigInteger`. Both the journaled payload and the observation go through this parser. Hand-built inputs in tests can hold other types.

| Case | Behavior |
| --- | --- |
| `int` against `double` | Compared numerically |
| `long`, `decimal` (direct callers only) | Converted to `double`; precision loss above 2^53 is possible and not reachable from parsed input |
| `BigInteger`, other numeric types | Not in the number set; exact text comparison |
| Integers beyond 32 bits from JSON | Parsed as `double`; above 2^53 distinct integers can already collapse today |
| Boolean | Not a number; `$true` does not match 1 |
| Number against numeric string | No match |
| Two strings | Exact, case-sensitive |
| `null` | Matches only `null`; `null` does not match 0 |
| NaN, Infinity | Not valid JSON literals. If one arises, step 1 keeps today's text equality and a NaN difference is never within tolerance |
| Object keys | Same set, case-sensitive, order ignored |
| Arrays | Same length, order significant; empty matches empty only |
| Array against object or scalar | No match |
| Top-level properties and shape name | Unchanged: extra board properties are ignored, a missing property is not held, names use `-ceq` |

## 5. Tests

Existing tests affected: none expected. The numeric mismatches they assert are large (64 against 120), the operation id tests do not use the comparison, and no test asserts that two values within 0.001 differ. Not verified by a run.

New tests: the journal test file is 511 lines, above the 500-line guidance. Put the new cases in `tests/scripts/claude-lib/ux-evidence/UxPenpotReadBack.Tests.ps1` and call `Compare-UxPenpotReadBack` through `InModuleScope UxPenpotJournal` with in-memory tables. This needs no journal mocks. Remove the imported modules in `AfterAll`, as the existing file does.

- 120.0000048 and 119.9999976 for 120, each for `create` and `property-change`, return `full`.
- Both sides of the limit (section 2). With a second matching property, an out-of-tolerance value gives `partial`; with width as the only property of a `property-change`, it gives `none`.
- One test each: string, boolean, null, and number against numeric string stay exact.
- One nested case within tolerance and one above it; array length or order and an extra nested key remain mismatches.
- `op_id`: the existing test against the fixed hash already covers the unchanged identifier.

## 6. Runbook edits

Section 8 (I1): keep the table row and its SVG route, and add below the table:

> Observed on 2027-01-01 in Claude Code: I1 does not hold. The PNG export is saved as a file, so the agent can store it. This check keeps the SVG route of section 7. Codex was not observed.

The observation is marked "reported" in the live check record; do not claim more than that.

Section 3 (observation fields): add a bullet:

> `session_id` is the Penpot session id. Read it with `execute_code` from `penpot.currentUser.sessionId`. An empty value is reported as `PENPOT_DISCONNECTED`. It is not the `<session>` name passed as `-SessionId`.

The code confirms the second part: `ConvertTo-UxPenpotClassification` returns `PENPOT_DISCONNECTED` with reason `no_session` for a missing or blank value, after the checks for a missing tool, file system access, and a suspended tab. The property name `penpot.currentUser.sessionId` is reported by the live check and was not verified here.

`UxPenpotRunbook.Tests.ps1`: the existing section and token assertions are unaffected, provided no heading or listed token is removed and no `userToken=` is added. The count of six code files stays, since no code file is added to the library. Optionally add `penpot.currentUser.sessionId` to the token list.

Bundle copies to keep byte-identical: `UxPenpotJournal.psm1` and `penpot-live-check-runbook.md` under `extensions/drm-harness/resources/claude-customizations/.claude/lib/ux-evidence/`.

## Pre-Mortem

- Review checklists: a reviewer may read nested tolerance as beyond the criterion wording, or find the sub-tolerance change undocumented. Mitigation: state both in the plan and the function help.
- Coverage: the object and list branches could stay unexecuted. Mitigation: the nested match and mismatch tests in section 5.
- Mirror parity: a bundle copy left unchanged fails the resource contract test. Mitigation: a task that copies both files and runs that test. No fact in the execution-environment brief changes.
- File size: adding cases to the 511-line journal test file moves it further past guidance. Mitigation: the new test file; the module stays far below 800.
- Test isolation: a module left imported can affect other files in the same shard. Mitigation: `Remove-Module` in `AfterAll`, no files written.
- CI-only behavior: an exact-boundary assertion on inexact decimals could be wrong. Mitigation: boundary values from section 2. No path or platform dependence is introduced.
- Evidence: finding 1 has no existing failing test. Mitigation: run the new noise tests before the fix and record the failure under `evidence/regression-testing/`.
