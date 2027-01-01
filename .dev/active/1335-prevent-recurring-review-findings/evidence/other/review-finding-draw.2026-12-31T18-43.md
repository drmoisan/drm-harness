Timestamp: 2026-12-31T18-43
Command: pwsh -NoProfile -File scripts/dev-tools/Get-ReviewFindingReport.ps1 -SampleSeed 13350 -SampleSize 40 -ExcludePath review-finding-exclusions.2026-12-31T18-43.txt
EXIT_CODE: 0
Output Summary:
- Seed: 13350. Size: 40. Findings in the sample: 40.
- Exclusion file: review-finding-exclusions.2026-12-31T18-43.txt, 54 unique paths from the 60 headings of the research sample. Each path is present below .dev; no listed file has moved.
- Sample source paths that are in the exclusion file: 0.
- Sample file: review-finding-sample.2026-12-31T18-43.md. SHA-256: 0748bee76cde566b4fb2e90d43aa1749285326a550b1c230c2947cdf4455f174.
- SHA-256 of scripts/dev-tools/ReviewFinding.psm1 at the draw: 52269c04bc0025f410e4351607164ae319f7ca38dc5f6323cbce0704cd70953d.
- Root: the default root, .dev. The working tree held commit bfee39861 with no change to the module.
- No classifier label or count of a live finding was printed before or during the draw.
