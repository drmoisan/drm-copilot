Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function global:Get-DrmHarnessNormalizedPath {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,

        [Parameter()]
        [scriptblock]$GetLocationPath = { $PWD.ProviderPath }
    )

    # Resolve relative input against the PowerShell location, not the process directory.
    return [System.IO.Path]::GetFullPath([System.IO.Path]::Combine((& $GetLocationPath), $Path)).TrimEnd('\', '/')
}

function global:Test-DrmHarnessPathWithinRepo {
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$RelativePath
    )

    if ($RelativePath -eq ".") {
        return $true
    }

    return -not (
        $RelativePath -eq ".." -or
        $RelativePath.StartsWith("..\", [System.StringComparison]::Ordinal) -or
        $RelativePath.StartsWith("../", [System.StringComparison]::Ordinal)
    )
}

function global:Get-DrmHarnessPromptPath {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$RepoRootPath,

        [Parameter(Mandatory = $true)]
        [string]$LocationPath
    )

    $normalizedRepoRoot = Get-DrmHarnessNormalizedPath -Path $RepoRootPath
    $normalizedLocation = Get-DrmHarnessNormalizedPath -Path $LocationPath

    if ($normalizedLocation -eq $normalizedRepoRoot) {
        return "\"
    }

    $relativePath = [System.IO.Path]::GetRelativePath($normalizedRepoRoot, $normalizedLocation)
    if (-not (Test-DrmHarnessPathWithinRepo -RelativePath $relativePath)) {
        return $normalizedLocation
    }

    return "\" + $relativePath.Replace('/', '\')
}

function global:Get-DrmHarnessPromptText {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$RepoRootPath,

        [Parameter(Mandatory = $true)]
        [string]$LocationPath,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$PromptName = "drm-harness"
    )

    $promptPath = Get-DrmHarnessPromptPath -RepoRootPath $RepoRootPath -LocationPath $LocationPath
    return "($PromptName):$promptPath"
}

function global:Set-DrmHarnessPrompt {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$RepoRootPath,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$PromptName = "drm-harness",

        [Parameter()]
        [scriptblock]$GetLocationPath = { (Get-Location).Path }
    )

    $resolvedRepoRoot = Get-DrmHarnessNormalizedPath -Path $RepoRootPath
    $resolvedPromptName = $PromptName
    $resolvedGetLocationPath = $GetLocationPath.GetNewClosure()

    $promptScript = {
        $locationPath = & $resolvedGetLocationPath
        $promptText = Get-DrmHarnessPromptText `
            -RepoRootPath $resolvedRepoRoot `
            -LocationPath $locationPath `
            -PromptName $resolvedPromptName
        return "$promptText> "
    }.GetNewClosure()

    Set-Item -Path Function:\global:prompt -Value $promptScript
}

function global:Resolve-DrmHarnessActivationScriptPath {
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [string]$RepoRootPath,

        [Parameter()]
        [string]$VirtualEnvironmentPath = (Join-Path -Path $RepoRootPath -ChildPath ".venv"),

        [Parameter()]
        [scriptblock]$GetLocationPath = { $PWD.ProviderPath }
    )

    $activationScriptPath = Join-Path -Path $VirtualEnvironmentPath -ChildPath "Scripts\Activate.ps1"
    if (-not (Test-Path -LiteralPath $activationScriptPath)) {
        throw "Virtual environment activation script not found at $activationScriptPath"
    }

    # Test-Path above resolves against the PowerShell location; resolve the returned path the same way.
    return [System.IO.Path]::GetFullPath([System.IO.Path]::Combine((& $GetLocationPath), $activationScriptPath))
}

function global:Start-DrmHarnessPromptSession {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$RepoRootPath,

        [Parameter()]
        [string]$VirtualEnvironmentPath = (Join-Path -Path $RepoRootPath -ChildPath ".venv"),

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$PromptName = "drm-harness",

        [Parameter()]
        [scriptblock]$ActivateEnvironment = {
            param(
                [string]$ActivationScriptPath,
                [string]$ResolvedPromptName
            )

            & $ActivationScriptPath -Prompt $ResolvedPromptName
        },

        [Parameter()]
        [scriptblock]$GetLocationPath = { (Get-Location).Path },

        [Parameter()]
        [scriptblock]$ResolveActivationScriptPath = {
            param([string]$RepoRootPath, [string]$VirtualEnvironmentPath)
            Resolve-DrmHarnessActivationScriptPath `
                -RepoRootPath $RepoRootPath `
                -VirtualEnvironmentPath $VirtualEnvironmentPath
        }
    )

    $activationScriptPath = & $ResolveActivationScriptPath $RepoRootPath $VirtualEnvironmentPath

    & $ActivateEnvironment $activationScriptPath $PromptName
    Set-DrmHarnessPrompt -RepoRootPath $RepoRootPath -PromptName $PromptName -GetLocationPath $GetLocationPath
}
