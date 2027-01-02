import { describe, expect, it } from "@jest/globals";

import { REPO_AUTOMATION_TOOL_DEFINITIONS } from "../src/mcp-repo-automation-tool-definitions";
import { toolDefinitions } from "../src/mcp-tool-definitions";
import { resolveValidateOrchestrationArtifactsToolInput } from "../src/mcp-tool-inputs";

/**
 * MCP surface tests for the `ux-state` artifact type (issue #1326): both
 * definition surfaces advertise it last, and the input resolver accepts it.
 */

/** Return the advertised artifact types of one definition surface. */
function artifactTypes(
  definitions: ReadonlyArray<{
    readonly name: string;
    readonly inputSchema: { readonly properties?: unknown };
  }>,
): string[] {
  const definition = definitions.find(
    ({ name }) => name === "validate_orchestration_artifacts",
  );
  const properties = definition?.inputSchema.properties as
    Record<string, { readonly enum?: string[] }> | undefined;
  return properties?.["artifact_type"]?.enum ?? [];
}

describe("definitions", () => {
  it("ux-state-last-in-tool-definitions", () => {
    const types = artifactTypes(toolDefinitions);

    expect(types).toContain("ux-state");
    expect(types.slice(-2)).toEqual([
      "portable-orchestration-handoff",
      "ux-state",
    ]);
  });

  it("ux-state-last-in-repo-automation-definitions", () => {
    const types = artifactTypes(REPO_AUTOMATION_TOOL_DEFINITIONS);

    expect(types).toContain("ux-state");
    expect(types.slice(-2)).toEqual([
      "portable-orchestration-handoff",
      "ux-state",
    ]);
  });

  it("resolver-accepts-ux-state", () => {
    // Arrange / Act
    const resolved = resolveValidateOrchestrationArtifactsToolInput({
      workspace_root: "/fixture-workspace",
      artifact_type: "ux-state",
      artifact_path: "artifacts/orchestration/ux-state.json",
    });

    // Assert
    expect(resolved).toEqual({
      workspaceRoot: "/fixture-workspace",
      artifactType: "ux-state",
      artifactPath: "artifacts/orchestration/ux-state.json",
    });
  });
});
