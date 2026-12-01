/**
 * Read-only text contract of the additive index resolver wiring (issue #1248,
 * AC-45 to AC-52, AC-56, AC-57, AC-72).
 *
 * Each rule is a pure checker that returns its violations for one text, so
 * every rule runs once against the real tree (no violation) and once against
 * a mutated copy (at least one violation). Whitespace is collapsed inside each
 * section or bullet, so a reflow does not change the result. Nothing is
 * written.
 */
import { describe, expect, it } from "@jest/globals";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const REPO = join(__dirname, "..", "..", "..", "..");
const EXTENSION = join(REPO, "extensions", "drm-copilot");
const CLAUDE_BUNDLE = join(EXTENSION, "resources", "claude-customizations");
const AGENTS_BUNDLE = join(
  EXTENSION,
  "resources",
  "codex-and-agents-customizations",
);
const TOOL = "resolve_additive_index_conflicts";
const MCP_TOOL = `mcp__drm-copilot__${TOOL}`;

/** Read a file of the repository as LF text. */
function read(...segments: string[]): string {
  return readFileSync(join(REPO, ...segments), "utf8").replace(/\r\n/g, "\n");
}

/** Read a file as raw bytes. */
function bytes(path: string): Buffer {
  return readFileSync(path);
}

/** Collapse every whitespace run to one space. */
function collapse(text: string): string {
  return text.replace(/\s+/g, " ").trim();
}

/** Return the text of a `## ` section, from its heading to the next `## ` heading. */
function section(text: string, heading: string): string {
  const start = text.indexOf(`\n${heading}\n`);
  if (start < 0) {
    return "";
  }
  const body = text.slice(start + heading.length + 2);
  const end = body.search(/^## /m);
  return end < 0 ? body : body.slice(0, end);
}

/** Return the YAML frontmatter of a Markdown file. */
function frontmatter(text: string): string {
  const match = /^---\n([\s\S]*?)\n---\n/.exec(text);
  return match?.[1] ?? "";
}

/** Return the entries of a frontmatter list key (`tools:` or `allowed-tools:`). */
function frontmatterList(text: string, key: string): string[] {
  const lines = frontmatter(text).split("\n");
  const start = lines.indexOf(`${key}:`);
  if (start < 0) {
    return [];
  }
  const entries: string[] = [];
  for (const line of lines.slice(start + 1)) {
    const match = /^ {2}- "?([^"]*)"?$/.exec(line);
    if (match === null) {
      break;
    }
    entries.push(match[1] ?? "");
  }
  return entries;
}

/** Return each missing token of `tokens` in `text`. */
function missing(text: string, tokens: ReadonlyArray<string>): string[] {
  return tokens
    .filter((token) => !text.includes(token))
    .map((token) => `missing: ${token}`);
}

// --- Rule checkers -------------------------------------------------------

/** AC-47: the orchestrate remediation section ends with the additive index pass. */
function checkOrchestrate(text: string): string[] {
  const body = section(text, "## Merge-Conflict Remediation");
  const items = [...body.matchAll(/^(\d+)\. \*\*/gm)].map((match) => match[1]);
  const violations: string[] = [];
  if (items.join(",") !== "1,2,3,4,5,6,7") {
    violations.push(`item numbering is ${items.join(",")}`);
  }
  const paragraphs = body.trim().split(/\n\s*\n/);
  const last = collapse(paragraphs[paragraphs.length - 1] ?? "");
  if (!last.startsWith("Additive index pass (issue #1248).")) {
    violations.push("the section does not end with the additive index pass");
  }
  return violations.concat(
    missing(last, [
      MCP_TOOL,
      "`workspace_root` set to the feature worktree",
      "no `refused` path",
      "`git diff --name-only --diff-filter=U` is empty",
      "`git commit -F <message file>`",
      "pushes, and re-runs S9",
      "consumes no remediation attempt",
      "when the tool is unavailable",
      "today's procedure runs unchanged",
    ]),
  );
}

/** AC-48: the parallel per-item section calls the tool before the #643 resolver. */
function checkParallel(text: string): string[] {
  const body = collapse(section(text, "## Per-Item Merge-Conflict Handling"));
  const toolIndex = body.indexOf(MCP_TOOL);
  const resolverIndex = body.indexOf("Resolve-MergeableConflict.ps1");
  const violations =
    toolIndex < 0 || resolverIndex < 0 || toolIndex > resolverIndex
      ? ["the tool is not called before the #643 resolver"]
      : [];
  return violations.concat(
    missing(body, [
      "no unmerged path remains",
      "skips the #643 call and the three dotnet commands",
      "lists the resolved index paths",
      "continues at step (d)",
      "## Merge-Conflict Remediation",
      "issue #643 resolver escalates",
      "applies the regenerate path of",
      "only a fallback writes the synthetic Blocking finding and consumes an attempt",
    ]),
  );
}

/** AC-49: the cleanup skill resolves cherry-pick conflicts through the tool. */
function checkCleanup(text: string): string[] {
  const workflow = section(text, "## End-to-End Workflow");
  const stepStart = workflow.indexOf("3. **Consolidate");
  const stepEnd = workflow.indexOf("4. **Push");
  const step = collapse(
    stepStart < 0 || stepEnd < 0 ? "" : workflow.slice(stepStart, stepEnd),
  );
  const shortcuts = collapse(section(text, "## Prohibited Shortcuts"));
  const violations = frontmatterList(text, "allowed-tools").includes(MCP_TOOL)
    ? []
    : ["allowed-tools does not list the tool"];
  return violations.concat(
    missing(step, [
      MCP_TOOL,
      "`refused` and `untouched` are empty and no unmerged path remains",
      "git -c core.editor=true -C <consolidation root> cherry-pick --continue",
      "git -C <consolidation root> diff --cached --quiet HEAD",
      "git -C <consolidation root> cherry-pick --skip",
      "cherry-pick --abort",
      "keeps the `CONFLICT` record",
      "**Cleanup context.**",
    ]),
    missing(shortcuts, [
      `auto-resolve cherry-pick conflicts that \`${MCP_TOOL}\` does not resolve`,
    ]),
  );
}

/** AC-50: the parallel-orchestrator agent grants the tool after the validator. */
function checkAgentTools(text: string): string[] {
  const tools = frontmatterList(text, "tools");
  const index = tools.indexOf(
    "mcp__drm-copilot__validate_orchestration_artifacts",
  );
  return index >= 0 && tools[index + 1] === MCP_TOOL
    ? []
    : ["the tool does not follow validate_orchestration_artifacts in tools:"];
}

/** AC-52: the brief bullet follows the Child-CI opt-out (#1233) bullet. */
function checkBrief(text: string): string[] {
  const bullets = section(text, "## MCP Surfaces Run the Installed Extension")
    .split("\n")
    .filter((line) => line.startsWith("- "));
  const index = bullets.findIndex((line) =>
    line.startsWith("- Child-CI opt-out (#1233): installed MCP"),
  );
  const next = bullets[index + 1] ?? "";
  const violations =
    index >= 0 && next.startsWith("- Additive index resolver (#1248):")
      ? []
      : [
          "the additive index bullet does not follow the Child-CI opt-out bullet",
        ];
  return violations.concat(
    missing(next, [
      `\`${TOOL}\``,
      "release that carries it",
      "today's procedure runs unchanged",
    ]),
  );
}

/** Return the names of a `- \`name\`` list under a heading. */
function listedTools(text: string, heading: string): string[] {
  return section(text, heading)
    .split("\n")
    .filter((line) => /^- `[a-z_]+`$/.test(line))
    .map((line) => line.slice(3, -1));
}

/** Return the quoted names of the drm-copilot `enabled_tools` array. */
function enabledTools(text: string): string[] {
  const block = text.slice(
    Math.max(0, text.indexOf("[mcp_servers.drm-copilot]")),
  );
  const open = block.indexOf("enabled_tools = [");
  if (open < 0) {
    return [];
  }
  return [
    ...block.slice(open, block.indexOf("]", open)).matchAll(/"([^"]+)"/g),
  ].map((match) => match[1] ?? "");
}

/** AC-45 and AC-46: a name list holds the tool right after the push-down validator. */
function checkFollowsValidate(names: ReadonlyArray<string>): string[] {
  const index = names.indexOf("validate_push_down_integration");
  return index >= 0 && names[index + 1] === TOOL
    ? []
    : ["the tool does not follow validate_push_down_integration"];
}

/** AC-56 and AC-72: a module has no run-time `vscode` import. */
function checkNoRuntimeVscode(text: string): string[] {
  const runtimeImport = /^\s*import\s+(?!type\b)[^;]*?from\s+["']vscode["']/m;
  const requireCall = /require\(\s*["']vscode["']\s*\)/;
  return runtimeImport.test(text) || requireCall.test(text)
    ? ["run-time vscode import"]
    : [];
}

/** Temporary-file API tokens, built at run time so this file does not match itself. */
const TEMP_FILE_TOKENS = [
  ["mk", "dtemp"].join(""),
  ["tmp", "dir("].join(""),
  ["write", "FileSync"].join(""),
  ["mkdir", "Sync"].join(""),
  ["rm", "Sync"].join(""),
];

/** AC-57: a test file uses no temporary-file API. */
function checkNoTempFiles(text: string): string[] {
  return TEMP_FILE_TOKENS.filter((token) => text.includes(token)).map(
    (token) => `temporary-file API: ${token}`,
  );
}

// --- Inputs --------------------------------------------------------------

const ORCHESTRATE = ".claude/skills/orchestrate/SKILL.md";
const PARALLEL = ".claude/skills/parallel-orchestrate/SKILL.md";
const CLEANUP = ".claude/skills/cleanup-merged-worktrees/SKILL.md";
const AGENT = ".claude/agents/parallel-orchestrator.md";
const HAND_EDITED = [ORCHESTRATE, PARALLEL, CLEANUP, AGENT];

const BRIEF_COPIES = [
  join(REPO, ".claude", "skills", "execution-environment", "SKILL.md"),
  join(REPO, ".agents", "skills", "execution-environment", "SKILL.md"),
  join(CLAUDE_BUNDLE, ".claude", "skills", "execution-environment", "SKILL.md"),
  join(AGENTS_BUNDLE, ".agents", "skills", "execution-environment", "SKILL.md"),
];

const PURE_MODULES = [
  "src/lib/additive-index/additive-index-lines.ts",
  "src/lib/additive-index/additive-index-union.ts",
  "src/lib/additive-index/additive-index-git.ts",
  "src/lib/additive-index/additive-index-config.ts",
  "src/lib/additive-index/resolve-additive-index-conflicts.ts",
  "src/lib/additive-index/additive-index-scm-context-key.ts",
  "src/lib/additive-index/additive-index-command-target.ts",
  "src/mcp-additive-index-tool-definitions.ts",
  "src/mcp-handlers/additive-index-handlers.ts",
];

const NEW_TEST_FILES = [
  "test/lib/additive-index/additive-index-lines.test.ts",
  "test/lib/additive-index/additive-index-union.test.ts",
  "test/lib/additive-index/additive-index-git.test.ts",
  "test/lib/additive-index/additive-index-config.test.ts",
  "test/lib/additive-index/additive-index-fakes.ts",
  "test/lib/additive-index/resolve-additive-index-conflicts.test.ts",
  "test/lib/additive-index/additive-index-scm-context-key.test.ts",
  "test/lib/additive-index/additive-index-command-target.test.ts",
  "test/repo-automation-service-additive-index.test.ts",
  "test/mcp-additive-index-tool-definitions.test.ts",
  "test/mcp-handlers/additive-index-handlers.test.ts",
  "test/additive-index-scm-context.test.ts",
  "test/additive-index-command-registration.test.ts",
  "test/packaging/additive-index-scm-menus.test.ts",
  "test/packaging/additive-index-wiring.test.ts",
];

// --- Tests ---------------------------------------------------------------

describe("additive index wiring: skills and agent", () => {
  it("AC-47: the orchestrate remediation section ends with the additive index pass and keeps items 1 to 7", () => {
    // Arrange
    const text = read(ORCHESTRATE);
    const mutated = text
      .replace("Additive index pass (issue #1248).", "Index pass.")
      .replace("7. **Attempt accounting.**", "8. **Attempt accounting.**");

    // Act and Assert
    expect(checkOrchestrate(text)).toEqual([]);
    expect(checkOrchestrate(mutated).length).toBeGreaterThanOrEqual(2);
  });

  it("AC-48: the parallel per-item section calls the tool before the #643 resolver and keeps the RSC-PARALLEL literals", () => {
    const text = read(PARALLEL);
    const mutated = text
      .split(MCP_TOOL)
      .join("a tool")
      .replace("issue #643 resolver escalates", "resolver escalates");
    expect(checkParallel(text)).toEqual([]);
    expect(checkParallel(mutated).length).toBeGreaterThanOrEqual(2);
  });

  it("AC-49: the cleanup skill calls the tool after a cherry-pick CONFLICT, scopes the shortcut bullet, and allows the tool", () => {
    const text = read(CLEANUP);
    const mutated = text
      .replace(`  - ${MCP_TOOL}\n`, "")
      .replace("cherry-pick --continue", "cherry-pick --skip")
      .replace("does not resolve.", "does not apply.");
    expect(checkCleanup(text)).toEqual([]);
    expect(checkCleanup(mutated).length).toBeGreaterThanOrEqual(3);
  });

  it("AC-50: the parallel-orchestrator agent lists the tool right after validate_orchestration_artifacts", () => {
    const text = read(AGENT);
    const mutated = text.replace(`  - "${MCP_TOOL}"\n`, "");
    expect(checkAgentTools(text)).toEqual([]);
    expect(checkAgentTools(mutated)).not.toEqual([]);
  });

  it("AC-51: each hand-edited wiring file is byte-identical to its claude-customizations copy", () => {
    for (const relative of HAND_EDITED) {
      const source = bytes(join(REPO, relative));
      const bundle = bytes(join(CLAUDE_BUNDLE, relative));
      expect({ relative, equal: source.equals(bundle) }).toEqual({
        relative,
        equal: true,
      });
    }
    const mutated = Buffer.concat([
      bytes(join(REPO, ORCHESTRATE)),
      Buffer.from(" "),
    ]);
    expect(mutated.equals(bytes(join(CLAUDE_BUNDLE, ORCHESTRATE)))).toBe(false);
  });

  it("AC-52: the brief bullet follows the Child-CI opt-out bullet and the four copies are byte-identical", () => {
    const copies = BRIEF_COPIES.map((path) => bytes(path));
    const text = copies[0]?.toString("utf8").replace(/\r\n/g, "\n") ?? "";
    const mutated = text.replace(
      "- Additive index resolver (#1248):",
      "- Additive index resolver:",
    );
    expect(checkBrief(text)).toEqual([]);
    expect(checkBrief(mutated)).not.toEqual([]);
    for (const copy of copies) {
      expect(copy.equals(copies[0] ?? Buffer.alloc(0))).toBe(true);
    }
  });
});

describe("additive index wiring: Codex exposure", () => {
  it("AC-46: the bundled adapter skill lists the tool after validate_push_down_integration", () => {
    const text = read(
      "extensions/drm-copilot/resources/codex-and-agents-customizations/.agents/skills/repo-automation-adapter/SKILL.md",
    );
    const names = listedTools(text, "## Published MCP Tool Surface");
    expect(checkFollowsValidate(names)).toEqual([]);
    expect(
      checkFollowsValidate(names.filter((name) => name !== TOOL)),
    ).not.toEqual([]);
  });

  it("AC-45: the bundled Codex config enables the tool after validate_push_down_integration with no approval table", () => {
    const text = read(
      "extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/config.toml",
    );
    const names = enabledTools(text);
    expect(checkFollowsValidate(names)).toEqual([]);
    expect(text).not.toContain(`[mcp_servers.drm-copilot.tools.${TOOL}]`);
    expect(
      checkFollowsValidate(enabledTools(text.replace(`"${TOOL}"`, '"other"'))),
    ).not.toEqual([]);
  });
});

describe("additive index wiring: module and test hygiene", () => {
  it("AC-56 and AC-72: the nine pure modules have no run-time vscode import", () => {
    for (const relative of PURE_MODULES) {
      const text = readFileSync(join(EXTENSION, relative), "utf8");
      expect({ relative, violations: checkNoRuntimeVscode(text) }).toEqual({
        relative,
        violations: [],
      });
    }
    expect(
      checkNoRuntimeVscode('import * as vscode from "vscode";\n'),
    ).not.toEqual([]);
    expect(
      checkNoRuntimeVscode('const vscode = require("vscode");\n'),
    ).not.toEqual([]);
    expect(
      checkNoRuntimeVscode('import type { Uri } from "vscode";\n'),
    ).toEqual([]);
  });

  it("AC-57: no new test file uses a temporary-file API", () => {
    for (const relative of NEW_TEST_FILES) {
      const text = readFileSync(join(EXTENSION, relative), "utf8");
      expect({ relative, violations: checkNoTempFiles(text) }).toEqual({
        relative,
        violations: [],
      });
    }
    expect(
      checkNoTempFiles(`fs.${TEMP_FILE_TOKENS[0] ?? ""}(prefix)`),
    ).not.toEqual([]);
  });
});
