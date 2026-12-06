import { describe, expect, it } from "@jest/globals";

import { type FileSystem } from "../../src/lib/file-system";
import {
  createBugEntry,
  DEFAULT_AUTHOR,
  defaultEnvLookup,
  renderContent,
  resolveAuthor,
  validateShortName,
} from "../../src/lib/new-potential-bug-entry";

/**
 * Tests for the in-process `new-potential-bug-entry` port (F6), mirroring the
 * scenarios in `tests/scripts/dev_tools/test_new_potential_bug_entry.py`. All
 * external interactions (filesystem, git, which, env, editor launch) are
 * injected; no real subprocess, filesystem, or temp file is used.
 */

/**
 * Map-backed in-memory {@link FileSystem} fake. Records `ensureDir` calls and
 * `writeTextFile` content; `readTextFile` throws for an absent path to mirror
 * the Python `copy_file` raising `FileNotFoundError`. `glob`/`isFile` are
 * unused by the unit under test.
 */
class InMemoryFileSystem implements FileSystem {
  readonly files = new Map<string, string>();
  readonly ensuredDirs: string[] = [];

  glob(): string[] {
    return [];
  }

  isFile(path: string): boolean {
    return this.files.has(path);
  }

  exists(path: string): boolean {
    return this.files.has(path) || this.isDirectory(path);
  }

  isDirectory(path: string): boolean {
    // A directory exists when a seeded file lies beneath it (D-P5).
    return [...this.files.keys()].some((file) => file.startsWith(`${path}/`));
  }

  listDirectory(): string[] {
    throw new Error("not used");
  }

  readTextFile(path: string): string {
    const content = this.files.get(path);
    if (content === undefined) {
      throw new Error(`File not found: ${path}`);
    }
    return content;
  }

  writeTextFile(path: string, content: string): void {
    this.files.set(path, content);
  }

  ensureDir(path: string): void {
    this.ensuredDirs.push(path);
  }
}

describe("validateShortName", () => {
  it("accepts a valid kebab-case name without throwing", () => {
    // Arrange / Act / Assert
    expect(() => {
      validateShortName("api-timeout");
    }).not.toThrow();
  });

  it("rejects an invalid name with the byte-identical Python message", () => {
    // Arrange / Act / Assert
    expect(() => {
      validateShortName("Invalid Name");
    }).toThrow(
      "Aborted: 'Invalid Name' is invalid. Use kebab-case letters/numbers only (e.g., api-timeout).",
    );
  });

  it("rejects an empty string", () => {
    // Arrange / Act / Assert
    expect(() => {
      validateShortName("");
    }).toThrow(
      "Aborted: '' is invalid. Use kebab-case letters/numbers only (e.g., api-timeout).",
    );
  });
});

describe("renderContent", () => {
  it("replaces all occurrences of every placeholder", () => {
    // Arrange: each placeholder appears more than once to exercise replace-all.
    const template =
      "<bug-name> on YYYY-MM-DD by - Author: name\n" +
      "<bug-name> again YYYY-MM-DD";

    // Act
    const rendered = renderContent(
      template,
      "api-timeout",
      "2025-12-15",
      "Jane",
    );

    // Assert
    expect(rendered).toBe(
      "api-timeout on 2025-12-15 by - Author: Jane\n" +
        "api-timeout again 2025-12-15",
    );
  });
});

describe("resolveAuthor", () => {
  it("returns 'repository owner' when no override is supplied", () => {
    // Arrange / Act
    const author = resolveAuthor();

    // Assert
    expect(author).toBe("repository owner");
    expect(DEFAULT_AUTHOR).toBe("repository owner");
  });

  it("trims a valid override", () => {
    // Arrange / Act
    const author = resolveAuthor("  Example Author  ");

    // Assert
    expect(author).toBe("Example Author");
  });

  it.each([
    ["empty", "", "must not be empty or whitespace only"],
    ["whitespace-only", "   ", "must not be empty or whitespace only"],
    ["line-feed", "Example\nAuthor", "must be a single line"],
    ["carriage-return", "Example\rAuthor", "must be a single line"],
    ["angle-bracket", "Example <Author>", "must not contain '<' or '>'"],
  ])(
    "rejects a %s override naming author and the rule, never the value",
    (_label, value, rule) => {
      // Arrange
      let message = "";

      // Act
      try {
        resolveAuthor(value);
      } catch (error) {
        message = (error as Error).message;
      }

      // Assert
      expect(message).toContain("author");
      expect(message).toContain(rule);
      if (value.trim().length > 0) {
        expect(message).not.toContain(value.trim());
      }
    },
  );
});

describe("defaultEnvLookup", () => {
  it("returns undefined for a blank value", () => {
    // Arrange: set a whitespace-only value on a dedicated variable.
    const name = "DRM_TEST_BLANK_ENV";
    const previous = process.env[name];
    process.env[name] = "   ";
    try {
      // Act
      const value = defaultEnvLookup(name);
      // Assert
      expect(value).toBeUndefined();
    } finally {
      // Restore prior state so the test leaves no global side effect.
      if (previous === undefined) {
        delete process.env[name];
      } else {
        process.env[name] = previous;
      }
    }
  });
});

// Editor-launcher / PATH-probe tests live in
// `new-potential-bug-entry-launcher.test.ts` to keep both files under 500 lines.

describe("createBugEntry", () => {
  const template = "<bug-name> on YYYY-MM-DD by - Author: name";

  it("defaults the entry date to today's YYYY-MM-DD when no entryDate is given", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    const templateRoot = "/ext/feature-templates";
    fs.files.set(`${templateRoot}/bug/potential_bug.md`, template);

    // Act: omit entryDate so the production today-date branch runs.
    const created = createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      templateRoot,
      authorProvider: () => "Example Author",
      codeLauncher: () => true,
    });

    // Assert: the created path carries a YYYY-MM-DD-prefixed filename.
    expect(created).toMatch(
      /^\/workspace\/docs\/features\/potential\/\d{4}-\d{2}-\d{2}-api-timeout\.md$/,
    );
  });

  it("writes the rendered file at the workspace potential path and returns it", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    const templateRoot = "/ext/feature-templates";
    fs.files.set(`${templateRoot}/bug/potential_bug.md`, template);

    // Act
    const created = createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      templateRoot,
      authorProvider: () => "Example Author",
      codeLauncher: () => true,
      entryDate: "2025-12-15",
    });

    // Assert
    expect(created).toBe(
      "/workspace/docs/features/potential/2025-12-15-api-timeout.md",
    );
    expect(fs.files.get(created)).toBe(
      "api-timeout on 2025-12-15 by - Author: Example Author",
    );
  });

  it("uses templateRoot/bug/potential_bug.md when templateRoot is provided", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    const templateRoot = "/ext/feature-templates";
    fs.files.set(`${templateRoot}/bug/potential_bug.md`, template);

    // Act
    const created = createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      templateRoot,
      authorProvider: () => "Example Author",
      codeLauncher: () => true,
      entryDate: "2025-12-15",
    });

    // Assert: read came from the templateRoot path (write succeeded => present).
    expect(fs.files.get(created)).toBe(
      "api-timeout on 2025-12-15 by - Author: Example Author",
    );
  });

  it("falls back to the workspace template when templateRoot is undefined", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    fs.files.set(
      "/workspace/docs/features/templates/bug/potential_bug.md",
      template,
    );

    // Act
    const created = createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      authorProvider: () => "Example Author",
      codeLauncher: () => true,
      entryDate: "2025-12-15",
    });

    // Assert
    expect(created).toBe(
      "/workspace/docs/features/potential/2025-12-15-api-timeout.md",
    );
    expect(fs.files.get(created)).toBe(
      "api-timeout on 2025-12-15 by - Author: Example Author",
    );
  });

  it("calls ensureDir on the target directory before writing", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    fs.files.set("/ext/bug/potential_bug.md", template);

    // Act
    createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      templateRoot: "/ext",
      authorProvider: () => "Example Author",
      codeLauncher: () => true,
      entryDate: "2025-12-15",
    });

    // Assert
    expect(fs.ensuredDirs).toContain("/workspace/docs/features/potential");
  });

  it("emits the two WARNING lines through log when the launcher returns false", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    fs.files.set("/ext/bug/potential_bug.md", template);
    const logged: string[] = [];

    // Act
    const created = createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      templateRoot: "/ext",
      authorProvider: () => "Example Author",
      codeLauncher: () => false,
      entryDate: "2025-12-15",
      log: (message) => logged.push(message),
    });

    // Assert
    expect(logged).toEqual([
      "WARNING: VS Code 'code' command not found. Open file manually:",
      `  ${created}`,
    ]);
  });

  it("throws a file-not-found error when the template path is absent", () => {
    // Arrange: no template registered in the fake.
    const fs = new InMemoryFileSystem();

    // Act / Assert
    expect(() =>
      createBugEntry({
        shortName: "api-timeout",
        workspace: "/workspace",
        fs,
        templateRoot: "/ext",
        authorProvider: () => "Example Author",
        codeLauncher: () => true,
        entryDate: "2025-12-15",
      }),
    ).toThrow(/File not found/);
  });

  it("throws the validation error and performs no write for an invalid short name", () => {
    // Arrange
    const fs = new InMemoryFileSystem();

    // Act / Assert
    expect(() =>
      createBugEntry({
        shortName: "Invalid Name",
        workspace: "/workspace",
        fs,
        templateRoot: "/ext",
        authorProvider: () => "Example Author",
        codeLauncher: () => true,
        entryDate: "2025-12-15",
      }),
    ).toThrow(
      "Aborted: 'Invalid Name' is invalid. Use kebab-case letters/numbers only (e.g., api-timeout).",
    );
    // Validation runs before any filesystem work, so nothing was written.
    expect(fs.files.size).toBe(0);
    expect(fs.ensuredDirs).toHaveLength(0);
  });
});

describe("createBugEntry development-docs root", () => {
  const template = "<bug-name> on YYYY-MM-DD by - Author: name";

  /**
   * Create an entry in `/workspace` with the routing file selecting `.dev`.
   *
   * @param devPresent Whether a file under `/workspace/.dev` exists.
   * @returns The created path.
   */
  function createWithDevConfigured(devPresent: boolean): string {
    const fs = new InMemoryFileSystem();
    fs.files.set(`/ext/feature-templates/bug/potential_bug.md`, template);
    fs.files.set(
      "/workspace/config/orchestration-routing.json",
      '{"development_docs_root": ".dev"}',
    );
    fs.files.set("/workspace/docs/features/README.md", "x");
    if (devPresent) {
      fs.files.set("/workspace/.dev/README.md", "x");
    }
    return createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      templateRoot: "/ext/feature-templates",
      authorProvider: () => "Example Author",
      codeLauncher: () => true,
      entryDate: "2025-12-15",
    });
  }

  it("writes under <workspace>/.dev/potential when .dev is present", () => {
    // Act / Assert
    expect(createWithDevConfigured(true)).toBe(
      "/workspace/.dev/potential/2025-12-15-api-timeout.md",
    );
  });

  it("writes under <workspace>/docs/features/potential when .dev is absent", () => {
    // Act / Assert
    expect(createWithDevConfigured(false)).toBe(
      "/workspace/docs/features/potential/2025-12-15-api-timeout.md",
    );
  });
});

describe("createBugEntry author (issue #1270)", () => {
  const template = "<bug-name> on YYYY-MM-DD by - Author: name";

  it("writes 'repository owner' when no author or provider is supplied", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    const templateRoot = "/ext/feature-templates";
    fs.files.set(`${templateRoot}/bug/potential_bug.md`, template);

    // Act
    const created = createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      templateRoot,
      codeLauncher: () => true,
      entryDate: "2025-12-15",
    });

    // Assert
    expect(fs.files.get(created)).toBe(
      "api-timeout on 2025-12-15 by - Author: repository owner",
    );
  });

  it("writes a trimmed author override", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    const templateRoot = "/ext/feature-templates";
    fs.files.set(`${templateRoot}/bug/potential_bug.md`, template);

    // Act
    const created = createBugEntry({
      shortName: "api-timeout",
      workspace: "/workspace",
      fs,
      templateRoot,
      author: "  Example Author  ",
      codeLauncher: () => true,
      entryDate: "2025-12-15",
    });

    // Assert
    expect(fs.files.get(created)).toBe(
      "api-timeout on 2025-12-15 by - Author: Example Author",
    );
  });

  it("rejects an invalid override before any file is written", () => {
    // Arrange
    const fs = new InMemoryFileSystem();
    const templateRoot = "/ext/feature-templates";
    fs.files.set(`${templateRoot}/bug/potential_bug.md`, template);

    // Act / Assert
    expect(() =>
      createBugEntry({
        shortName: "api-timeout",
        workspace: "/workspace",
        fs,
        templateRoot,
        author: "   ",
        codeLauncher: () => true,
        entryDate: "2025-12-15",
      }),
    ).toThrow("author must not be empty or whitespace only.");
    expect([...fs.files.keys()]).toEqual([
      `${templateRoot}/bug/potential_bug.md`,
    ]);
  });
});
