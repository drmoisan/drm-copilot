<#
.SYNOPSIS
    Release gate for publish-extension.yml: waits until npm lists the MCP server
    version that the bundled Codex configuration pins.

.DESCRIPTION
    Issue #723. The VS Code extension ships a Codex MCP configuration that starts
    the MCP server with an exact-version npx operand. An extension published
    before npm lists that version ships a configuration that cannot start the
    server, so the Marketplace publish step of publish-extension.yml runs only
    after this gate succeeds.

    The gate reads the pin from the bundled configuration (the file packed into
    the VSIX), validates it, and polls npm with the exact-version operand until
    the pinned version is listed or the attempt budget is exhausted. Every
    failure writes one GitHub Actions error annotation with a recovery sentence
    and ends with exit 1; nothing is published by this script.

    Every boundary is a seam: Get-PinnedMcpConfigText (file read),
    Invoke-PinnedMcpNpmView (npm), Invoke-PinnedMcpSleep (wait), and
    Write-PinnedMcpLine (output). The entry block is skipped when the file is
    dot-sourced, so Pester tests can mock every seam.

.PARAMETER ConfigPath
    Path of the bundled Codex configuration, resolved against the working
    directory, which is the checkout root on the runner.

.PARAMETER PackageName
    npm package name of the MCP server.

.PARAMETER IntervalSeconds
    Wait between two attempts, in seconds.

.PARAMETER MaxAttempts
    Number of npm queries before the gate gives up.

.EXAMPLE
    pwsh -NoProfile -File ./scripts/ci/Wait-PinnedMcpServerVersion.ps1 -IntervalSeconds 60 -MaxAttempts 245
#>

[CmdletBinding()]
param(
    [string]$ConfigPath = 'extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/config.toml',
    [string]$PackageName = '@danmoisan/drm-copilot-mcp',
    [int]$IntervalSeconds = 60,
    [int]$MaxAttempts = 245
)

function Get-PinnedMcpConfigText {
    <#
    .SYNOPSIS
        Read seam for the bundled Codex configuration.
    .OUTPUTS
        The file text (an empty string for an empty file), or $null when the
        file does not exist.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return $null
    }

    # Get-Content -Raw yields $null for an empty file; the cast turns it into ''.
    return [string](Get-Content -LiteralPath $Path -Raw)
}

function Invoke-PinnedMcpNpmView {
    <#
    .SYNOPSIS
        Wrapper seam for 'npm view <operand> version'.
    .DESCRIPTION
        Discards stderr and resets the global exit code to 0, because the query
        is expected to fail until the version is listed and only the output
        decides the result.
    .OUTPUTS
        The trimmed first output line, or an empty string when npm printed
        nothing.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$PackageOperand,
        [string]$ExecutableName = 'npm'
    )

    $firstLine = & $ExecutableName 'view' $PackageOperand 'version' 2>$null | Select-Object -First 1
    Set-Variable -Name LASTEXITCODE -Value 0 -Scope Global
    # Concatenation turns an absent line ($null or AutomationNull) into ''.
    return ('' + $firstLine).Trim()
}

function Invoke-PinnedMcpSleep {
    <#
    .SYNOPSIS
        Wrapper seam for the wait between two npm queries.
    .OUTPUTS
        None.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory = $true)]
        [int]$Seconds
    )
    Start-Sleep -Seconds $Seconds
}

function Write-PinnedMcpLine {
    <#
    .SYNOPSIS
        Output seam. Writes one line to the information stream, which reaches
        the runner log, outside the return value of the caller.
    .OUTPUTS
        None.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message
    )
    Write-Information -MessageData $Message -InformationAction Continue
}

function Get-PinnedMcpServerVersion {
    <#
    .SYNOPSIS
        Reads the exact MCP server version pinned in Codex configuration text.
        Pure function; performs no external call.
    .DESCRIPTION
        The entry shape is the one Set-CodexMcpVersionPin in
        scripts/dev-tools/Invoke-FullRelease.ps1 writes:
        args = ["-y", "<package>@<version>"]. Error codes:
        PIN_CONFIG_MISSING ($null text), PIN_MISSING (no entry naming the
        package, or an entry without a version), PIN_AMBIGUOUS (more than one
        entry, whether or not the values agree), PIN_MALFORMED (a value that is
        not an exact semantic version, for example 'latest').
    .OUTPUTS
        A PSCustomObject with Version and Error; exactly one of them is $null.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()]
        [AllowEmptyString()]
        [object]$ConfigText,
        [string]$PackageName = '@danmoisan/drm-copilot-mcp'
    )

    if ($null -eq $ConfigText) {
        return [pscustomobject]@{ Version = $null; Error = 'PIN_CONFIG_MISSING' }
    }

    $entryPattern = '(?m)^\s*args\s*=\s*\[\s*"-y"\s*,\s*"' + [regex]::Escape($PackageName) + '(?:@(?<Value>[^"\r\n]*))?"\s*\]\s*$'
    $entries = [regex]::Matches([string]$ConfigText, $entryPattern)
    if ($entries.Count -eq 0) {
        return [pscustomobject]@{ Version = $null; Error = 'PIN_MISSING' }
    }
    if ($entries.Count -gt 1) {
        return [pscustomobject]@{ Version = $null; Error = 'PIN_AMBIGUOUS' }
    }

    $valueGroup = $entries[0].Groups['Value']
    if (-not $valueGroup.Success -or [string]::IsNullOrWhiteSpace($valueGroup.Value)) {
        return [pscustomobject]@{ Version = $null; Error = 'PIN_MISSING' }
    }

    $versionPattern = '^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?$'
    if ($valueGroup.Value -notmatch $versionPattern) {
        return [pscustomobject]@{ Version = $null; Error = 'PIN_MALFORMED' }
    }

    return [pscustomobject]@{ Version = $valueGroup.Value; Error = $null }
}

function Wait-PinnedMcpServerVersion {
    <#
    .SYNOPSIS
        Polls npm until the exact pinned version is listed.
    .DESCRIPTION
        Each attempt queries the exact-version operand; the bare package name is
        never queried. Output equal to the version succeeds; empty output means
        "not listed yet"; any other output is an unexpected version and stops
        the poll. A wait is taken only between attempts, so an exhausted budget
        of M attempts waits M-1 times.
    .OUTPUTS
        0 when the version is listed, otherwise 1.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Version,
        [string]$PackageName = '@danmoisan/drm-copilot-mcp',
        [ValidateRange(0, 86400)]
        [int]$IntervalSeconds = 60,
        [ValidateRange(1, 100000)]
        [int]$MaxAttempts = 245
    )

    $packageOperand = '{0}@{1}' -f $PackageName, $Version
    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        $observed = Invoke-PinnedMcpNpmView -PackageOperand $packageOperand
        if ($observed -eq $Version) {
            Write-PinnedMcpLine -Message "Resolved $packageOperand on attempt $attempt of $MaxAttempts."
            return 0
        }
        if (-not [string]::IsNullOrWhiteSpace($observed)) {
            Write-PinnedMcpLine -Message "::error::npm returned version '$observed' for $packageOperand instead of the pinned version '$Version'. The Marketplace publish did not run and nothing was published. Check the registry and the bundled pin before re-running."
            return 1
        }
        Write-PinnedMcpLine -Message "Attempt $attempt of ${MaxAttempts}: $packageOperand is not listed on npm yet."
        if ($attempt -lt $MaxAttempts) {
            Invoke-PinnedMcpSleep -Seconds $IntervalSeconds
        }
    }

    $scheduleMinutes = [Math]::Round((($MaxAttempts - 1) * $IntervalSeconds) / 60.0, 1)
    Write-PinnedMcpLine -Message "::error::$packageOperand was not listed on npm after $MaxAttempts attempts over about $scheduleMinutes minutes. The Marketplace publish did not run. When 'npm view $packageOperand version' prints $Version, re-run the failed job of this workflow run; the re-run is safe because nothing was published."
    return 1
}

function Invoke-PinnedMcpServerVersionGate {
    <#
    .SYNOPSIS
        Entry function: reads and validates the pin, then waits for npm to list
        it.
    .OUTPUTS
        0 when the pinned version is listed, otherwise 1.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [string]$ConfigPath = 'extensions/drm-copilot/resources/codex-and-agents-customizations/.codex/config.toml',
        [string]$PackageName = '@danmoisan/drm-copilot-mcp',
        [int]$IntervalSeconds = 60,
        [int]$MaxAttempts = 245
    )

    $configText = Get-PinnedMcpConfigText -Path $ConfigPath
    $pin = Get-PinnedMcpServerVersion -ConfigText $configText -PackageName $PackageName
    if ($null -ne $pin.Error) {
        $problem = switch ($pin.Error) {
            'PIN_CONFIG_MISSING' { 'the file does not exist' }
            'PIN_AMBIGUOUS' { "more than one args entry names $PackageName" }
            'PIN_MALFORMED' { "the pinned value of $PackageName is not an exact version" }
            default { "no args entry pins an exact version of $PackageName" }
        }
        Write-PinnedMcpLine -Message "::error::$($pin.Error): cannot read the MCP server pin from ${ConfigPath}: $problem. Nothing was published. Restore an exact pin with the release bump (Set-CodexMcpVersionPin in scripts/dev-tools/Invoke-FullRelease.ps1), merge it, and push a new release tag."
        return 1
    }

    Write-PinnedMcpLine -Message "Pinned MCP server version in ${ConfigPath}: $($pin.Version)."
    return (Wait-PinnedMcpServerVersion -Version $pin.Version -PackageName $PackageName -IntervalSeconds $IntervalSeconds -MaxAttempts $MaxAttempts)
}

# Entry point: skipped when the script is dot-sourced for testing.
if ($MyInvocation.InvocationName -ne '.') {
    $gateResult = Invoke-PinnedMcpServerVersionGate -ConfigPath $ConfigPath -PackageName $PackageName -IntervalSeconds $IntervalSeconds -MaxAttempts $MaxAttempts
    if ($gateResult -eq 0) {
        exit 0
    }
    exit 1
}
