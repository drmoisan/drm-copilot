"use strict";

// Copy the extension's bundled resources into the MCP-server package for
// packaging, excluding Python. After F11 removed the dead Python bridge and
// bundled Python, the standalone MCP server ships no `.py` file and no
// (removed) bundled `scripts/` subtree, except the Python-native documentation
// analyzer helper of issue #1031 under the Claude docs library, which ships in
// the python pack; bytecode and `__pycache__` directories are never copied. Non-Python payloads (PowerShell
// wrappers, policy_audit assets, the PoshQC tree, and the customization data
// payloads) are still copied so the server's commands keep working.

const {
  cpSync,
  existsSync,
  mkdirSync,
  readFileSync,
  writeFileSync,
} = require("node:fs");
const path = require("node:path");

const SOURCE_DIR = path.join(
  __dirname,
  "..",
  "..",
  "extensions",
  "drm-copilot",
  "resources",
);
const DESTINATION_DIR = path.join(__dirname, "resources");
// The only Python source copied: the issue #1031 helper, relative to SOURCE_DIR.
const PYTHON_HELPER_PREFIX = "claude-customizations/.claude/lib/docs/python/";

/**
 * Decide whether a source path should be copied into the packaged resources.
 *
 * Excludes every `__pycache__` path and every `.pyc` and `.pyo` file, every
 * Python file at any depth except those under PYTHON_HELPER_PREFIX, and the
 * resources-root `scripts/` subtree (the removed bundled Python tree). The exclusion is anchored at the
 * resources root, so nested `scripts` directories such as the Codex bundle's
 * `.codex/scripts` PowerShell wrappers are still copied. Every other path is
 * copied, preserving the PowerShell and customization-data payloads.
 *
 * @param {string} source Absolute source path being considered by cpSync.
 * @returns {boolean} True to copy the path; false to skip it.
 */
function shouldCopy(source) {
  const posix = source.replace(/\\/g, "/");
  const relative = path.relative(SOURCE_DIR, source).replace(/\\/g, "/");

  // Never copy bytecode or a __pycache__ directory, at any depth.
  if (
    posix.split("/").includes("__pycache__") ||
    posix.endsWith(".pyc") ||
    posix.endsWith(".pyo")
  ) {
    return false;
  }

  // Skip Python source files except the issue #1031 docs helper.
  if (posix.endsWith(".py")) {
    return relative.startsWith(PYTHON_HELPER_PREFIX);
  }

  // Skip only the resources-root scripts subtree (the directory itself and
  // anything beneath it), comparing the root-relative path in POSIX form.
  if (relative === "scripts" || relative.startsWith("scripts/")) {
    return false;
  }

  return true;
}

const REPOSITORY_ROOT = path.join(__dirname, "..", "..");

// Issue #1247: the harness workflows are not committed under the extension
// resources; each is copied from its `.github/workflows/` source after the
// tree copy. The list equals CI_DERIVED_BUNDLE_FILES of the extension.
const DERIVED_FILES = [
  {
    bundlePath: "ci-workflows/workflows/harness-python.yml",
    sourcePath: ".github/workflows/harness-python.yml",
  },
  {
    bundlePath: "ci-workflows/workflows/harness-powershell.yml",
    sourcePath: ".github/workflows/harness-powershell.yml",
  },
  {
    bundlePath: "ci-workflows/workflows/harness-typescript.yml",
    sourcePath: ".github/workflows/harness-typescript.yml",
  },
  {
    bundlePath: "ci-workflows/workflows/harness-dotnet.yml",
    sourcePath: ".github/workflows/harness-dotnet.yml",
  },
];

/**
 * Copy each derived file from its repository source into DESTINATION_DIR,
 * byte for byte.
 *
 * @param {{ exists: (p: string) => boolean, readFile: (p: string) => Uint8Array,
 *   writeFile: (p: string, bytes: Uint8Array) => void,
 *   mkdir: (p: string) => void }} seams File-system seams.
 * @returns {void}
 * @throws {Error} Naming the source path when a source is missing; nothing is written then.
 */
function copyDerivedFiles(seams) {
  const copies = DERIVED_FILES.map((file) => {
    const source = path.join(REPOSITORY_ROOT, ...file.sourcePath.split("/"));
    if (!seams.exists(source)) {
      throw new Error(
        `mcp-server prepack: source ${file.sourcePath} is missing (bundle path ${file.bundlePath}).`,
      );
    }
    return {
      destination: path.join(DESTINATION_DIR, ...file.bundlePath.split("/")),
      bytes: seams.readFile(source),
    };
  });
  for (const copy of copies) {
    seams.mkdir(path.dirname(copy.destination));
    seams.writeFile(copy.destination, copy.bytes);
  }
}

module.exports = {
  SOURCE_DIR,
  DESTINATION_DIR,
  DERIVED_FILES,
  PYTHON_HELPER_PREFIX,
  shouldCopy,
  copyDerivedFiles,
};

// Copy only when run as `node prepack.cjs` (the package prepack script), so a
// test can require this module without copying anything.
if (require.main === module) {
  cpSync(SOURCE_DIR, DESTINATION_DIR, {
    recursive: true,
    force: true,
    filter: shouldCopy,
  });
  copyDerivedFiles({
    exists: existsSync,
    readFile: (source) => readFileSync(source),
    writeFile: (destination, bytes) => writeFileSync(destination, bytes),
    mkdir: (directory) => mkdirSync(directory, { recursive: true }),
  });
}
