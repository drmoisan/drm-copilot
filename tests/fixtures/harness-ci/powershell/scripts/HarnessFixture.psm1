#Requires -Version 7.0
<#
.SYNOPSIS
    Harness self-test fixture module for harness-powershell.yml (issue #1247).
#>

function Get-HarnessFixtureGreeting {
    <#
    .SYNOPSIS
        Returns the greeting for a name.
    .PARAMETER Name
        The name to greet.
    .OUTPUTS
        [string] The greeting text.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string] $Name
    )

    return "Hello, $Name."
}

Export-ModuleMember -Function Get-HarnessFixtureGreeting
