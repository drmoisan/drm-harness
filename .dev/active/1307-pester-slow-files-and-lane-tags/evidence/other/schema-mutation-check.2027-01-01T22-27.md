Timestamp: 2027-01-01T22-27
Command: git grep for the callers of Get-DocsComposedSchemaSet and for assignments to, and mutating calls on, Schemas, Value, and schema or composed variables, before the [P4-T2] edit
EXIT_CODE: 0
Output Summary: no production or test caller writes to Schemas or to a Value dictionary of a composed set, so no caller needs a copy.

| Caller | Writes to `Schemas` or a `Value` |
|---|---|
| `.claude/lib/docs/DocsInventory.psm1` line 211 | no |
| `.claude/lib/docs/DocsLedgerCommands.psm1` line 262 | no |
| `.claude/lib/docs/DocsPageCheck.psm1` line 397 | no |
| `.claude/lib/docs/DocsProfileCommands.psm1` line 109 | no |
| `.claude/lib/docs/DocsReferenceWriter.psm1` line 393 | no |
| `.claude/lib/docs/DocsSurfaceDeltaCommands.psm1` line 179 | no |
| `tests/scripts/claude-lib/docs/DocsAuthorPageTemplates.Acceptance.Tests.ps1` line 36 | no |
| `tests/scripts/claude-lib/docs/DocsInventory.PythonNative.Tests.ps1` line 23 | no |
| `tests/scripts/claude-lib/docs/DocsInventory.Tests.ps1` line 32 | no |
| `tests/scripts/claude-lib/docs/DocsInventorySnapshot.Tests.ps1` line 28 | no |
| `tests/scripts/claude-lib/docs/DocsLedger.TestSupport.psm1` line 85 | no |
| `tests/scripts/claude-lib/docs/DocsPageCheck.LinkMap.Tests.ps1` line 25 | no |
| `tests/scripts/claude-lib/docs/DocsPageCheck.Tests.ps1` line 27 | no |
| `tests/scripts/claude-lib/docs/DocsPageCheck.Tests.ps1` line 568 | no |
| `tests/scripts/claude-lib/docs/DocsPageFrontMatter.Tests.ps1` line 373 | no |
| `tests/scripts/claude-lib/docs/DocsPageMetadata.ReviewDate.Tests.ps1` line 25 | no |
| `tests/scripts/claude-lib/docs/DocsPageMetadata.Tests.ps1` line 25 | no |
| `tests/scripts/claude-lib/docs/DocsProfile.ReviewCadence.Tests.ps1` line 21 | no |
| `tests/scripts/claude-lib/docs/DocsProfile.Tests.ps1` line 24 | no |
| `tests/scripts/claude-lib/docs/DocsProfileCommands.Tests.ps1` line 26 | no |
| `tests/scripts/claude-lib/docs/DocsProfileFamilies.Schema.Tests.ps1` line 24 | no |
| `tests/scripts/claude-lib/docs/DocsReference.TestSupport.psm1` line 550 | no |
| `tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1` line 251 | no |
| `tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1` line 261 | no |
| `tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1` line 276 | no |
| `tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1` line 285 | no |
| `tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1` line 291 | no |
| `tests/scripts/claude-lib/docs/DocsSchema.Tests.ps1` line 297 | no |
| `tests/scripts/claude-lib/docs/DocsSchemaContract.Tests.ps1` line 28 | no |
| `tests/scripts/claude-lib/docs/DocsSurfaceDeltaCommands.Tests.ps1` line 23 | no |
| `tests/scripts/claude-lib/docs/Invoke-DocsCommand.Tests.ps1` line 26 | no |
| `tests/scripts/claude-runtime/docs-authoring-roles.Templates.Tests.ps1` line 38 | no |

Matches of the two searches for writes, each of which was read:

| Match | Finding |
|---|---|
| `.claude/lib/docs/DocsSchema.psm1` lines 230 and 264 | `Join-DocsSchemaText` edits the dictionary that it parsed itself, before the result is stored; not a caller. |
| `.claude/lib/docs/DocsPageFrontMatter.psm1` line 365 | Adds a resolved front-matter value to a list; not a schema. |
| `.claude/lib/docs/DocsReferenceWriter.psm1` line 392 and `DocsReference.TestSupport.psm1` line 548 | Build the map of schema paths, which is the input of the read; not a composed set. |
| `DocsPageCheck.Tests.ps1` line 422 | Collects a literal of a syntax-tree node; not a schema. |
| `DocsReferenceWriter.Errors.Tests.ps1` lines 151 and 152, `EndToEndDocumentationEstate.Tests.ps1` line 40 | Copy or change a map of schema texts, which is the input of the composition and part of the cache key; not a composed set. |
