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
        @('@danmoisan/drm-copilot-mcp', '@danmoisan/drm-harness-mcp'),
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
    $values = @(
        'urn:drm-copilot:', 'https://drm-copilot.dev/schemas/', 'drm-copilot.dev/schemas/', 'semantic-tool:drm-copilot.',
        'drm-copilot/discovery', 'drm-copilot\discovery', "'drm-copilot', 'discovery'", '"drm-copilot", "discovery"',
        'drm-copilot/test-execution', 'drm-copilot\test-execution', "'drm-copilot', 'test-execution'", '"drm-copilot", "test-execution"',
        'drm-copilot.generation', 'drm-copilot.migration-v1', 'drmoisan/drm-copilot'
    )
    $number = 0
    foreach ($value in $values) {
        $number++
        [pscustomobject]@{ Number = $number; Value = $value; Paths = $null; LineContains = $null }
    }
    [pscustomobject]@{
        Number       = 16
        Value        = 'drm-copilot CI Required Gate'
        Paths        = [string[]]@('scripts/ci/Set-CiRequiredChecks.ps1', 'extensions/*/resources/ci-workflows/Set-CiRequiredChecks.ps1', 'tests/scripts/ci/Set-CiRequiredChecks.Tests.ps1')
        LineContains = 'Legacy'
    }
    [pscustomobject]@{ Number = 17; Value = 'drmCopilotExtension.'; Paths = [string[]]@('extensions/*/README.md'); LineContains = 'deprecated' }
}

function Get-ProductRenameSpecMappingObject {
    # The spec mapping as a JSON-shaped ordered object (schema_version 1, mapping_version 1).
    $spans = foreach ($span in (Get-ProductRenameSpecSpan)) {
        $item = [ordered]@{ kind = 'literal'; value = $span.Value }
        if ($null -ne $span.Paths) { $item['paths'] = [string[]]$span.Paths }
        if ($null -ne $span.LineContains) { $item['line_contains'] = $span.LineContains }
        $item
    }
    $entries = foreach ($entry in (Get-ProductRenameSpecEntry)) { [ordered]@{ from = $entry.From; to = $entry.To } }
    return [ordered]@{ schema_version = 1; mapping_version = 1; entries = @($entries); protected_spans = @($spans) }
}

function Get-ProductRenameSpecMappingJson {
    # The spec mapping serialized as rename-mapping.json text.
    return (Get-ProductRenameSpecMappingObject | ConvertTo-Json -Depth 8)
}
