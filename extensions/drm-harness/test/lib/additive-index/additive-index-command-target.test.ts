/**
 * Unit tests of the resolver command's directory resolution (issue #1248,
 * AC-70). Menu arguments are plain objects of the `SourceControl` and
 * resource-group shapes.
 */
import { describe, expect, it } from "@jest/globals";

import {
  hasAdditiveIndexMenuArguments,
  resolveAdditiveIndexCommandRoot,
  type AdditiveIndexCommandTargetSeam,
} from "../../../src/lib/additive-index/additive-index-command-target";

/** Build a seam over a fixed repository map and selected root. */
function seam(selected: string | undefined): AdditiveIndexCommandTargetSeam & {
  lookups: string[];
} {
  const lookups: string[] = [];
  return {
    lookups,
    repositoryRootFor: (fsPath) => {
      lookups.push(fsPath);
      return fsPath.startsWith("/repos/one/") ? "/repos/one" : undefined;
    },
    selectedRepositoryRoot: () => selected,
    workspaceRoot: () => "/workspace",
  };
}

const sourceControl = { id: "git", rootUri: { fsPath: "/repos/two" } };

/** A resource group holding resources at the given paths. */
function group(...paths: string[]): unknown {
  return {
    id: "merge",
    resourceStates: paths.map((fsPath) => ({ resourceUri: { fsPath } })),
  };
}

describe("resolveAdditiveIndexCommandRoot", () => {
  it("AC-70: no arguments give the workspace root", () => {
    expect(resolveAdditiveIndexCommandRoot([], seam("/repos/sel"))).toBe(
      "/workspace",
    );
    expect(
      resolveAdditiveIndexCommandRoot([undefined], seam("/repos/sel")),
    ).toBe("/workspace");
  });

  it("AC-70: a SourceControl-shaped argument gives its rootUri.fsPath", () => {
    expect(
      resolveAdditiveIndexCommandRoot([sourceControl], seam(undefined)),
    ).toBe("/repos/two");
  });

  it("AC-70: a resource-group argument gives the repository root of its first resource", () => {
    const target = seam("/repos/sel");
    expect(
      resolveAdditiveIndexCommandRoot(
        [group("/repos/one/MEMORY.md", "/elsewhere/x.md")],
        target,
      ),
    ).toBe("/repos/one");
    expect(target.lookups).toEqual(["/repos/one/MEMORY.md"]);
  });

  it.each([
    ["a resource group with no resources", [group()]],
    ["a resource outside every repository", [group("/elsewhere/MEMORY.md")]],
    ["a resource without a resourceUri", [{ resourceStates: [{}] }]],
    ["an unrecognized object", [{ id: "other" }]],
    ["a primitive argument", ["text"]],
    ["a rootUri without a string fsPath", [{ rootUri: { fsPath: 3 } }]],
  ])("AC-70: %s gives the selected repository root", (_label, args) => {
    expect(resolveAdditiveIndexCommandRoot(args, seam("/repos/sel"))).toBe(
      "/repos/sel",
    );
  });

  it("AC-70: unresolvable menu arguments with no selected repository give the workspace root", () => {
    expect(resolveAdditiveIndexCommandRoot([group()], seam(undefined))).toBe(
      "/workspace",
    );
  });
});

describe("hasAdditiveIndexMenuArguments", () => {
  it("reports whether any argument is defined", () => {
    expect(hasAdditiveIndexMenuArguments([])).toBe(false);
    expect(hasAdditiveIndexMenuArguments([undefined, undefined])).toBe(false);
    expect(hasAdditiveIndexMenuArguments([sourceControl])).toBe(true);
  });
});
