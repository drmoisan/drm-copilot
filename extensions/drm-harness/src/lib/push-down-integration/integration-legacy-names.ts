/**
 * Legacy product-name scanner of the push-down integration (issue #1253, spec
 * B3 to B6).
 *
 * Purpose:
 *     Report every old product-name token that remains in a destination after
 *     a push-down run as a `legacy-name` item, and every present,
 *     manifest-recorded legacy CI path as a `legacy-path` item, so the
 *     `push-down-integration` skill can convert destination-owned and
 *     destination-modified content.
 *
 * Invariants / Constraints:
 *     - Reads only; never writes. A read error on a present file propagates.
 *     - The push-down state files are never read.
 *     - Matching is case-sensitive and longest-first; each character belongs to
 *       at most one match, and an exemption match is consumed unreported.
 */

import { compareCodePoint } from "../string-ordering";
import { toPosixPath } from "../push-down/filesystem-adapter";
import { EXCLUSION_MANIFEST_RELATIVE_PATH } from "../push-down/claude-exclusion-manifest";
import {
  EXTERNAL_REFERENCE_EXEMPTIONS,
  LEGACY_NAME_TOKENS,
  legacyTokenPattern,
  MCP_SERVER_KEY_ALIASES,
} from "../push-down/legacy-name-mapping";
import { legacyCiPathPairs } from "../push-down/push-down-ci-workflows";
import {
  DESTINATION_MANIFEST_RELATIVE_PATH,
  type DestinationManifest,
} from "../push-down/push-down-destination-manifest";
import { joinPosix } from "../push-down/push-down-pipeline";
import { type IntegrationReadFileSystem } from "./integration-ecosystems";
import {
  createIntegrationItem,
  HOOK_PATH_PREFIXES,
  INTEGRATION_NEEDED_RELATIVE_PATH,
  type IntegrationItem,
  type IntegrationItemSource,
  mergeIntegrationItems,
} from "./integration-items";

/** Fixed configuration files scanned when present (B4). */
export const LEGACY_SCAN_CONFIGURATION_PATHS: ReadonlyArray<string> = [
  ".mcp.json",
  ".claude/settings.json",
  ".claude/settings.local.json",
  ".claude/hooks/pretooluse-dispatch.json",
  ".codex/config.toml",
  ".codex/hooks/pretooluse-dispatch.json",
  ".vscode/mcp.json",
];

/** Push-down state files that are never scanned (B4). */
export const LEGACY_SCAN_SKIPPED_PATHS: ReadonlySet<string> = new Set([
  DESTINATION_MANIFEST_RELATIVE_PATH,
  INTEGRATION_NEEDED_RELATIVE_PATH,
  EXCLUSION_MANIFEST_RELATIVE_PATH,
]);

/** Renamed MCP server package whose alias keys are exempt (B5). */
export const RENAMED_MCP_PACKAGE = "@danmoisan/drm-harness-mcp";

/** Inputs of {@link scanLegacyNames}. */
export interface LegacyNameScanInput {
  readonly fs: IntegrationReadFileSystem;
  /** Destination root (POSIX). */
  readonly destinationRoot: string;
  /** Post-run destination manifest, read as V5 reads it. */
  readonly manifest: DestinationManifest | undefined;
  readonly source: IntegrationItemSource;
  /** Alias keys; {@link MCP_SERVER_KEY_ALIASES} when omitted. */
  readonly aliases?: ReadonlyArray<string>;
}

/**
 * Count the reported old-token matches of a text (B3).
 *
 * @param text Text to scan.
 * @returns Match count per old token; exemption matches are not counted.
 */
export function countLegacyTokens(text: string): Map<string, number> {
  const counts = new Map<string, number>();
  for (const match of text.matchAll(legacyTokenPattern())) {
    const token = match[0];
    if (!EXTERNAL_REFERENCE_EXEMPTIONS.includes(token)) {
      counts.set(token, (counts.get(token) ?? 0) + 1);
    }
  }
  return counts;
}

/** Subtract the token counts of one exempt server key, once. */
function subtractKey(counts: Map<string, number>, key: string): void {
  for (const [token, count] of countLegacyTokens(key)) {
    const remaining = (counts.get(token) ?? 0) - count;
    if (remaining > 0) {
      counts.set(token, remaining);
    } else {
      counts.delete(token);
    }
  }
}

/** Return the exempt alias keys of a `.mcp.json` text (B5). */
function exemptJsonKeys(
  text: string,
  aliases: ReadonlyArray<string>,
): string[] {
  let loaded: unknown;
  try {
    loaded = JSON.parse(text);
  } catch {
    return [];
  }
  const servers =
    loaded !== null && typeof loaded === "object"
      ? (loaded as Record<string, unknown>)["mcpServers"]
      : undefined;
  if (servers === null || typeof servers !== "object") {
    return [];
  }
  return Object.entries(servers as Record<string, unknown>)
    .filter(
      ([key, server]) =>
        aliases.includes(key) &&
        JSON.stringify(server).includes(RENAMED_MCP_PACKAGE),
    )
    .map(([key]) => key);
}

/** Return the exempt alias keys of a `.codex/config.toml` text (B5). */
function exemptTomlKeys(
  text: string,
  aliases: ReadonlyArray<string>,
): string[] {
  const lines = text.split(/\r\n?|\n/);
  const keys: string[] = [];
  lines.forEach((line, index) => {
    const header = /^\s*\[mcp_servers\.(?:"([^"]+)"|([^\].]+))\]\s*$/.exec(
      line,
    );
    const key = header?.[1] ?? header?.[2];
    if (key === undefined || !aliases.includes(key)) {
      return;
    }
    const end = lines.findIndex(
      (next, nextIndex) =>
        nextIndex > index &&
        /^\s*\[/.test(next) &&
        !next.trimStart().startsWith(`[mcp_servers.${key}.`),
    );
    const body = lines.slice(index + 1, end === -1 ? undefined : end);
    if (body.join("\n").includes(RENAMED_MCP_PACKAGE)) {
      keys.push(key);
    }
  });
  return keys;
}

/**
 * Count the reported tokens of one destination file, applying the MCP alias
 * exemption of B5.
 *
 * @param path Destination-relative path.
 * @param text File text.
 * @param aliases Alias keys.
 * @returns Match count per old token.
 */
export function countFileLegacyTokens(
  path: string,
  text: string,
  aliases: ReadonlyArray<string>,
): Map<string, number> {
  const counts = countLegacyTokens(text);
  const exempt =
    aliases.length === 0
      ? []
      : path === ".mcp.json"
        ? exemptJsonKeys(text, aliases)
        : path === ".codex/config.toml"
          ? exemptTomlKeys(text, aliases)
          : [];
  for (const key of exempt) {
    subtractKey(counts, key);
  }
  return counts;
}

/**
 * Return the destination-relative scan set (B4), sorted.
 *
 * @param input Seam, root, and manifest.
 * @param legacyPaths Legacy CI paths, which are never scanned for names.
 * @returns The present scan-set paths.
 */
function scanSet(
  input: LegacyNameScanInput,
  legacyPaths: ReadonlySet<string>,
): string[] {
  const root = toPosixPath(input.destinationRoot).replace(/\/+$/, "");
  const candidates = new Set<string>([
    ...LEGACY_SCAN_CONFIGURATION_PATHS,
    ...Object.keys(input.manifest?.files ?? {}),
  ]);
  for (const prefix of HOOK_PATH_PREFIXES) {
    for (const absolute of input.fs.listFiles(joinPosix(root, prefix))) {
      candidates.add(toPosixPath(absolute).slice(root.length + 1));
    }
  }
  return [...candidates]
    .filter(
      (path) =>
        !LEGACY_SCAN_SKIPPED_PATHS.has(path) &&
        !legacyPaths.has(path) &&
        input.fs.isFile(joinPosix(root, path)),
    )
    .sort(compareCodePoint);
}

/**
 * Scan a destination for legacy names and legacy CI paths (B3 to B6).
 *
 * @param input Seam, root, post-run manifest, item source, and aliases.
 * @returns The items sorted by id in code-point order.
 */
export function scanLegacyNames(input: LegacyNameScanInput): IntegrationItem[] {
  const aliases = input.aliases ?? MCP_SERVER_KEY_ALIASES;
  const pairs = legacyCiPathPairs();
  const legacyPaths = new Set(pairs.map(([legacy]) => legacy));
  const items: IntegrationItem[] = [];
  for (const [legacy, renamed] of pairs) {
    if (
      input.manifest?.files[legacy] !== undefined &&
      input.fs.isFile(joinPosix(input.destinationRoot, legacy))
    ) {
      items.push(
        createIntegrationItem("legacy-path", legacy, input.source, {
          new_path: renamed,
        }),
      );
    }
  }
  for (const path of scanSet(input, legacyPaths)) {
    const text = input.fs.readTextFile(joinPosix(input.destinationRoot, path));
    const counts = countFileLegacyTokens(path, text, aliases);
    for (const pair of LEGACY_NAME_TOKENS) {
      const occurrences = counts.get(pair.old);
      if (occurrences !== undefined) {
        items.push(
          createIntegrationItem("legacy-name", path, input.source, {
            new_token: pair.new,
            occurrences,
            old_token: pair.old,
          }),
        );
      }
    }
  }
  return mergeIntegrationItems(items);
}
