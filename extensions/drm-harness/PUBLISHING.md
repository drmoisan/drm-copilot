# Publishing the drm-harness Extension

This runbook covers building, validating, and publishing the
`extensions/drm-harness/` extension to the VS Code Marketplace.

All operations are wrapped by `scripts/powershell/Publish-DrmHarnessExtension.ps1`.
Run the script from the repository root.

## One-Time Setup

These steps run once per machine. Skip if already done.

### 1. Microsoft account and Azure DevOps organization

Sign in at <https://dev.azure.com> with a Microsoft account. Create an
organization if you do not already have one. The organization is only used
to mint a Personal Access Token (PAT); no code needs to live in it.

### 2. Personal Access Token (PAT)

1. In Azure DevOps, open **User settings -> Personal access tokens -> New Token**.
2. Set **Organization** to **All accessible organizations**.
3. Set **Scopes** to **Custom defined**, and under **Marketplace**, select **Manage**.
4. Set an expiration (max 1 year; rotate before it expires).
5. Copy the token value once. It cannot be retrieved later.

### 3. Marketplace publisher

1. Go to <https://marketplace.visualstudio.com/manage>.
2. Sign in with the same Microsoft account.
3. Click **Create publisher**. Use Publisher ID `DanMoisan`. The Publisher ID
   must match the `publisher` field in `extensions/drm-harness/package.json`.

### 4. Authenticate vsce

Install vsce globally and log in:

```powershell
npm install -g @vscode/vsce
vsce login DanMoisan
# Paste the PAT when prompted.
```

The PAT is stored in the OS credential store. Subsequent publishes do not
require re-entering it until the PAT expires.

## Publish Workflow

Three modes. Always run earlier modes first.

### Mode 1: Dry run

Validate the manifest and list files that would ship. No build, no package,
no publish.

```powershell
pwsh ./scripts/powershell/Publish-DrmHarnessExtension.ps1 -DryRun
```

Use this to confirm:

- All required manifest fields are present.
- `vsce ls` shows only intended files (no `.git/`, `.venv/`, Python wheels,
  test fixtures, agent runtime files, etc.).
- File count is reasonable (a few hundred for the current extension).

### Mode 2: Package locally

Validate, build, and produce a timestamped `.vsix` under `artifacts/vsix/`.
No publish.

```powershell
pwsh ./scripts/powershell/Publish-DrmHarnessExtension.ps1 -Package
```

Output is at `artifacts/vsix/drm-harness-<version>-<timestamp>.vsix`.

Install locally for testing:

```powershell
code --install-extension "artifacts/vsix/drm-harness-0.0.1-20260502-101530.vsix"
# Or for VS Code Insiders:
code-insiders --install-extension "artifacts/vsix/drm-harness-0.0.1-20260502-101530.vsix"
```

Verify the extension loads, commands appear, and the MCP provider registers
in a real VS Code window before publishing.

### Mode 3: Publish to Marketplace

Validate, build, package, and publish. Requires confirmation by typing the
version number when prompted.

```powershell
pwsh ./scripts/powershell/Publish-DrmHarnessExtension.ps1 -Publish
```

Optional flags:

- `-VersionBump patch` (or `minor`, `major`) bumps `package.json` version
  before packaging. Versions must increase; you cannot republish an existing
  version.
- `-Tag` creates a `v<version>` git tag after a successful publish. Push the
  tag manually with `git push origin v<version>`.

Example: bump patch version, publish, and tag:

```powershell
pwsh ./scripts/powershell/Publish-DrmHarnessExtension.ps1 -Publish -VersionBump patch -Tag
```

## Important Notes

- **Marketplace versions are immutable.** A published version cannot be
  republished or deleted, only unpublished. Confirm the version is correct
  before invoking `-Publish`.
- **The script does not push the version-bump commit or the git tag.** After
  publishing, commit the bumped `package.json` and push the tag manually:
  ```powershell
  git add extensions/drm-harness/package.json extensions/drm-harness/CHANGELOG.md
  git commit -m "chore(drm-harness): release v0.0.2"
  git push origin main
  git push origin v0.0.2
  ```
- **The script never runs `vsce publish` automatically.** A confirmation
  prompt requires typing the version number.

## Troubleshooting

### "vsce is not on PATH"

```powershell
npm install -g @vscode/vsce
```

### "Manifest is missing required fields"

The script enforces presence of `name`, `version`, `publisher`,
`engines.vscode`, `main`, `displayName`, and `description`. Add the missing
field to `extensions/drm-harness/package.json` and re-run.

### "vsce ls flagged potentially unwanted files"

Update `extensions/drm-harness/.vscodeignore` to exclude the flagged paths,
then re-run `-DryRun` to confirm.

### `secretlint` crash during publish

Indicates a file larger than ~512 MB is being staged. Review `vsce ls` for
unexpectedly large content. The `.vscodeignore` should be excluding it.

### "Both a .vscodeignore file and a 'files' property in package.json were found"

Newer `vsce` versions reject both. Use only `.vscodeignore`. Remove any
`files` array from the extension's `package.json`.

### Authentication failure

PAT may have expired. Mint a new one (see One-Time Setup step 2) and run
`vsce login DanMoisan` again.

## First Release of the Renamed Listings

The first release of the `DanMoisan.drm-harness` extension and the
`@dmoisan/drm-harness-mcp` package follows a one-time procedure that differs
from the routine release flow above: it includes an owner bootstrap of the new
npm package, the creation of the npm trusted-publisher record and the
Marketplace Trusted Publishing policy, and a verification step before any
follow-up action. The procedure is recorded in issue #1254, and its step-by-step
instructions are in the release runbook
`.dev/active/1254-drm-harness-release-and-deprecation/release-and-deprecation.runbook.md`.
Follow it for the first release, then use the routine flow for later releases.

## CI/CD

The GitHub Actions workflow `.github/workflows/publish-extension.yml` publishes
the extension on push of a tag matching `v*`. After the extension test matrix
passes, it restores Node, installs dependencies in `extensions/drm-harness/`,
runs `npm run compile`, packages the extension, and calls
`vsce publish --oidc`.

Before the Marketplace publish step, the gate step runs
`scripts/ci/Wait-PinnedMcpServerVersion.ps1`. The script reads the MCP server
version pinned in the bundled Codex configuration and polls `npm view` on that
exact version every 60 seconds for up to 245 attempts, about four hours. The
gate step has a 300-minute timeout and the `publish` job has a 330-minute
timeout, so an extension is never published before npm lists the pinned
version.

When the gate fails, the Marketplace publish never ran. Wait until `npm view`
lists the pinned version, then re-run the failed job of `publish-extension.yml`.

The MCP server workflow, `.github/workflows/publish-mcp-npm.yml`, skips its npm
publish step when the exact version already resolves, so a re-run is safe. Its
propagation poll after publish reports a version that is still not listed as a
warning, not a failure.

`scripts/dev-tools/Invoke-ReleaseTagPush.ps1` pushes both release tags without
waiting for npm, then confirms that each publish workflow started and prints
the run URL of each. When an earlier run pushed only the `mcp-server-v<version>`
tag at the current commit, the script resumes and pushes the remaining tag.

The scheduled workflow `.github/workflows/verify-published-releases.yml` runs
daily and on demand. It compares every pushed `mcp-server-v*` tag whose version
is above the exclusive floor in `config/release-reconciliation-floor.json` with
the versions published to npm, and fails when a tag has no published version.
A failure of this workflow after a green publish run is not a failed release:
query the registry and do not re-publish.

Publishing uses Marketplace Trusted Publishing: the `publish` job requests a
GitHub OIDC token (`id-token: write`) and `vsce` exchanges it for a short-lived
Marketplace credential. No secret is required. The trust policy (repository
owner, repository, workflow file `publish-extension.yml`, and an empty
environment) is configured in the Marketplace publisher management page for the
publisher.
