/**
 * Codex-only installation of the UX workflow (issue #1330).
 *
 * The harness runs with the `codex` ecosystem and the `core` pack over the real
 * bundle. Reads come from the extension folder, every write lands in an
 * in-memory destination, and no test starts a process or opens a connection.
 */

import * as nodePath from "node:path";

import { beforeAll, describe, expect, it } from "@jest/globals";

import { pushDownHarness } from "../../../src/lib/push-down/push-down-harness";
import { buildInMemoryFileSystem, fixedClock } from "./push-down.test-helpers";
import {
  collectRegisteredHookClosure,
  ReadThroughPushDownFileSystem,
} from "./real-bundle-filesystem.test-helpers";

const EXTENSION_ROOT = nodePath
  .resolve(__dirname, "../../..")
  .replace(/\\/g, "/");
const CODEX_BUNDLE = `${EXTENSION_ROOT}/resources/codex-and-agents-customizations`;
const DEST = "/dest";

/** The `Codex-only expected list` of the epic file inventory of issue #1330. */
const EXPECTED_PATHS: readonly string[] = [
  ".agents/skills/ux-approve/SKILL.md",
  ".agents/skills/ux-approve/references/standard.md",
  ".agents/skills/ux-brief/SKILL.md",
  ".agents/skills/ux-brief/references/standard.md",
  ".agents/skills/ux-design/SKILL.md",
  ".agents/skills/ux-design/references/standard.md",
  ".agents/skills/ux-implementation-handoff/SKILL.md",
  ".agents/skills/ux-implementation-handoff/references/standard.md",
  ".agents/skills/ux-orchestrate/SKILL.md",
  ".agents/skills/ux-orchestrate/references/standard.md",
  ".agents/skills/ux-review/SKILL.md",
  ".agents/skills/ux-review/references/standard.md",
  ".codex/agents/ux-brief-facilitator-c1.toml",
  ".codex/agents/ux-brief-facilitator-c2.toml",
  ".codex/agents/ux-brief-facilitator-c3-elevated.toml",
  ".codex/agents/ux-brief-facilitator-c3.toml",
  ".codex/agents/ux-brief-facilitator-c4.toml",
  ".codex/agents/ux-brief-facilitator.toml",
  ".codex/agents/ux-designer-c1.toml",
  ".codex/agents/ux-designer-c2.toml",
  ".codex/agents/ux-designer-c3-elevated.toml",
  ".codex/agents/ux-designer-c3.toml",
  ".codex/agents/ux-designer-c4.toml",
  ".codex/agents/ux-designer.toml",
  ".codex/agents/ux-reviewer-c1.toml",
  ".codex/agents/ux-reviewer-c2.toml",
  ".codex/agents/ux-reviewer-c3-elevated.toml",
  ".codex/agents/ux-reviewer-c3.toml",
  ".codex/agents/ux-reviewer-c4.toml",
  ".codex/agents/ux-reviewer.toml",
  ".codex/hooks/enforce-orchestration-preimplementation-gate-ux-records.ps1",
  ".codex/hooks/enforce-ux-write-boundary.ps1",
  ".codex/hooks/record-ux-approval.ps1",
  ".codex/hooks/ux-write-boundary-command-scan.ps1",
  ".codex/hooks/ux-write-boundary-command-structure.ps1",
  ".codex/hooks/ux-write-boundary-command-words.ps1",
  ".codex/hooks/ux-write-boundary-command.ps1",
  ".codex/hooks/ux-write-boundary-policy.ps1",
  ".codex/lib/ux-approval/UxApprovalReceipt.psm1",
  ".codex/lib/ux-approval/UxApprovalReceiptLookup.psm1",
  ".codex/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1",
  ".codex/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1",
  ".codex/lib/ux-evidence/UxChromeResolution.psm1",
  ".codex/lib/ux-evidence/UxEvidenceCapture.psm1",
  ".codex/lib/ux-evidence/UxPenpotJournal.psm1",
  ".codex/lib/ux-evidence/UxPenpotObservation.psm1",
  ".codex/lib/ux-evidence/penpot-live-check-runbook.md",
  ".codex/lib/ux-evidence/templates/ipc-mock-adapter.ts.template",
  ".codex/lib/ux-evidence/templates/msw-handlers.ts.template",
  ".codex/lib/ux-evidence/templates/preview-guidance.md",
  ".codex/lib/ux-evidence/templates/sidecar-mock-adapter.ts.template",
  ".codex/lib/ux-evidence/templates/storybook-story.tsx.template",
  ".codex/lib/ux-workflow/Invoke-UxImplementationHandoff.ps1",
  ".codex/lib/ux-workflow/UxApprovalRecord.psm1",
  ".codex/lib/ux-workflow/UxApprovalRecordShape.psm1",
  ".codex/lib/ux-workflow/UxBlockedReason.psm1",
  ".codex/lib/ux-workflow/UxCommon.psm1",
  ".codex/lib/ux-workflow/UxGateState.psm1",
  ".codex/lib/ux-workflow/UxHandoffDocument.psm1",
  ".codex/lib/ux-workflow/UxImplementationHandoff.psm1",
  ".codex/lib/ux-workflow/UxManifest.psm1",
  ".codex/lib/ux-workflow/UxProfile.psm1",
  ".codex/lib/ux-workflow/UxResumption.psm1",
  ".codex/lib/ux-workflow/UxWorkflow.psm1",
  ".codex/lib/ux-workflow/profiles/electron-react-sidecar.json",
  ".codex/lib/ux-workflow/profiles/web-react.json",
];

const UX_SKILLS = EXPECTED_PATHS.filter((path) =>
  path.startsWith(".agents/skills/ux-"),
);
const UX_HOOKS = EXPECTED_PATHS.filter((path) =>
  path.startsWith(".codex/hooks/"),
);

const CAPTURE_REASON =
  "the Visual Evidence section maps the folder to .codex/lib/ux-evidence/";
const LIBRARY_REASON =
  "the Enforcement and State section maps the folder to .codex/lib/";

/** `.claude/` paths that a published UX skill may name, each with its reason. */
const CLAUDE_PATHS_IN_SKILLS: Readonly<
  Record<string, Readonly<Record<string, string>>>
> = {
  ".agents/skills/ux-design/SKILL.md": {
    ".claude/lib/ux-evidence/templates/": CAPTURE_REASON,
    ".claude/lib/ux-evidence/templates/preview-guidance.md": CAPTURE_REASON,
    ".claude/lib/ux-evidence/Invoke-UxEvidenceCapture.ps1": CAPTURE_REASON,
    ".claude/lib/ux-evidence/Invoke-UxPenpotAdapter.ps1": CAPTURE_REASON,
    ".claude/lib/ux-evidence/penpot-live-check-runbook.md": CAPTURE_REASON,
  },
  ".agents/skills/ux-orchestrate/SKILL.md": {
    ".claude/skills/orchestrate/SKILL.md":
      "the sentence states the Claude Code route, and the next one the Codex route",
    ".claude/lib/ux-workflow/": LIBRARY_REASON,
    ".claude/lib/ux-approval/": LIBRARY_REASON,
    ".claude/lib/ux-workflow/UxWorkflow.psm1": LIBRARY_REASON,
    ".claude/lib/ux-approval/UxApprovalReceipt.psm1": LIBRARY_REASON,
    ".claude/lib/ux-approval/UxApprovalReceiptLookup.psm1": LIBRARY_REASON,
  },
};

/** Return every path of the given roots that a text names, without duplicates. */
function namedPaths(text: string, roots: string): string[] {
  const matches = text.match(new RegExp(`\\.(?:${roots})/[\\w./-]*`, "g"));
  return [
    ...new Set((matches ?? []).map((path) => path.replace(/[.]+$/, ""))),
  ].sort();
}

/** Remove the block comments and the whole-line comments of a PowerShell text. */
function withoutComments(text: string): string {
  return text
    .replace(/<#[\s\S]*?#>/g, "")
    .split(/\r?\n/)
    .filter((line) => !line.trimStart().startsWith("#"))
    .join("\n");
}

/** Return whether a path is published, or is a folder of a published path. */
function resolves(path: string, published: readonly string[]): boolean {
  const folder = `${path.replace(/\/+$/, "")}/`;
  return published.some((item) => item === path || item.startsWith(folder));
}

/**
 * Return the `.claude/` paths of a hook that are no library fallback. A
 * fallback names the same library folder below `.codex/lib`, which is published.
 */
function unexpectedClaudePaths(
  text: string,
  published: readonly string[],
): string[] {
  return namedPaths(text, "claude").filter((path) => {
    const library = /^\.claude\/lib\/([\w-]+)/.exec(path)?.[1];
    if (library === undefined) {
      return true;
    }
    const codexForm = new RegExp(
      `(?:\\.\\./lib|\\.codex/lib)/${library}(?![\\w-])`,
    );
    return (
      !codexForm.test(text) || !resolves(`.codex/lib/${library}`, published)
    );
  });
}

describe("Codex-only installation of the UX workflow (issue #1330)", () => {
  let published: string[] = [];
  const texts = new Map<string, string>();

  beforeAll(() => {
    const memory = buildInMemoryFileSystem({}, [DEST]);
    pushDownHarness({
      extensionRoot: EXTENSION_ROOT,
      destinationRoot: DEST,
      fs: new ReadThroughPushDownFileSystem(EXTENSION_ROOT, memory),
      ecosystems: { codex: { packs: ["core"] } },
      clock: fixedClock("2027-01-02T00:00:00.000Z"),
      listEntries: () => [],
    });
    published = memory
      .listFiles(DEST)
      .map((path) => path.slice(DEST.length + 1));
    for (const path of [...UX_SKILLS, ...UX_HOOKS]) {
      const target = `${DEST}/${path}`;
      const text = memory.isFile(target) ? memory.readTextFile(target) : "";
      texts.set(path, UX_HOOKS.includes(path) ? withoutComments(text) : text);
    }
  });

  it("publishes every path of the Codex-only expected list", () => {
    expect(EXPECTED_PATHS).toHaveLength(66);
    expect(EXPECTED_PATHS.filter((path) => !published.includes(path))).toEqual(
      [],
    );
  });

  it("publishes no .claude/ path", () => {
    expect(published.filter((path) => path.startsWith(".claude/"))).toEqual([]);
  });

  it("resolves every .codex/ and .agents/ path named in UX text", () => {
    const unresolved = [...texts].flatMap(([file, text]) =>
      namedPaths(text, "codex|agents")
        .filter((path) => !resolves(path, published))
        .map((path) => `${file}: ${path}`),
    );

    expect(texts.size).toBe(UX_SKILLS.length + UX_HOOKS.length);
    expect(unresolved).toEqual([]);
  });

  it("contains the registered Codex hook closure", () => {
    const closure = collectRegisteredHookClosure(CODEX_BUNDLE);

    expect(closure).toContain(".codex/hooks/record-ux-approval.ps1");
    expect(closure.filter((path) => !published.includes(path))).toEqual([]);
  });

  it("still publishes the non-UX core paths", () => {
    expect(published).toContain(".agents/skills/orchestrate/SKILL.md");
    expect(published).toContain(".codex/hooks/validate-bash.ps1");
  });

  it("publishes no UX text that depends on a .claude/ path: skills", () => {
    const named = Object.fromEntries(
      UX_SKILLS.map((file) => [
        file,
        namedPaths(texts.get(file) ?? "", "claude"),
      ]),
    );
    const listed = Object.fromEntries(
      UX_SKILLS.map((file) => [
        file,
        Object.keys(CLAUDE_PATHS_IN_SKILLS[file] ?? {}).sort(),
      ]),
    );

    expect(named).toEqual(listed);
  });

  it("publishes no UX text that depends on a .claude/ path: hooks", () => {
    const unexpected = UX_HOOKS.flatMap((file) =>
      unexpectedClaudePaths(texts.get(file) ?? "", published).map(
        (path) => `${file}: ${path}`,
      ),
    );

    expect(unexpected).toEqual([]);
  });

  it("reports a hook text whose .claude path is no library fallback", () => {
    const text = withoutComments(
      [
        "<# .claude/hooks/a.ps1",
        ".claude/hooks/b.ps1 #>",
        "  # .claude/hooks/c.ps1",
        "$a = '.claude/hooks/d.ps1' # code",
        "$b = '.claude/lib/ux-workflow/A.psm1'",
        "$c = '.claude/lib/ux-approval/A.psm1', '../lib/ux-approval/A.psm1'",
      ].join("\r\n"),
    );

    expect(unexpectedClaudePaths(text, published)).toEqual([
      ".claude/hooks/d.ps1",
      ".claude/lib/ux-workflow/A.psm1",
    ]);
  });
});
