Timestamp: 2027-01-02T03-47
Command: step "Verify shard completeness" of the CI job `poshqc / PowerShell QC`, run 53242683843, head dd3eb14988290d9103a8ca109236e96f292efa84; then a read of the seven downloaded manifests
EXIT_CODE: 0
Output Summary: the real-tree check of [P2-T3] passes in CI. The local SCRATCH script for it was refused by the test-execution hook and was not run in another form.

Job log:
- poshqc-static: success; poshqc-shard: success
- poshqc-integration-lane: success
- Shard completeness verified: 6 shards and the integration lane (8 files), 1038 test files, tests 7678 + 5448 + 7155 + 6676 + 5688 + 6494 + 129 = discovery 39268.
- Merged PowerShell line coverage: 55310 of 56834 lines (97.32%), 1524 missed.

Manifests (six shard-files.json and lane-files.json):
- Shard files selected: 1030, all unique. Lane files selected: 8. Overlap: 0.
- Shard files plus lane files equal the 1038 files of the lane manifest `all` list.
- No lane file is in the `all` list of a shard manifest, and no shard JUnit holds a lane file.
