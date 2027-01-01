# Fail-before proof of the self-review finding (P2-T3, returned to P1-T1)

Timestamp: 2027-01-01T17-25
Command: `pwsh -NoProfile -File SCRATCH/issue-1337-c2casesmid.ps1`, which evaluates every new case with the predicate of commit `5abd66015`
EXIT_CODE: 0
Output Summary: 4 of 310 cases gave the wrong result before the edit. After the edit, all 310 cases give the expected result. The script reports results and always exits 0.

The self-review applied AC-10 to options that follow the accepted form. `npm config get prefix` showed that npm reads `--prefi`, `-prefix`, and `-prefi` as `--prefix`, so such an option moves npm out of W. The leg declined only `--prefix` and `-C`. This was a FAIL row, so it was corrected and the phase restarted at P2-T1.

| Command | Expected | Before the edit |
|---|---|---|
| `npm --prefix <W> run lint --prefi .` | declined | accepted |
| `npm --prefix <W> run lint -prefix .` | declined | accepted |
| `npm --prefix <W> run lint --silent` | declined | accepted |
| `sh '<launcher of W> ' pytest`, with a space at the end of the quoted path | declined | accepted |

Two rules follow from this. npm gets no option of its own after the script name; words after `--` belong to the script, and npm was shown not to read them. The launcher path has the same check for white space as every other path. The same probe showed that `poetry -C <W> run` passes a later `-C`, `--directory`, `-P`, or `--project` to the tool and keeps its directory, so no change is needed there.
