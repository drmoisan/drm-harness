# Cycle 4 Design Direction (plain-forms allowlist) - Issue #1327

Timestamp: 2027-01-02T03-04
Source: message of the epic coordinator (main session) to the item orchestrator, received while the revision of `remediation-plan.2027-01-02T02-21.md` was running. The coordinator states that it is its own decision under the overnight mandate and not an owner directive; its stated basis is the owner's approval of further rounds with a guard that refuses any command it cannot read with confidence. It supplements `cycle-4-requirements.2027-01-02T01-34.md` and `remediation-inputs.2027-01-02T00-30.md`, and it replaces the design of the two earlier plans of this attempt (rules M and G that model the shell language construct by construct).

## Reason

Two plans and three preflights each found further shell constructs that the modelled reading read less strictly than bash. A design that claims exact readings for nearly the whole language does not converge under review.

## Direction

1. Reverse the default. A text is resolved only when every character belongs to a small allowlist of plain forms. Everything else is unresolvable through rules Q and S, without a named shape per case. One generic shape, `outside-plain-forms`, is enough.
2. Suggested allowlist, to be confirmed against the existing tests and bash parse evidence: words, blanks, line feeds, `;`, `&&`, `||`, pipes, `&`, plain redirections, `'...'`, `"..."` holding no backtick and no `$(`, `${` or `$((`, simple `$NAME`, a backslash before an ordinary printable character, and a heredoc with a plain or single-quoted delimiter word. Drop any of these that bash evidence does not support.
3. Outside the allowlist, so unresolvable: `$'` and `$"`, backticks, arithmetic, `${...}` beyond `${NAME}`, a substitution inside quotes, a line continuation, a `#` anywhere except at the start of a line or after a blank, control and non-ASCII blank characters, `case`, extended globs, and any nesting of these. An unquoted `$( )` may stay resolved only if its whole body is itself plain.
4. Rule Q stays the only source of records for an unresolvable text, so a read-only command still gives no record (AC-35), and a text with a write word or an output operator is refused during a run (AC-36). Rule S stays for the receipt store (AC-38). The control-character defect of the last preflight (U+0001 to U+0003 in rule Q) is corrected.
5. Rule G and the chain walk shrink: prove that plain forms are read as bash reads them, and that one example of each excluded form is unresolvable. No exact results are derived for nested chains. Rows of earlier cycles whose expected result was an exact target in an excluded form may change to unresolvable. They may never change to "no record" where a write runs. Each changed row is listed in the plan.
6. The refusal-rate measurement stays. It reports the number and the commonest refused shapes (generic shapes and counts only; no transcript content). A higher refusal rate during an active UX run is acceptable; refusing read-only commands, or any command outside an active run except store writes, is not.
7. If an acceptance criterion, or an existing test that may not change, contradicts this direction, name it and report it. Do not weaken the criterion.
8. The plan is to be much smaller than the earlier 28 tasks.

## Effect on the inputs file

- `Results that must not change` and `Do not weaken or remove an existing test row`: by item 5, a row whose text holds an excluded form may move from an exact target to an unresolvable record. This is a coordinator decision, recorded here for the reviewer; it is not an owner approval. No row may move to "no record" where a write runs, and rows for plain forms keep their results.
- The `Verification` section already accepts "the exact target or an unresolvable record" for the F16, F17, and F18 probes.
- All other `Do Not Do` items and the hard limits of the requirements file stay in force.
