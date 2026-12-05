<#
.SYNOPSIS
    Release verification library: process seams, the exact-version registry
    check, and the workflow run-existence wait.

.DESCRIPTION
    Dot-sourced by scripts/dev-tools/Invoke-ReleaseTagPush.ps1 (issues #526 and
    #723). The library has no parameters and no entry point; dot-sourcing it
    only defines its functions:

      - Invoke-GhExe, Invoke-NpmExe, and Invoke-Sleep isolate every external
        executable call and every wait, so Pester unit tests can mock them
        without touching a real process, the network, or the wall clock.
      - ConvertFrom-JsonSafely parses CLI output without throwing.
      - Test-NpmVersionResolved reports whether one exact package version
        resolves on npm; the tag-push script uses it as the
        VERSION_CONSUMED_ELSEWHERE pre-check.
      - Wait-ForWorkflowRun waits for a workflow run to exist for a pushed tag
        and returns its URL.

.EXAMPLE
    . ./scripts/dev-tools/Invoke-ReleaseVerification.ps1
#>

function Invoke-GhExe {
    <#
    .SYNOPSIS
        Wrapper seam for the GitHub CLI, so tests can mock it without real gh.
    .PARAMETER ExecutableName
        Command to invoke; 'gh' unless a test injects an in-process command.
    .OUTPUTS
        A hashtable with keys Output (string[]) and ExitCode (int).
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$GhArgs,
        [string]$ExecutableName = 'gh'
    )
    $output = & $ExecutableName @GhArgs 2>&1
    $exitCode = [int](Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction Ignore)
    return @{ Output = @($output); ExitCode = $exitCode }
}

function Invoke-NpmExe {
    <#
    .SYNOPSIS
        Wrapper seam for npm, so tests can mock it without real npm.
    .PARAMETER ExecutableName
        Command to invoke; 'npm' unless a test injects an in-process command.
    .OUTPUTS
        A hashtable with keys Output (string[]) and ExitCode (int).
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$NpmArgs,
        [string]$ExecutableName = 'npm'
    )
    $output = & $ExecutableName @NpmArgs 2>&1
    $exitCode = [int](Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction Ignore)
    return @{ Output = @($output); ExitCode = $exitCode }
}

function Invoke-Sleep {
    <#
    .SYNOPSIS
        Wrapper seam isolating the wait cmdlet, so tests can mock every wait and
        assert the exact number of polling intervals without consuming wall time.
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

function ConvertFrom-JsonSafely {
    <#
    .SYNOPSIS
        Parses JSON text, returning $null instead of throwing when the text is
        empty or malformed. Pure helper; performs no external call.
    .DESCRIPTION
        The gh seam returns whatever the CLI wrote, which on a transient error is
        not JSON. A poll must treat that attempt as "nothing found yet" and retry
        rather than terminate, so a parse failure is a value here, not a throw.
    .OUTPUTS
        The deserialized object, or $null when the text is empty or unparseable.
    #>
    [CmdletBinding()]
    [OutputType([object])]
    param(
        [string]$Text
    )

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return $null
    }

    try {
        return ($Text | ConvertFrom-Json)
    }
    catch {
        return $null
    }
}

function Test-NpmVersionResolved {
    <#
    .SYNOPSIS
        Reports whether one exact package version resolves on npm.
    .DESCRIPTION
        The package operand is built in the exact-version form, joining the
        package name and the requested version with an at sign. The bare-package
        form is prohibited here: it resolves the 'latest' dist-tag, so it would
        have reported success throughout the 1.0.25 failure this guard exists to
        catch. Success requires both halves of a conjunction, exit code 0 AND
        trimmed stdout equal to the requested version, because a bare-package
        query also exits 0 while returning a different version string.
    .OUTPUTS
        Boolean. True only when the exact requested version resolves.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Version,
        [string]$PackageName = '@danmoisan/drm-copilot-mcp'
    )

    $packageOperand = '{0}@{1}' -f $PackageName, $Version
    $result = Invoke-NpmExe -NpmArgs @('view', $packageOperand, 'version')

    if ($result.ExitCode -ne 0) {
        return $false
    }

    $observed = (@($result.Output) -join "`n").Trim()
    return ($observed -eq $Version)
}

function Wait-ForWorkflowRun {
    <#
    .SYNOPSIS
        Waits for a workflow run to exist for the supplied tag.
    .DESCRIPTION
        The match is performed on the run listing's headBranch field against the
        short tag name. That field carries the tag name for a tag-triggered run,
        confirmed empirically in the gh-run-list-headbranch probe artifact of
        issue #526, so no head-SHA fallback is required. Polling is bounded and a
        sleep is taken only between attempts: a run found on the first attempt
        sleeps zero times, one found on attempt N sleeps N-1 times, and an
        exhausted budget of M attempts sleeps M-1 times.
    .OUTPUTS
        The run URL as a string (the run identifier when the listing carries no
        URL), or the token 'NO_RUN' on exhaustion.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$TagName,
        [string]$WorkflowFileName = 'publish-mcp-npm.yml',
        [int]$IntervalSeconds = 10,
        [int]$MaxAttempts = 18
    )

    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++) {
        $result = Invoke-GhExe -GhArgs @(
            'run', 'list',
            "--workflow=$WorkflowFileName",
            '--limit', '20',
            '--json', 'databaseId,headBranch,status,conclusion,url'
        )

        if ($result.ExitCode -eq 0) {
            $runs = ConvertFrom-JsonSafely -Text (@($result.Output) -join "`n")
            foreach ($run in @($runs)) {
                if ($run -and $run.headBranch -eq $TagName) {
                    $urlProperty = $run.PSObject.Properties['url']
                    $runUrl = if ($null -ne $urlProperty) { [string]$urlProperty.Value } else { '' }
                    if ([string]::IsNullOrWhiteSpace($runUrl)) {
                        return [string]$run.databaseId
                    }
                    return $runUrl
                }
            }
        }

        if ($attempt -lt $MaxAttempts) {
            Invoke-Sleep -Seconds $IntervalSeconds
        }
    }

    return 'NO_RUN'
}
