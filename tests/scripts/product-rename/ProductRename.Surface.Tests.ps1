Set-StrictMode -Version Latest

# Unit suite for scripts/product-rename/ProductRename.Surface.psm1 (issue #1250).
#
# The committed-data cases read scripts/product-rename/rename-surfaces.json and assert rules and supersets
# only (spec rule R3), so later surface children that edit their own rows leave them passing. Every other
# case builds its surface data from the in-memory spec-table fixture ProductRename.SpecTables.ps1 (rule R4).

BeforeDiscovery {
    $script:SurfaceRows = @('tool', 'runbook', 'extension', 'harness', 'python', 'push-down', 'release', 'residual' | ForEach-Object { @{ Name = $_; Expected = ($_ -ceq 'extension') } })
    $script:FolderForms = @('extensions/drm-copilot', 'extensions\drm-copilot', 'extensions\\drm-copilot', '"extensions","drm-copilot"', '"extensions", "drm-copilot"', "'extensions','drm-copilot'", "'extensions', 'drm-copilot'" | ForEach-Object { @{ Form = $_ } })
    $script:ExclusionGlobs = @('.dev/completed/**', '.dev/archive/**', '.dev/potential/promoted/**', '.dev/epics/drm-harness-rename/**', '.dev/active/*/evidence/**', 'extensions/*/src/legacy-identity/**', 'extensions/*/test/legacy-identity/**', 'extensions/*/src/lib/push-down/legacy-name-mapping.ts', 'extensions/*/test/lib/push-down/legacy-name-mapping.test.ts', 'docs/drm-harness-rename-runbook.md', 'extensions/*/CHANGELOG.md' | ForEach-Object { @{ Glob = $_ } })
    $script:X6Rows = @(
        @{ Path = 'tests/scripts/workflows/CiWorkflow.Tests.ps1'; Surface = 'residual' }
        @{ Path = '.github/workflows/ci.yml'; Surface = 'residual' }
        @{ Path = 'tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1'; Surface = 'release' }
        @{ Path = 'scripts/dev_tools/push_down_claude_gitignore_merge.py'; Surface = 'push-down' }
        @{ Path = 'scripts/dev_tools/orchestration_handoff_contract_support.py'; Surface = 'harness' }
        @{ Path = 'tests/schemas/discovery/test_v1_fixtures.py'; Surface = 'python' }
        @{ Path = '.dev/engineering/legacy-discovery-and-parity/cli-reference.md'; Surface = 'extension' }
    )
    $script:X4Paths = @('extensions/drm-copilot/src/legacy-identity/a.ts', 'extensions/drm-harness/test/legacy-identity/a.test.ts', 'extensions/drm-copilot/src/lib/push-down/legacy-name-mapping.ts', 'extensions/drm-copilot/test/lib/push-down/legacy-name-mapping.test.ts', 'docs/drm-harness-rename-runbook.md', '.dev/active/0999-x/evidence/a.md' | ForEach-Object { @{ Path = $_ } })
}

BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'ProductRename.SpecTables.ps1')
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/ProductRename.Mapping.psm1') -Force -ErrorAction Stop
    Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename/ProductRename.Surface.psm1') -Force -ErrorAction Stop
    $script:Spec = Get-ProductRenameSpecData
    $script:Utf8 = [System.Text.UTF8Encoding]::new($false)

    function Get-InvalidSurfaceRule {
        # Serialize an edited spec surface object, load it, and return the rule label of the named error.
        param([scriptblock] $Mutate)
        $object = Get-ProductRenameSpecSurfaceObject
        & $Mutate $object
        try {
            $null = ConvertFrom-ProductRenameSurfaceJson -JsonText (Get-ProductRenameSpecSurfaceJson -Object $object) -Mapping $script:Spec.Mapping
        } catch {
            $_.Exception.Message | Should -BeLike 'PRODUCT_RENAME_SURFACES_INVALID: *'
            return ($_.Exception.Message -split ': ')[1]
        }
        return 'NO_ERROR'
    }

    function Get-EditedConfig {
        param([scriptblock] $Mutate)
        $object = Get-ProductRenameSpecSurfaceObject
        & $Mutate $object
        return ConvertFrom-ProductRenameSurfaceJson -JsonText (Get-ProductRenameSpecSurfaceJson -Object $object) -Mapping $script:Spec.Mapping
    }

    function Get-FolderBinding {
        param([string] $Folder = '0123-x', [AllowNull()][object] $Text, [pscustomobject] $Config = $script:Spec.Config)
        $bytes = $null
        if ($null -ne $Text) { $bytes = $script:Utf8.GetBytes($Text) }
        return Get-ProductRenameFolderBinding -Config $Config -Folder $Folder -IssueBytes $bytes
    }
}

Describe 'Committed rename-surfaces.json (rule R3)' {
    BeforeAll {
        $root = Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename'
        $mapping = ConvertFrom-ProductRenameMappingJson -JsonText ([System.IO.File]::ReadAllText((Join-Path -Path $root -ChildPath 'rename-mapping.json')))
        $script:Committed = ConvertFrom-ProductRenameSurfaceJson -JsonText ([System.IO.File]::ReadAllText((Join-Path -Path $root -ChildPath 'rename-surfaces.json'))) -Mapping $mapping
    }

    It 'passes S1 to S6 with schema_version 1' {
        $script:Committed.SchemaVersion | Should -Be 1
    }

    It 'sets reference_follow_through on <Name> to <Expected>' -ForEach $script:SurfaceRows {
        (Get-ProductRenameSurfaceRow -Config $script:Committed -Name $Name).ReferenceFollowThrough | Should -Be $Expected
    }

    It 'lists the X-3 old-folder form <Form> among the extension reference_rewrites' -ForEach $script:FolderForms {
        $froms = @((Get-ProductRenameSurfaceRow -Config $script:Committed -Name 'extension').ReferenceRewrites | ForEach-Object { $_.From })
        $froms | Should -Contain $Form
    }

    It 'lists <Glob> in permanent_exclusions' -ForEach $script:ExclusionGlobs {
        $script:Committed.PermanentExclusions | Should -Contain $Glob
    }

    It 'holds the runbook path, the eight epic child slugs, the four lock globs, and the five .dev areas' {
        $script:Committed.RunbookPath | Should -BeExactly 'docs/drm-harness-rename-runbook.md'
        $expectedSlugs = @((Get-ProductRenameSpecSurfaceObject).epic_child_slugs)
        @($script:Committed.EpicChildSlugs | Sort-Object -Unique) | Should -Be @($expectedSlugs | Sort-Object -Unique)
        foreach ($glob in (Get-ProductRenameSpecSurfaceObject).lock_files) { $script:Committed.LockFiles | Should -Contain $glob }
        foreach ($area in (Get-ProductRenameSpecSurfaceObject).dev_areas_outside_d1a) { $script:Committed.DevAreasOutsideD1a | Should -Contain $area }
    }
}

Describe 'ConvertFrom-ProductRenameSurfaceJson rules (fixture)' {
    It 'loads the fixture' {
        $script:Spec.Config.Surfaces.Count | Should -Be 8
        @(Get-ProductRenameSurfaceName).Count | Should -Be 8
        @(Get-ProductRenameSurfaceName -MarkerAllowed) | Should -Not -Contain 'tool'
        Get-ProductRenameSurfaceRow -Config $script:Spec.Config -Name 'nope' | Should -BeNullOrEmpty
    }

    It 'names <Rule> for <Case>' -ForEach @(
        @{ Rule = 'S1'; Case = 'schema_version 2'; Edit = { param($o) $o.schema_version = 2 } }
        @{ Rule = 'S1'; Case = 'a missing name'; Edit = { param($o) $o.surfaces = @($o.surfaces | Where-Object { $_.name -cne 'release' }) } }
        @{ Rule = 'S1'; Case = 'a duplicate name'; Edit = { param($o) $o.surfaces = @($o.surfaces) + @($o.surfaces[6]) } }
        @{ Rule = 'S1'; Case = 'an extra name'; Edit = { param($o) $extra = Get-ProductRenameSpecSurfaceRow -Name 'docs' -Owner 'x' -Invocable $true -Include @('docs/**'); $o.surfaces = @($o.surfaces) + @($extra) } }
        @{ Rule = 'S1'; Case = 'surfaces not an array'; Edit = { param($o) $o.surfaces = 'none' } }
        @{ Rule = 'S1'; Case = 'a surface that is not an object'; Edit = { param($o) $o.surfaces = @($o.surfaces) + @('x') } }
        @{ Rule = 'S2'; Case = 'no fallback'; Edit = { param($o) $o.surfaces[7].fallback = $false } }
        @{ Rule = 'S2'; Case = 'two fallbacks'; Edit = { param($o) $o.surfaces[6].fallback = $true } }
        @{ Rule = 'S2'; Case = 'a fallback other than residual'; Edit = { param($o) $o.surfaces[7].fallback = $false; $o.surfaces[6].fallback = $true } }
        @{ Rule = 'S2'; Case = 'tool invocable'; Edit = { param($o) $o.surfaces[0].invocable = $true } }
        @{ Rule = 'S2'; Case = 'runbook invocable'; Edit = { param($o) $o.surfaces[1].invocable = $true } }
        @{ Rule = 'S3'; Case = 'an empty glob'; Edit = { param($o) $o.surfaces[6].include = [string[]]@('') } }
        @{ Rule = 'S3'; Case = 'a glob with a backslash'; Edit = { param($o) $o.surfaces[6].include = [string[]]@('docs\a.md') } }
        @{ Rule = 'S3'; Case = 'an absolute glob'; Edit = { param($o) $o.surfaces[6].exclude = [string[]]@('/docs/a.md') } }
        @{ Rule = 'S3'; Case = 'an include that is not an array'; Edit = { param($o) $o.surfaces[6].include = 'docs/**' } }
        @{ Rule = 'S3'; Case = 'an advisory without a path'; Edit = { param($o) $o.hash_coupled_advisories = @([ordered]@{ owner = 'python' }) } }
        @{ Rule = 'S3'; Case = 'an absolute lock glob'; Edit = { param($o) $o.lock_files = [string[]]@('/package-lock.json') } }
        @{ Rule = 'S4'; Case = 'a pair whose to is not the mapping of its from'; Edit = { param($o) $o.surfaces[4].reference_rewrites = @([ordered]@{ from = 'drm_copilot_discovery'; to = 'drm_foo_discovery' }) } }
        @{ Rule = 'S4'; Case = 'a pair without a to'; Edit = { param($o) $o.surfaces[4].reference_rewrites = @([ordered]@{ from = 'drm_copilot_discovery' }) } }
        @{ Rule = 'S5'; Case = 'an empty epic_child_slugs'; Edit = { param($o) $o.epic_child_slugs = [string[]]@() } }
        @{ Rule = 'S5'; Case = 'a non-string lock_files entry'; Edit = { param($o) $o.lock_files = @(5) } }
        @{ Rule = 'S5'; Case = 'an empty-string permanent exclusion'; Edit = { param($o) $o.permanent_exclusions = [string[]]@('') } }
        @{ Rule = 'S5'; Case = 'an override of zero'; Edit = { param($o) $o.folder_issue_overrides = [ordered]@{ '0123-x' = 0 } } }
        @{ Rule = 'S5'; Case = 'a negative override'; Edit = { param($o) $o.folder_issue_overrides = [ordered]@{ '0123-x' = -4 } } }
        @{ Rule = 'S5'; Case = 'an override string other than exclude'; Edit = { param($o) $o.folder_issue_overrides = [ordered]@{ '0123-x' = 'skip' } } }
        @{ Rule = 'S5'; Case = 'overrides that are not an object'; Edit = { param($o) $o.folder_issue_overrides = 'none' } }
        @{ Rule = 'S5'; Case = 'dev areas that are not an array'; Edit = { param($o) $o.dev_areas_outside_d1a = 'none' } }
        @{ Rule = 'S6'; Case = 'a missing reference_follow_through'; Edit = { param($o) $o.surfaces[3].Remove('reference_follow_through') } }
        @{ Rule = 'S6'; Case = 'a non-boolean reference_follow_through'; Edit = { param($o) $o.surfaces[3].reference_follow_through = 'yes' } }
        @{ Rule = 'S6'; Case = 'true on a surface with empty directory_renames'; Edit = { param($o) $o.surfaces[3].reference_follow_through = $true } }
        @{ Rule = 'S6'; Case = 'a runbook_path absent from permanent_exclusions'; Edit = { param($o) $o.runbook_path = 'docs/other.md' } }
    ) {
        Get-InvalidSurfaceRule $Edit | Should -Be $Rule
    }

    It 'names JSON for text that is not a JSON object' {
        { ConvertFrom-ProductRenameSurfaceJson -JsonText '{' -Mapping $script:Spec.Mapping } | Should -Throw 'PRODUCT_RENAME_SURFACES_INVALID: JSON: *'
        { ConvertFrom-ProductRenameSurfaceJson -JsonText '7' -Mapping $script:Spec.Mapping } | Should -Throw 'PRODUCT_RENAME_SURFACES_INVALID: JSON: *'
    }

    It 'loads both data files from bytes and fails on a missing mapping file' {
        $data = Import-ProductRenameData -MappingBytes $script:Utf8.GetBytes((Get-ProductRenameSpecMappingJson)) -SurfaceBytes $script:Utf8.GetBytes((Get-ProductRenameSpecSurfaceJson))
        $data.Config.Surfaces.Count | Should -Be 8
        { Import-ProductRenameData -MappingBytes $null -SurfaceBytes $null } | Should -Throw 'PRODUCT_RENAME_MAPPING_INVALID: JSON: *'
        { Import-ProductRenameData -MappingBytes $script:Utf8.GetBytes((Get-ProductRenameSpecMappingJson)) -SurfaceBytes $null } | Should -Throw 'PRODUCT_RENAME_SURFACES_INVALID: JSON: *'
    }
}

Describe 'Claim, collision, and exclusion (fixture)' {
    It 'claims <Path> for <Surface>' -ForEach @(
        @{ Path = 'extensions/drm-copilot/resources/claude-customizations/a.md'; Surface = 'harness' }
        @{ Path = 'extensions/drm-copilot/src/a.ts'; Surface = 'extension' }
        @{ Path = 'extensions/drm-harness/src/a.ts'; Surface = 'extension' }
        @{ Path = 'extensions/drm-copilot/src/lib/push-down/a.ts'; Surface = 'push-down' }
        @{ Path = 'extensions/drm-copilot/src/push-down-command-support.ts'; Surface = 'push-down' }
        @{ Path = 'extensions/drm-harness/test/push-down-wrapper-compatibility.test.ts'; Surface = 'push-down' }
        @{ Path = 'docs/unclaimed.md'; Surface = 'residual' }
    ) {
        Get-ProductRenamePathSurface -Config $script:Spec.Config -Path $Path | Should -BeExactly $Surface
    }

    It 'assigns the X-6 path <Path> to <Surface>' -ForEach $script:X6Rows {
        Get-ProductRenamePathSurface -Config $script:Spec.Config -Path $Path | Should -BeExactly $Surface
    }

    It 'names both surfaces of a two-surface collision and all three of a three-surface collision' {
        $two = Get-EditedConfig { param($o) $o.surfaces[3].include = [string[]]@($o.surfaces[3].include) + 'docs/**'; $o.surfaces[6].include = [string[]]@($o.surfaces[6].include) + 'docs/**' }
        @(Get-ProductRenameCollision -Config $two -Path @('docs/a.md', 'other/b.md')) | Should -Be @('docs/a.md: harness, release')
        $three = Get-EditedConfig { param($o) foreach ($i in 3, 4, 6) { $o.surfaces[$i].include = [string[]]@($o.surfaces[$i].include) + 'docs/**' } }
        @(Get-ProductRenameCollision -Config $three -Path @('docs/b.md', 'docs/a.md')) | Should -Be @('docs/a.md: harness, python, release', 'docs/b.md: harness, python, release')
        @(Get-ProductRenameClaimingSurface -Config $three -Path 'docs/a.md') | Should -Be @('harness', 'python', 'release')
    }

    It 'reports no collision on the fixture for representative paths' {
        $map = Get-ProductRenameSurfaceMap -Config $script:Spec.Config -Path @('package.json', 'extensions/drm-copilot/README.md', 'docs/a.md')
        $map.Collision.Count | Should -Be 0
        $map.Surface['package.json'] | Should -BeExactly 'extension'
    }

    It 'excludes <Path> by <Rule> in tool mode' -ForEach @(
        @{ Path = '.dev/completed/0001-x/a.md'; Rule = 'X1' }
        @{ Path = '.dev/archive/a.md'; Rule = 'X1' }
        @{ Path = '.dev/potential/promoted/a.md'; Rule = 'X1' }
        @{ Path = '.dev/epics/drm-harness-rename/epic.md'; Rule = 'X3' }
        @{ Path = '.dev/active/0123-x/plan.md'; Rule = 'X2' }
        @{ Path = '.dev/active/1250-drm-harness-rename-tool-and-guard/plan.md'; Rule = 'X4' }
        @{ Path = '.dev/potential/2026-11-29-drm-harness-rename-runbook.md'; Rule = 'X4' }
        @{ Path = 'scripts/product-rename/rename-mapping.json'; Rule = 'X5' }
        @{ Path = 'package-lock.json'; Rule = 'X6' }
        @{ Path = 'extensions/drm-copilot/package-lock.json'; Rule = 'X6' }
        @{ Path = 'packages/mcp-server/package-lock.json'; Rule = 'X6' }
        @{ Path = 'poetry.lock'; Rule = 'X6' }
    ) {
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path $Path -FolderDecision @{ '0123-x' = 'exclude' } | Should -BeExactly $Rule
    }

    It 'excludes the X-4 path <Path> under both the tool and the guard decision' -ForEach $script:X4Paths {
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path $Path -FolderDecision @{ '0999-x' = 'include' } | Should -Not -BeNullOrEmpty
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path $Path -Mode Guard | Should -Not -BeNullOrEmpty
    }

    It 'does not exclude an included .dev/active plan or a .dev/potential path outside X1 and X4 in tool mode' {
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path '.dev/active/0999-x/plan.md' -FolderDecision @{ '0999-x' = 'include' } | Should -BeNullOrEmpty
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path '.dev/potential/2026-01-01-other-idea.md' | Should -BeNullOrEmpty
    }

    It 'excludes a .dev/active folder with no recorded decision (fail closed)' {
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path '.dev/active/0555-y/plan.md' | Should -BeExactly 'X2'
    }

    It 'guard mode excludes every .dev path (G1) and marker exclude globs (X8)' {
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path '.dev/active/0999-x/plan.md' -Mode Guard -FolderDecision @{ '0999-x' = 'include' } | Should -BeExactly 'G1'
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path '.dev/potential/2026-01-01-other-idea.md' -Mode Guard | Should -BeExactly 'G1'
        $matcher = New-ProductRenameGlobMatcher -Glob @('scripts/ci/Set-CiRequiredChecks.ps1')
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path 'scripts/ci/Set-CiRequiredChecks.ps1' -Mode Guard -MarkerExcludeMatcher $matcher | Should -BeExactly 'X8'
        Get-ProductRenameExclusionRule -Config $script:Spec.Config -Path 'docs/a.md' -Mode Guard | Should -BeNullOrEmpty
    }
}

Describe '.dev/active resolution (X-8, fixture)' {
    It 'uses an override number without reading issue.md' {
        $config = Get-EditedConfig { param($o) $o.folder_issue_overrides = [ordered]@{ '0123-x' = 77 } }
        $binding = Get-FolderBinding -Text '- Issue: #5' -Config $config
        $binding.Issue | Should -Be 77
        $binding.State | Should -BeExactly 'PENDING'
    }

    It 'gives UNRESOLVED/exclude/override for an override of exclude' {
        $config = Get-EditedConfig { param($o) $o.folder_issue_overrides = [ordered]@{ '0123-x' = 'exclude' } }
        $binding = Get-FolderBinding -Text '- Issue: #5' -Config $config
        "$($binding.State)/$($binding.Decision)/$($binding.Reason)" | Should -BeExactly 'UNRESOLVED/exclude/override'
    }

    It 'binds <Text> to issue 456, not the folder number' -ForEach @(
        @{ Text = "# t`n- Issue: #456`n" }
        @{ Text = "Issue: #456`n" }
        @{ Text = "- Issue: #456`r`n" }
        @{ Text = "- Issue: #456   `n" }
        @{ Text = "- Issue: #456`n- Issue: #456`n" }
    ) {
        $binding = Get-FolderBinding -Text $Text
        $binding.Issue | Should -Be 456
        $binding.State | Should -BeExactly 'PENDING'
    }

    It 'gives UNRESOLVED/exclude/unresolved for <Case>' -ForEach @(
        @{ Case = 'no issue.md'; Text = $null }
        @{ Case = 'no binding line'; Text = "# title`n" }
        @{ Case = 'a number without #'; Text = "- Issue: 456`n" }
        @{ Case = 'issue zero'; Text = "- Issue: #0`n" }
        @{ Case = 'an Issue URL line'; Text = "- Issue URL: https://example.invalid/456`n" }
    ) {
        $binding = Get-FolderBinding -Text $Text
        "$($binding.State)/$($binding.Decision)/$($binding.Reason)" | Should -BeExactly 'UNRESOLVED/exclude/unresolved'
    }

    It 'gives UNRESOLVED for a non-UTF-8 issue.md' {
        $binding = Get-ProductRenameFolderBinding -Config $script:Spec.Config -Folder '0123-x' -IssueBytes ([byte[]](0x2D, 0xC3, 0x28))
        $binding.Reason | Should -BeExactly 'unresolved'
    }

    It 'gives MISMATCH/exclude/mismatch for two different bound numbers' {
        $binding = Get-FolderBinding -Text "- Issue: #4`n- Issue: #5`n"
        "$($binding.State)/$($binding.Decision)/$($binding.Reason)" | Should -BeExactly 'MISMATCH/exclude/mismatch'
    }

    It 'maps lookup state <State> to <Decision>/<Reason>' -ForEach @(
        @{ State = 'OPEN'; Decision = 'include'; Reason = 'open' }
        @{ State = 'CLOSED'; Decision = 'exclude'; Reason = 'closed' }
        @{ State = 'LOOKUP_FAILED'; Decision = 'exclude'; Reason = 'lookup-failed' }
    ) {
        $binding = Get-FolderBinding -Text "- Issue: #456`n"
        $result = Complete-ProductRenameFolderBinding -Config $script:Spec.Config -Binding $binding -LookupState @{ [long]456 = $State }
        "$($result.State)/$($result.Decision)/$($result.Reason)" | Should -BeExactly "$State/$Decision/$Reason"
    }

    It 'treats a missing lookup result as LOOKUP_FAILED and keeps a resolved state' {
        $binding = Get-FolderBinding -Text "- Issue: #456`n"
        (Complete-ProductRenameFolderBinding -Config $script:Spec.Config -Binding $binding -LookupState @{}).Reason | Should -BeExactly 'lookup-failed'
        $unresolved = Get-FolderBinding -Text $null
        (Complete-ProductRenameFolderBinding -Config $script:Spec.Config -Binding $unresolved -LookupState @{}).State | Should -BeExactly 'UNRESOLVED'
    }

    It 'maps gh output <Case> to <Expected>' -ForEach @(
        @{ Case = 'OPEN'; ExitCode = 0; Output = '{"state":"OPEN"}'; Expected = 'OPEN' }
        @{ Case = 'CLOSED'; ExitCode = 0; Output = '{"state":"CLOSED"}'; Expected = 'CLOSED' }
        @{ Case = 'a non-zero exit'; ExitCode = 1; Output = '{"state":"OPEN"}'; Expected = 'LOOKUP_FAILED' }
        @{ Case = 'empty output'; ExitCode = 0; Output = ''; Expected = 'LOOKUP_FAILED' }
        @{ Case = 'non-JSON output'; ExitCode = 0; Output = 'not json'; Expected = 'LOOKUP_FAILED' }
        @{ Case = 'an unknown state'; ExitCode = 0; Output = '{"state":"MERGED"}'; Expected = 'LOOKUP_FAILED' }
        @{ Case = 'no state key'; ExitCode = 0; Output = '{"x":1}'; Expected = 'LOOKUP_FAILED' }
    ) {
        ConvertFrom-ProductRenameLookupResult -ExitCode $ExitCode -Output $Output | Should -BeExactly $Expected
    }

    It 'excludes an epic-child slug folder as epic-child even when OPEN' {
        $binding = Get-FolderBinding -Folder '1250-drm-harness-rename-tool-and-guard' -Text "- Issue: #1250`n"
        $result = Complete-ProductRenameFolderBinding -Config $script:Spec.Config -Binding $binding -LookupState @{ [long]1250 = 'OPEN' }
        "$($result.State)/$($result.Decision)/$($result.Reason)" | Should -BeExactly 'OPEN/exclude/epic-child'
    }

    It 'resolves only directories directly under .dev/active/' {
        @(Get-ProductRenameActiveFolder -Path @('.dev/active/README.md', '.dev/active/b/x.md', '.dev/active/a/y/z.md', '.dev/activex/q/a.md', 'docs/a.md')) | Should -Be @('a', 'b')
    }

    It 'lists each distinct bound issue once in ascending numeric order' {
        $bindings = @(30, 5, 30, 100 | ForEach-Object { [pscustomobject]@{ Folder = "f$_"; Issue = [long]$_; State = 'PENDING' } }) + @([pscustomobject]@{ Folder = 'u'; Issue = $null; State = 'UNRESOLVED' })
        @(Get-ProductRenameLookupIssue -Binding $bindings) | Should -Be @(5, 30, 100)
    }
}

Describe 'Move units and markers (fixture)' {
    BeforeAll {
        $script:TokenSet = $script:Spec.Mapping.TokenSet
        $script:Tracked = [string[]]@('scripts/ci/Set-CiRequiredChecks.ps1', 'extensions/drm-copilot/src/a.ts', 'scripts/product-rename/enforced/push-down.json')

        function Test-Marker {
            param([string] $MarkerPath, [string] $Text)
            return Test-ProductRenameMarker -Config $script:Spec.Config -MarkerPath $MarkerPath -Bytes $script:Utf8.GetBytes($Text) -TrackedPath $script:Tracked
        }
    }

    It 'ends a directory unit at the shallowest token segment and maps the target' {
        $units = Get-ProductRenameMoveUnit -Config $script:Spec.Config -Path @('packages/discovery-runtime/src/drm_copilot_discovery/a.py') -Surface 'python' -TokenSet $script:TokenSet
        $units.Count | Should -Be 1
        $units[0].Old | Should -BeExactly 'packages/discovery-runtime/src/drm_copilot_discovery'
        $units[0].New | Should -BeExactly 'packages/discovery-runtime/src/drm_harness_discovery'
        $units[0].Unit | Should -BeExactly 'directory'
        $units[0].Status | Should -BeExactly 'planned'
    }

    It 'gives a file unit for a token only in the file name' {
        $units = Get-ProductRenameMoveUnit -Config $script:Spec.Config -Path @('scripts/dev_tools/drm_copilot_tool.py', 'scripts/dev_tools/plain.py') -Surface 'python' -TokenSet $script:TokenSet
        $units.Count | Should -Be 1
        "$($units[0].Unit) $($units[0].New)" | Should -BeExactly 'file scripts/dev_tools/drm_harness_tool.py'
    }

    It 'defers a directory unit named by another surface and keeps it out of the planned moves' {
        $units = Get-ProductRenameMoveUnit -Config $script:Spec.Config -Path @('extensions/drm-copilot/resources/a.md') -Surface 'harness' -TokenSet $script:TokenSet
        $units[0].Status | Should -BeExactly 'deferred-to-owner:extension'
        @($units | Where-Object { $_.Status -ceq 'planned' }).Count | Should -Be 0
    }

    It 'defers a directory unit that no surface names to residual (TG-D20) and plans every named one with -Surface *' {
        $units = Get-ProductRenameMoveUnit -Config $script:Spec.Config -Path @('docs/drm-copilot/a.md', 'extensions/drm-copilot/x.md') -Surface '*' -TokenSet $script:TokenSet
        ($units | Where-Object { $_.Old -ceq 'docs/drm-copilot' }).Status | Should -BeExactly 'deferred-to-owner:residual'
        ($units | Where-Object { $_.Old -ceq 'extensions/drm-copilot' }).Status | Should -BeExactly 'planned'
    }

    It 'gives no unit for an excluded path' {
        $units = Get-ProductRenameMoveUnit -Config $script:Spec.Config -Path @('.dev/completed/drm-copilot/a.md', 'poetry.lock', '.dev/active/0123-drm-copilot/a.md') -Surface 'residual' -TokenSet $script:TokenSet
        $units.Count | Should -Be 0
    }

    It 'sorts units by segment count descending, then ordinally' {
        $units = Get-ProductRenameMoveUnit -Config $script:Spec.Config -Path @('docs/drmcopilot.md', 'docs/b/drm_copilot.md', 'docs/a/drmCopilot.md') -Surface 'residual' -TokenSet $script:TokenSet
        @($units | ForEach-Object { $_.Old }) | Should -Be @('docs/a/drmCopilot.md', 'docs/b/drm_copilot.md', 'docs/drmcopilot.md')
    }

    It 'gives a unit for every token segment of one path, deepest first' {
        $units = Get-ProductRenameMoveUnit -Config $script:Spec.Config -Path @('docs/drm-copilot/drmcopilot.md') -Surface 'residual' -TokenSet $script:TokenSet
        @($units | ForEach-Object { "$($_.Old) -> $($_.New)" }) | Should -Be @('docs/drm-copilot/drmcopilot.md -> docs/drm-copilot/drmharness.md', 'docs/drm-copilot -> docs/drm-harness')
    }

    It 'rejects marker <Case>' -ForEach @(
        @{ Case = 'with a stem mismatch'; MarkerPath = 'scripts/product-rename/enforced/push-down.json'; Text = '{"schema_version":1,"surface":"python"}' }
        @{ Case = 'tool.json'; MarkerPath = 'scripts/product-rename/enforced/tool.json'; Text = '{"schema_version":1,"surface":"tool"}' }
        @{ Case = 'runbook.json'; MarkerPath = 'scripts/product-rename/enforced/runbook.json'; Text = '{"schema_version":1,"surface":"runbook"}' }
        @{ Case = 'with an unknown stem'; MarkerPath = 'scripts/product-rename/enforced/docs.json'; Text = '{"schema_version":1,"surface":"docs"}' }
        @{ Case = 'with an unknown key'; MarkerPath = 'scripts/product-rename/enforced/python.json'; Text = '{"schema_version":1,"surface":"python","note":"x"}' }
        @{ Case = 'with invalid JSON'; MarkerPath = 'scripts/product-rename/enforced/python.json'; Text = '{' }
        @{ Case = 'with schema_version 2'; MarkerPath = 'scripts/product-rename/enforced/python.json'; Text = '{"schema_version":2,"surface":"python"}' }
        @{ Case = 'with an exclude that is not an array of strings'; MarkerPath = 'scripts/product-rename/enforced/python.json'; Text = '{"schema_version":1,"surface":"python","exclude":"a"}' }
        @{ Case = 'full.json with an exclude'; MarkerPath = 'scripts/product-rename/enforced/full.json'; Text = '{"schema_version":1,"surface":"full","exclude":[]}' }
        @{ Case = 'with an exclude glob outside the surface'; MarkerPath = 'scripts/product-rename/enforced/push-down.json'; Text = '{"schema_version":1,"surface":"push-down","exclude":["extensions/*/src/a.ts"]}' }
        @{ Case = 'that is neither .gitkeep nor .json'; MarkerPath = 'scripts/product-rename/enforced/notes.txt'; Text = 'x' }
    ) {
        { Test-Marker -MarkerPath $MarkerPath -Text $Text } | Should -Throw "PRODUCT_RENAME_MARKER_INVALID: ${MarkerPath}: *"
    }

    It 'accepts .gitkeep, a valid surface marker with an in-surface exclude, and full.json' {
        Test-Marker -MarkerPath 'scripts/product-rename/enforced/.gitkeep' -Text '' | Should -BeNullOrEmpty
        $marker = Test-Marker -MarkerPath 'scripts/product-rename/enforced/push-down.json' -Text '{"schema_version":1,"surface":"push-down","exclude":["scripts/ci/Set-CiRequiredChecks.ps1"]}'
        $marker.Surface | Should -BeExactly 'push-down'
        @($marker.Exclude) | Should -Be @('scripts/ci/Set-CiRequiredChecks.ps1')
        (Test-Marker -MarkerPath 'scripts/product-rename/enforced/full.json' -Text '{"schema_version":1,"surface":"full"}').IsFull | Should -BeTrue
    }

    It 'parses git ls-files -z and -s -z output' {
        $nul = [string][char]0
        $paths = ConvertFrom-ProductRenameTrackedList -Output "a.md${nul}dir/b.md${nul}"
        $paths | Should -Be @('a.md', 'dir/b.md')
        $modes = ConvertFrom-ProductRenameTrackedList -Output "100644 abc 0`ta.md${nul}120000 def 0`tlink${nul}bad${nul}" -Stage
        $modes['a.md'] | Should -BeExactly '100644'
        $modes['link'] | Should -BeExactly '120000'
        $modes.Count | Should -Be 2
    }
}
