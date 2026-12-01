/**
 * In-memory fakes of the additive index resolver suites (issue #1248).
 *
 * None of these fakes touches the disk or starts a process. Each records its
 * calls in a shared event log, so a suite can assert the order of blob reads,
 * writes, and stages across fakes.
 */
import type {
  AdditiveIndexGit,
  GitOperation,
  UnmergedEntry,
} from "../../../src/lib/additive-index/additive-index-git";
import { compileGlob, type FileSystem } from "../../../src/lib/file-system";
import type {
  CommandResult,
  CommandRunOptions,
  CommandRunner,
} from "../../../src/lib/subprocess-runner";

/** Ordered log of `read:`, `write:`, and `stage:` events. */
export type EventLog = string[];

/** Options of {@link FakeAdditiveIndexGit}. */
export interface FakeAdditiveIndexGitOptions {
  readonly topLevel?: string;
  readonly operation?: GitOperation;
  readonly entries?: ReadonlyArray<UnmergedEntry>;
  readonly blobs?: Readonly<Record<string, Uint8Array>>;
  /** Path whose `stage` call throws. */
  readonly failStageFor?: string;
}

/** Recording fake of the git seam. */
export class FakeAdditiveIndexGit implements AdditiveIndexGit {
  readonly reads: string[] = [];
  readonly staged: string[] = [];
  listCalls = 0;

  constructor(
    private readonly options: FakeAdditiveIndexGitOptions = {},
    readonly events: EventLog = [],
  ) {}

  topLevel(): string {
    return this.options.topLevel ?? "/repo";
  }

  operation(): GitOperation {
    return this.options.operation ?? "merge";
  }

  listUnmerged(): ReadonlyArray<UnmergedEntry> {
    this.listCalls += 1;
    return this.options.entries ?? [];
  }

  readBlob(oid: string): Uint8Array {
    this.reads.push(oid);
    this.events.push(`read:${oid}`);
    const blob = this.options.blobs?.[oid];
    if (blob === undefined) {
      throw new Error(`unknown blob ${oid}`);
    }
    return blob;
  }

  stage(path: string): void {
    if (path === this.options.failStageFor) {
      throw new Error(`git add -- ${path} failed`);
    }
    this.staged.push(path);
    this.events.push(`stage:${path}`);
  }
}

/** Recording fake runner: records argv and options, returns a scripted result. */
export class FakeCommandRunner implements CommandRunner {
  readonly calls: Array<{
    readonly args: ReadonlyArray<string>;
    readonly options: CommandRunOptions | undefined;
  }> = [];

  constructor(
    private readonly respond: (
      args: ReadonlyArray<string>,
    ) => CommandResult = () => ({ stdout: "", stderr: "", code: 0 }),
  ) {}

  run(args: readonly string[], options?: CommandRunOptions): CommandResult {
    this.calls.push({ args: [...args], options });
    return this.respond(args);
  }
}

/** Options of {@link RecordingFileSystem}. */
export interface RecordingFileSystemOptions {
  readonly files?: Readonly<Record<string, string>>;
  readonly directories?: ReadonlyArray<string>;
  /** Path whose `writeTextFile` call throws. */
  readonly failWriteFor?: string;
}

/** Recording in-memory {@link FileSystem} keyed by forward-slash path. */
export class RecordingFileSystem implements FileSystem {
  readonly files = new Map<string, string>();
  readonly directories: Set<string>;
  readonly writes: Array<{ readonly path: string; readonly content: string }> =
    [];

  constructor(
    private readonly options: RecordingFileSystemOptions = {},
    readonly events: EventLog = [],
  ) {
    for (const [path, content] of Object.entries(options.files ?? {})) {
      this.files.set(path, content);
    }
    this.directories = new Set(options.directories ?? []);
  }

  glob(root: string, pattern: string): string[] {
    const matcher = compileGlob(pattern);
    const prefix = `${root.replace(/\/+$/, "")}/`;
    return [...this.files.keys()].filter(
      (path) =>
        path.startsWith(prefix) && matcher.test(path.slice(prefix.length)),
    );
  }

  isFile(path: string): boolean {
    return this.files.has(path);
  }

  exists(path: string): boolean {
    return this.isFile(path) || this.isDirectory(path);
  }

  isDirectory(path: string): boolean {
    return this.directories.has(path);
  }

  listDirectory(): string[] {
    return [];
  }

  readTextFile(path: string): string {
    const content = this.files.get(path);
    if (content === undefined) {
      throw new Error(`ENOENT: ${path}`);
    }
    return content;
  }

  writeTextFile(path: string, content: string): void {
    if (path === this.options.failWriteFor) {
      throw new Error(`EACCES: ${path}`);
    }
    this.files.set(path, content);
    this.writes.push({ path, content });
    this.events.push(`write:${path}`);
  }

  ensureDir(path: string): void {
    this.directories.add(path);
  }
}

/** Encode text as UTF-8 bytes, with an optional BOM prefix. */
export function blob(text: string, hasBom = false): Uint8Array {
  const body = new TextEncoder().encode(text);
  return hasBom ? new Uint8Array([0xef, 0xbb, 0xbf, ...body]) : body;
}

/** Build the unmerged entries of one path for the given stages. */
export function entriesFor(
  path: string,
  stages: Readonly<Partial<Record<1 | 2 | 3, string>>>,
  mode = "100644",
): UnmergedEntry[] {
  return ([1, 2, 3] as const).flatMap((stage) => {
    const oid = stages[stage];
    return oid === undefined ? [] : [{ path, stage, mode, oid }];
  });
}
