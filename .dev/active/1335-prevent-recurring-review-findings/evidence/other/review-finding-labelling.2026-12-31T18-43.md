Timestamp: 2026-12-31T18-43
Command: none (labels set by reading the blind sample)
EXIT_CODE: 0
Output Summary:
- Draw file: review-finding-draw.2026-12-31T18-43.md. Sample: review-finding-sample.2026-12-31T18-43.md. Labels: review-finding-labels.2026-12-31T18-43.tsv, 40 rows.
- Labelling start: 2026-12-31T18-43. Labelling end: 2026-12-31T18-43.
- Labeller: the executing agent, which also wrote the classifier. The labels are independent of the classifier output, not of knowledge of its rules.
- No classifier label of a live finding was read before or during labelling. The research files in SCRATCH that hold draft labels were not opened during execution.
- Meanings: the table under Causes in the plan. A finding whose stated disposition is a wait for CI is ci_pending, as that table states.
- Judgment calls: S3 (parity divergence whose remedy is documentation) is mirror_parity; S12 (no stated remediability, open point is a green run) is ci_pending; S23 (one untested branch) is test_strength; S24 (criterion text behind the spec) is document_text; S30 (tests that depend on shared registry content) is test_strength.
- Counts by label: ci_pending 8, coverage 9, document_text 6, file_size 2, mirror_parity 4, registry_manifest 2, test_strength 3, unclassified 6. not_a_finding 0.
