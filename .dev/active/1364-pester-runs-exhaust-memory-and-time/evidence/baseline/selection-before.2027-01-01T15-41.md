# Selections before the change (issue #1364)

Timestamp: 2027-01-01T15-41
Command: launcher suite `pester -TestPath <files>` at the base commit, with the committed settings (coverage on)
EXIT_CODE: 0
Output Summary: a five-file selection needs 95.2 s and 5,591 MB for 1 s of tests; 160 files need 175.2 s and 7,547 MB.

| Selection | Wall time | Queue | Longest test time of a worker | Peak of the process tree | Peaks of the workers | Load |
|---|---|---|---|---|---|---|
| Five PoshQC runner files (`PoshQC.ParallelRunner`, `PoshQC.ParallelScoped`, `PoshQC.ParallelMerge`, `PoshQC.Shard`, `PoshQC.TestingShard`), 58 tests | 95.2 s | 1.0 s | 1.0 s | 5,591 MB | 1,312 to 1,373 MB | 2.4 to 5.6 |
| 160 files (list in `selection-160-files`), 5,815 tests | 175.2 s | 1.0 s | 53.1 s | 7,547 MB | 1,911 to 2,052 MB | 5.6 to 4.7 |

The merged coverage report of the 160-file run is kept as the reference for the line-by-line comparison after the change (SCRATCH).
