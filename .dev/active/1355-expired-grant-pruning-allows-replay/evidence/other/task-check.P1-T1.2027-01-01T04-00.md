# Task check P1-T1

Timestamp: 2027-01-01T03-59
Command: npx prettier --write, npx eslint, npm run typecheck, then the jest-extension launcher suite on the selection
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: Prettier 0 (unchanged), ESLint 0, type check 0; tests exit 1 with the 13 expected failures and 1 pass.

Changed files: `extensions/drm-harness/test/discovery-root-grant.interleaving.test.ts`
Selection: that file. Rule: a changed test file is its own selection.
