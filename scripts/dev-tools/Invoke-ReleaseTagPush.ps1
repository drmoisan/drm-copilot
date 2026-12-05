<#
.SYNOPSIS
    Post-merge task that pushes the release tags behind an explicit confirmation
    token.

.DESCRIPTION
    Invoked by the VS Code task "Release: Push Release Tags (post-merge)" after
    a version-bump PR has merged to main. Exits non-zero unless -ConfirmToken
    equals the literal string 'yes'. On confirmation, in one run:

      1. Updates local main from origin (git pull origin main).
      2. Reads the merged versions from both committed manifests
         (extensions/drm-copilot/package.json and
         packages/mcp-server/package.json).
      3. Derives the tags v<ext-version> and mcp-server-v<mcp-version>.
      4. Reads the release tags on origin (git ls-remote) and the HEAD commit,
         then pushes both tags (fresh release) or only v<ext-version> (resume
         after an earlier run pushed mcp-server-v<mcp-version> at HEAD). The
         pushes fire the CI publish workflows (publish-mcp-npm.yml and
         publish-extension.yml); the script does not wait for npm or for a
         publish step.
      5. Confirms that a workflow run started for each pushed tag and prints
         the run URL.

    This is the only task that pushes a release tag. It performs no version
    bump and no Marketplace/npm upload; publishing happens in CI against the
    tagged commits. publish-extension.yml waits for npm to list the MCP server
    version that the bundled Codex configuration pins before it publishes the
    extension (issue #723).

    All external executable calls are isolated behind wrapper-function seams
    (Invoke-GitExe, Invoke-NpmExe, Invoke-GhExe) so Pester unit tests can mock
    them without touching real git, npm, gh, or the network, per repo policy.

.PARAMETER ConfirmToken
    Must be the literal string 'yes' (case-sensitive) for the tag push to
    proceed. Any other value causes the wrapper to write an error and return
    exit code 2. Named -ConfirmToken (rather than -Confirm) to avoid collision
    with the PowerShell common parameter -Confirm.

.EXAMPLE
    pwsh ./scripts/dev-tools/Invoke-ReleaseTagPush.ps1 -ConfirmToken yes
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ConfirmToken
)

# Release verification library (issues #526 and #723). Dot-sourced rather than
# invoked so Test-NpmVersionResolved and Wait-ForWorkflowRun resolve inside
# Invoke-ReleaseTagPushGuarded and stay mockable from Pester.
. (Join-Path -Path $PSScriptRoot -ChildPath 'Invoke-ReleaseVerification.ps1')

function Write-StderrLine {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message
    )
    [Console]::Error.WriteLine($Message)
}

function Invoke-GitExe {
    <#
    .SYNOPSIS
        Wrapper seam for invoking git. Exists so tests can mock the external
        call without executing real git. Splats the supplied argument array
        into git and returns the captured output plus exit code.
    .OUTPUTS
        A hashtable with keys Output (string[]) and ExitCode (int).
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$GitArgs
    )
    $output = & git @GitArgs 2>&1
    return @{ Output = @($output); ExitCode = $LASTEXITCODE }
}

function Get-NpmVersion {
    <#
    .SYNOPSIS
        Reads the version field from a package.json manifest by JSON parse.
        Pure read; performs no external executable call.
    .OUTPUTS
        The version string from the manifest.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$ManifestPath
    )

    if (-not (Test-Path -LiteralPath $ManifestPath)) {
        throw "Manifest not found at '$ManifestPath'."
    }

    $raw = Get-Content -LiteralPath $ManifestPath -Raw
    $manifest = $raw | ConvertFrom-Json

    $version = $manifest.version
    if ([string]::IsNullOrWhiteSpace($version)) {
        throw "Manifest '$ManifestPath' has no 'version' field."
    }

    return [string]$version
}

function Get-ExtensionTagName {
    <#
    .SYNOPSIS
        Constructs the extension git tag name from a version string. Pure
        function; performs no external call.
    .OUTPUTS
        The tag name in the form v<version>.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Version
    )
    return "v$Version"
}

function Get-McpServerTagName {
    <#
    .SYNOPSIS
        Constructs the mcp-server git tag name from a version string. Pure
        function; performs no external call.
    .OUTPUTS
        The tag name in the form mcp-server-v<version>.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Version
    )
    return "mcp-server-v$Version"
}

function ConvertFrom-LsRemoteTagOutput {
    <#
    .SYNOPSIS
        Maps the output of 'git ls-remote --tags' to tag name and commit. Pure
        function; performs no external call.
    .DESCRIPTION
        Each line has the form '<commit><tab>refs/tags/<name>'. An annotated tag
        also has a peeled line '<commit><tab>refs/tags/<name>^{}' whose commit is
        the tagged commit, while the direct line names the tag object, so the
        peeled line wins when both are present. Lines of any other shape are
        ignored.
    .OUTPUTS
        A hashtable from tag name to commit; empty when no tag line is present.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [AllowNull()]
        [AllowEmptyCollection()]
        [string[]]$Lines
    )

    $direct = @{}
    $peeled = @{}
    foreach ($line in @($Lines)) {
        if ([string]::IsNullOrWhiteSpace($line)) {
            continue
        }
        $match = [regex]::Match($line, '^(?<Commit>\S+)\s+refs/tags/(?<Name>[^\s^]+)(?<Peeled>\^\{\})?\s*$')
        if (-not $match.Success) {
            continue
        }
        if ($match.Groups['Peeled'].Success) {
            $peeled[$match.Groups['Name'].Value] = $match.Groups['Commit'].Value
        }
        else {
            $direct[$match.Groups['Name'].Value] = $match.Groups['Commit'].Value
        }
    }

    $tags = @{}
    foreach ($name in $direct.Keys) {
        $tags[$name] = $direct[$name]
    }
    foreach ($name in $peeled.Keys) {
        $tags[$name] = $peeled[$name]
    }
    return $tags
}

function Invoke-ReleaseTagPushGuarded {
    <#
    .SYNOPSIS
        Validates the confirmation token and pushes the release tags without
        waiting for npm or for any publish step.
    .DESCRIPTION
        After updating main and deriving mcp-server-v<mcp-version> and
        v<ext-version> from the merged manifests, the remote tag state decides
        the path:

          - v<ext-version> already on origin: RELEASE_ALREADY_TAGGED, nothing
            is created or pushed.
          - mcp-server-v<mcp-version> on origin at a commit other than HEAD:
            MCP_TAG_COMMIT_MISMATCH, nothing is pushed.
          - mcp-server-v<mcp-version> on origin at HEAD (resume): only
            v<ext-version> is created (or a local tag at HEAD is reused) and
            pushed; the VERSION_CONSUMED_ELSEWHERE pre-check is skipped because
            the earlier run published that version.
          - neither tag on origin (fresh): the VERSION_CONSUMED_ELSEWHERE
            pre-check runs, then both tags are created and pushed in order.

        The ordering guarantee that the extension is published only after npm
        lists the pinned MCP version is enforced by the gate step of
        publish-extension.yml (issue #723), not by this script. The script
        confirms that a workflow run started for each pushed tag and prints its
        URL.
    .OUTPUTS
        Integer exit code: 0 on success; 1 on a missing manifest, a failed git
        seam, an abort case, or a run that was not found; 2 on missing
        confirmation.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$ConfirmToken,
        [Parameter(Mandatory = $true)]
        [string]$RepoRoot
    )

    if ($ConfirmToken -cne 'yes') {
        Write-StderrLine -Message "Release tag push not confirmed (got '$ConfirmToken'). Re-run the task and select 'yes' to proceed."
        return 2
    }

    $extensionManifest = Join-Path -Path $RepoRoot -ChildPath 'extensions/drm-copilot/package.json'
    $mcpManifest = Join-Path -Path $RepoRoot -ChildPath 'packages/mcp-server/package.json'

    if (-not (Test-Path -LiteralPath $extensionManifest)) {
        Write-StderrLine -Message "Extension manifest not found at '$extensionManifest'."
        return 1
    }
    if (-not (Test-Path -LiteralPath $mcpManifest)) {
        Write-StderrLine -Message "mcp-server manifest not found at '$mcpManifest'."
        return 1
    }

    # Step 1: update local main so the tags point at the merged commit.
    $pull = Invoke-GitExe -GitArgs @('pull', 'origin', 'main')
    if ($pull.ExitCode -ne 0) {
        Write-StderrLine -Message "Failed to update main from origin (git exit code $($pull.ExitCode))."
        return 1
    }

    # Step 2: read the merged versions from both manifests.
    $extVersion = Get-NpmVersion -ManifestPath $extensionManifest
    $mcpVersion = Get-NpmVersion -ManifestPath $mcpManifest

    # Step 3: derive both tag names.
    $extTag = Get-ExtensionTagName -Version $extVersion
    $mcpTag = Get-McpServerTagName -Version $mcpVersion

    # Step 4: read the remote tag state and the local HEAD commit.
    $remote = Invoke-GitExe -GitArgs @('ls-remote', '--tags', 'origin', "refs/tags/$mcpTag", "refs/tags/$mcpTag^{}", "refs/tags/$extTag", "refs/tags/$extTag^{}")
    if ($remote.ExitCode -ne 0) {
        Write-StderrLine -Message "Failed to read the release tags on origin (git exit code $($remote.ExitCode)). No tag was created and none was pushed."
        return 1
    }
    $head = Invoke-GitExe -GitArgs @('rev-parse', 'HEAD')
    if ($head.ExitCode -ne 0) {
        Write-StderrLine -Message "Failed to read the HEAD commit (git exit code $($head.ExitCode)). No tag was created and none was pushed."
        return 1
    }
    # String concatenation turns an empty output into an empty string, so the
    # trim never runs on $null.
    $headCommit = ('' + (@($head.Output) | Select-Object -First 1)).Trim()
    $remoteTags = ConvertFrom-LsRemoteTagOutput -Lines @(@($remote.Output) | ForEach-Object { [string]$_ })

    $mcpEntry = @{ Tag = $mcpTag; Message = "mcp-server $mcpVersion"; WorkflowFileName = 'publish-mcp-npm.yml' }
    $extEntry = @{ Tag = $extTag; Message = "Release $extTag"; WorkflowFileName = 'publish-extension.yml' }

    # Step 5: decide the path from the remote state.
    if ($remoteTags.ContainsKey($extTag)) {
        Write-StderrLine -Message "RELEASE_ALREADY_TAGGED: tag '$extTag' already exists on origin, so this release was already tagged. No tag was created and none was pushed."
        return 1
    }

    $pending = [System.Collections.Generic.List[hashtable]]::new()
    if ($remoteTags.ContainsKey($mcpTag)) {
        $remoteMcpCommit = [string]$remoteTags[$mcpTag]
        if ($remoteMcpCommit -ne $headCommit) {
            Write-StderrLine -Message "MCP_TAG_COMMIT_MISMATCH: tag '$mcpTag' on origin points at commit $remoteMcpCommit, but HEAD is $headCommit. Nothing was pushed. Check out the commit that '$mcpTag' names and re-run, or resolve the release tags by hand."
            return 1
        }

        # Resume path: the mcp-server tag was pushed by an earlier run at this
        # commit, so its version already resolving is expected and the
        # VERSION_CONSUMED_ELSEWHERE pre-check does not apply.
        $localExt = Invoke-GitExe -GitArgs @('rev-parse', '-q', '--verify', "refs/tags/$extTag^{commit}")
        if ($localExt.ExitCode -eq 0) {
            $localExtCommit = ('' + (@($localExt.Output) | Select-Object -First 1)).Trim()
            if ($localExtCommit -ne $headCommit) {
                Write-StderrLine -Message "Local tag '$extTag' points at commit $localExtCommit, not at HEAD $headCommit. Nothing was pushed. Delete or move the local tag, then re-run."
                return 1
            }
            $extEntry.Reuse = $true
        }
        $pending.Add($extEntry)
    }
    else {
        # Fresh path: a target version that ALREADY resolves was consumed by
        # some other run, so pushing this tag could never publish it and the
        # release would appear to succeed while shipping nothing. Abort before
        # any tag is created; nothing is created and nothing is pushed.
        if (Test-NpmVersionResolved -Version $mcpVersion) {
            Write-StderrLine -Message "VERSION_CONSUMED_ELSEWHERE: mcp-server version '$mcpVersion' already resolves on the registry. No tag was created and none was pushed; bump the version again and re-run the release."
            return 1
        }
        $pending.Add($mcpEntry)
        $pending.Add($extEntry)
    }

    # Step 6: create and push each pending tag in dependency order, without
    # waiting for npm or for a publish step between or after the pushes.
    foreach ($entry in $pending) {
        if (-not $entry.ContainsKey('Reuse')) {
            $create = Invoke-GitExe -GitArgs @('tag', '-a', $entry.Tag, '-m', $entry.Message)
            if ($create.ExitCode -ne 0) {
                Write-StderrLine -Message "Failed to create git tag '$($entry.Tag)' (git exit code $($create.ExitCode))."
                return 1
            }
        }
        $push = Invoke-GitExe -GitArgs @('push', 'origin', $entry.Tag)
        if ($push.ExitCode -ne 0) {
            Write-StderrLine -Message "Failed to push git tag '$($entry.Tag)' (git exit code $($push.ExitCode))."
            return 1
        }
    }

    # Step 7: confirm that a workflow run started for each pushed tag.
    $exitCode = 0
    foreach ($entry in $pending) {
        $run = Wait-ForWorkflowRun -TagName $entry.Tag -WorkflowFileName $entry.WorkflowFileName
        if ($run -eq 'NO_RUN') {
            Write-StderrLine -Message "RUN_NOT_FOUND: $($entry.Tag) $($entry.WorkflowFileName) - no workflow run started for the pushed tag. Check the Actions tab, and re-dispatch the workflow against the tag if it did not start."
            $exitCode = 1
            continue
        }
        Write-Information -MessageData "Workflow run for $($entry.Tag) ($($entry.WorkflowFileName)): $run" -InformationAction Continue
    }

    return $exitCode
}

# Entry point: skipped when the script is dot-sourced for testing.
if ($MyInvocation.InvocationName -ne '.') {
    $resolvedRepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    $exitCode = Invoke-ReleaseTagPushGuarded -ConfirmToken $ConfirmToken -RepoRoot $resolvedRepoRoot
    exit $exitCode
}
