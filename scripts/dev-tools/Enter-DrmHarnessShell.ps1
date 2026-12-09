#!/usr/bin/env pwsh
[CmdletBinding()]
param(
    [Parameter()]
    [string]$RepoRootPath,

    [Parameter()]
    [string]$VirtualEnvironmentPath,

    [Parameter()]
    [ValidateNotNullOrEmpty()]
    [string]$PromptName = "drm-harness"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Both defaults come from the script location. A supplied value, including an empty string, is
# forwarded unchanged, so the checks test for a bound parameter rather than for a non-empty value.
$defaultRepoRootPath = [System.IO.Path]::GetFullPath((Join-Path -Path $PSScriptRoot -ChildPath "..\.."))
if (-not $PSBoundParameters.ContainsKey("RepoRootPath")) {
    $RepoRootPath = $defaultRepoRootPath
}
if (-not $PSBoundParameters.ContainsKey("VirtualEnvironmentPath")) {
    $VirtualEnvironmentPath = Join-Path -Path $defaultRepoRootPath -ChildPath ".venv"
}

. (Join-Path -Path $PSScriptRoot -ChildPath "DrmHarnessPromptSupport.ps1")

Start-DrmHarnessPromptSession `
    -RepoRootPath $RepoRootPath `
    -VirtualEnvironmentPath $VirtualEnvironmentPath `
    -PromptName $PromptName
