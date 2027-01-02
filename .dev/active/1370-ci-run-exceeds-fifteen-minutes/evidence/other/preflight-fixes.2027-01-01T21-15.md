# Preflight fixes

Timestamp: 2027-01-01T21-15
Plan: .dev/active/1370-ci-run-exceeds-fifteen-minutes/plan.2027-01-01T15-56.md

- P2-T1 | inaccurate fact | The text said that the 10-minute progress limit is above the slowest file. The JUnit files of the four source runs show 333, 395, 632, and 655 seconds for that file. The text now gives these times, the largest part outside the tests (about 380 seconds), and states that the limits are starting values.
- P3-T2 | incomplete decision input | The limit decision now uses the slowest recorded file time plus the measured preparation time, not only the probe.
- P2-T2 | unnamed asserting tests | Three tests that read changed workflow files are now named with their disposition (unchanged).

Source of the times: `testsuite` and `testcase` times in `SCRATCH/junit/<run>/pester-junit-shard-1.xml` for runs 53187705660, 53183236543, 53182870088, and 53180129551.
