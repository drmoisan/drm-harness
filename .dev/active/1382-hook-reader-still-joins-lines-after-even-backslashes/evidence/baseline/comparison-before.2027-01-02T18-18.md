Timestamp: 2027-01-02T18-18
Command: sh SCRATCH/exec/side.sh before <claude|codex> SCRATCH/exec/in.tsv full
EXIT_CODE: 0
Output Summary: The before side (tree of 9d5094026173c950e95c466cda154b52f3f3aa17, exported with `git archive` of `.claude`, `.codex`, and `config`) was evaluated on all 9810 texts in both runtimes. All controls passed in both processes. Seven of the eight rows of the issue table are allowed in each listed runtime; the test execution row is denied only by the preimplementation gate. These rows are the fail-before evidence of #1382.

## Harness

- One PowerShell process for each side and runtime, started as `nice -n 10 pwsh -NoProfile -File decide.ps1`, in an empty directory, with an empty `PATH` and `VIRTUAL_ENV=/outside/.venv`. Two processes ran at once. No command text is executed, and no function can start a program.
- Each hook file is loaded in its own module. The harness stops when the set of hooks that `pretooluse-dispatch.json` selects for `Bash` differs from the evaluated hooks and the recorded hooks that do not read the command.
- Evaluated on Claude (15): `validate-bash`, `enforce-promotion-mcp-only`, `enforce-pr-author-skill`, `enforce-orchestration-preimplementation-gate`, `enforce-epic-merge-gate`, `enforce-docs-complete-gate`, `enforce-epic-worktree-removal-gate`, `enforce-parallel-worktree-removal-gate`, `enforce-parallel-abandon-gate`, `enforce-worktree-poetry-venv`, `enforce-test-execution-policy`, `enforce-discovery-artifact-gate`, `enforce-docs-role-write-scope`, `enforce-ux-write-boundary`, `enforce-ux-agent-write-scope`. Not evaluated, because it does not read the command of a Bash call: `enforce-owner-directive-pass-down`.
- Evaluated on Codex (11): `validate-bash`, `enforce-promotion-mcp-only`, `enforce-orchestration-preimplementation-gate`, `enforce-epic-merge-gate`, `enforce-epic-worktree-removal-gate`, `enforce-worktree-poetry-venv`, `enforce-test-execution-policy`, `enforce-discovery-artifact-gate`, `enforce-ux-write-boundary`, `enforce-epic-child-worktree-binding`, `enforce-epic-planning-only`. Not evaluated, because they do not read the command: `enforce-epic-root-invocation`, `enforce-codex-model-routing`, `enforce-epic-wave-barrier`.
- The decision function is the one function `Invoke-*Decision` of each file, called with the payload of the tool call, or on Codex with the `tool_input` where the entry of the hook passes it. The combined decision is a deny when one function denies.
- A function that throws gives no decision on Claude (the process exits 1) and a deny on Codex (exit 2), as the real process does.
- The direct leg and the allowlist hook are recorded by themselves. The allowlist hook is never part of the combined decision.

## State

Only read functions are replaced, and each replacement is checked to be in force when the gate is loaded: checkpoint and receipt readers, the main-checkout and worktree resolvers, the worktree listing, and the `gh` and `git` wrappers. The test execution gate gets the policy file of its tree, a free lock, and no script file.

| State | Content |
|---|---|
| `default` | session `/synthetic/session` on `main`, no checkpoint, no pull request evidence, no receipt |
| `direct` | also `/plain` on `feature/x` and `/int` on `epic/demo-integration`, with a fast-mode epic checkpoint at `/int`; session root `/a/b/c` is on `feature/c` with `/a/b/int` on `feature/int` |
| `merge` | an epic checkpoint at the session root that records pull request 99 with a green gate |
| `author` | a valid receipt for each canonical body path |

State controls in each process show that each state changes a decision.

## SHA-256 values

| File | SHA-256 |
|---|---|
| SCRATCH/exec/decide.ps1 | 03a26d75690c66d248b019a91a91047cadc84c91b7ce16f48c018c48af90afdc |
| SCRATCH/exec/governed.tsv | 1b8bb6ad1bf91178b60072148b2b0ba58b3dd678e34ad1d7d9c5e0ad834c03df |
| SCRATCH/exec/state.tsv | 1803819c60b1a0265ec4d34c51419338f1d6ed3900953bd2bf2ca231ad7458cb |
| SCRATCH/exec/in.tsv | f631bd74a2981c8957d12b0a30e843261636aebcb3a4e66fe9db4f7dc7d59a03 |
| .claude/hooks/enforce-batch-budget-route.ps1 | ba036391e50073dc4b7cf5e27b090127d467a878fc127ab8c99deccd776ecf2b |
| .claude/hooks/enforce-checkpoint-monotonic.ps1 | afbf7cf7d5e7ee0329a5b877df6059d7403f0334eda2d6c3d0ab6f76ee40bbd9 |
| .claude/hooks/enforce-completion-consistency.ps1 | 9ca80f8f655baf77f3d86e85e10dfb5a3d1a2571bba7367ddfe28444531e41f6 |
| .claude/hooks/enforce-completion-helpers.ps1 | e4b23072901fb7dadf46deb6ff3f225f92255e3e70309668aea157ece3b4718c |
| .claude/hooks/enforce-discovery-artifact-gate.ps1 | 6e43b02e9e1e8f5623ac526d77495918ddfb3fe30694de87fea1d9ce1aa9f67c |
| .claude/hooks/enforce-discovery-planning-gate.ps1 | 190c3bc41bc088d9a60c966e0948b66b031465d481adf80de320845b95b8db2a |
| .claude/hooks/enforce-docs-complete-gate-target.ps1 | 5c9de039c65533cd95499fac8dcdb726d55b985e68dcbabb1a4bb4169cb76e7f |
| .claude/hooks/enforce-docs-complete-gate.ps1 | 64f663e9da3fdcb49613dbd77c9182b75fceaa49d520e5c7355015c46ec4fbdd |
| .claude/hooks/enforce-docs-role-write-scope.ps1 | e7637a817252f3f6a121a57c0bb2e5d814fcf9b3d94134123f7cd7f216e58466 |
| .claude/hooks/enforce-epic-invocation-origin.ps1 | 1d3dcb87783a7a54db3ac08c18aac96b0b727a3cbae29452718f7ba91e69e5b4 |
| .claude/hooks/enforce-epic-merge-gate-authorization.ps1 | 08fb2de608b32eb0f830151c004f172cce9a83c40477a1a90a1c2112cf1129c3 |
| .claude/hooks/enforce-epic-merge-gate-child-ci.ps1 | a4494799fbeb4dda1cd21499034248899a5f649a75fd5dc5154f339252a965ef |
| .claude/hooks/enforce-epic-merge-gate-command.ps1 | 0a803a30eaeb0ca1adbb03c14d59ce15d18026ab3fbfde951218b6b48cbb6aac |
| .claude/hooks/enforce-epic-merge-gate-direct-planner.ps1 | 431bfd6ae15a397c5efdda70a76e9e73fb2477544feb761c151e70abb32480a3 |
| .claude/hooks/enforce-epic-merge-gate-direct.ps1 | 6685a2879eff8bab664fd4c32c3fd1c16135d31db2be23bbc4c6dc2466b1e5af |
| .claude/hooks/enforce-epic-merge-gate-green-ci.ps1 | 69fb7156d2c0addbe1a3b8bb97853d9829ae90983cdffbba3ffa9dedf3b7330d |
| .claude/hooks/enforce-epic-merge-gate-regeneration.ps1 | f0148b3fc667e3e9ca767c8a467113b6742b22a03f293c8c998be4c81c12e9bc |
| .claude/hooks/enforce-epic-merge-gate-release.ps1 | c9e3c5ef3e389289cace8bee81e28819a00062d75992893976dc918aa095558b |
| .claude/hooks/enforce-epic-merge-gate-resolution.ps1 | 5bf2b372934c146cd8cb48cf719d5b95143df851ee2eecf28a38ee2b5484a7c9 |
| .claude/hooks/enforce-epic-merge-gate-review.ps1 | 1397d5142f2c16271c2515bb64a975dcf79ea8c03cd6769930d5914aebe77109 |
| .claude/hooks/enforce-epic-merge-gate.ps1 | 5031b7f96fffec159496ddf04aaa8aad0d1b4b6b47bca1fdb9e935bfc682e631 |
| .claude/hooks/enforce-epic-wave-barrier.ps1 | bad8f8eaa08fc840437b94fd5a496408f8b429fe1e2708b6563fa9ad7447c991 |
| .claude/hooks/enforce-epic-worktree-removal-gate-resolution.ps1 | ccebbcab3660aa5944bcf5c69efd5360d3cb6cc4314d8ecd8d75948d10079888 |
| .claude/hooks/enforce-epic-worktree-removal-gate.ps1 | 01f3eb2abe76d5b50aa2bdde1f5a9695dca1aeb9445c0d5c6f6affda58732cf0 |
| .claude/hooks/enforce-evidence-locations.ps1 | 500f0a5f92dba02e5436983267c8376b46df413dc81e685b0e03b378149bc8dc |
| .claude/hooks/enforce-feature-folder-order.ps1 | 2f0283d53b8f9e91b17f72d68ec399b3ee334753a25359155254535f55aa35bd |
| .claude/hooks/enforce-file-size-limit.ps1 | bec3c4a191089fa4752543850194321928559707e5d08ca5e36416c0034d810a |
| .claude/hooks/enforce-mermaid-validation.ps1 | 49c9e2cd3b25468387e49802441ac1b47f88939487ec7a63ea1edd88ba7d413b |
| .claude/hooks/enforce-model-routing-receipt-docs.ps1 | 3d5e4991c9e690c4401797ff64495ec1cd261cc7c42805a34a35934fdb6e44ac |
| .claude/hooks/enforce-model-routing-receipt-parallel.ps1 | 4be0d04a64ee1d0796e82f1520ca61127c6370099a865cb07b2d9e143fb9f62a |
| .claude/hooks/enforce-model-routing-receipt-records.ps1 | 25c4b6a7675b3e8cc95aa93372f6f1292b69521fb9eb3407555e8c57420cd205 |
| .claude/hooks/enforce-model-routing-receipt-release.ps1 | dd8925c7f70933b0878202fc2c770f7fb0b572763486db97ef28a70931305845 |
| .claude/hooks/enforce-model-routing-receipt.ps1 | 6b2c4f4e4daaf914088eaa85919faee26cc2c4efc14163a875c62781ba54261c |
| .claude/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | 76897b7d72a08040eb4b5176c2dee55ef5f70f4553d80b5e6c4fe4000c0fd8f7 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-child-recovery.ps1 | 8f389c632c6506c62f1a947255ee97ec2c672af7bfd489692336edef9a0ad338 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-classify.ps1 | d2ff656bb2999e3bb9efd283c0bc989c88f493f57f509bc1aeb02c7de10927cb |
| .claude/hooks/enforce-orchestration-preimplementation-gate-cleanup.ps1 | 0eb6426a5a984fca5ec3bdc2d655df93144ec18d502bc13a26e72a42f5fc5398 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | 85604004684d87e10c6ea65ad8491a28eaeffbe53c20cbab63a4ea5eb7718ebf |
| .claude/hooks/enforce-orchestration-preimplementation-gate-docs.ps1 | 1d0ea64d1f2455cc564d0f8c06d62b35bc2c104c435317d6683101f7da231c85 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | c117aef73e08ecbe8bfa08c458b07a68a02d1063ca782da19667bd69c889b95e |
| .claude/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1 | 45de3030db73a42935f2546e71b3c32837b11e7e328000d0db09df09a308db74 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-helpers.ps1 | 7be87829de9400aaa017430f1975edb75462c7a924ee16a8f424258fc9877ae9 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-modes.ps1 | 067a7290a92a668eee0ac2474c638aa244980a35f394d1f5ecdbaaad37302695 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-operands.ps1 | 15af77ec5907425faf431d019470025a88ec697b0c9930b014e89de5c8244d5e |
| .claude/hooks/enforce-orchestration-preimplementation-gate-parallel-records.ps1 | 4c219e7cbf4ed4f5764fa80d3910b21212bbc209e1cee83bf68675f8565ddc1f |
| .claude/hooks/enforce-orchestration-preimplementation-gate-records.ps1 | 370d04f75cc037b246c1b8537c429caa5e9444de1fc4e5e75f3f80e1f5e30089 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-release-receipt.ps1 | f2db1804bcc0262ea7fd084d3ebc24178d4493ddc5d41e9fb03446abb26f1f4d |
| .claude/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | 180eedb8967f9ff97459390221db013046d678e295ce8e519fdeb341c6da8d13 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-targets.ps1 | ebe9dce17c9779a47ab47eca1a0621c0b51a7f2d277da811528671339298dab6 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-task-trial.ps1 | 0715aaed08cdb06468094d4e69be9e2ccbf953343f531d05a93d9594908f1605 |
| .claude/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1 | cb77f0b2a8cc191de5040f7bbb363414817047a044b614b1ac6006eea2736854 |
| .claude/hooks/enforce-orchestration-preimplementation-gate.ps1 | 741c2110c29e99b49687621fefbe1d990c115409690e36346bb37dbe79d8f6f5 |
| .claude/hooks/enforce-owner-directive-pass-down.ps1 | 7810dbbb31340a7f0166af25220a9cf5caf94abe047b6cde24b95f9fac7604c8 |
| .claude/hooks/enforce-parallel-abandon-gate.ps1 | 0bdf11627bcdf99e87f4f5393aa229b29b7850b6dfd062933c956a8c0dbdbf2b |
| .claude/hooks/enforce-parallel-cohort-barrier-helpers.ps1 | cd065d41ae3ff1b9053433a7236c01739009becdad10324d530fe4f019304358 |
| .claude/hooks/enforce-parallel-cohort-barrier.ps1 | 7122d50459790c0cc9d9043d063846e128ed2493b2c50960d28c83d1cf9bfa8f |
| .claude/hooks/enforce-parallel-drift-gate-helpers.ps1 | 5e3ff3162da2c49a5e51b6636aa0d5dc4e207016b1e58fb5e9b691016ae19bf2 |
| .claude/hooks/enforce-parallel-drift-gate.ps1 | a3c5a8af8971f2095aabb792c5f29c452f026c850ec2f2cd341cb41b4d69ef19 |
| .claude/hooks/enforce-parallel-worktree-removal-gate.ps1 | ff27f3513d56c4fcd6d452f08b01a0e149e8e651ea2b7b29c5b3bf64aa412b99 |
| .claude/hooks/enforce-powershell-batch-budget.ps1 | f0c3665a3ad4e90d2d829749d3afd3dbf92b1b9301b0c299a1e029c3cc9d2a40 |
| .claude/hooks/enforce-pr-author-command-allowlist.ps1 | 9c595da2a0d4cf008e3223a13d002fa49377d493b27a60ea51f9642487edcec8 |
| .claude/hooks/enforce-pr-author-skill-helpers.ps1 | aa71d73ce233c4a0d132da1f4b0b862a1230ce9b81e457fa5b4e80d18ca8d847 |
| .claude/hooks/enforce-pr-author-skill.artifact-root.ps1 | 264d900bd6800c086bce8f3825a87819f71601db3c8f15b69834859543433b09 |
| .claude/hooks/enforce-pr-author-skill.cleanup.ps1 | 318ef5803238f1ed7b2432de51bb0ba659ef0e8393b2d12588f05597faa23d7e |
| .claude/hooks/enforce-pr-author-skill.current-branch.ps1 | 6836f3338cc9da4334d02338d833e53c4d2605cd759e6355d73ff0e1c145fed3 |
| .claude/hooks/enforce-pr-author-skill.docs-only.ps1 | 746d38bd0815647742bd5f18fe59a0d08bfff3459bb76678baf605974fe3f0dc |
| .claude/hooks/enforce-pr-author-skill.epic-base-branch.ps1 | 27042c9c3d1c7a0b19853e2a1c8dfa6f91f683a239ad9974cbf1da0e5a9ecfe6 |
| .claude/hooks/enforce-pr-author-skill.ps1 | 28ddb413e6f6d4b7019319d4e4ad83e516cc304bb4c96664eebf03dbed80fe9b |
| .claude/hooks/enforce-pr-author-skill.release.ps1 | 69eacb842f2ba44895a8d5d5826ebb8fef800931ef303f681df4351862b77238 |
| .claude/hooks/enforce-prd-feature-before-planner-helpers.ps1 | 22a4616895180ed9d6779d2cffb6fc014fbaf9f0c8777e66e909965308dca416 |
| .claude/hooks/enforce-prd-feature-before-planner.ps1 | 2edd33d351c58d1896bf8c67ad1ec83177a7941d00c66349164a25b3ca5bd4a0 |
| .claude/hooks/enforce-promotion-mcp-only.ps1 | e8f6777473326900ac73ee56f3cc894d5a2b8e4f71e02cf837ade34304ccb84b |
| .claude/hooks/enforce-python-batch-budget.ps1 | 9144baf3f20d1ae7d360ed6223887136884dcf812390fd805134dc08f7833cbd |
| .claude/hooks/enforce-test-execution-policy.ps1 | 962e3ec36efaa9c79bc52eebabb3d45a08c2f9b8fc4e2d3829c4ae80a914efde |
| .claude/hooks/enforce-ux-agent-write-scope.ps1 | 705ba9a18486803aa504fcadca87b49095e3924ab483219296acad2113beabec |
| .claude/hooks/enforce-ux-approve-typed-invocation.ps1 | 1d332c43b5ca7e68aac1cfbabbc6d095208ef196164ed622b33336b11d547ab5 |
| .claude/hooks/enforce-ux-write-boundary.ps1 | a998cd93ca427985f8c8b9531b106ccc5fde653b9bd6b44b8857fd8f62444d0d |
| .claude/hooks/enforce-worktree-poetry-venv.ps1 | 622ecb0c18ac7de895f309331f6035a7d57fe2c389c87737c3ae259486e0401b |
| .claude/hooks/enforce-worktree-removal-gate-planner.ps1 | 78a32378d2fae5865f5a46b4f565d2783e5ffa7f2870a0a0bcb9a8daf47bdae8 |
| .claude/hooks/enforce-worktree-removal-gate-standalone.ps1 | f9b2dadd12cd0068d16eb32305385ff0d3d4a3b4c0cf031b4cb2210afb78928c |
| .claude/hooks/validate-bash.ps1 | 2707e5c6f8fa0079005e45dfe3572c1546162d737fac1b90c7e33cef43f8433e |
| .claude/hooks/hook-command-heredoc.ps1 | 1f6cc67221337f9cdc977bc9122ecb6b68c16e97633ac8d735f694125489c8d2 |
| .claude/hooks/hook-command-invocation-operands.ps1 | 2cb871fa89cc79f41c92a0288f794e568cab5c5e6bd0361ec7226df78d91071b |
| .claude/hooks/hook-command-invocation.ps1 | bbb9a429aa8dc3bb5177bc46937f1a67c9cab6776aab973cc7a291f2d447a424 |
| .claude/hooks/hook-command-payload-powershell.ps1 | 8d8ee3b39903eb09ffe91b51027f7f64126222e39e2cbea0478d3579cbeb95b5 |
| .claude/hooks/hook-command-payload.ps1 | 8c833c86cc2e5f742e69935576257d71e876380ce1fba1d3da291134a2a439ee |
| .claude/hooks/hook-command-scanner.ps1 | 6035abf0c2785861591bcdae17d533b260f1a27defca4f7c9ab842c8623d325f |
| .claude/hooks/invoke-pretooluse-dispatch.ps1 | 1e51663518d5550e4fdf0cdfc70eaf31bd5d9c433791d3e2879dfd7e6f8451c0 |
| .codex/hooks/enforce-batch-budget-route.ps1 | ba036391e50073dc4b7cf5e27b090127d467a878fc127ab8c99deccd776ecf2b |
| .codex/hooks/enforce-checkpoint-monotonic.ps1 | a8b70ac22ff84214236d16f827b6d875e70ad941806607c0f01d1abf002cbdf8 |
| .codex/hooks/enforce-codex-model-routing.ps1 | d9d5062e7af286257d211af493ac76c2c7b0c880a7420464ddaf1254748e74e7 |
| .codex/hooks/enforce-completion-consistency.ps1 | eab28e09772f7814da625ed932a3b54a29bdcd6dc5afbe0120b037ab9bec7094 |
| .codex/hooks/enforce-completion-helpers.ps1 | e4b23072901fb7dadf46deb6ff3f225f92255e3e70309668aea157ece3b4718c |
| .codex/hooks/enforce-discovery-artifact-gate.ps1 | 3fa605f5726a9c9376c707f24e1587500d3ce35486b225cd14ee248ce442c037 |
| .codex/hooks/enforce-discovery-planning-gate.ps1 | 0bfb12e3c16aaba87e53dd27776f4839f66bf2c8960f8e8b54b9d3deb26bfef1 |
| .codex/hooks/enforce-epic-child-worktree-binding.ps1 | 2bc885f6e16837c07fdb44ac8a8027b4d6c68e5a7c9aa0819343f79cf2873009 |
| .codex/hooks/enforce-epic-merge-gate-child-ci.ps1 | a4494799fbeb4dda1cd21499034248899a5f649a75fd5dc5154f339252a965ef |
| .codex/hooks/enforce-epic-merge-gate-command.ps1 | 0a803a30eaeb0ca1adbb03c14d59ce15d18026ab3fbfde951218b6b48cbb6aac |
| .codex/hooks/enforce-epic-merge-gate-direct-planner.ps1 | 431bfd6ae15a397c5efdda70a76e9e73fb2477544feb761c151e70abb32480a3 |
| .codex/hooks/enforce-epic-merge-gate-direct.ps1 | 6685a2879eff8bab664fd4c32c3fd1c16135d31db2be23bbc4c6dc2466b1e5af |
| .codex/hooks/enforce-epic-merge-gate-regeneration.ps1 | f0148b3fc667e3e9ca767c8a467113b6742b22a03f293c8c998be4c81c12e9bc |
| .codex/hooks/enforce-epic-merge-gate-release.ps1 | c9e3c5ef3e389289cace8bee81e28819a00062d75992893976dc918aa095558b |
| .codex/hooks/enforce-epic-merge-gate-review.ps1 | 1397d5142f2c16271c2515bb64a975dcf79ea8c03cd6769930d5914aebe77109 |
| .codex/hooks/enforce-epic-merge-gate.ps1 | 070c9f0762e80d1f8474e834a808c2126bca02b33f7045dd617234d46f629c95 |
| .codex/hooks/enforce-epic-planning-only.ps1 | 66b356e35cfb4d63d09ca22dfa865590bab70876d20342b2af413919f53c4968 |
| .codex/hooks/enforce-epic-root-invocation.ps1 | 2d33c1c9db8fa3e83c8d6727f54c5dcd998f9b5281cf5ae99b8832f2a80e8f06 |
| .codex/hooks/enforce-epic-wave-barrier.ps1 | c0f64244c26d51dd7c1f8bc2b6812662fcc9598e91502edbe78cfc0343856f91 |
| .codex/hooks/enforce-epic-worktree-removal-gate-planner.ps1 | 2925416d4f8bc0211e0c9f738be15ca43edde6e90a4c1715d69f0aaa97fac384 |
| .codex/hooks/enforce-epic-worktree-removal-gate.ps1 | f748dbdd25e5b117d3a6974715ae8d4448eacf0940163eca68cc1b571c9d2488 |
| .codex/hooks/enforce-evidence-locations.ps1 | b2bd90cce7e2465dbcc8ee4592b9e0854470f4437b14b3fe7e5c3aa1b75286d4 |
| .codex/hooks/enforce-file-size-limit.ps1 | 221dc5f3749ba23c536dee0562a8130c000ce7bd84570c99d167695bfcab5fe3 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-bookkeeping.ps1 | 76897b7d72a08040eb4b5176c2dee55ef5f70f4553d80b5e6c4fe4000c0fd8f7 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-classify.ps1 | d2ff656bb2999e3bb9efd283c0bc989c88f493f57f509bc1aeb02c7de10927cb |
| .codex/hooks/enforce-orchestration-preimplementation-gate-cleanup.ps1 | 0eb6426a5a984fca5ec3bdc2d655df93144ec18d502bc13a26e72a42f5fc5398 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-commands.ps1 | 85604004684d87e10c6ea65ad8491a28eaeffbe53c20cbab63a4ea5eb7718ebf |
| .codex/hooks/enforce-orchestration-preimplementation-gate-docs.ps1 | 1d0ea64d1f2455cc564d0f8c06d62b35bc2c104c435317d6683101f7da231c85 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-epic-resolution.ps1 | 5f3dac627c3e189acf52c96c54d735d0d52251cb6c817ae10ec92bf4bb6f7182 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-epic-scope.ps1 | c1ea6e79673f980fa92c187ae568f8bd95958c7499f523a79d63de1e14224c94 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-foreign.ps1 | 45de3030db73a42935f2546e71b3c32837b11e7e328000d0db09df09a308db74 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-helpers.ps1 | 7be87829de9400aaa017430f1975edb75462c7a924ee16a8f424258fc9877ae9 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-modes.ps1 | 212da1112380b7faab1cb15a31d6c660f69ff6b4434ae87a393e923622c62031 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-operands.ps1 | 15af77ec5907425faf431d019470025a88ec697b0c9930b014e89de5c8244d5e |
| .codex/hooks/enforce-orchestration-preimplementation-gate-records.ps1 | 370d04f75cc037b246c1b8537c429caa5e9444de1fc4e5e75f3f80e1f5e30089 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-release.ps1 | 180eedb8967f9ff97459390221db013046d678e295ce8e519fdeb341c6da8d13 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-targets.ps1 | ebe9dce17c9779a47ab47eca1a0621c0b51a7f2d277da811528671339298dab6 |
| .codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1 | cb77f0b2a8cc191de5040f7bbb363414817047a044b614b1ac6006eea2736854 |
| .codex/hooks/enforce-orchestration-preimplementation-gate.ps1 | 99a97aff60acf541fd3e19de06bad79dbf892ea6a544fd14e9336b98e204f93b |
| .codex/hooks/enforce-powershell-batch-budget.ps1 | 46a1c0a84b42a9580611e5f4540462cf558e96723b37fe692729a845deb4ba6b |
| .codex/hooks/enforce-promotion-mcp-only.ps1 | 36fd30883e492b6868cdfd65b7b0c3f785ac3cf4061cb2c939d734f0d04348b3 |
| .codex/hooks/enforce-python-batch-budget.ps1 | bce6fe15c44994ba7b23e86b74c41c5686543eb7bda1cd4834738ec3cea175b3 |
| .codex/hooks/enforce-test-execution-policy.ps1 | c3a36f74a5a5e292be32c7a252d638a05abfbac35d66724dd260df13e8323faf |
| .codex/hooks/enforce-ux-write-boundary.ps1 | 48d2615421cebae66d204242795e01f47e48428b8e58f16888e45b8ca6abda5e |
| .codex/hooks/enforce-worktree-poetry-venv.ps1 | 393439b4d5bcf3d73e58950d2f4943d23533086ff2f48bfb6b7dd50258dfbacb |
| .codex/hooks/validate-bash.ps1 | 24b8e919c7961718823045aa614ac34c8b2a2eb6ebc2c3ef16bacf8d90e4b105 |
| .codex/hooks/hook-command-heredoc.ps1 | 1f6cc67221337f9cdc977bc9122ecb6b68c16e97633ac8d735f694125489c8d2 |
| .codex/hooks/hook-command-invocation-operands.ps1 | 2cb871fa89cc79f41c92a0288f794e568cab5c5e6bd0361ec7226df78d91071b |
| .codex/hooks/hook-command-invocation.ps1 | bbb9a429aa8dc3bb5177bc46937f1a67c9cab6776aab973cc7a291f2d447a424 |
| .codex/hooks/hook-command-payload-powershell.ps1 | 8d8ee3b39903eb09ffe91b51027f7f64126222e39e2cbea0478d3579cbeb95b5 |
| .codex/hooks/hook-command-payload.ps1 | 8c833c86cc2e5f742e69935576257d71e876380ce1fba1d3da291134a2a439ee |
| .codex/hooks/hook-command-scanner.ps1 | 6035abf0c2785861591bcdae17d533b260f1a27defca4f7c9ab842c8623d325f |
| .codex/hooks/invoke-pretooluse-dispatch.ps1 | 2bb17ae770dd3604ae2f2f60e8d51479ae36bf8d06d7bee0fd95e7bb343f56e6 |

## Controls

Columns: result, control, expected token or decision, gates that deny.

### claude

- ok | merge | EPIC_MERGE_GATE_BLOCKED: | enforce-epic-merge-gate
- ok | direct | EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED:  | enforce-epic-merge-gate
- ok | prcreate | PR_AUTHOR_SKILL_BLOCKED: | enforce-pr-author-skill
- ok | preimpl | PREIMPLEMENTATION_GATE_BLOCKED: | enforce-orchestration-preimplementation-gate
- ok | removal | EPIC_WORKTREE_REMOVAL_BLOCKED: | enforce-epic-worktree-removal-gate,enforce-parallel-worktree-removal-gate
- ok | poetry | WORKTREE_VENV_BLOCKED: | enforce-worktree-poetry-venv
- ok | testexec | TEST_EXECUTION_POLICY_BLOCKED: | enforce-orchestration-preimplementation-gate,enforce-test-execution-policy
- ok | promotion | PROMOTION_MCP_ONLY_BLOCKED: | enforce-promotion-mcp-only
- ok | state merge, recorded merge 99 | allow | 
- ok | state merge, unrecorded merge 12 | deny | enforce-epic-merge-gate
- ok | state author, body file with a receipt | allow | 
- ok | state default, same without a receipt | deny | enforce-pr-author-skill
- ok | state direct, merge in the item worktree | allow | 
- ok | state direct, push in the item worktree | allow | 
- ok | state direct, push of the integration branch to main | deny | enforce-epic-merge-gate
- ok | state direct, merge in the integration worktree | deny | enforce-epic-merge-gate
- ok | echo a (default) | allow | 
- ok | echo a (direct) | allow | 
- ok | echo a (merge) | allow | 
- ok | echo a (author) | allow | 

### codex

- ok | merge | EPIC_MERGE_GATE_BLOCKED: | enforce-epic-merge-gate
- ok | direct | EPIC_MERGE_GATE_BLOCKED: EPIC_FAST_MERGE_NOT_VERIFIED:  | enforce-epic-merge-gate
- ok | preimpl | PREIMPLEMENTATION_GATE_BLOCKED: | enforce-orchestration-preimplementation-gate
- ok | removal | EPIC_WORKTREE_REMOVAL_BLOCKED: | enforce-epic-worktree-removal-gate
- ok | poetry | WORKTREE_VENV_BLOCKED: | enforce-worktree-poetry-venv
- ok | testexec | TEST_EXECUTION_POLICY_BLOCKED: | enforce-orchestration-preimplementation-gate,enforce-test-execution-policy
- ok | promotion | PROMOTION_MCP_ONLY_BLOCKED: | enforce-promotion-mcp-only
- ok | state merge, recorded merge 99 | allow | 
- ok | state merge, unrecorded merge 12 | deny | enforce-epic-merge-gate
- ok | state direct, merge in the item worktree | allow | 
- ok | state direct, push in the item worktree | allow | 
- ok | state direct, push of the integration branch to main | deny | enforce-epic-merge-gate
- ok | state direct, merge in the integration worktree | deny | enforce-epic-merge-gate
- ok | echo a (default) | allow | 
- ok | echo a (direct) | allow | 
- ok | echo a (merge) | allow | 
- ok | echo a (author) | allow | 

## Counts

### claude: 9810 rows, 9810 identifiers, throws 3, second readings 0, untriggered differences 0, rows with handoff-input in T or T' 0

| Part | Texts | Combined deny | Combined allow | Denies by gate (T, and T' when evaluated) | Direct leg deny | Allowlist hook deny |
|---|---|---|---|---|---|---|
| named | 20 | 15 | 5 | epic-merge-gate 15, epic-worktree-removal-gate 1, orchestration-preimplementation-gate 1, parallel-worktree-removal-gate 1, pr-author-skill 1, promotion-mcp-only 1 | 15 | 20 |
| merge | 5 | 5 | 0 | epic-merge-gate 4, orchestration-preimplementation-gate 1 | 0 | 5 |
| poetry | 3 | 3 | 0 | worktree-poetry-venv 3 | 0 | 3 |
| probeA | 12 | 12 | 0 | epic-merge-gate 12 | 12 | 12 |
| probeB | 14 | 11 | 3 | epic-merge-gate 11, epic-worktree-removal-gate 5, orchestration-preimplementation-gate 5, parallel-worktree-removal-gate 5, pr-author-skill 5, promotion-mcp-only 5 | 4 | 14 |
| table | 8 | 1 | 7 | orchestration-preimplementation-gate 1 | 0 | 8 |
| form | 128 | 51 | 77 | epic-merge-gate 7, epic-worktree-removal-gate 7, orchestration-preimplementation-gate 23, parallel-worktree-removal-gate 7, pr-author-skill 7, promotion-mcp-only 7 | 0 | 128 |
| corpus-direct | 5773 | 3024 | 2749 | epic-merge-gate 3024, epic-worktree-removal-gate 36, orchestration-preimplementation-gate 36, parallel-worktree-removal-gate 36, pr-author-skill 36, promotion-mcp-only 36 | 3000 | 5773 |
| corpus-merge | 2472 | 1807 | 665 | epic-merge-gate 1803, epic-worktree-removal-gate 22, orchestration-preimplementation-gate 24, parallel-worktree-removal-gate 22, pr-author-skill 22, promotion-mcp-only 22, validate-bash 6 | 0 | 2472 |
| corpus-author | 1375 | 690 | 685 | epic-merge-gate 11, epic-worktree-removal-gate 11, orchestration-preimplementation-gate 11, parallel-worktree-removal-gate 11, pr-author-skill 690, promotion-mcp-only 11 | 0 | 858 |

Table rows of the issue:

- `table-merge`: allow; gates: none
- `table-direct`: allow; gates: none
- `table-prcreate`: allow; gates: none
- `table-preimpl`: allow; gates: none
- `table-removal`: allow; gates: none
- `table-poetry`: allow; gates: none
- `table-testexec`: deny; gates: orchestration-preimplementation-gate
- `table-promotion`: allow; gates: none

### codex: 9810 rows, 9810 identifiers, throws 3, second readings 0, untriggered differences 0, rows with handoff-input in T or T' 0

| Part | Texts | Combined deny | Combined allow | Denies by gate (T, and T' when evaluated) | Direct leg deny | Allowlist hook deny |
|---|---|---|---|---|---|---|
| named | 20 | 15 | 5 | epic-merge-gate 15, epic-worktree-removal-gate 1, orchestration-preimplementation-gate 1, promotion-mcp-only 1 | 15 | n/a |
| merge | 5 | 5 | 0 | epic-merge-gate 4, orchestration-preimplementation-gate 1 | 0 | n/a |
| poetry | 3 | 3 | 0 | worktree-poetry-venv 3 | 0 | n/a |
| probeA | 12 | 12 | 0 | epic-merge-gate 12 | 12 | n/a |
| probeB | 14 | 11 | 3 | epic-merge-gate 11, epic-worktree-removal-gate 5, orchestration-preimplementation-gate 5, promotion-mcp-only 5 | 4 | n/a |
| table | 8 | 1 | 7 | orchestration-preimplementation-gate 1 | 0 | n/a |
| form | 128 | 44 | 84 | epic-merge-gate 7, epic-worktree-removal-gate 7, orchestration-preimplementation-gate 23, promotion-mcp-only 7 | 0 | n/a |
| corpus-direct | 5773 | 3024 | 2749 | epic-merge-gate 3024, epic-worktree-removal-gate 36, orchestration-preimplementation-gate 36, promotion-mcp-only 36 | 3000 | n/a |
| corpus-merge | 2472 | 1810 | 662 | epic-merge-gate 1803, epic-worktree-removal-gate 22, orchestration-preimplementation-gate 24, promotion-mcp-only 22, validate-bash 6 | 0 | n/a |
| corpus-author | 1375 | 11 | 1364 | epic-merge-gate 11, epic-worktree-removal-gate 11, orchestration-preimplementation-gate 11, promotion-mcp-only 11 | 0 | n/a |

Table rows of the issue:

- `table-merge`: allow; gates: none
- `table-direct`: allow; gates: none
- `table-prcreate`: allow; gates: none
- `table-preimpl`: allow; gates: none
- `table-removal`: allow; gates: none
- `table-poetry`: allow; gates: none
- `table-testexec`: deny; gates: orchestration-preimplementation-gate
- `table-promotion`: allow; gates: none

The three throws are equal in both runtimes: `validate-bash` rejects an empty token in rows 2173, 2199, and 2212 of `corpus-merge.txt`. This is a defect of today, and it is equal on both sides.
