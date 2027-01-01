# Task check P1-T2

Timestamp: 2027-01-01T04-01
Command: npx prettier --write, npx eslint, npm run typecheck, then the jest-extension launcher suite on the selection
EXIT_CODE: 1
ExpectedExitCode: 1
Output Summary: Prettier 0 (unchanged), ESLint 0, type check 0; tests exit 1 with the 2 expected failures and 12 passes.

Changed files: `extensions/drm-harness/test/repo-automation-service-discovery.doctor.test.ts`
Selection: that file. Rule: a changed test file is its own selection.
