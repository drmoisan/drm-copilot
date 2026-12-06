/**
 * Contract test of the resolver command's Source Control placements in the
 * extension manifest (issue #1248, OD-1248-3, AC-65 to AC-67). It reads the
 * real `extensions/drm-harness/package.json` and writes nothing.
 */
import { describe, expect, it } from "@jest/globals";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const COMMAND = "drmHarnessExtension.resolveAdditiveIndexConflicts";

/** One menu entry of the manifest. */
interface MenuEntry {
  readonly command: string;
  readonly when?: string;
  readonly group?: string;
}

/** The manifest fields this test reads. */
interface Manifest {
  readonly extensionDependencies?: unknown;
  readonly contributes: {
    readonly commands: ReadonlyArray<{
      readonly command: string;
      readonly title: string;
      readonly icon?: string;
    }>;
    readonly menus?: Readonly<Record<string, ReadonlyArray<MenuEntry>>>;
  };
}

const manifest = JSON.parse(
  readFileSync(join(__dirname, "..", "..", "package.json"), "utf8"),
) as Manifest;

/** Entries of one menu for the resolver command. */
function entries(menu: string): ReadonlyArray<MenuEntry> {
  return (manifest.contributes.menus?.[menu] ?? []).filter(
    (entry) => entry.command === COMMAND,
  );
}

describe("additive index Source Control menus", () => {
  it("AC-65: the merge-changes group context menu runs the command for the Git provider", () => {
    expect(entries("scm/resourceGroup/context")).toEqual([
      {
        command: COMMAND,
        when: "scmProvider == git && scmResourceGroup == merge",
        group: "drmHarness@1",
      },
    ]);
  });

  it("AC-66: the Source Control title bar runs the command while the context key is set", () => {
    expect(entries("scm/title")).toEqual([
      {
        command: COMMAND,
        when: "scmProvider == git && drmHarness.additiveIndexConflictsPresent",
        group: "navigation",
      },
    ]);
  });

  it("AC-67: the command has its title and icon, no commandPalette entry, and no extensionDependencies", () => {
    expect(
      manifest.contributes.commands.filter(
        (entry) => entry.command === COMMAND,
      ),
    ).toEqual([
      {
        command: COMMAND,
        title: "drm-harness: Resolve Additive Index Conflicts",
        icon: "$(git-merge)",
      },
    ]);
    expect(entries("commandPalette")).toEqual([]);
    expect(Object.keys(manifest)).not.toContain("extensionDependencies");
  });
});
