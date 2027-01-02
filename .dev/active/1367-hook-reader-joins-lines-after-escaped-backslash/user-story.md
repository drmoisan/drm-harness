# hook-reader-joins-lines-after-escaped-backslash (User Story)

- **Issue:** #1367
- **Last Updated:** 2027-01-02
- **Work Mode:** full-bug

`spec.md` governs this change and is the only source of acceptance criteria. This file gives context and adds no criteria.

> **Note of 2027-01-02.** This story is not delivered. The shared reader is unchanged, and the reader defect is not fixed by this change. By a main-session decision of 2027-01-02 it continues in issue #1382, and #1367 closes with the stricter gate rules G1 to G4 of `spec.md` only. The scenario below describes the wanted behavior, not the present one.

## Story

As the repository owner, I want the enforcement hooks to read line breaks after backslashes as the shell does, so that a governed command on its own line is evaluated by its gate.

## Scenario

An agent submits two lines. The first is an ordinary command that ends in an escaped backslash; the second is a governed command, such as a pull request merge. The shell runs both. Today the hooks read them as one command and the gate admits the text. After the change the hooks read two commands and the gate evaluates the second one.

A governed command that is split over lines with a single backslash is still read as one command and is still denied. Where the text contains a heredoc, a comment, or an unclosed quote, the hooks keep joining single-backslash continuations as they do today.

## Limits

Known differences from the shell that remain, such as the handling of CRLF line endings, are listed as follow-ups in `spec.md`.
