Set-StrictMode -Version Latest

# Remote tag state, resume path, and run confirmation of
# scripts/dev-tools/Invoke-ReleaseTagPush.ps1 (issue #723).
#
# Every external call is mocked: git through Invoke-GitExe (dispatched on its argv), npm
# through Invoke-NpmExe, gh through Invoke-GhExe, waits through Invoke-Sleep, and the run
# lookup through Wait-ForWorkflowRun. Test-NpmVersionResolved stays real so the number of
# npm calls is observable. Commits, versions, and URLs are synthetic.

Describe "Invoke-ReleaseTagPush.ps1 - remote tag state and resume path" {
    BeforeAll {
        $script:scriptPath = (Resolve-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath "../../../scripts/dev-tools/Invoke-ReleaseTagPush.ps1")).Path
        # The entry-point block is skipped because the script is dot-sourced.
        . $script:scriptPath -ConfirmToken 'no'

        $script:headSha = '1111111111111111111111111111111111111111'
        $script:otherSha = '2222222222222222222222222222222222222222'
        $script:tagObjectSha = '3333333333333333333333333333333333333333'
        $script:mcpTag = 'mcp-server-v0.0.2'
        $script:extTag = 'v0.0.3'

        function Get-PushLine {
            return @($script:gitCalls | ForEach-Object { $_ -join ' ' } | Where-Object { $_ -match '^push ' })
        }

        function Get-TagCreateLine {
            return @($script:gitCalls | ForEach-Object { $_ -join ' ' } | Where-Object { $_ -match '^tag ' })
        }
    }

    BeforeEach {
        $script:gitCalls = [System.Collections.Generic.List[object]]::new()
        $script:stderrLines = [System.Collections.Generic.List[string]]::new()
        $script:infoLines = [System.Collections.Generic.List[string]]::new()
        $script:remoteLines = @()
        $script:lsRemoteExitCode = 0
        $script:headExitCode = 0
        $script:localExtSha = $null
        $script:runResults = @{}

        Mock -CommandName Test-Path -MockWith { param($LiteralPath) $null = $LiteralPath; return $true }
        Mock -CommandName Get-NpmVersion -MockWith {
            param([string]$ManifestPath)
            if ($ManifestPath -match 'mcp-server') { return '0.0.2' }
            return '0.0.3'
        }
        Mock -CommandName Invoke-GitExe -MockWith {
            param([string[]]$GitArgs)
            $script:gitCalls.Add($GitArgs)
            switch ($GitArgs[0]) {
                'ls-remote' { return @{ Output = @($script:remoteLines); ExitCode = $script:lsRemoteExitCode } }
                'rev-parse' {
                    if ($GitArgs[1] -eq 'HEAD') { return @{ Output = @($script:headSha); ExitCode = $script:headExitCode } }
                    if ($null -ne $script:localExtSha) { return @{ Output = @($script:localExtSha); ExitCode = 0 } }
                    return @{ Output = @(); ExitCode = 1 }
                }
                default { return @{ Output = @(); ExitCode = 0 } }
            }
        }
        # Not listed on npm unless a case says otherwise.
        Mock -CommandName Invoke-NpmExe -MockWith {
            param([string[]]$NpmArgs)
            $null = $NpmArgs
            return @{ Output = @('npm error code E404'); ExitCode = 1 }
        }
        Mock -CommandName Invoke-GhExe -MockWith { param([string[]]$GhArgs) $null = $GhArgs; return @{ Output = @('[]'); ExitCode = 0 } }
        Mock -CommandName Invoke-Sleep -MockWith { param([int]$Seconds) $null = $Seconds }
        Mock -CommandName Wait-ForWorkflowRun -MockWith {
            param([string]$TagName, [string]$WorkflowFileName, [int]$IntervalSeconds, [int]$MaxAttempts)
            $null = $WorkflowFileName, $IntervalSeconds, $MaxAttempts
            if ($script:runResults.ContainsKey($TagName)) { return $script:runResults[$TagName] }
            return "https://github.example/synthetic/actions/runs/$TagName"
        }
        Mock -CommandName Write-StderrLine -MockWith { param([string]$Message) $script:stderrLines.Add($Message) }
        Mock -CommandName Write-Information -MockWith { param($MessageData) $script:infoLines.Add([string]$MessageData) }
    }

    Context "ls-remote output parsing" {
        It "maps an annotated tag to the commit of its peeled line" {
            $map = ConvertFrom-LsRemoteTagOutput -Lines @("$($script:tagObjectSha)`trefs/tags/v0.0.3", "$($script:headSha)`trefs/tags/v0.0.3^{}")
            $map['v0.0.3'] | Should -Be $script:headSha
            $map.Count | Should -Be 1
        }

        It "maps a lightweight tag to the commit of its direct line" {
            $map = ConvertFrom-LsRemoteTagOutput -Lines @("$($script:otherSha)`trefs/tags/mcp-server-v0.0.2")
            $map['mcp-server-v0.0.2'] | Should -Be $script:otherSha
            $map.Count | Should -Be 1
        }

        It "skips blank lines and lines that are not tag references" {
            $map = ConvertFrom-LsRemoteTagOutput -Lines @('', "$($script:otherSha)`trefs/heads/main", 'From origin', "$($script:headSha)`trefs/tags/v0.0.3")
            $map['v0.0.3'] | Should -Be $script:headSha
            $map.Count | Should -Be 1
        }

        It "returns an empty map for empty ls-remote output" {
            (ConvertFrom-LsRemoteTagOutput -Lines @()).Count | Should -Be 0
            (ConvertFrom-LsRemoteTagOutput -Lines $null).Count | Should -Be 0
        }
    }

    Context "remote state reads" {
        It "requests the direct and peeled ref patterns of both release tags from ls-remote" {
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Out-Null
            $lsRemoteCalls = @($script:gitCalls | Where-Object { $_[0] -eq 'ls-remote' })
            $lsRemoteCalls.Count | Should -Be 1
            $lsRemoteArgs = @($lsRemoteCalls[0])
            $lsRemoteArgs | Should -Contain "refs/tags/$($script:mcpTag)"
            $lsRemoteArgs | Should -Contain "refs/tags/$($script:mcpTag)^{}"
            $lsRemoteArgs | Should -Contain "refs/tags/$($script:extTag)"
            $lsRemoteArgs | Should -Contain "refs/tags/$($script:extTag)^{}"
        }

        It "returns 1 without creating or pushing a tag when ls-remote fails" {
            $script:lsRemoteExitCode = 128
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 1
            @(Get-TagCreateLine).Count | Should -Be 0
            @(Get-PushLine).Count | Should -Be 0
        }

        It "returns 1 without creating or pushing a tag when rev-parse HEAD fails" {
            $script:headExitCode = 128
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 1
            @(Get-TagCreateLine).Count | Should -Be 0
            @(Get-PushLine).Count | Should -Be 0
        }
    }

    Context "abort cases" {
        It "aborts with RELEASE_ALREADY_TAGGED when the extension tag is already on origin" {
            $script:remoteLines = @("$($script:headSha)`trefs/tags/$($script:mcpTag)", "$($script:headSha)`trefs/tags/$($script:extTag)")
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 1
            @($script:stderrLines | Where-Object { $_ -like 'RELEASE_ALREADY_TAGGED:*' }).Count | Should -Be 1
            @(Get-TagCreateLine).Count | Should -Be 0
            @(Get-PushLine).Count | Should -Be 0
            Should -Invoke -CommandName Invoke-NpmExe -Times 0 -Exactly
        }

        It "aborts with MCP_TAG_COMMIT_MISMATCH naming both commits when the mcp-server tag is at another commit" {
            $script:remoteLines = @("$($script:otherSha)`trefs/tags/$($script:mcpTag)")
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 1
            $mismatch = @($script:stderrLines | Where-Object { $_ -like 'MCP_TAG_COMMIT_MISMATCH:*' })
            $mismatch.Count | Should -Be 1
            $mismatch[0] | Should -Match $script:otherSha
            $mismatch[0] | Should -Match $script:headSha
            @(Get-PushLine).Count | Should -Be 0
        }
    }

    Context "resume path" {
        BeforeEach {
            $script:remoteLines = @("$($script:tagObjectSha)`trefs/tags/$($script:mcpTag)", "$($script:headSha)`trefs/tags/$($script:mcpTag)^{}")
        }

        It "pushes only the extension tag and skips the registry pre-check" {
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 0
            $pushLines = @(Get-PushLine)
            $pushLines.Count | Should -Be 1
            $pushLines[0] | Should -Be 'push origin v0.0.3'
            @(Get-TagCreateLine | Where-Object { $_ -match '^tag -a v0\.0\.3 ' }).Count | Should -Be 1
            Should -Invoke -CommandName Invoke-NpmExe -Times 0 -Exactly
        }

        It "reuses a local extension tag at HEAD without creating it" {
            $script:localExtSha = $script:headSha
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 0
            @(Get-TagCreateLine).Count | Should -Be 0
            @(Get-PushLine) | Should -Be @('push origin v0.0.3')
        }

        It "aborts without pushing when the local extension tag points at another commit" {
            $script:localExtSha = $script:otherSha
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 1
            @(Get-PushLine).Count | Should -Be 0
            @(Get-TagCreateLine).Count | Should -Be 0
        }

        It "prints the run URL of the pushed extension tag" {
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 0
            Should -Invoke -CommandName Wait-ForWorkflowRun -Times 1 -Exactly -ParameterFilter { $TagName -eq 'v0.0.3' -and $WorkflowFileName -eq 'publish-extension.yml' }
            @($script:infoLines | Where-Object { $_ -match [regex]::Escape('https://github.example/synthetic/actions/runs/v0.0.3') }).Count | Should -Be 1
        }

        It "returns 1 with RUN_NOT_FOUND when the resumed extension run is not found" {
            $script:runResults['v0.0.3'] = 'NO_RUN'
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 1
            @($script:stderrLines | Where-Object { $_ -like 'RUN_NOT_FOUND: v0.0.3 publish-extension.yml*' }).Count | Should -Be 1
        }
    }

    Context "fresh path run confirmation" {
        It "pushes both tags and returns 1 with RUN_NOT_FOUND when only the mcp-server run is missing" {
            $script:runResults[$script:mcpTag] = 'NO_RUN'
            Invoke-ReleaseTagPushGuarded -ConfirmToken 'yes' -RepoRoot '/repo' | Should -Be 1
            @(Get-PushLine) | Should -Be @('push origin mcp-server-v0.0.2', 'push origin v0.0.3')
            @($script:stderrLines | Where-Object { $_ -like 'RUN_NOT_FOUND: mcp-server-v0.0.2 publish-mcp-npm.yml*' }).Count | Should -Be 1
            Should -Invoke -CommandName Wait-ForWorkflowRun -Times 1 -Exactly -ParameterFilter { $TagName -eq 'v0.0.3' -and $WorkflowFileName -eq 'publish-extension.yml' }
        }
    }
}
