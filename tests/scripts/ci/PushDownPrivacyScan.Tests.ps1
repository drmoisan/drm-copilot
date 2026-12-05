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

    # Render a text as its UTF-16 code units in hexadecimal. String comparison in PowerShell and in
    # Should -BeExactly is culture-aware and treats canonically equivalent texts as equal, so the
    # normalization cases compare these renderings instead (issue #1272).
    function Get-TestCodeUnitText {
        param([AllowEmptyString()][string] $Text)
        ($Text.ToCharArray() | ForEach-Object { ([int]$_).ToString('X4') }) -join ' '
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
            $entry['flags'] | Should -BeExactly '' -Because "$($entry['id']) uses no flag, so no runtime case data applies"
            [string]::IsNullOrWhiteSpace($entry['description']) | Should -BeFalse
        }

        # The PD2 and PD3 path segment class excludes exactly the PD5 trim set, never the runtime \s
        # set (issue #1272): every BMP code unit except / is probed in the segment position.
        $trimSet = @(
            0x0009, 0x000A, 0x000B, 0x000C, 0x000D, 0x0020, 0x0085, 0x00A0, 0x1680,
            0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008, 0x2009, 0x200A,
            0x2028, 0x2029, 0x202F, 0x205F, 0x3000, 0xFEFF
        )
        foreach ($probe in @(@{ Id = 'PD2'; Prefix = '/Users/a' }, @{ Id = 'PD3'; Prefix = '/home/a' })) {
            $entry = @($script:Document['patterns'] | Where-Object { $_['id'] -eq $probe.Id })[0]
            $regex = [regex]::new([string]$entry['source'], [System.Text.RegularExpressions.RegexOptions]::CultureInvariant)
            $excluded = [System.Collections.Generic.List[int]]::new()
            for ($unit = 0; $unit -le 0xFFFF; $unit++) {
                if ($unit -ne 0x2F -and -not $regex.IsMatch($probe.Prefix + [string][char]$unit + 'x/')) {
                    $excluded.Add($unit)
                }
            }
            ($excluded -join ',') | Should -BeExactly ($trimSet -join ',') -Because "the $($probe.Id) segment class excludes exactly the PD5 trim set"
        }
    }

    It 'declares PD5 as the git-user-name kind with no source' {
        $pd5 = @($script:Document['patterns'] | Where-Object { $_['id'] -eq 'PD5' })[0]
        $pd5['kind'] | Should -Be 'git-user-name'
        $pd5.ContainsKey('source') | Should -BeFalse
    }

    It 'declares the PD5 normalization' {
        $pd5 = @($script:Document['patterns'] | Where-Object { $_['id'] -eq 'PD5' })[0]
        $normalization = [string]$pd5['normalization']
        [string]::IsNullOrWhiteSpace($normalization) | Should -BeFalse
        $normalization.Contains('NFC') | Should -BeTrue -Because 'the normalization names Unicode NFC'
        $normalization.Contains('U+0130') | Should -BeTrue -Because 'the normalization names the U+0130 override'
        $normalization.Contains('U+FFFE') | Should -BeTrue -Because 'the normalization names the U+FFFE NFC skip'
        $normalization.Contains('push-down-privacy-lowercase.json') | Should -BeTrue -Because 'the normalization names the pinned data file'
        $normalization.Contains('push-down-privacy-nfc-skip.json') | Should -BeTrue -Because 'the normalization names the pinned NFC skip data file'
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
        $findings = Find-PushDownPrivacyFinding -Text $Text -RelativePath 'vectors/sample.md' -GitUserName $GitUserName -Pattern $script:Pattern -ErrorAction Stop

        # Assert
        (@($findings | ForEach-Object { $_.PatternId }) -join ',') | Should -BeExactly (@($Expected) -join ',')
    }
}

Describe 'ConvertTo-PushDownPrivacyComparableText' {
    It 'ConvertTo-PushDownPrivacyComparableText returns the expected output for normalization vector <Name>' -ForEach $script:NormalizationCase {
        # Act
        $actual = ConvertTo-PushDownPrivacyComparableText -Text $Source -ErrorAction Stop

        # Assert: code units, because a culture-aware comparison equates canonically equivalent texts.
        (Get-TestCodeUnitText -Text $actual) | Should -BeExactly (Get-TestCodeUnitText -Text $ExpectedText)
    }

    It 'normalizes the B-witness vectors as the shared corpus expects' {
        # Arrange: the b-witness vectors hold compositions and combining-class orderings assigned at or
        # just below the baseline Unicode version B of push-down-privacy-nfc-skip.json, so a runtime
        # whose normalization data is older than B fails this case (issue #1272).
        $corpus = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'tests/fixtures/push-down-privacy/vectors.json') -Raw | ConvertFrom-Json -AsHashtable
        $witness = @($corpus['normalization_vectors'] | Where-Object { $_['name'] -like 'b-witness-*' })
        @($witness | Where-Object { $_['name'] -like 'b-witness-composition-*' }).Count | Should -BeGreaterThan 0
        @($witness | Where-Object { $_['name'] -like 'b-witness-reorder-*' }).Count | Should -BeGreaterThan 0

        # Act
        $mismatch = @(foreach ($vector in $witness) {
                $actual = ConvertTo-PushDownPrivacyComparableText -Text ([string]$vector['input']) -ErrorAction Stop
                if ((Get-TestCodeUnitText -Text $actual) -cne (Get-TestCodeUnitText -Text ([string]$vector['expected']))) {
                    "$($vector['name']) gave $(Get-TestCodeUnitText -Text $actual)"
                }
            })

        # Assert
        ($mismatch -join '; ') | Should -BeExactly '' -Because 'the runtime normalization data must be at the baseline Unicode version B or later'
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

    It 'normalizes text holding U+FFFE without an error record' {
        # Arrange: A, a combining diaeresis, and U+FFFE; NFC is skipped for this text.
        $text = 'A' + [string][char]0x0308 + [string][char]0xFFFE

        # Act
        $actual = ConvertTo-PushDownPrivacyComparableText -Text $text -ErrorAction Stop

        # Assert
        $actual | Should -BeExactly ('a' + [string][char]0x0308 + [string][char]0xFFFE)
    }

    It 'lowers without runtime case data' {
        # Arrange
        $moduleText = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'scripts/ci/PushDownPrivacyScan.psm1') -Raw

        # Assert
        $moduleText.Contains('ToLowerInvariant') | Should -BeFalse -Because 'the lowering reads the pinned data file only'
    }
}

Describe 'ConvertFrom-PushDownPrivacyLowercaseData' {
    BeforeAll {
        $script:LowercaseDataText = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'extensions/drm-copilot/src/lib/push-down/push-down-privacy-lowercase.json') -Raw

        function Get-LowercaseDataText {
            param([string] $Mappings = '{"00C0":"00E0"}', [string] $Schema = '1', [string] $Version = '"17.0"', [string] $Generator = '"g.ts"')
            '{"schema_version":' + $Schema + ',"description":"d","unicode_version":' + $Version + ',"generator":' + $Generator + ',"mappings":' + $Mappings + '}'
        }
    }

    It 'returns a dictionary of integers for a valid document' {
        # Act
        $map = ConvertFrom-PushDownPrivacyLowercaseData -Text (Get-LowercaseDataText -Mappings '{"00C0":"00E0","10400":"10428"}')

        # Assert
        $map.Count | Should -Be 2
        $map[0x00C0] | Should -Be 0x00E0
        $map[0x10400] | Should -Be 0x10428
    }

    It 'rejects <Label>' -ForEach @(
        @{ Label = 'a non-object document'; Text = '[1]' }
        @{ Label = 'schema_version 2'; Text = 'schema:2' }
        @{ Label = 'a string schema_version'; Text = 'schema:"1"' }
        @{ Label = 'an empty unicode_version'; Text = 'version:""' }
        @{ Label = 'a non-string generator'; Text = 'generator:5' }
        @{ Label = 'an empty mappings object'; Text = 'mappings:{}' }
        @{ Label = 'an array mappings value'; Text = 'mappings:[]' }
        @{ Label = 'a lowercase key'; Text = 'mappings:{"00c0":"00E0"}' }
        @{ Label = 'a three-digit key'; Text = 'mappings:{"0C0":"00E0"}' }
        @{ Label = 'a non-string value'; Text = 'mappings:{"00C0":224}' }
        @{ Label = 'a key above U+10FFFF'; Text = 'mappings:{"110000":"00E0"}' }
        @{ Label = 'a surrogate key'; Text = 'mappings:{"D800":"00E0"}' }
        @{ Label = 'a surrogate value'; Text = 'mappings:{"00C0":"DC00"}' }
        @{ Label = 'a key at U+007F'; Text = 'mappings:{"007F":"00E0"}' }
        @{ Label = 'a value equal to its key'; Text = 'mappings:{"00C0":"00C0"}' }
        @{ Label = 'a key with a trailing line feed'; Text = 'mappings:{"00C0\n":"00E0"}' }
    ) {
        # Arrange: Text is a raw document or one field override of the valid document.
        $document = switch -Regex ($Text) {
            '^schema:(.*)$' { Get-LowercaseDataText -Schema $Matches[1] }
            '^version:(.*)$' { Get-LowercaseDataText -Version $Matches[1] }
            '^generator:(.*)$' { Get-LowercaseDataText -Generator $Matches[1] }
            '^mappings:(.*)$' { Get-LowercaseDataText -Mappings $Matches[1] }
            default { $Text }
        }

        # Act and Assert
        { ConvertFrom-PushDownPrivacyLowercaseData -Text $document } | Should -Throw 'push-down privacy lowercase data:*'
    }

    It 'pins the lowercase data to Unicode 17.0' {
        # Arrange
        $document = $script:LowercaseDataText | ConvertFrom-Json -AsHashtable

        # Act
        $map = ConvertFrom-PushDownPrivacyLowercaseData -Text $script:LowercaseDataText

        # Assert
        $document['unicode_version'] | Should -BeExactly '17.0'
        $map[0x1C89] | Should -Be 0x1C8A
        $map[0x10D50] | Should -Be 0x10D70
        $map.ContainsKey(0x0130) | Should -BeFalse -Because 'U+0130 is handled by the override'
        @($map.Keys | Where-Object { $_ -le 0x7F }).Count | Should -Be 0
    }
}

Describe 'ConvertFrom-PushDownPrivacyNfcSkipData' {
    BeforeAll {
        $script:NfcSkipDataText = Get-Content -LiteralPath (Join-Path $script:RepoRoot 'extensions/drm-copilot/src/lib/push-down/push-down-privacy-nfc-skip.json') -Raw

        function Get-NfcSkipDataText {
            param([hashtable] $Override = @{})
            $document = [ordered]@{
                schema_version = 1; description = 'synthetic'; unicode_version = '17.0'; baseline_unicode_version = '14.0'
                generator = 'synthetic-generator.ts'; age_source = 'synthetic-age.txt'; age_source_sha256 = '0123456789abcdef' * 4
                ranges = @('0378-0379', '105C9-105D2')
            }
            foreach ($key in $Override.Keys) { $document[$key] = $Override[$key] }
            ConvertTo-Json -InputObject $document -Compress -Depth 5
        }

        function Test-NfcSkipRangeHold {
            param([object[]] $Range, [int] $CodePoint)
            @($Range | Where-Object { $CodePoint -ge $_[0] -and $CodePoint -le $_[1] }).Count -gt 0
        }
    }

    It 'returns ranges for a valid document' {
        # Act
        $ranges = ConvertFrom-PushDownPrivacyNfcSkipData -Text (Get-NfcSkipDataText)

        # Assert
        $ranges.Count | Should -Be 2
        $ranges[0][0] | Should -Be 0x0378
        $ranges[0][1] | Should -Be 0x0379
        $ranges[1][0] | Should -Be 0x105C9
        $ranges[1][1] | Should -Be 0x105D2
    }

    It 'rejects <Label>' -ForEach @(
        @{ Label = 'a non-object document'; Raw = '[1]'; Override = @{} }
        @{ Label = 'schema_version 2'; Override = @{ schema_version = 2 } }
        @{ Label = 'an empty description'; Override = @{ description = '' } }
        @{ Label = 'an empty unicode_version'; Override = @{ unicode_version = '' } }
        @{ Label = 'a malformed baseline_unicode_version'; Override = @{ baseline_unicode_version = '14' } }
        @{ Label = 'an empty generator'; Override = @{ generator = '' } }
        @{ Label = 'an empty age_source'; Override = @{ age_source = '' } }
        @{ Label = 'an uppercase age_source_sha256'; Override = @{ age_source_sha256 = '0123456789ABCDEF' * 4 } }
        @{ Label = 'a short age_source_sha256'; Override = @{ age_source_sha256 = ('0123456789abcdef' * 4).Substring(1) } }
        @{ Label = 'an empty ranges array'; Override = @{ ranges = @() } }
        @{ Label = 'a non-string range'; Override = @{ ranges = @(888) } }
        @{ Label = 'a lowercase range'; Override = @{ ranges = @('0378-037a') } }
        @{ Label = 'a three-digit range'; Override = @{ ranges = @('378-0379') } }
        @{ Label = 'a range with a trailing line feed'; Override = @{ ranges = @("0378-0379`n") } }
        @{ Label = 'a range start above its end'; Override = @{ ranges = @('0379-0378') } }
        @{ Label = 'a range end above U+10FFFF'; Override = @{ ranges = @('10FFFF-110000') } }
        @{ Label = 'a range touching the surrogates'; Override = @{ ranges = @('D7FF-D800') } }
        @{ Label = 'ranges out of order'; Override = @{ ranges = @('105C9-105D2', '0378-0379') } }
        @{ Label = 'adjacent ranges left unmerged'; Override = @{ ranges = @('0378-0379', '037A-037A') } }
    ) {
        # Arrange: Raw is a raw document; otherwise Override replaces fields of the valid document.
        $document = if ($_.ContainsKey('Raw')) { $Raw } else { Get-NfcSkipDataText -Override $Override }

        # Act and Assert
        { ConvertFrom-PushDownPrivacyNfcSkipData -Text $document } | Should -Throw 'push-down privacy NFC skip data:*'
    }

    It 'pins the NFC skip data facts' {
        # Arrange
        $document = $script:NfcSkipDataText | ConvertFrom-Json -AsHashtable

        # Act
        $ranges = ConvertFrom-PushDownPrivacyNfcSkipData -Text $script:NfcSkipDataText

        # Assert: facts of the committed file only, never of the running runtime.
        $document['unicode_version'] | Should -BeExactly '17.0'
        $missing = @(0x105C9, 0x105D2, 0x16D67, 0x16D68, 0x0897, 0x0378, 0xFFFE | Where-Object { -not (Test-NfcSkipRangeHold -Range $ranges -CodePoint $_) })
        $missing.Count | Should -Be 0 -Because 'the P1-T5 inclusions are in the skip set'
        $held = @(0x0041, 0x0061, 0x00E4, 0x0308, 0x0323 | Where-Object { Test-NfcSkipRangeHold -Range $ranges -CodePoint $_ })
        $held.Count | Should -Be 0 -Because 'the P1-T5 exclusions are outside the skip set'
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
