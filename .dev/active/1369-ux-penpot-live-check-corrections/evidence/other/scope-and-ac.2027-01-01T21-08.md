# Scope and acceptance criteria

Timestamp: 2027-01-01T21-08
Command: git merge-base origin/epic/ux-gated-workflow-integration HEAD; git diff --name-status <merge base>; git status --porcelain
EXIT_CODE: 0
Output Summary:
- changed paths outside the feature folder: UxPenpotJournal.psm1 and its bundle copy, penpot-live-check-runbook.md and its bundle copy, UxPenpotReadBack.Tests.ps1 (new), UxPenpotRunbook.Tests.ps1, the promoted potential record, and the Codex preimplementation gate hook with its bundle copy
- every path is covered by ## Write Set; the two Codex hook paths were added to it during execution, because the main session added that fix to this item
- the module diff does not touch ConvertTo-UxPenpotCanonicalJson, Get-UxPenpotOperationId, or Add-UxPenpotJournalRecord
- each bundle copy is byte-identical to its source
- AC1: UxPenpotReadBack.Tests.ps1 "names the tolerance 0.001 and documents it" and "applies the tolerance to a number nested in an array and an object"
- AC2: "reads <Actual> as 120 for <Kind>" (4 of 4)
- AC3: "is full for <Actual>, within the tolerance", "is none for <Actual>, above the tolerance", "is full at the exact limit"
- AC4: "compares a <Type> exactly" (4 of 4) and "keeps a nested <Difference> as a mismatch" (5 of 5)
- AC5: UxPenpotJournal.Tests.ps1, including "is the SHA-256 of the canonical JSON", unedited and passing
- AC6 and AC7: UxPenpotRunbook.Tests.ps1 token cases
- AC8: UxEvidence.Manifest.Tests.ps1 bundle context and a byte comparison
- results are from evidence/qa-gates/pester.2027-01-01T21-07.md; no criterion depends on integration CI
