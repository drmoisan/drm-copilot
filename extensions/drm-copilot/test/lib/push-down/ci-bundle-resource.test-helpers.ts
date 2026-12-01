/**
 * Read helper for extension resources in tests (issue #1247).
 *
 * The four harness workflows are no longer committed under `resources/`: a
 * `CI_DERIVED_BUNDLE_FILES` bundle path is read from its `.github/workflows/`
 * source, and every other path is read under `extensions/drm-copilot/resources/`.
 * The helper reads only; it never copies or writes a file.
 */

import { readFileSync } from "node:fs";
import { join } from "node:path";

import { CI_DERIVED_BUNDLE_FILES } from "../../../src/lib/push-down/push-down-ci-workflows";

const REPO_ROOT = join(__dirname, "..", "..", "..", "..", "..");
const RESOURCES_ROOT = join(
  REPO_ROOT,
  "extensions",
  "drm-copilot",
  "resources",
);

/**
 * Read an extension resource as UTF-8 text.
 *
 * @param resourcesRelativePath POSIX path relative to `extensions/drm-copilot/resources/`.
 * @returns The text of the derived file's source, or of the resource itself.
 */
export function readCiBundleResource(resourcesRelativePath: string): string {
  const derived = CI_DERIVED_BUNDLE_FILES.find(
    (file) => file.bundlePath === resourcesRelativePath,
  );
  const path =
    derived === undefined
      ? join(RESOURCES_ROOT, ...resourcesRelativePath.split("/"))
      : join(REPO_ROOT, ...derived.sourcePath.split("/"));
  return readFileSync(path, "utf8");
}
