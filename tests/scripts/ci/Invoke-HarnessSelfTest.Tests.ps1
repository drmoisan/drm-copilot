#Requires -Version 7.0
Set-StrictMode -Version Latest

<#
.SYNOPSIS
    Tests of the harness self-test entry script scripts/ci/Invoke-HarnessSelfTest.ps1 (issue #1247).
.DESCRIPTION
    The entry script is dot-sourced, so its guard skips the CI entry point. Each mode runs with explicit
    -EventName and -EventPath; the payload reader is mocked in the HarnessSelfTest module scope, git runs
    through the mocked Invoke-GitExe wrapper, and outputs, artifacts, and VSIX entries come from in-memory
    fakes. No process, temporary file, or network call is made.
#>

BeforeAll {
    $script:EntryPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/ci/Invoke-HarnessSelfTest.ps1'
    . $script:EntryPath
    $script:RepoRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).ProviderPath
    $script:PrPayload = '{"pull_request":{"base":{"sha":"0123456789abcdef0123456789abcdef01234567"}}}'

    function Get-IhtNeed {
        <#
        .SYNOPSIS
            Returns a needs JSON text in which every self-test job is selected and succeeded, with one job result replaced.
        #>
        [CmdletBinding()]
        [OutputType([string])]
        param([string] $Job = '', [string] $Result = 'success')

        $needs = [ordered]@{ select = [ordered]@{ result = 'success'; outputs = [ordered]@{ dotnet = 'true'; powershell = 'true'; python = 'true'; typescript = 'true' } } }
        foreach ($row in @(Get-HarnessSelfTestMatrix)) { $needs[$row.Job] = [ordered]@{ result = $(if ($row.Job -ceq $Job) { $Result } else { 'success' }); outputs = [ordered]@{} } }
        return (ConvertTo-Json -InputObject $needs -Depth 5 -Compress)
    }

    $script:Counters = '<report><counter type="LINE" missed="0" covered="3"/><counter type="BRANCH" missed="0" covered="2"/></report>'
    $script:Folder = { $true }
    $script:Entry = { $script:Counters }
}

AfterAll {
    Remove-Module -Name HarnessSelfTest -ErrorAction SilentlyContinue
}

Describe 'Invoke-HarnessSelfTest.ps1 -Mode Select' {
    BeforeEach {
        $script:Lines = [System.Collections.Generic.List[string]]::new()
        $script:Writer = { param([string] $Line) $script:Lines.Add($Line) }
    }

    It 'diffs a pull_request payload through Invoke-GitExe and writes four output lines' {
        Mock -ModuleName HarnessSelfTest Read-HarnessSelfTestEventPayload { $script:PrPayload }
        Mock Invoke-GitExe { [pscustomobject]@{ ExitCode = 0; Lines = [string[]] @('.github/workflows/harness-python.yml', '') } }

        $code = Invoke-HarnessSelfTestSelect -EventName 'pull_request' -EventPath 'event.json' -OutputWriter $script:Writer

        $code | Should -Be 0
        ($script:Lines -join ';') | Should -BeExactly 'dotnet=false;powershell=false;python=true;typescript=false'
        Should -Invoke Invoke-GitExe -Times 1 -Exactly -ParameterFilter { ($GitArgs -join ' ') -ceq 'diff --name-only --no-renames 0123456789abcdef0123456789abcdef01234567...HEAD' }
    }

    It 'selects all stems with no git call for <Trigger>' -ForEach @(@{ Trigger = 'push' }, @{ Trigger = 'workflow_dispatch' }) {
        Mock -ModuleName HarnessSelfTest Read-HarnessSelfTestEventPayload { $script:PrPayload }
        Mock Invoke-GitExe { throw 'git must not run' }

        Invoke-HarnessSelfTestSelect -EventName $Trigger -EventPath 'event.json' -OutputWriter $script:Writer | Should -Be 0

        ($script:Lines -join ';') | Should -BeExactly 'dotnet=true;powershell=true;python=true;typescript=true'
        Should -Invoke Invoke-GitExe -Times 0 -Exactly
    }

    It 'selects all stems with no git call for a <Case> payload' -ForEach @(@{ Case = 'missing'; Throws = $true }, @{ Case = 'unreadable'; Throws = $false }) {
        $throws = $Throws
        Mock -ModuleName HarnessSelfTest Read-HarnessSelfTestEventPayload { if ($throws) { throw 'no payload' }; '{broken' }
        Mock Invoke-GitExe { throw 'git must not run' }

        Invoke-HarnessSelfTestSelect -EventName 'pull_request' -EventPath 'event.json' -OutputWriter $script:Writer | Should -Be 0

        ($script:Lines -join ';') | Should -BeExactly 'dotnet=true;powershell=true;python=true;typescript=true'
        Should -Invoke Invoke-GitExe -Times 0 -Exactly
    }

    It 'selects all stems when the merge-base diff fails' {
        Mock -ModuleName HarnessSelfTest Read-HarnessSelfTestEventPayload { $script:PrPayload }
        Mock Invoke-GitExe { [pscustomobject]@{ ExitCode = 128; Lines = [string[]] @('fatal: bad revision') } }

        Invoke-HarnessSelfTestSelect -EventName 'pull_request' -EventPath 'event.json' -OutputWriter $script:Writer | Should -Be 0

        ($script:Lines -join ';') | Should -BeExactly 'dotnet=true;powershell=true;python=true;typescript=true'
    }

    It 'runs through Invoke-HarnessSelfTestEntry with the default writer' {
        Mock Get-HarnessSelfTestVariable { 'github-output.txt' }
        Mock Add-Content { }

        Invoke-HarnessSelfTestEntry -Mode Select -EventName 'schedule' -EventPath '' | Should -Be 0

        Should -Invoke Add-Content -Times 4 -Exactly -ParameterFilter { $LiteralPath -ceq 'github-output.txt' }
    }

    It 'shows the output line when GITHUB_OUTPUT is blank' {
        Mock Get-HarnessSelfTestVariable { '' }
        Mock Write-Information { }
        Mock Add-Content { }

        Write-HarnessSelfTestOutput -Line 'python=true'

        Should -Invoke Write-Information -Times 1 -Exactly -ParameterFilter { $MessageData -ceq 'python=true' }
        Should -Invoke Add-Content -Times 0 -Exactly
    }
}

Describe 'Invoke-HarnessSelfTest.ps1 -Mode VerifyArtifacts' {
    BeforeEach { Mock Write-Information { } }

    It 'verifier row O01 exits 0' {
        Invoke-HarnessSelfTestVerifyArtifact -NeedsJson (Get-IhtNeed) -TestArtifactFolder $script:Folder -ReadArtifactEntry $script:Entry | Should -Be 0
    }

    It 'verifier row O02 exits 1' {
        Invoke-HarnessSelfTestVerifyArtifact -NeedsJson (Get-IhtNeed -Job 'python' -Result 'failure') -TestArtifactFolder $script:Folder -ReadArtifactEntry $script:Entry | Should -Be 1

        Should -Invoke Write-Information -Times 1 -Exactly -ParameterFilter { $MessageData -like 'python:*' }
    }

    It 'exits 1 for needs JSON that cannot be read' {
        Invoke-HarnessSelfTestVerifyArtifact -NeedsJson '{broken' -TestArtifactFolder $script:Folder -ReadArtifactEntry $script:Entry | Should -Be 1
    }

    It 'reports absent artifact folders through the default seams' {
        Invoke-HarnessSelfTestEntry -Mode VerifyArtifacts -NeedsJson (Get-IhtNeed) -ArtifactRoot (Join-Path -Path $script:RepoRoot -ChildPath 'artifacts/harness-self-test-absent-root') | Should -Be 1

        Should -Invoke Write-Information -Times 6 -Exactly -ParameterFilter { $MessageData -like '*artifact folder is absent.' }
    }
}

Describe 'Invoke-HarnessSelfTest.ps1 -Mode VerifyPackage' {
    BeforeEach {
        Mock Write-Information { }
        $prefix = 'extension/resources/ci-workflows/workflows/'
        $script:Packaged = @{}
        foreach ($stem in 'dotnet', 'powershell', 'python', 'typescript') {
            $script:Packaged["${prefix}harness-$stem.yml"] = [System.IO.File]::ReadAllBytes((Join-Path -Path $script:RepoRoot -ChildPath ".github/workflows/harness-$stem.yml"))
        }
    }

    It 'package comparison row P01 exits 0 with the default source reader' {
        Invoke-HarnessSelfTestVerifyPackage -VsixPath 'ci-check.vsix' -ReadZipEntry { $script:Packaged } | Should -Be 0
    }

    It 'package comparison row P02 exits 1' {
        $script:Packaged['extension/resources/ci-workflows/workflows/harness-python.yml'] = [byte[]] @(0x6e)

        Invoke-HarnessSelfTestVerifyPackage -VsixPath 'ci-check.vsix' -ReadZipEntry { $script:Packaged } | Should -Be 1

        Should -Invoke Write-Information -Times 1 -Exactly -ParameterFilter { $MessageData -like '*harness-python.yml: the entry differs*' }
    }

    It 'reports an unreadable VSIX through the default zip reader' {
        Invoke-HarnessSelfTestEntry -Mode VerifyPackage -VsixPath (Join-Path -Path $script:RepoRoot -ChildPath 'artifacts/vsix/no-such.vsix') | Should -Be 1

        Should -Invoke Write-Information -Times 1 -Exactly -ParameterFilter { $MessageData -like '*the VSIX could not be read*' }
    }

    It 'reads only the harness workflow entries of an in-memory archive' {
        # Arrange: an archive built in a memory stream.
        $memory = [System.IO.MemoryStream]::new()
        $writer = [System.IO.Compression.ZipArchive]::new($memory, [System.IO.Compression.ZipArchiveMode]::Create, $true)
        foreach ($name in 'extension/resources/ci-workflows/workflows/harness-python.yml', 'extension/package.json', 'extension/resources/ci-workflows/workflows/') {
            $stream = $writer.CreateEntry($name).Open()
            $bytes = [System.Text.Encoding]::UTF8.GetBytes("name: $name`r`n")
            $stream.Write($bytes, 0, $bytes.Length)
            $stream.Dispose()
        }
        $writer.Dispose()
        $memory.Position = 0
        $archive = [System.IO.Compression.ZipArchive]::new($memory, [System.IO.Compression.ZipArchiveMode]::Read)

        # Act
        $entries = ConvertFrom-HarnessSelfTestZipArchive -Archive $archive
        $archive.Dispose()

        # Assert
        @($entries.Keys) | Should -Be @('extension/resources/ci-workflows/workflows/harness-python.yml')
        [System.Text.Encoding]::UTF8.GetString($entries['extension/resources/ci-workflows/workflows/harness-python.yml']) | Should -BeExactly "name: extension/resources/ci-workflows/workflows/harness-python.yml`r`n"
    }
}

Describe 'Invoke-HarnessSelfTest.ps1 environment seam' {
    It 'Get-HarnessSelfTestVariable returns nothing for a variable that no process sets' {
        # Act
        $value = Get-HarnessSelfTestVariable -Name 'DRM_COPILOT_HARNESS_SELF_TEST_UNSET_VARIABLE'

        # Assert
        $value | Should -BeNullOrEmpty
    }
}
