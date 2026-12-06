Set-StrictMode -Version Latest

# Repository gate for the product rename data (issue #1250, rules R6, R7, R8, and R10 of the spec's
# ### Committed-Data Test Rules (Revision 0.4)).
#
# It reads the tracked path list through the tool's git wrapper Invoke-GitExe (local and read-only, no
# network) and the committed data files through the tool's default store. Every assertion is a rule or a
# superset, never a committed count, position, or exact list, so the later surface children (their own
# rows, spans, pairs, and markers, the extension folder move, and the residual workflow rename) leave it
# passing. The discrimination cases feed the same rules in-memory inputs that must be rejected.
# Literal rows are classified as path strings: the tool and runbook rows name files that later work
# creates, and testResults.xml is no longer tracked on this child's base (decision TG-D27).

BeforeDiscovery {
    $script:RowCases = @(
        @{ Path = '.github/workflows/ci.yml'; Surface = 'residual'; Literal = $false }
        @{ Path = 'tests/scripts/workflows/CiWorkflow.Tests.ps1'; Surface = 'residual'; Literal = $false }
        @{ Path = '.github/workflows/README.md'; Surface = 'residual'; Literal = $false }
        @{ Path = '.github/workflows/_drm-copilot-extension-tests.yml'; Surface = 'residual'; Literal = $false }
        @{ Path = 'tests/scripts/workflows/CiRequiredGateWorkflow.Tests.ps1'; Surface = 'residual'; Literal = $false }
        @{ Path = 'scripts/ci/CiRequiredGate.psm1'; Surface = 'residual'; Literal = $false }
        @{ Path = 'testResults.xml'; Surface = 'residual'; Literal = $true }
        @{ Path = 'quality-tiers.yml'; Surface = 'extension'; Literal = $false }
        @{ Path = 'package.json'; Surface = 'extension'; Literal = $false }
        @{ Path = 'tests/scripts/dev_tools/test_discovery_documentation_contracts.py'; Surface = 'extension'; Literal = $false }
        @{ Path = '.dev/engineering/legacy-discovery-and-parity/cli-reference.md'; Surface = 'extension'; Literal = $false }
        @{ Path = 'extensions/drm-copilot/src/push-down-command-support.ts'; Surface = 'push-down'; Literal = $false }
        @{ Path = 'scripts/ci/Set-CiRequiredChecks.ps1'; Surface = 'push-down'; Literal = $false }
        @{ Path = 'extensions/drm-copilot/jest.push-down-coverage.json'; Surface = 'push-down'; Literal = $false }
        @{ Path = 'tests/fixtures/push_down/gitignore-merge-parity.json'; Surface = 'push-down'; Literal = $false }
        @{ Path = 'scripts/dev_tools/push_down_claude_gitignore_merge.py'; Surface = 'push-down'; Literal = $false }
        @{ Path = 'tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py'; Surface = 'push-down'; Literal = $false }
        @{ Path = 'tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py'; Surface = 'push-down'; Literal = $false }
        @{ Path = 'tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py'; Surface = 'push-down'; Literal = $false }
        @{ Path = 'scripts/harness/HarnessParityMatrix.psm1'; Surface = 'harness'; Literal = $false }
        @{ Path = '.github/copilot-instructions.md'; Surface = 'harness'; Literal = $false }
        @{ Path = 'config/orchestration-handoff-registry.json'; Surface = 'harness'; Literal = $false }
        @{ Path = 'config/orchestration-handoff.schema.json'; Surface = 'harness'; Literal = $false }
        @{ Path = 'scripts/dev_tools/orchestration_handoff_contract_support.py'; Surface = 'harness'; Literal = $false }
        @{ Path = '.dev/engineering/claude-code-architecture.md'; Surface = 'harness'; Literal = $false }
        @{ Path = 'tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py'; Surface = 'harness'; Literal = $false }
        @{ Path = 'tests/scripts/dev_tools/test_orchestration_handoff_contract.py'; Surface = 'harness'; Literal = $false }
        @{ Path = 'tests/scripts/dev_tools/test_orchestration_handoff_schema.py'; Surface = 'harness'; Literal = $false }
        @{ Path = 'tests/fixtures/discovery_host/sentinel-consumption.json'; Surface = 'harness'; Literal = $false }
        @{ Path = 'tests/fixtures/codex-hooks/invalid-operation-orchestration-handoff-registry.json'; Surface = 'harness'; Literal = $false }
        @{ Path = 'tests/fixtures/codex-hooks/invalid-alias-orchestration-handoff-registry.json'; Surface = 'harness'; Literal = $false }
        @{ Path = 'tests/fixtures/orchestration-handoff/contract/semantic-mcp-alias-cases.json'; Surface = 'harness'; Literal = $false }
        @{ Path = 'tests/schemas/discovery/test_v1_fixtures.py'; Surface = 'python'; Literal = $false }
        @{ Path = 'tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1'; Surface = 'release'; Literal = $false }
        @{ Path = 'tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1'; Surface = 'tool'; Literal = $true }
        @{ Path = 'docs/drm-harness-rename-runbook.md'; Surface = 'runbook'; Literal = $true }
    )
}

BeforeAll {
    $script:ScriptRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../scripts/product-rename'
    . (Join-Path -Path $script:ScriptRoot -ChildPath 'Invoke-ProductRename.ps1')
    $script:Store = New-ProductRenameDefaultStore
    $list = Invoke-GitExe -GitArgs @('ls-files', '-z')
    if ($list.ExitCode -ne 0) { throw "git ls-files -z exited $($list.ExitCode)" }
    $script:Tracked = [string[]](ConvertFrom-ProductRenameTrackedList -Output $list.Output)
    $script:TrackedSet = [System.Collections.Generic.HashSet[string]]::new($script:Tracked, [StringComparer]::Ordinal)
    $script:Data = Import-ProductRenameData -MappingBytes (& $script:Store.ReadBytes 'scripts/product-rename/rename-mapping.json') -SurfaceBytes (& $script:Store.ReadBytes 'scripts/product-rename/rename-surfaces.json')
    $script:Utf8 = [System.Text.UTF8Encoding]::new($false)

    function Get-MarkerSetViolation {
        # Rule R6: enforced/ is tracked, and every tracked file in it is .gitkeep or a valid marker.
        param([string[]] $Tracked, [scriptblock] $ReadBytes)
        $violations = [System.Collections.Generic.List[string]]::new()
        $markers = @($Tracked | Where-Object { $_.StartsWith('scripts/product-rename/enforced/', [System.StringComparison]::Ordinal) })
        if ($markers.Count -eq 0) { $violations.Add('scripts/product-rename/enforced/ has no tracked file') }
        foreach ($path in $markers) {
            $bytes = & $ReadBytes $path
            if ($null -eq $bytes) { $bytes = [byte[]]@() }
            try {
                $null = Test-ProductRenameMarker -Config $script:Data.Config -MarkerPath $path -Bytes $bytes -TrackedPath $Tracked
            } catch {
                $violations.Add($_.Exception.Message)
            }
        }
        return , $violations.ToArray()
    }

    function Get-RowViolation {
        # Rule R7: exactly one distinct form of (path, mapped path) is tracked and claimed by the surface.
        param([string] $Path, [string] $Surface, [bool] $Literal, [System.Collections.Generic.HashSet[string]] $TrackedSet)
        if ($Literal) {
            $actual = Get-ProductRenamePathSurface -Config $script:Data.Config -Path $Path
            if ($actual -cne $Surface) { return "$Path is claimed by $actual, not $Surface" }
            return $null
        }
        $forms = [System.Collections.Generic.List[string]]::new()
        $forms.Add($Path)
        $mapped = ConvertTo-ProductRenameMappedString -Value $Path -TokenSet $script:Data.Mapping.TokenSet
        if ($mapped -cne $Path) { $forms.Add($mapped) }
        $present = @($forms | Where-Object { $TrackedSet.Contains($_) })
        if ($present.Count -ne 1) { return "$Path has $($present.Count) tracked forms ($($forms -join ', '))" }
        $actual = Get-ProductRenamePathSurface -Config $script:Data.Config -Path $present[0]
        if ($actual -cne $Surface) { return "$($present[0]) is claimed by $actual, not $Surface" }
        return $null
    }
}

Describe 'Committed product rename data against the tracked tree' {
    It 'passes S1 to S6 (rule R10)' {
        $script:Data.Config.SchemaVersion | Should -Be 1
        $script:Data.Mapping.SchemaVersion | Should -Be 1
    }

    It 'has no collision on the tracked list (rule R10)' {
        @(Get-ProductRenameCollision -Config $script:Data.Config -Path $script:Tracked) | Should -BeNullOrEmpty
    }

    It 'has no collision on the tracked list with extensions/drm-copilot/ moved to extensions/drm-harness/ (rule R10)' {
        $moved = [string[]]@($script:Tracked | ForEach-Object { if ($_.StartsWith('extensions/drm-copilot/', [System.StringComparison]::Ordinal)) { 'extensions/drm-harness/' + $_.Substring(23) } else { $_ } })
        @(Get-ProductRenameCollision -Config $script:Data.Config -Path $moved) | Should -BeNullOrEmpty
    }

    It 'passes the guard on the current tree (rule R10)' {
        . (Join-Path -Path $script:ScriptRoot -ChildPath 'Invoke-ProductRenameGuard.ps1')
        $output = [System.IO.StringWriter]::new()
        $errors = [System.IO.StringWriter]::new()
        $exit = Invoke-ProductRenameGuard -OutputWriter $output -ErrorWriter $errors
        $errors.ToString() | Should -BeNullOrEmpty
        $exit | Should -Be 0
        $output.ToString() | Should -Match 'PRODUCT_RENAME_GUARD_PASS: '
    }

    It 'holds only .gitkeep and valid markers in enforced/ (rule R6)' {
        Get-MarkerSetViolation -Tracked $script:Tracked -ReadBytes $script:Store.ReadBytes | Should -BeNullOrEmpty
    }

    It 'assigns every hash-coupled advisory to the surface that claims its paths (rule R8)' {
        $violations = [System.Collections.Generic.List[string]]::new()
        $names = Get-ProductRenameSurfaceName
        foreach ($advisory in $script:Data.Config.HashCoupledAdvisories) {
            if ($names -cnotcontains $advisory.Owner) { $violations.Add("$($advisory.Path): owner $($advisory.Owner) is not a surface") }
            $matcher = New-ProductRenameGlobMatcher -Glob @($advisory.Path)
            foreach ($path in $script:Tracked) {
                if ($matcher.IsMatch($path)) {
                    $actual = Get-ProductRenamePathSurface -Config $script:Data.Config -Path $path
                    if ($actual -cne $advisory.Owner) { $violations.Add("${path}: claimed by $actual, advisory owner $($advisory.Owner)") }
                }
            }
        }
        $violations | Should -BeNullOrEmpty
    }

    It 'resolves <Path> to <Surface> in its tracked form (rule R7)' -ForEach $script:RowCases {
        Get-RowViolation -Path $Path -Surface $Surface -Literal $Literal -TrackedSet $script:TrackedSet | Should -BeNullOrEmpty
    }
}

Describe 'Repository gate rules reject bad inputs (in-memory)' {
    It 'rejects a tracked <Name> in enforced/' -ForEach @(
        @{ Name = 'tool.json'; Text = '{"schema_version":1,"surface":"tool"}' }
        @{ Name = 'notes.txt'; Text = 'notes' }
    ) {
        $path = "scripts/product-rename/enforced/$Name"
        $bytes = $script:Utf8.GetBytes($Text)
        $read = { param([string] $Path) if ($Path -ceq $path) { return , $bytes } return (& $script:Store.ReadBytes $Path) }.GetNewClosure()
        @(Get-MarkerSetViolation -Tracked ([string[]]($script:Tracked + $path)) -ReadBytes $read) | Should -Not -BeNullOrEmpty
    }

    It 'rejects an enforced/ directory with no tracked file' {
        @(Get-MarkerSetViolation -Tracked ([string[]]@('docs/a.md')) -ReadBytes $script:Store.ReadBytes) | Should -Be @('scripts/product-rename/enforced/ has no tracked file')
    }

    It 'rejects a row whose path and mapped form are both tracked, a mistyped row, and a misassigned row' {
        $set = [System.Collections.Generic.HashSet[string]]::new([string[]]@('docs/drm-copilot.md', 'docs/drm-harness.md', 'docs/a.md'), [StringComparer]::Ordinal)
        Get-RowViolation -Path 'docs/drm-copilot.md' -Surface 'residual' -Literal $false -TrackedSet $set | Should -Match '2 tracked forms'
        Get-RowViolation -Path 'docs/typo.md' -Surface 'residual' -Literal $false -TrackedSet $set | Should -Match '0 tracked forms'
        Get-RowViolation -Path 'docs/a.md' -Surface 'python' -Literal $false -TrackedSet $set | Should -Match 'claimed by residual'
        Get-RowViolation -Path 'docs/a.md' -Surface 'tool' -Literal $true -TrackedSet $set | Should -Match 'claimed by residual'
    }
}
