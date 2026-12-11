# Test support for the product rename tests (issue #1250, decision TG-D19).
#
# In-memory fixture of the spec tables of .dev/active/1250-drm-harness-rename-tool-and-guard/spec.md:
# the mapping table, the protected-span table, and the surface table. Every function returns new data
# on each call and writes no file, global, or environment variable, so no test shares a mutable fixture.
# Behavior cases build their mapping and surface data from these functions; no behavior case reads the
# committed data files, so later surface children can edit those files without editing these tests.

function Get-ProductRenameSpecEntry {
    # The 17 mapping entries of the spec table, in canonical order (rule M5).
    $pairs = @(
        @('@danmoisan/drm-copilot-mcp', '@dmoisan/drm-harness-mcp'),
        @('DanMoisan.drm-copilot', 'DanMoisan.drm-harness'),
        @('danmoisan.drm-copilot', 'danmoisan.drm-harness'),
        @('drmCopilotExtension', 'drmHarnessExtension'),
        @('drmcopilotextension', 'drmharnessextension'),
        @('mcp__drm-copilot__', 'mcp__drm-harness__'),
        @('mcp_drmcopilotext_', 'mcp_drmharnessext_'),
        @('drmcopilotshell', 'drmharnessshell'),
        @('drmcopilotext', 'drmharnessext'),
        @('DRM Copilot', 'DRM Harness'),
        @('DRM-COPILOT', 'DRM-HARNESS'),
        @('DRM_COPILOT', 'DRM_HARNESS'),
        @('drm-copilot', 'drm-harness'),
        @('drm_copilot', 'drm_harness'),
        @('DrmCopilot', 'DrmHarness'),
        @('drmCopilot', 'drmHarness'),
        @('drmcopilot', 'drmharness')
    )
    foreach ($pair in $pairs) { [pscustomobject]@{ From = $pair[0]; To = $pair[1] } }
}

function Get-ProductRenameSpecSpan {
    # The 17 protected spans of the spec table (X-1 spans 1 to 15, X-5 spans 16 and 17), in order.
    # Span 15 is limited to records and test fixtures since the GitHub repository was renamed.
    $values = @(
        'urn:drm-copilot:', 'https://drm-copilot.dev/schemas/', 'drm-copilot.dev/schemas/', 'semantic-tool:drm-copilot.',
        'drm-copilot/discovery', 'drm-copilot\discovery', "'drm-copilot', 'discovery'", '"drm-copilot", "discovery"',
        'drm-copilot/test-execution', 'drm-copilot\test-execution', "'drm-copilot', 'test-execution'", '"drm-copilot", "test-execution"',
        'drm-copilot.generation', 'drm-copilot.migration-v1'
    )
    $number = 0
    foreach ($value in $values) {
        $number++
        [pscustomobject]@{ Number = $number; Value = $value; Paths = $null; LineContains = $null }
    }
    [pscustomobject]@{ Number = 15; Value = 'drmoisan/drm-copilot'; Paths = [string[]]@('.dev/**', 'extensions/*/test/**', 'tests/**'); LineContains = $null }
    [pscustomobject]@{
        Number       = 16
        Value        = 'drm-copilot CI Required Gate'
        Paths        = [string[]]@('scripts/ci/Set-CiRequiredChecks.ps1', 'extensions/*/resources/ci-workflows/Set-CiRequiredChecks.ps1', 'tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1')
        LineContains = 'Legacy'
    }
    [pscustomobject]@{ Number = 17; Value = 'drmCopilotExtension.'; Paths = [string[]]@('extensions/*/README.md'); LineContains = 'deprecated' }
}

function Get-ProductRenameSpecMappingObject {
    # The spec mapping as a JSON-shaped ordered object (schema_version 1, mapping_version 1), with the
    # declared scope move of the npm package (issue #1286, rule M7).
    $spans = foreach ($span in (Get-ProductRenameSpecSpan)) {
        $item = [ordered]@{ kind = 'literal'; value = $span.Value }
        if ($null -ne $span.Paths) { $item['paths'] = [string[]]$span.Paths }
        if ($null -ne $span.LineContains) { $item['line_contains'] = $span.LineContains }
        $item
    }
    $entries = foreach ($entry in (Get-ProductRenameSpecEntry)) { [ordered]@{ from = $entry.From; to = $entry.To } }
    $scopeMoves = @([ordered]@{ from = '@danmoisan/'; to = '@dmoisan/' })
    return [ordered]@{ schema_version = 1; mapping_version = 1; scope_moves = $scopeMoves; entries = @($entries); protected_spans = @($spans) }
}

function Get-ProductRenameSpecMappingJson {
    # The spec mapping serialized as rename-mapping.json text.
    return (Get-ProductRenameSpecMappingObject | ConvertTo-Json -Depth 8)
}

function Get-ProductRenameSpecSurfaceRow {
    # One surface object in the rename-surfaces.json shape.
    param([string] $Name, [string] $Owner, [bool] $Invocable, [string[]] $Include, [string[]] $Exclude = @(), [string[]] $DirectoryRenames = @(), [bool] $FollowThrough = $false, [object[]] $Pairs = @(), [bool] $Fallback = $false)
    return [ordered]@{
        name = $Name; owner_child = $Owner; invocable = $Invocable; fallback = $Fallback
        include = [string[]]$Include; exclude = [string[]]$Exclude; directory_renames = [string[]]$DirectoryRenames
        reference_follow_through = $FollowThrough; reference_rewrites = @($Pairs)
    }
}

function Get-ProductRenameSpecExtensionPair {
    # The eight extension reference_rewrites pairs of the spec (X-3), as from/to objects.
    $froms = @('extensions/drm-copilot', 'extensions\drm-copilot', 'extensions\\drm-copilot', '"extensions","drm-copilot"', '"extensions", "drm-copilot"', "'extensions','drm-copilot'", "'extensions', 'drm-copilot'", 'drm-copilot-extension-tests')
    foreach ($from in $froms) { [ordered]@{ from = $from; to = $from.Replace('drm-copilot', 'drm-harness') } }
}

function Get-ProductRenameSpecSurfaceObject {
    # The spec surface table of ### Surface Table as a JSON-shaped ordered object.
    $extensionExclude = @('extensions/*/resources/**', 'extensions/*/src/lib/push-down/**', 'extensions/*/src/lib/push-down-integration/**', 'extensions/*/src/**/*push-down*', 'extensions/*/src/*push-down*', 'extensions/*/test/lib/push-down/**', 'extensions/*/test/lib/push-down-integration/**', 'extensions/*/test/**/*push-down*', 'extensions/*/test/*push-down*', 'extensions/*/jest.push-down-coverage.json', 'extensions/*/PUBLISHING.md', 'extensions/*/CHANGELOG.md')
    $surfaces = @(
        (Get-ProductRenameSpecSurfaceRow -Name 'tool' -Owner 'drm-harness-rename-tool-and-guard' -Invocable $false -Include @('scripts/product-rename/**', 'tests/scripts/product-rename/**', '.github/workflows/_product-rename-guard.yml', 'tests/scripts/workflows/ProductRenameGuardWorkflow.Tests.ps1')),
        (Get-ProductRenameSpecSurfaceRow -Name 'runbook' -Owner 'drm-harness-rename-runbook' -Invocable $false -Include @('docs/drm-harness-rename-runbook.md')),
        (Get-ProductRenameSpecSurfaceRow -Name 'extension' -Owner 'drm-harness-extension-and-mcp-identity' -Invocable $true -Include @('extensions/*/**', 'packages/mcp-server/**', '.vscode/**', '.github/workflows/_npm-audit-gate.yml', '.github/dependabot.yml', 'package.json', 'package-lock.json', 'jest.config.cjs', 'run-node-tool.cjs', '.gitignore', 'quality-tiers.yml', 'tests/unit/**', 'tests/scripts/dev_tools/test_discovery_documentation_contracts.py', '.dev/engineering/legacy-discovery-and-parity/cli-reference.md') -Exclude $extensionExclude -DirectoryRenames @('extensions/drm-copilot') -FollowThrough $true -Pairs @(Get-ProductRenameSpecExtensionPair)),
        (Get-ProductRenameSpecSurfaceRow -Name 'harness' -Owner 'drm-harness-harness-sources-regeneration' -Invocable $true -Include @('scripts/harness-generation/**', 'scripts/harness/**', '.claude/**', '.agents/**', '.codex/**', '.github/agents/**', '.github/instructions/**', '.github/codex/**', '.github/hooks/**', '.github/copilot-instructions.md', '.mcp.json', 'AGENTS.md', 'CLAUDE.md', 'extensions/*/resources/**', 'config/harness-parity-matrix.json', 'config/harness-parity-matrix.schema.json', 'config/orchestration-handoff-registry.json', 'config/orchestration-handoff.schema.json', 'scripts/dev_tools/orchestration_handoff_contract_support.py', '.dev/engineering/claude-code-architecture.md', 'tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py', 'tests/scripts/dev_tools/test_orchestration_handoff_contract.py', 'tests/scripts/dev_tools/test_orchestration_handoff_schema.py', 'tests/fixtures/discovery_host/sentinel-consumption.json', 'tests/fixtures/codex-hooks/invalid-operation-orchestration-handoff-registry.json', 'tests/fixtures/codex-hooks/invalid-alias-orchestration-handoff-registry.json', 'tests/fixtures/orchestration-handoff/contract/semantic-mcp-alias-cases.json', 'tests/scripts/claude-hooks/**', 'tests/scripts/codex-hooks/**', 'tests/scripts/copilot-hooks/**', 'tests/scripts/claude-lib/**', 'tests/scripts/claude-runtime/**', 'tests/scripts/claude-skills/**', 'tests/scripts/codex-scripts/**', 'tests/scripts/harness-generation/**', 'tests/scripts/harness/**') -Exclude @('extensions/*/resources/ci-workflows/**')),
        (Get-ProductRenameSpecSurfaceRow -Name 'python' -Owner 'drm-harness-python-discovery-runtime' -Invocable $true -Include @('packages/discovery-runtime/**', 'tests/discovery_runtime/**', 'tests/schemas/discovery/**', 'pyproject.toml', 'poetry.lock', 'scripts/dev_tools/**', 'tests/scripts/dev_tools/**') -Exclude @('scripts/dev_tools/push_down_claude_gitignore_merge.py', 'scripts/dev_tools/orchestration_handoff_contract_support.py', 'tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py', 'tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py', 'tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py', 'tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py', 'tests/scripts/dev_tools/test_orchestration_handoff_contract.py', 'tests/scripts/dev_tools/test_orchestration_handoff_schema.py', 'tests/scripts/dev_tools/test_discovery_documentation_contracts.py') -DirectoryRenames @('packages/discovery-runtime/src/drm_copilot_discovery') -Pairs @([ordered]@{ from = 'drm_copilot_discovery'; to = 'drm_harness_discovery' })),
        (Get-ProductRenameSpecSurfaceRow -Name 'push-down' -Owner 'drm-harness-push-down-compatibility' -Invocable $true -Include @('extensions/*/src/lib/push-down/**', 'extensions/*/src/lib/push-down-integration/**', 'extensions/*/src/**/*push-down*', 'extensions/*/src/*push-down*', 'extensions/*/test/lib/push-down/**', 'extensions/*/test/lib/push-down-integration/**', 'extensions/*/test/**/*push-down*', 'extensions/*/test/*push-down*', 'extensions/*/jest.push-down-coverage.json', 'extensions/*/resources/ci-workflows/**', '.github/workflows/harness-*.yml', 'scripts/ci/Set-CiRequiredChecks.ps1', 'tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1', 'tests/fixtures/push_down/**', 'scripts/dev_tools/push_down_claude_gitignore_merge.py', 'tests/scripts/dev_tools/test_push_down_claude_gitignore_merge.py', 'tests/scripts/dev_tools/test_push_down_claude_gitignore_parity.py', 'tests/scripts/dev_tools/test_push_down_claude_gitignore_delivery.py')),
        (Get-ProductRenameSpecSurfaceRow -Name 'release' -Owner 'drm-harness-release-and-deprecation' -Invocable $true -Include @('.github/workflows/publish-*.yml', '.github/workflows/verify-published-releases.yml', 'extensions/*/PUBLISHING.md', 'extensions/*/CHANGELOG.md', 'scripts/powershell/Publish-*Extension.ps1', 'tests/scripts/powershell/Publish-*Extension.Tests.ps1', 'scripts/dev-tools/Invoke-FullRelease*.ps1', 'scripts/dev-tools/Invoke-MarketplacePublish.ps1', 'scripts/dev-tools/Invoke-ReleaseReconciliation.ps1', 'scripts/dev-tools/Invoke-ReleaseTagPush.ps1', 'scripts/dev-tools/Invoke-ReleaseVerification*.ps1', 'scripts/dev-tools/SideloadedExtensionPublish.psm1', 'scripts/dev-tools/publish-sideloaded-extension.ps1', 'tests/scripts/dev-tools/Invoke-FullRelease*.Tests.ps1', 'tests/scripts/dev-tools/Invoke-MarketplacePublish.Tests.ps1', 'tests/scripts/dev-tools/Invoke-ReleaseReconciliation.Tests.ps1', 'tests/scripts/dev-tools/Invoke-ReleaseTagPush*.Tests.ps1', 'tests/scripts/dev-tools/Invoke-ReleaseVerification*.Tests.ps1', 'tests/scripts/dev-tools/SideloadedExtensionPublish*.Tests.ps1', 'tests/scripts/dev-tools/publish-sideloaded-extension.Tests.ps1', 'tests/scripts/workflows/PublishMcpNpmWorkflow.Tests.ps1', 'tests/scripts/workflows/VerifyPublishedReleasesWorkflow.Tests.ps1')),
        (Get-ProductRenameSpecSurfaceRow -Name 'residual' -Owner 'drm-harness-residual-sweep-and-guard-enforcement' -Invocable $true -Include @() -Fallback $true)
    )
    return [ordered]@{
        schema_version          = 1
        surfaces                = $surfaces
        lock_files              = [string[]]@('package-lock.json', 'extensions/*/package-lock.json', 'packages/mcp-server/package-lock.json', 'poetry.lock')
        permanent_exclusions    = [string[]]@('.dev/completed/**', '.dev/archive/**', '.dev/potential/promoted/**', '.dev/epics/drm-harness-rename/**', '.dev/active/*/evidence/**', 'extensions/*/src/legacy-identity/**', 'extensions/*/test/legacy-identity/**', 'extensions/*/src/lib/push-down/legacy-name-mapping.ts', 'extensions/*/test/lib/push-down/legacy-name-mapping.test.ts', 'docs/drm-harness-rename-runbook.md')
        epic_child_slugs        = [string[]]@('drm-harness-rename-tool-and-guard', 'drm-harness-rename-runbook', 'drm-harness-extension-and-mcp-identity', 'drm-harness-python-discovery-runtime', 'drm-harness-harness-sources-regeneration', 'drm-harness-push-down-compatibility', 'drm-harness-release-and-deprecation', 'drm-harness-residual-sweep-and-guard-enforcement')
        runbook_path            = 'docs/drm-harness-rename-runbook.md'
        folder_issue_overrides  = [ordered]@{}
        hash_coupled_advisories = @(
            [ordered]@{ path = 'packages/discovery-runtime/src/*/_build_manifest.json'; owner = 'python'; note = 'records sha256 of package files' },
            [ordered]@{ path = 'tests/scripts/dev_tools/parallel_orchestrator_surface_expectations.py'; owner = 'harness'; note = 'pins byte hashes of harness files' },
            [ordered]@{ path = 'examples/discovery/v2/**/scn-*.feature'; owner = 'residual'; note = 'named by content hash' }
        )
        dev_areas_outside_d1a   = [string[]]@('.dev/potential/', '.dev/epics/', '.dev/research/', '.dev/parallel/', '.dev/engineering/')
    }
}

function Get-ProductRenameSpecSurfaceJson {
    # The spec surface table serialized as rename-surfaces.json text, optionally from an edited object.
    param([object] $Object = (Get-ProductRenameSpecSurfaceObject))
    return ($Object | ConvertTo-Json -Depth 8)
}

function Get-ProductRenameSpecData {
    # The spec mapping and surface data loaded through the modules (requires the Surface module).
    $mapping = ConvertFrom-ProductRenameMappingJson -JsonText (Get-ProductRenameSpecMappingJson)
    return [pscustomobject]@{ Mapping = $mapping; Config = ConvertFrom-ProductRenameSurfaceJson -JsonText (Get-ProductRenameSpecSurfaceJson) -Mapping $mapping }
}

function Get-ProductRenameTestWorld {
    # An in-memory repository for the tool and guard cases: a Dictionary[string, byte[]] holding the two
    # data files serialized from the spec fixture plus -File (path to text or bytes), and a store
    # { ReadBytes, WriteBytes, EnsureDirectory } over it that logs every write and directory creation.
    param(
        [System.Collections.IDictionary] $File = @{},
        [System.Collections.IDictionary] $Mode = @{},
        [string] $MappingJson = (Get-ProductRenameSpecMappingJson),
        [string] $SurfaceJson = (Get-ProductRenameSpecSurfaceJson)
    )
    $utf8 = [System.Text.UTF8Encoding]::new($false)
    $data = [System.Collections.Generic.Dictionary[string, byte[]]]::new([StringComparer]::Ordinal)
    $data['scripts/product-rename/rename-mapping.json'] = $utf8.GetBytes($MappingJson)
    $data['scripts/product-rename/rename-surfaces.json'] = $utf8.GetBytes($SurfaceJson)
    foreach ($key in $File.Keys) {
        if ($File[$key] -is [byte[]]) { $data[$key] = $File[$key] } else { $data[$key] = $utf8.GetBytes([string]$File[$key]) }
    }
    $world = [pscustomobject]@{
        Data = $data; Mode = $Mode; Log = [System.Collections.Generic.List[string]]::new(); Writes = [System.Collections.Generic.List[string]]::new()
        GhArgs = [System.Collections.Generic.List[object]]::new(); GhResult = @{}; Status = ''; FailGit = @{}; FailWrite = $false; FailEnsure = $false; Store = $null
    }
    $world.Store = @{
        ReadBytes       = {
            param([string] $Path)
            $bytes = $null
            if ($world.Data.TryGetValue($Path, [ref]$bytes)) { return , $bytes }
            return $null
        }.GetNewClosure()
        WriteBytes      = {
            param([string] $Path, [byte[]] $Bytes)
            if ($world.FailWrite) { throw 'store write failed' }
            $world.Log.Add("write $Path")
            $world.Writes.Add($Path)
            $world.Data[$Path] = $Bytes
        }.GetNewClosure()
        EnsureDirectory = {
            param([string] $Path)
            if ($world.FailEnsure) { throw 'directory creation failed' }
            $world.Log.Add("ensure $Path")
        }.GetNewClosure()
    }
    return $world
}

function Invoke-ProductRenameTestGit {
    # Simulated git over a test world: ls-files -z, ls-files -s -z, status, and mv (which moves keys).
    param([pscustomobject] $World, [string[]] $GitArgs)
    $nul = [string][char]0
    $tracked = [System.Collections.Generic.List[string]]::new($World.Data.Keys)
    $tracked.Sort([StringComparer]::Ordinal)
    $joined = $GitArgs -join ' '
    if ($World.FailGit.ContainsKey($joined)) { return [pscustomobject]@{ ExitCode = 128; Output = '' } }
    switch -CaseSensitive ($joined) {
        'ls-files -z' { return [pscustomobject]@{ ExitCode = 0; Output = (($tracked | ForEach-Object { $_ + $nul }) -join '') } }
        'ls-files -s -z' {
            $records = foreach ($path in $tracked) {
                $mode = '100644'
                if ($World.Mode.Contains($path)) { $mode = $World.Mode[$path] }
                "$mode 0000000000000000000000000000000000000000 0`t$path$nul"
            }
            return [pscustomobject]@{ ExitCode = 0; Output = (@($records) -join '') }
        }
        'status --porcelain=v1 -z' { return [pscustomobject]@{ ExitCode = 0; Output = $World.Status } }
    }
    if ($GitArgs.Count -eq 4 -and $GitArgs[0] -ceq 'mv' -and $GitArgs[1] -ceq '--') {
        $World.Log.Add("mv $($GitArgs[2]) $($GitArgs[3])")
        if ($World.FailGit.ContainsKey("mv $($GitArgs[2])")) { return [pscustomobject]@{ ExitCode = 1; Output = 'fatal: bad source' } }
        foreach ($key in @($tracked)) {
            if ($key -ceq $GitArgs[2] -or $key.StartsWith($GitArgs[2] + '/', [System.StringComparison]::Ordinal)) {
                $World.Data[$GitArgs[3] + $key.Substring($GitArgs[2].Length)] = $World.Data[$key]
                [void]$World.Data.Remove($key)
            }
        }
        return [pscustomobject]@{ ExitCode = 0; Output = '' }
    }
    throw "unexpected git call: $joined"
}

function Invoke-ProductRenameTestGh {
    # Simulated read-only gh over a test world: records each argument list; OPEN unless -GhResult says otherwise.
    param([pscustomobject] $World, [string[]] $GhArgs)
    $World.GhArgs.Add([string[]]$GhArgs)
    if ($World.GhResult.ContainsKey($GhArgs[2])) { return $World.GhResult[$GhArgs[2]] }
    return [pscustomobject]@{ ExitCode = 0; Output = '{"state":"OPEN"}' }
}
