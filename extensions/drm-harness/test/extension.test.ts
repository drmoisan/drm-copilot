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
  activateFreshHandlerWithPosixPathResolve,
  appendLineMock,
  childProcessMock,
  commandHandlers,
  createMockProcess,
  createMockProcessWithStderr,
  deactivate,
  detectRuntime,
  fsMock,
  getFreshChildProcessMock,
  mockPosixPathResolve,
  registerCommandMock,
  resetExtensionHarnessState,
  resolveCodexExecutable,
  setExecutablePresence,
  setFreshExecutablePresence,
  setLegacyExtensionInstalled,
  setWorkspaceFolders,
  showWarningMessageMock,
  showInformationMessageMock,
  showErrorMessageMock,
} from "./extension-test-harness";
import {
  LEGACY_COMMAND_IDS,
  LEGACY_EXTENSION_ID,
} from "../src/legacy-identity/legacy-identity-map";

const expectedPathResolvedCodexExecutable =
  process.platform === "win32" ? "C:/bin/codex.EXE" : "C/codex";

describe("drm-harness core command behavior", () => {
  beforeEach(() => {
    resetExtensionHarnessState();
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it("activates with the legacy extension absent", () => {
    // Arrange
    setLegacyExtensionInstalled(false);

    // Act
    activateAndGetHandler("drmHarnessExtension.helloPython");

    // Assert: every deprecated alias is registered beside the new ids.
    expect(LEGACY_COMMAND_IDS.length).toBeGreaterThan(0);
    for (const pair of LEGACY_COMMAND_IDS) {
      expect(commandHandlers.has(pair.oldId)).toBe(true);
      expect(commandHandlers.has(pair.newId)).toBe(true);
    }
  });

  it("activates with the legacy extension present", () => {
    // Arrange
    setLegacyExtensionInstalled(true);

    // Act
    activateAndGetHandler("drmHarnessExtension.helloPython");

    // Assert: no deprecated alias is registered and one reason line is written.
    expect(LEGACY_COMMAND_IDS.length).toBeGreaterThan(0);
    for (const pair of LEGACY_COMMAND_IDS) {
      expect(commandHandlers.has(pair.oldId)).toBe(false);
    }
    const reasonLines = appendLineMock.mock.calls.filter(([line]) =>
      line.includes(LEGACY_EXTENSION_ID),
    );
    expect(reasonLines).toHaveLength(1);
  });

  it("activate registers drmHarnessExtension.helloPython", () => {
    activateAndGetHandler("drmHarnessExtension.helloPython");

    expect(commandHandlers.has("drmHarnessExtension.helloPython")).toBe(true);
  });

  it("activate registers drmHarnessExtension.helloPowerShell", () => {
    activateAndGetHandler("drmHarnessExtension.helloPowerShell");

    expect(commandHandlers.has("drmHarnessExtension.helloPowerShell")).toBe(
      true,
    );
  });

  it("activate registers drmHarnessExtension.listMcpTools", () => {
    activateAndGetHandler("drmHarnessExtension.listMcpTools");

    expect(commandHandlers.has("drmHarnessExtension.listMcpTools")).toBe(true);
  });

  it("activate registers drmHarnessExtension.runCodexNativeConverter", () => {
    activateAndGetHandler("drmHarnessExtension.runCodexNativeConverter");

    expect(
      commandHandlers.has("drmHarnessExtension.runCodexNativeConverter"),
    ).toBe(true);
  });

  it("activate registers drmHarnessExtension.resolvePolicyAuditTemplateAsset exactly once", () => {
    activateAndGetHandler(
      "drmHarnessExtension.resolvePolicyAuditTemplateAsset",
    );

    expect(
      commandHandlers.has(
        "drmHarnessExtension.resolvePolicyAuditTemplateAsset",
      ),
    ).toBe(true);
    expect(
      [...commandHandlers.keys()].filter(
        (commandId) =>
          commandId === "drmHarnessExtension.resolvePolicyAuditTemplateAsset",
      ),
    ).toHaveLength(1);
  });

  it("does not register the retired placeholder commands", () => {
    activateAndGetHandler("drmHarnessExtension.newPotentialEntry");

    expect(
      commandHandlers.has(
        "drmHarnessExtension.newActiveFeatureFolderPlaceholder",
      ),
    ).toBe(false);
    expect(
      commandHandlers.has("drmHarnessExtension.potentialToIssuePlaceholder"),
    ).toBe(false);
    expect(
      commandHandlers.has(
        "drmHarnessExtension.newPotentialBugEntryPyPlaceholder",
      ),
    ).toBe(false);
    expect(
      commandHandlers.has("drmHarnessExtension.newPotentialEntryPsPlaceholder"),
    ).toBe(false);
  });

  it("no workspace throws clear no-workspace error", () => {
    setWorkspaceFolders(undefined);

    const handler = activateAndGetHandler("drmHarnessExtension.helloPython");
    // The in-process helloPython resolves the workspace root via
    // getWorkspaceRoot(), which throws synchronously when no workspace folder
    // is open.
    expect(() => handler()).toThrow("No workspace");
  });

  it("detectRuntime probes pwsh then powershell", () => {
    setExecutablePresence({ pwsh: true, powershell: true });

    const runtime = detectRuntime("powershell");
    expect(runtime.executable).toBe("pwsh");
  });

  it("missing PowerShell returns actionable runtime error when pwsh and powershell are unavailable", () => {
    setExecutablePresence({ pwsh: false, powershell: false });

    expect(() => detectRuntime("powershell")).toThrow(
      "PowerShell runtime not found. Expected 'pwsh' or 'powershell' on PATH.",
    );
  });

  it("resolveCodexExecutable finds default codex on PATH", () => {
    setExecutablePresence({ codex: true });

    expect(resolveCodexExecutable("")).toBe(
      expectedPathResolvedCodexExecutable,
    );
  });

  it("resolveCodexExecutable treats undefined configuration as PATH fallback", () => {
    setExecutablePresence({ codex: true });

    expect(resolveCodexExecutable(undefined)).toBe(
      expectedPathResolvedCodexExecutable,
    );
  });

  it("resolveCodexExecutable resolves configured command names from PATH", () => {
    setExecutablePresence({ codex: true });

    expect(resolveCodexExecutable("codex")).toBe(
      expectedPathResolvedCodexExecutable,
    );
  });

  it("resolveCodexExecutable validates configured executable paths", () => {
    setExecutablePresence({ codex: true });

    expect(resolveCodexExecutable("C:/Tools/Codex/codex.exe")).toBe(
      "C:/Tools/Codex/codex.exe",
    );
  });

  it("resolveCodexExecutable fails when a configured executable path is missing", () => {
    setExecutablePresence({ codex: false });

    expect(() => resolveCodexExecutable("C:/Tools/Codex/codex.exe")).toThrow(
      "Codex CLI not found. Configure drmHarnessExtension.newCodexWorktreeSession.codexExecutablePath or install codex on PATH.",
    );
  });

  it("resolveCodexExecutable fails when a configured command name is missing", () => {
    setExecutablePresence({ codex: false });

    expect(() => resolveCodexExecutable("codex")).toThrow(
      "Codex CLI not found. Configure drmHarnessExtension.newCodexWorktreeSession.codexExecutablePath or install codex on PATH.",
    );
  });

  it("resolveCodexExecutable fails when default codex cannot be found", () => {
    setExecutablePresence({ codex: false });

    expect(() => resolveCodexExecutable("")).toThrow(
      "Codex CLI not found. Configure drmHarnessExtension.newCodexWorktreeSession.codexExecutablePath or install codex on PATH.",
    );
  });

  it("resolveCodexExecutable resolves installed extension package executable when PATH misses", () => {
    const installedExtensionCodexExecutable =
      process.platform === "win32"
        ? "C:/extensions/openai.chatgpt/bin/windows-x86_64/codex.EXE"
        : "C:/extensions/openai.chatgpt/bin/codex";
    setExecutablePresence({
      codex: false,
      [installedExtensionCodexExecutable]: true,
    });

    expect(resolveCodexExecutable("", ["C:/extensions/openai.chatgpt"])).toBe(
      installedExtensionCodexExecutable,
    );
  });

  it("helloPython writes artifacts/hello_python.txt in-process without spawning", async () => {
    const handler = activateAndGetHandler("drmHarnessExtension.helloPython");
    await handler();

    // The in-process path writes the smoke-test file through node:fs and never
    // spawns a runtime.
    const writeCall = fsMock.writeFileSync.mock.calls[0] as [
      string,
      string,
      string,
    ];
    expect(writeCall[0]).toBe("C:/workspace/artifacts/hello_python.txt");
    expect(writeCall[1]).toBe("hello_python:ok\n");
    expect(childProcessMock.spawn).not.toHaveBeenCalled();
  });

  it("helloPowerShell uses bundled extension script path", async () => {
    setExecutablePresence({ pwsh: true });
    childProcessMock.spawn.mockReturnValue(createMockProcess(0));

    const handler = activateAndGetHandler(
      "drmHarnessExtension.helloPowerShell",
    );
    await handler();

    const [, args] = childProcessMock.spawn.mock.calls[0] as [string, string[]];
    expect(args[args.length - 1]).toBe(
      "C:/extension/resources/templates/hello_pwsh.ps1",
    );
  });

  it("helloPython ensures the artifacts parent directory in-process", async () => {
    const handler = activateAndGetHandler("drmHarnessExtension.helloPython");
    await handler();

    const mkdirCall = fsMock.mkdirSync.mock.calls[0] as [
      string,
      { recursive?: boolean },
    ];
    expect(mkdirCall[0]).toBe("C:/workspace/artifacts");
    expect(mkdirCall[1]).toEqual({ recursive: true });
  });

  it("helloPython does not copy the hello script into the workspace root", async () => {
    const handler = activateAndGetHandler("drmHarnessExtension.helloPython");
    await handler();

    // The in-process write targets artifacts/hello_python.txt only; no script
    // file is copied into the workspace root.
    const writtenPaths = fsMock.writeFileSync.mock.calls.map(
      ([writtenPath]) => writtenPath,
    );
    expect(writtenPaths).toContain("C:/workspace/artifacts/hello_python.txt");
    expect(writtenPaths).not.toContain("C:/workspace/hello_python.py");
  });

  it("handlers log runtime probe start success failure to Scaffold Utils output channel", async () => {
    // The PowerShell command still spawns a runtime, so it exercises the
    // runtime-probe logging path that this test asserts.
    setExecutablePresence({ pwsh: true });
    childProcessMock.spawn.mockReturnValue(createMockProcess(1));

    const handler = activateAndGetHandler(
      "drmHarnessExtension.helloPowerShell",
    );
    await expect(handler()).rejects.toThrow("Command exited with code 1");

    const logs = appendLineMock.mock.calls.map(([line]) => line);
    expect(logs.some((line) => line.includes("runtime probe start"))).toBe(
      true,
    );
    expect(logs.some((line) => line.includes("runtime probe success"))).toBe(
      true,
    );
    expect(logs.some((line) => line.includes("command failure"))).toBe(true);
  });

  it("subprocess calls use argv arrays and never shell-concatenated command strings", async () => {
    setExecutablePresence({ pwsh: true });
    childProcessMock.spawn.mockReturnValue(createMockProcess(0));

    const handler = activateAndGetHandler(
      "drmHarnessExtension.helloPowerShell",
    );
    await handler();

    const [executable, args, options] = childProcessMock.spawn.mock
      .calls[0] as [string, string[], { shell: boolean }];
    expect(typeof executable).toBe("string");
    expect(Array.isArray(args)).toBe(true);
    expect(options.shell).toBe(false);
    expect(executable.includes(" ")).toBe(false);
  });

  it("helloPowerShell preserves C:/extension on POSIX hosts", async () => {
    // The fresh module graph lives in an isolated registry, so the shared
    // registry the other tests use is never reset (issue #964).
    try {
      await jest.isolateModulesAsync(async () => {
        mockPosixPathResolve();
        setFreshExecutablePresence({ pwsh: true });
        const freshChildProcessMock = getFreshChildProcessMock();
        freshChildProcessMock.spawn.mockReturnValue(createMockProcess(0));
        const handler = await activateFreshHandlerWithPosixPathResolve(
          "drmHarnessExtension.helloPowerShell",
        );
        await handler();

        const [, args] = freshChildProcessMock.spawn.mock.calls[0] as [
          string,
          string[],
        ];
        expect(
          args[args.length - 1]?.startsWith(
            "C:/extension/resources/templates/",
          ),
        ).toBe(true);
      });
    } finally {
      jest.dontMock("node:path");
    }
  });
});

describe("drmHarnessExtension.removeSecondaryWorktrees", () => {
  beforeEach(() => {
    resetExtensionHarnessState();
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  it("activate registers the command exactly once", () => {
    activateAndGetHandler("drmHarnessExtension.removeSecondaryWorktrees");

    expect(
      commandHandlers.has("drmHarnessExtension.removeSecondaryWorktrees"),
    ).toBe(true);
    const registrations = registerCommandMock.mock.calls.filter(
      ([command]) => command === "drmHarnessExtension.removeSecondaryWorktrees",
    ).length;
    expect(registrations).toBe(1);
  });

  it("issues no git command when the confirmation is cancelled", async () => {
    showWarningMessageMock.mockResolvedValue(undefined);
    const handler = activateAndGetHandler(
      "drmHarnessExtension.removeSecondaryWorktrees",
    );

    await handler();

    expect(childProcessMock.spawn).not.toHaveBeenCalled();
    expect(showInformationMessageMock).not.toHaveBeenCalled();
  });

  it("surfaces an error when git worktree list exits non-zero", async () => {
    showWarningMessageMock.mockResolvedValue("Remove All");
    childProcessMock.spawn.mockReturnValue(
      createMockProcessWithStderr(128, "fatal: not a git repository"),
    );
    const handler = activateAndGetHandler(
      "drmHarnessExtension.removeSecondaryWorktrees",
    );

    await handler();

    expect(showErrorMessageMock).toHaveBeenCalledTimes(1);
    const [message] = showErrorMessageMock.mock.calls[0] as [string];
    expect(message).toContain("Remove Secondary Worktrees failed");
  });
});

describe("deactivate", () => {
  it("completes without throwing (no-op implementation)", () => {
    expect(() => deactivate()).not.toThrow();
  });
});
