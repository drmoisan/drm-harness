# Final QC, static stages: TypeScript

Timestamp: 2027-01-02T08-21
Command: sh SCRATCH/static-all.sh (TypeScript part)
EXIT_CODE: 0
Output Summary: every step exits 0 and no file changed.

Head: ed9410edc1401396c9a34c379453645b2b1a18fb

| Step | Command | Exit code | Findings |
| --- | --- | --- | --- |
| Format | `npx prettier --check` over src, test, and the root configuration files | 0 | all files match |
| Lint | `npm run lint` | 0 | 0 |
| Types | `npm run typecheck` (both TSC projects) | 0 | 0 errors |
