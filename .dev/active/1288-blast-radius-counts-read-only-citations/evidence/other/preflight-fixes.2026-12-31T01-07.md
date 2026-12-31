# Preflight Fixes (round two)

Timestamp: 2026-12-31T01-07
Plan: .dev/active/1288-blast-radius-counts-read-only-citations/plan.2026-12-30T19-33.md

## Fixes

1. [P1-T1] | fixture clarification (untested parser branch) | The [P2-T1] design accepts `*` bullets and ignores blank lines and single-line HTML comment lines inside `## Write Set`, but no [P1-T1] case placed such a line in a well-formed section, so a parser that treated one of them as a non-entry line would pass every case. The `derives a path cited only in plan prose` case now carries one `*` bullet entry, a blank line, and a single-line HTML comment line in its write set. The asserted value (the write-set-derived list holding the prose-cited path) is unchanged, and the case still fails before [P2-T1].
2. `## Pre-Mortem` (Coverage bullet) | literal correction (branch list) | The per-branch case list now names the `*` bullet, blank line, and HTML comment line branches covered by fix 1.

## Round-One Defect Disposition

The round-one substantive defect ([P1-T1] lacked failing tests for the `### Write Set` heading, the `## Write Set (draft)` heading, an empty backticked token, and a level-1 section end, plus the [P1-T4] expected-failure list) is resolved: [P1-T1] carries `ends the section at a level-1 heading` and the three added fallback shapes, the companion-path sentence names bullets 4, 5, 6, 8, and 9 in the renumbered list, and [P1-T4] lists `ends the section at a level-1 heading` among the expected failures.
