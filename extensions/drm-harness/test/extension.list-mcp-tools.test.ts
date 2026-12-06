import {
  afterEach,
  beforeEach,
  describe,
  expect,
  it,
  jest,
} from "@jest/globals";

import {
  activateAndGetHandler,
  appendLineMock,
  resetExtensionHarnessState,
  showQuickPickMock,
} from "./extension-test-harness";

describe("drm-harness listMcpTools command", () => {
  beforeEach(() => {
    resetExtensionHarnessState();
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it("shows the MCP tool list in a Quick Pick and logs it to the output channel", async () => {
    const handler = activateAndGetHandler("drmHarnessExtension.listMcpTools");

    await handler();

    expect(showQuickPickMock).toHaveBeenCalledWith(
      expect.arrayContaining([
        expect.objectContaining({
          label: "collect_commit_context",
        }),
        expect.objectContaining({
          label: "collect_pr_context",
          detail: "Required inputs: workspace_root, base",
        }),
        expect.objectContaining({
          label: "run_codex_native_converter",
          detail:
            "Required inputs: workspace_root, mode, source_ecosystem, source_root",
        }),
        expect.objectContaining({
          label: "run_poshqc_suite",
        }),
        expect.objectContaining({
          label: "validate_orchestration_artifacts",
          detail:
            "Required inputs: workspace_root, artifact_type, artifact_path",
        }),
      ]),
      expect.objectContaining({
        title: "drm-harness: List MCP Tools",
        placeHolder: "Available tools on the drmHarnessExtension MCP server.",
      }),
    );

    const logs = appendLineMock.mock.calls.map(([line]) => String(line));
    expect(logs).toContain(
      "[drmHarnessExtension.listMcpTools] available MCP tools:",
    );
    expect(
      logs.some(
        (line) => line.includes("collect_pr_context") && line.includes("base"),
      ),
    ).toBe(true);
  });
});
