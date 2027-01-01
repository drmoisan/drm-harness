# Gold Standard: ux-approve

## Objective

Owner-typed approval command of the gated UX workflow. The owner types the command with a gate and an option, and a capture hook records an approval receipt. This standard states the behavior that every expression of the skill shows; differences between tools are limited to mechanism.

## Observable Behaviors

- **OB-1** What to Report: A receipt is reported as recorded only when the hook context text of the same turn names a gate, an option, and a receipt hash; otherwise the report states that no receipt was recorded.
- **OB-2** Who Records an Approval: Only the UX coordinator records an approval, after a lookup of the receipt; the skill records nothing and changes no gate state.
- **OB-3** Limits: The skill states that the receipt prevents fabrication by assertion, that it is not cryptographic authentication, that a process that writes the store directly is not prevented, that the controls are policy-level, that editing the state file alone can open a boundary, and that receipt-backed gate state is not implemented.
- **OB-4** Uncovered Paths: The skill lists the path classes the write boundary does not cover in a section apart from the covered tools, and states that the coordinator skill carries the list and that the coordinator records uncovered events per run.
- **OB-5** Model Invocation: The skill is not callable by the model; the command is reachable only when the owner types it.

## Acceptance Checks

- **AC-1** (OB-1) An expression of the skill states the behavior described under What to Report, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-2** (OB-2) An expression of the skill states the behavior described under Who Records an Approval, and a run of the skill shows that behavior in its outputs, files or tool calls.
- **AC-3** (OB-3) An expression of the skill states each limit described under Limits.
- **AC-4** (OB-4) An expression of the skill states the list described under Uncovered Paths apart from the covered tools.
- **AC-5** (OB-5) An expression of the skill carries the setting that disables model invocation where the tool supports one.
- **AC-6** (OB-1, OB-2, OB-3, OB-4, OB-5) The expression states no rule that contradicts these behaviors, and differences between tools are limited to mechanism.
