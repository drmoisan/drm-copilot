#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Unit tests for scripts/ci/PushDownPrivacyScan.psm1 (issue #1270).

.DESCRIPTION
    Covers the schema of config/push-down-privacy-patterns.json, every vector and every
    normalization vector of the shared corpus tests/fixtures/push-down-privacy/vectors.json (also run
    by the Jest guard test; issue #1272 added the PD5 normalization vectors), the shape of a
    finding, pattern-file parse failures, and the payload file enumeration through its in-memory
    listing seam. The tests read two tracked repository files and write nothing.
#>

BeforeDiscovery {
    $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    $vectorText = Get-Content -LiteralPath (Join-Path $repoRoot 'tests/fixtures/push-down-privacy/vectors.json') -Raw
    $vectorDocument = $vectorText | ConvertFrom-Json -AsHashtable
    $script:VectorCase = @($vectorDocument['vectors'] | ForEach-Object {
            @{ Name = $_['name']; Text = $_['text']; GitUserName = $_['gitUserName']; Expected = @($_['expected_ids']) }
        })
    # The key for the JSON input field is Source, because $input is a PowerShell automatic variable.
    $script:NormalizationCase = @($vectorDocument['normalization_vectors'] | ForEach-Object {
            @{ Name = $_['name']; Source = [string]$_['input']; ExpectedText = [string]$_['expected'] }
        })
}

BeforeAll {
    $script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
    Import-Module -Name (Join-Path $script:RepoRoot 'scripts/ci/PushDownPrivacyScan.psm1') -Force -ErrorAction Stop
    $script:PatternText = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'config/push-down-privacy-patterns.json') -Raw
    $script:Pattern = ConvertFrom-PushDownPrivacyPatternText -Text $script:PatternText

    function Get-TestListingItem {
        param([string] $Name, [bool] $IsDirectory)
        [pscustomobject]@{ Name = $Name; PSIsContainer = $IsDirectory }
    }
}

AfterAll {
    Remove-Module -Name PushDownPrivacyScan -Force -ErrorAction SilentlyContinue
}

Describe 'config/push-down-privacy-patterns.json schema' {
    BeforeAll {
        $script:Document = $script:PatternText | ConvertFrom-Json -AsHashtable
    }

    It 'declares schema_version 1' {
        $script:Document['schema_version'] | Should -Be 1
    }

    It 'declares ids PD1 to PD5 in order' {
        @($script:Document['patterns'] | ForEach-Object { $_['id'] }) | Should -Be @('PD1', 'PD2', 'PD3', 'PD4', 'PD5')
    }

    It 'declares PD1 to PD4 as regex patterns with a source and flags' {
        foreach ($entry in @($script:Document['patterns'] | Select-Object -First 4)) {
            $entry['kind'] | Should -Be 'regex' -Because "$($entry['id']) is a regex rule"
            [string]::IsNullOrEmpty($entry['source']) | Should -BeFalse -Because "$($entry['id']) needs a source"
            $entry.ContainsKey('flags') | Should -BeTrue -Because "$($entry['id']) needs flags"
            [string]::IsNullOrWhiteSpace($entry['description']) | Should -BeFalse
        }
    }

    It 'declares PD5 as the git-user-name kind with no source' {
        $pd5 = @($script:Document['patterns'])[4]
        $pd5['kind'] | Should -Be 'git-user-name'
        $pd5.ContainsKey('source') | Should -BeFalse
    }

    It 'declares the PD5 normalization' {
        $normalization = [string](@($script:Document['patterns'])[4]['normalization'])
        [string]::IsNullOrWhiteSpace($normalization) | Should -BeFalse
        $normalization.Contains('NFC') | Should -BeTrue -Because 'the normalization names Unicode NFC'
        $normalization.Contains('U+0130') | Should -BeTrue -Because 'the normalization names the U+0130 override'
    }

    It 'declares exactly one allow rule: PD4 noreply with a reason' {
        $allow = @($script:Document['allow'])
        $allow.Count | Should -Be 1
        $allow[0]['pattern_id'] | Should -Be 'PD4'
        $allow[0]['rule'] | Should -Be 'noreply'
        [string]::IsNullOrWhiteSpace($allow[0]['reason']) | Should -BeFalse
    }

    It 'does not match any of its own source texts' {
        $findings = Find-PushDownPrivacyFinding -Text $script:PatternText -RelativePath 'config/push-down-privacy-patterns.json' -GitUserName '' -Pattern $script:Pattern
        $findings.Count | Should -Be 0
    }
}

Describe 'Find-PushDownPrivacyFinding over the shared vector corpus' {
    It 'returns the expected pattern ids for vector <Name>' -ForEach $script:VectorCase {
        # Act
        $findings = Find-PushDownPrivacyFinding -Text $Text -RelativePath 'vectors/sample.md' -GitUserName $GitUserName -Pattern $script:Pattern

        # Assert
        (@($findings | ForEach-Object { $_.PatternId }) -join ',') | Should -BeExactly (@($Expected) -join ',')
    }
}

Describe 'ConvertTo-PushDownPrivacyComparableText' {
    It 'ConvertTo-PushDownPrivacyComparableText returns the expected output for normalization vector <Name>' -ForEach $script:NormalizationCase {
        # Act
        $actual = ConvertTo-PushDownPrivacyComparableText -Text $Source

        # Assert
        $actual | Should -BeExactly $ExpectedText
    }

    It 'passes an unpaired surrogate through and leaves the text uncomposed' {
        # Arrange: an unpaired high surrogate, then a and a combining diaeresis.
        $text = [string][char]0xD800 + 'a' + [string][char]0x0308

        # Act
        $actual = ConvertTo-PushDownPrivacyComparableText -Text $text

        # Assert
        $actual.Length | Should -Be 3
        [int]$actual[0] | Should -Be 0xD800
        [int]$actual[1] | Should -Be 0x0061
        [int]$actual[2] | Should -Be 0x0308
    }
}

Describe 'Find-PushDownPrivacyFinding finding shape' {
    It 'returns objects with exactly RelativePath and PatternId and never the matched text' {
        # Arrange
        $text = 'see C:/Users/example/repos and someone@example.invalid'

        # Act
        $findings = Find-PushDownPrivacyFinding -Text $text -RelativePath 'a/b.md' -GitUserName $null -Pattern $script:Pattern

        # Assert
        $findings.Count | Should -Be 3
        foreach ($finding in $findings) {
            @($finding.PSObject.Properties.Name) | Should -Be @('RelativePath', 'PatternId')
            $finding.RelativePath | Should -Be 'a/b.md'
            ($finding | ConvertTo-Json -Compress) | Should -Not -Match 'example'
        }
    }

    It 'skips PD5 for a null user name' {
        $findings = Find-PushDownPrivacyFinding -Text 'Example Author' -RelativePath 'x.md' -GitUserName $null -Pattern $script:Pattern
        $findings.Count | Should -Be 0
    }

    It 'returns no finding for empty text' {
        $findings = Find-PushDownPrivacyFinding -Text '' -RelativePath 'x.md' -GitUserName 'Example Author' -Pattern $script:Pattern
        $findings.Count | Should -Be 0
    }
}

Describe 'ConvertFrom-PushDownPrivacyPatternText' {
    It 'rejects a schema_version other than 1' {
        { ConvertFrom-PushDownPrivacyPatternText -Text '{"schema_version":2,"patterns":[],"allow":[]}' } | Should -Throw '*schema_version must be 1*'
    }

    It 'rejects an unknown allow rule without naming a value' {
        { ConvertFrom-PushDownPrivacyPatternText -Text '{"schema_version":1,"patterns":[],"allow":[{"pattern_id":"PD4","rule":"other","reason":"r"}]}' } | Should -Throw '*unknown allow rule*'
    }

    It 'rejects an unknown pattern kind' {
        { ConvertFrom-PushDownPrivacyPatternText -Text '{"schema_version":1,"patterns":[{"id":"PDX","kind":"glob"}],"allow":[]}' } | Should -Throw "*'PDX' has unknown kind*"
    }

    It 'honors the i flag as a case-insensitive match' {
        # Arrange
        $pattern = ConvertFrom-PushDownPrivacyPatternText -Text '{"schema_version":1,"patterns":[{"id":"PDI","kind":"regex","source":"secret","flags":"i","description":"d"}],"allow":[]}'

        # Act
        $findings = Find-PushDownPrivacyFinding -Text 'A SECRET value' -RelativePath 'x.md' -GitUserName '' -Pattern $pattern

        # Assert
        @($findings | ForEach-Object { $_.PatternId }) | Should -Be @('PDI')
    }

    It 'marks only PD4 as carrying the noreply allow rule' {
        @($script:Pattern | Where-Object { $_.AllowNoreply } | ForEach-Object { $_.Id }) | Should -Be @('PD4')
    }
}

Describe 'Test-PushDownPrivacyNoreplyAddress' {
    It 'accepts noreply in the local part and the domain, ignoring case' {
        Test-PushDownPrivacyNoreplyAddress -Address 'NoReply@example.invalid' | Should -BeTrue
        Test-PushDownPrivacyNoreplyAddress -Address 'someone@users.noreply.example.invalid' | Should -BeTrue
    }

    It 'rejects an address without noreply' {
        Test-PushDownPrivacyNoreplyAddress -Address 'someone@example.invalid' | Should -BeFalse
    }
}

Describe 'Get-PushDownPrivacyFileList' {
    It 'walks nested directories, includes dot-entries, and returns sorted forward-slash paths' {
        # Arrange
        $listing = @{
            'root/a'                = @((Get-TestListingItem -Name '.claude' -IsDirectory $true), (Get-TestListingItem -Name 'z.md' -IsDirectory $false))
            'root/a/.claude'        = @((Get-TestListingItem -Name 'settings.json' -IsDirectory $false), (Get-TestListingItem -Name 'skills' -IsDirectory $true))
            'root/a/.claude/skills' = @((Get-TestListingItem -Name '.keep' -IsDirectory $false))
            'root/b'                = @((Get-TestListingItem -Name 'b.txt' -IsDirectory $false))
        }
        $seam = {
            param([string] $Path)
            $key = $Path.Replace('\', '/').Substring($Path.Replace('\', '/').IndexOf('root/'))
            $listing[$key]
        }.GetNewClosure()

        # Act
        $files = Get-PushDownPrivacyFileList -Root 'repo' -RelativeRoot @('root/a/', 'root/b') -ListChildItem $seam

        # Assert
        $files | Should -Be @('root/a/.claude/settings.json', 'root/a/.claude/skills/.keep', 'root/a/z.md', 'root/b/b.txt')
    }

    It 'returns an empty array for an empty root' {
        $files = Get-PushDownPrivacyFileList -Root 'repo' -RelativeRoot @('empty') -ListChildItem { param([string] $Path) [void]$Path; @() }
        $files.Count | Should -Be 0
    }
}
