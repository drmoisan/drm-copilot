/**
 * Unit tests for `packages/mcp-server/prepack.cjs` (issue #697).
 *
 * `packages/mcp-server` has no test runner, so the build script is tested from
 * the extension Jest suite, which CI executes. The script destructures
 * `cpSync` from `node:fs` when it loads, so a no-op spy is installed on the
 * shared `node:fs` object before the script is required: requiring the script
 * must copy nothing, and `shouldCopy` is exercised with path strings only.
 */

import { afterAll, describe, expect, it, jest } from "@jest/globals";
import type * as NodeFs from "node:fs";
import * as path from "node:path";

import { CI_DERIVED_BUNDLE_FILES } from "../../src/lib/push-down/push-down-ci-workflows";

/** Seams of `copyDerivedFiles`. */
interface DerivedCopySeams {
  readonly exists: (path: string) => boolean;
  readonly readFile: (path: string) => Uint8Array;
  readonly writeFile: (path: string, bytes: Uint8Array) => void;
  readonly mkdir: (path: string) => void;
}

interface PrepackModule {
  readonly SOURCE_DIR: string;
  readonly DESTINATION_DIR: string;
  readonly DERIVED_FILES: ReadonlyArray<{
    readonly bundlePath: string;
    readonly sourcePath: string;
  }>;
  readonly shouldCopy: (source: string) => boolean;
  readonly copyDerivedFiles: (seams: DerivedCopySeams) => void;
}

// eslint-disable-next-line @typescript-eslint/no-require-imports -- the spy must patch the shared CommonJS node:fs object that prepack.cjs destructures at load; an ES namespace import yields an interop copy the spy would not reach
const nodeFs = require("node:fs") as typeof NodeFs;
const cpSyncSpy = jest.spyOn(nodeFs, "cpSync").mockImplementation(() => {
  return undefined;
});
const writeFileSyncSpy = jest
  .spyOn(nodeFs, "writeFileSync")
  .mockImplementation(() => {
    return undefined;
  });
const mkdirSyncSpy = jest.spyOn(nodeFs, "mkdirSync").mockImplementation(() => {
  return undefined;
});
const PREPACK_PATH = "../../../../packages/mcp-server/prepack.cjs";
// eslint-disable-next-line @typescript-eslint/no-require-imports -- prepack.cjs is a CommonJS build script run by node; require loads the same module object that packaging executes
const prepack = require(PREPACK_PATH) as PrepackModule;

/** Build an absolute resource path from POSIX-style segments. */
function resource(relative: string): string {
  return path.join(prepack.SOURCE_DIR, ...relative.split("/"));
}

afterAll(() => {
  cpSyncSpy.mockRestore();
  writeFileSyncSpy.mockRestore();
  mkdirSyncSpy.mockRestore();
});

/** Seams over an in-memory source map that record each write and directory. */
function memorySeams(sources: ReadonlyMap<string, Uint8Array>): {
  seams: DerivedCopySeams;
  writes: Map<string, Uint8Array>;
  directories: string[];
} {
  const writes = new Map<string, Uint8Array>();
  const directories: string[] = [];
  return {
    seams: {
      exists: (source) => sources.has(source),
      readFile: (source) => sources.get(source) ?? new Uint8Array(),
      writeFile: (destination, bytes) => {
        writes.set(destination, bytes);
      },
      mkdir: (directory) => {
        directories.push(directory);
      },
    },
    writes,
    directories,
  };
}

const REPOSITORY_ROOT = path.join(prepack.SOURCE_DIR, "..", "..", "..");

/** Absolute source path of a derived file. */
function sourceOf(sourcePath: string): string {
  return path.join(REPOSITORY_ROOT, ...sourcePath.split("/"));
}

describe("mcp-server prepack", () => {
  it("exports shouldCopy and performs no copy when required", () => {
    // Assert: loading the module is side-effect free, including the derived copy.
    expect(cpSyncSpy).not.toHaveBeenCalled();
    expect(writeFileSyncSpy).not.toHaveBeenCalled();
    expect(mkdirSyncSpy).not.toHaveBeenCalled();
    expect(typeof prepack.shouldCopy).toBe("function");
    expect(typeof prepack.copyDerivedFiles).toBe("function");
  });

  it("lists the same derived files as CI_DERIVED_BUNDLE_FILES", () => {
    expect(prepack.DERIVED_FILES).toEqual(CI_DERIVED_BUNDLE_FILES);
  });

  it("copyDerivedFiles writes each derived file byte-for-byte under resources/ci-workflows/workflows", () => {
    // Arrange: distinct bytes per entry, with CRLF and non-ASCII bytes.
    const sources = new Map(
      prepack.DERIVED_FILES.map((file, index) => [
        sourceOf(file.sourcePath),
        Uint8Array.from([0x6e, 0x0d, 0x0a, 0xc3, 0xa9, index]),
      ]),
    );
    const { seams, writes, directories } = memorySeams(sources);
    const folder = path.join(
      prepack.DESTINATION_DIR,
      "ci-workflows",
      "workflows",
    );

    // Act
    prepack.copyDerivedFiles(seams);

    // Assert
    expect(writes.size).toBe(4);
    for (const file of prepack.DERIVED_FILES) {
      const destination = path.join(
        prepack.DESTINATION_DIR,
        ...file.bundlePath.split("/"),
      );
      expect(path.dirname(destination)).toBe(folder);
      expect(writes.get(destination)).toEqual(
        sources.get(sourceOf(file.sourcePath)),
      );
    }
    expect(directories).toContain(folder);
  });

  it("copyDerivedFiles throws an error naming a missing source and writes nothing", () => {
    // Arrange
    const missing = prepack.DERIVED_FILES[2];
    const sources = new Map(
      prepack.DERIVED_FILES.filter((file) => file !== missing).map((file) => [
        sourceOf(file.sourcePath),
        new Uint8Array([1]),
      ]),
    );
    const { seams, writes } = memorySeams(sources);

    // Act and Assert
    expect(() => {
      prepack.copyDerivedFiles(seams);
    }).toThrow(missing?.sourcePath ?? "missing");
    expect(writes.size).toBe(0);
  });

  it("copies the codex resolver wrappers and epic-child scripts", () => {
    // Arrange: every nested `.codex/scripts` entry the Codex bundle ships.
    const scripts = [
      "Resolve-CodexTopology.ps1",
      "Resolve-CodexDeployment.ps1",
      "codex-routing-cli-common.ps1",
      "epic-child-launch-contract.ps1",
      "epic-child-launch-runtime.ps1",
      "epic-child-persistence-runtime.ps1",
      "epic-child-sandbox-preflight.ps1",
      "launch-epic-child-wave.ps1",
      "resume-epic-child.ps1",
    ];

    // Act / Assert
    for (const name of scripts) {
      const source = resource(
        `codex-and-agents-customizations/.codex/scripts/${name}`,
      );
      expect(prepack.shouldCopy(source)).toBe(true);
    }
  });

  it("copies the newly mapped discovery hooks, helpers, config and templates (issue #980)", () => {
    // Arrange: one representative of each non-Python resource class P8-T9 mapped.
    const resources = [
      "lib/discovery-validation/DiscoveryAuthority.psm1",
      "lib/discovery-validation/DiscoveryStop.psm1",
      "lib/development-docs/DevelopmentDocsRoot.psm1",
      "customizations/.github/hooks/discovery-pre-tool.ps1",
      "customizations/.github/hooks/discovery.json",
      "customizations/.github/agents/legacy-parity-analyst.agent.md",
      "claude-customizations/.claude/hooks/enforce-discovery-artifact-gate.ps1",
      "claude-customizations/.claude/lib/discovery-validation/DiscoveryValidation.psm1",
      "claude-customizations/config/orchestration-routing.json",
      "codex-and-agents-customizations/.codex/hooks/validate-discovery-agent-output.ps1",
      "codex-and-agents-customizations/.codex/config.toml",
      "config/orchestration-routing.json",
      "templates/new-claude-worktree-session.ps1",
      "powershell/PoshQC/PoshQC.psd1",
    ];

    // Act / Assert
    for (const relative of resources) {
      expect(prepack.shouldCopy(resource(relative))).toBe(true);
    }
  });

  it("excludes the resources-root scripts subtree", () => {
    for (const relative of [
      "scripts",
      "scripts/tool.ps1",
      "scripts/nested/deeper/data.json",
    ]) {
      expect(prepack.shouldCopy(resource(relative))).toBe(false);
    }
  });

  it("excludes Python files at every depth", () => {
    for (const relative of [
      "tool.py",
      "scripts/tool.py",
      "codex-and-agents-customizations/.codex/scripts/helper.py",
      "a/b/c/d.py",
    ]) {
      expect(prepack.shouldCopy(resource(relative))).toBe(false);
    }
  });
});
