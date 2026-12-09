/**
 * Directory resolution of the resolver command (issue #1248, OD-1248-3).
 *
 * The Command Palette passes no argument, the `scm/title` menu passes a
 * `SourceControl`, and the `scm/resourceGroup/context` menu passes a resource
 * group. The module has no `vscode` import; it reads the arguments as plain
 * objects and asks a seam for Git repository roots.
 */

/** Repository and workspace lookups used by the resolution rules. */
export interface AdditiveIndexCommandTargetSeam {
  /** Root of the Git repository that contains `fsPath`, if any. */
  repositoryRootFor(fsPath: string): string | undefined;
  /** Root of the single selected Source Control repository, if any. */
  selectedRepositoryRoot(): string | undefined;
  /** The workspace root. */
  workspaceRoot(): string;
}

/**
 * Read a property of an unknown value.
 *
 * @param value Any value.
 * @param key Property name.
 * @returns The property, or `undefined` when `value` is not an object.
 */
function property(value: unknown, key: string): unknown {
  return typeof value === "object" && value !== null
    ? (value as Record<string, unknown>)[key]
    : undefined;
}

/**
 * Report whether the command received menu arguments.
 *
 * @param args Command arguments.
 * @returns True when any argument is defined.
 */
export function hasAdditiveIndexMenuArguments(
  args: ReadonlyArray<unknown>,
): boolean {
  return args.some((arg) => arg !== undefined);
}

/**
 * Resolve the directory the command runs in.
 *
 * Rules, in order: no arguments gives the workspace root; a first argument
 * with a `rootUri.fsPath` string gives that path; a first argument with a
 * `resourceStates` array gives the repository root of its first resource;
 * other menu arguments give the selected repository root; otherwise the
 * workspace root.
 *
 * @param args Command arguments.
 * @param seam Repository and workspace lookups.
 * @returns The directory.
 */
export function resolveAdditiveIndexCommandRoot(
  args: ReadonlyArray<unknown>,
  seam: AdditiveIndexCommandTargetSeam,
): string {
  if (!hasAdditiveIndexMenuArguments(args)) {
    return seam.workspaceRoot();
  }
  const first = args[0];
  const rootPath = property(property(first, "rootUri"), "fsPath");
  if (typeof rootPath === "string") {
    return rootPath;
  }
  const resources = property(first, "resourceStates");
  if (Array.isArray(resources)) {
    const resourcePath = property(
      property(resources[0], "resourceUri"),
      "fsPath",
    );
    const repositoryRoot =
      typeof resourcePath === "string"
        ? seam.repositoryRootFor(resourcePath)
        : undefined;
    if (repositoryRoot !== undefined) {
      return repositoryRoot;
    }
  }
  return seam.selectedRepositoryRoot() ?? seam.workspaceRoot();
}
