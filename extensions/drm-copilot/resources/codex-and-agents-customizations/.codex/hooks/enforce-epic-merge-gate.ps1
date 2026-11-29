<#
.SYNOPSIS
    Gates epic child and integration PR merges behind checkpointed green state.

.DESCRIPTION
    Trigger scope (issue #952): every gh pr merge invocation (any merge method, --auto, --admin,
    or no method flag) and every gh api merge or enqueue mutation is gated, because under a merge
    queue each of them reaches the base branch; only a pure --disable-auto is out of scope. The
    predicate and the PR selector reader live in enforce-epic-merge-gate-command.ps1.

    Docs-only branch (issue #927): after the standalone branch denies an explicit PR number,
    and only when no checkpoint is present at the repository root (both checkpoint texts are
    blank; operator decision OD-1, stricter than the Claude per-PR rule), the gate calls
    Get-DocsOnlyMergeExemption from hook-docs-only-diff.ps1 with the repository root. That
    function runs gh pr view and git there and allows the merge when its conditions M1-M9
    hold; otherwise the deny gains " (docs-only exemption not applied: <Reason>)", where the
    reason may be DOCS_ONLY_EXEMPTION_PR_UNRESOLVED. A blank RepositoryRoot denies at M2
    before any process starts. The hook never fetches; --match-head-commit, when present,
    must equal headRefOid (OD-2). Residual limits: an ambient GH_REPO or GH_HOST is not
    visible in the command text; gh and git run in the repository root, so a cd made by an
    earlier shell call is not visible either; a push after the lookup can change the head
    unless --match-head-commit is passed; and the control is policy-level, not cryptographic.

    Review guard (issue #1097): under review_mode concurrent, enforce-epic-merge-gate-review.ps1
    runs before every allow branch, with gh and git in the repository root, and denies a merge with
    no passing review at a current head. Its shape check precedes the out-of-scope allow and denies
    text that could be a merge and cannot be bound. Without the key it is inert and starts no process.

    Epic-child CI verification (issue #1130): when Test-CodexChildMergeReady holds, the child merge is
    allowed only when Get-EpicMergeGateChildCiDecision (enforce-epic-merge-gate-child-ci.ps1,
    byte-identical to the Claude copy) verifies a green CI run on the live PR head, with gh in the
    repository root. Any stage failure denies with EPIC_CHILD_CI_NOT_VERIFIED and never falls
    through to the epic, standalone, or docs-only branches.

    Child CI opt-out (issue #1233): under child_ci integration_only the same helper verifies the
    local final-QC evidence in place of a CI run (stages B, R, L1, L2, and L3), with gh and git in
    the repository root because -GitRoot defaults to -GhRoot, and a failure denies with
    EPIC_CHILD_LOCAL_QC_NOT_VERIFIED. The call below is unchanged.

    Release merge leg (issue #1234): after the docs-only branch declines an explicit PR number, the
    gate calls Get-EpicMergeGateReleaseDecision (enforce-epic-merge-gate-release.ps1, byte-identical
    to the Claude copy) with the repository root and the docs-only no-checkpoint rule. When the
    repository commits .claude/release-commit-allowance.json, the leg admits a checkpoint-free
    gh pr merge <N> --match-head-commit <sha> whose changed paths that file lists and whose newest
    CI run on the head is a successful pull_request run; otherwise the deny gains
    " (release merge not applied: <CODE>: <detail>)" as its last term. Without the file the leg
    adds nothing and starts no process. A policy-level control, not a security control.
#>
[CmdletBinding()]
param()
$script:HookDependencyGuardLoadFailed = $false; try { . (Join-Path $PSScriptRoot 'hook-dependency-guard.ps1') } catch { $script:HookDependencyGuardLoadFailed = $true }

# Shared command-line parser (issue #545). The scope filter and the PR-number resolver below
# both run against the segment that structurally invokes `gh pr merge`, which is what keeps
# the two runtimes on one implementation of the same concern.
try { . (Join-Path $PSScriptRoot 'hook-command-scanner.ps1') } catch { Add-HookDependencyFailure -Name 'hook-command-scanner.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'hook-command-invocation.ps1') } catch { Add-HookDependencyFailure -Name 'hook-command-invocation.ps1' -ErrorRecord $_ }
# Merge and enqueue scope predicate and the PR selector reader (issue #952), byte-identical to the
# Claude copy.
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-command.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-command.ps1' -ErrorRecord $_ }
# Shared docs-only diff classification and the merge-side docs-only exemption (issue #927).
try { . (Join-Path $PSScriptRoot 'hook-docs-only-diff.ps1') } catch { Add-HookDependencyFailure -Name 'hook-docs-only-diff.ps1' -ErrorRecord $_ }
# Review guard under review_mode concurrent, byte-identical to the Claude copy (issue #1097).
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-review.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-review.ps1' -ErrorRecord $_ }
# Development-docs root module (issue #1035), a call-time dependency of the review guard: the published .codex/lib copy first, the self-hosted .claude/lib copy otherwise.
if (Test-Path -LiteralPath (Join-Path $PSScriptRoot '../lib/development-docs/DevelopmentDocsRoot.psm1') -PathType Leaf) {
    try { Import-Module (Join-Path $PSScriptRoot '../lib/development-docs/DevelopmentDocsRoot.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'DevelopmentDocsRoot.psm1' -ErrorRecord $_ }
}
else {
    try { Import-Module (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) '.claude/lib/development-docs/DevelopmentDocsRoot.psm1') -ErrorAction Stop } catch { Add-HookDependencyFailure -Name 'DevelopmentDocsRoot.psm1' -ErrorRecord $_ }
}
# Epic-child CI verification, byte-identical to the Claude copy (issue #1130).
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-child-ci.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-child-ci.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-regeneration.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-regeneration.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-release.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-release.ps1' -ErrorRecord $_ }
try { . (Join-Path $PSScriptRoot 'enforce-epic-merge-gate-direct.ps1') } catch { Add-HookDependencyFailure -Name 'enforce-epic-merge-gate-direct.ps1' -ErrorRecord $_ }

# Reason codes for the standalone-merge authorization branch (issue #670), spelled
# byte-identically to the Claude helpers file. Each of the four assignments below is the only
# place its code literal appears in this file.
$script:CodexStandaloneAbsentReasonCode = 'STANDALONE_MERGE_AUTHORIZATION_ABSENT'
$script:CodexStandalonePrMismatchReasonCode = 'STANDALONE_MERGE_AUTHORIZATION_PR_MISMATCH'
$script:CodexStandaloneMalformedReasonCode = 'STANDALONE_MERGE_AUTHORIZATION_MALFORMED'
$script:CodexStandaloneNotPrSpecificReasonCode = 'STANDALONE_MERGE_AUTHORIZATION_NOT_PR_SPECIFIC'

function ConvertFrom-CodexMergeJson {
    [CmdletBinding()]
    param([AllowNull()][AllowEmptyString()][string] $Raw, [Parameter(Mandatory)][string] $Name, [switch] $Optional)

    if ([string]::IsNullOrWhiteSpace($Raw)) {
        if ($Optional) {
            return $null
        }
        throw "EPIC_MERGE_GATE_BLOCKED: $Name is empty."
    }
    try {
        return $Raw | ConvertFrom-Json -ErrorAction Stop
    } catch {
        if ($Optional) {
            return $null
        }
        throw "EPIC_MERGE_GATE_BLOCKED: $Name is malformed JSON: $_"
    }
}

function Get-CodexMergeCommandPrNumber {
    <#
    .SYNOPSIS
        Resolve the explicit pull-request number of a gh pr merge invocation, or $null.
    .DESCRIPTION
        The number is resolved by Get-EpicMergeGateSelectorPrNumber in
        enforce-epic-merge-gate-command.ps1 (issue #952), the file shared byte-identically with
        the Claude runtime, from the segment that structurally invokes gh pr merge or gh api and
        from nowhere else. A leading cd <path> segment contributes no selector, so no digit run
        outside the merge segment can be mistaken for a pull-request number.
    .OUTPUTS
        System.Nullable[int]
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param([Parameter(Mandatory)][string] $Command)

    return Get-EpicMergeGateSelectorPrNumber -CommandText $Command
}

function Test-CodexChildMergeReady {
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Checkpoint)

    if ($null -eq $Checkpoint) {
        return $false
    }
    $properties = @($Checkpoint.PSObject.Properties.Name)
    return (
        $properties -contains 'epic_mode' -and
        $Checkpoint.epic_mode -is [bool] -and
        [bool]$Checkpoint.epic_mode -and
        $properties -contains 'step9_status' -and
        @('passed', 'verified') -contains [string]$Checkpoint.step9_status
    )
}

function Test-CodexEpicMergeReady {
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Checkpoint, [AllowNull()][Nullable[int]] $CommandPrNumber)

    if ($null -eq $Checkpoint -or
        @($Checkpoint.PSObject.Properties.Name) -notcontains 'epic_merge_pr' -or
        $null -eq $Checkpoint.epic_merge_pr) {
        return $false
    }
    $mergePr = $Checkpoint.epic_merge_pr
    if (@($mergePr.PSObject.Properties.Name) -notcontains 'ci_gate' -or
        $null -eq $mergePr.ci_gate -or
        [string]$mergePr.ci_gate.conclusion -ne 'success') {
        return $false
    }
    if ($null -ne $CommandPrNumber) {
        $parsed = 0
        if (@($mergePr.PSObject.Properties.Name) -notcontains 'pr_number' -or
            -not [int]::TryParse([string]$mergePr.pr_number, [ref]$parsed) -or
            $parsed -ne $CommandPrNumber) {
            return $false
        }
    }
    return $true
}

function Invoke-CodexEpicMergeDecision {
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [Parameter(Mandatory)][string] $PayloadRaw,
        [AllowNull()][AllowEmptyString()][string] $ChildCheckpointRaw,
        [AllowNull()][AllowEmptyString()][string] $EpicCheckpointRaw,
        [AllowNull()][AllowEmptyString()][string] $RepositoryRoot,
        [AllowNull()][scriptblock] $ReadEpicCheckpointText,
        [AllowNull()][scriptblock] $ReadChildCheckpointText
    )
    $dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix 'EPIC_MERGE_GATE_BLOCKED:'
    if ($null -ne $dependencyDecision) { return $dependencyDecision }

    $payload = ConvertFrom-CodexMergeJson -Raw $PayloadRaw -Name 'PreToolUse input'
    if ([string]$payload.tool_name -ne 'Bash') {
        return $null
    }
    $command = [string]$payload.tool_input.command
    # Direct-merge leg (issue #1246): runs before the scope filter when the readers are supplied; it decides only when Applies holds.
    if ($null -ne $ReadEpicCheckpointText -and $null -ne $ReadChildCheckpointText) {
        $sessionRoot = $RepositoryRoot
        $direct = Get-EpicMergeGateDirectMergeDecision -CommandText $command -GetSessionRoot ({ $sessionRoot }.GetNewClosure())-ReadEpicCheckpointText $ReadEpicCheckpointText -ReadChildCheckpointText $ReadChildCheckpointText
        if ($direct.Applies) { if ($direct.Allowed) { return $null } else { return [ordered]@{ hookSpecificOutput = [ordered]@{ hookEventName = 'PreToolUse'; permissionDecision = 'deny'; permissionDecisionReason = $direct.Reason } } } }
    }
    # Scope (issue #952): every gh pr merge invocation except a pure --disable-auto, and every gh api
    # merge or enqueue mutation, is gated; Test-EpicMergeGateCommandInScope holds the predicate.
    $inScope = Test-EpicMergeGateCommandInScope -CommandText $command
    if (-not $inScope -and -not (Test-EpicMergeGateReviewMergeText -CommandText $command)) {
        return $null
    }

    $prNumber = Get-CodexMergeCommandPrNumber -Command $command
    $child = ConvertFrom-CodexMergeJson -Raw $ChildCheckpointRaw -Name 'child checkpoint' -Optional

    # Review guard (issue #1097): inert without review_mode concurrent, so it precedes every allow branch.
    $reviewDecision = Get-EpicMergeGateReviewShapeDecision -CommandText $command -KnownCheckpoint $child -KnownPrNumber $prNumber
    if (-not $reviewDecision.Denied) {
        if (-not $inScope) {
            return $null
        }
        $reviewDecision = Get-EpicMergeGateReviewDecision -Checkpoint $child -CommandPrNumber $prNumber -GhRoot $RepositoryRoot -GitRoot $RepositoryRoot
        if (-not $reviewDecision.Denied) { $reviewDecision = Get-EpicMergeGateRegenerationDecision -Checkpoint $child }
    }
    if ($reviewDecision.Denied) {
        return [ordered]@{
            hookSpecificOutput = [ordered]@{
                hookEventName            = 'PreToolUse'
                permissionDecision       = 'deny'
                permissionDecisionReason = $reviewDecision.Reason
            }
        }
    }

    if (Test-CodexChildMergeReady -Checkpoint $child) {
        # Issue #1130: an epic child merges only on a verified CI run; a failure denies without fall-through.
        $childCi = Get-EpicMergeGateChildCiDecision -Checkpoint $child -CommandPrNumber $prNumber -GhRoot $RepositoryRoot
        if ($childCi.Verified) {
            return $null
        }
        return [ordered]@{
            hookSpecificOutput = [ordered]@{
                hookEventName            = 'PreToolUse'
                permissionDecision       = 'deny'
                permissionDecisionReason = $childCi.Reason
            }
        }
    }
    $epic = ConvertFrom-CodexMergeJson -Raw $EpicCheckpointRaw -Name 'epic checkpoint' -Optional
    if (Test-CodexEpicMergeReady -Checkpoint $epic -CommandPrNumber $prNumber) {
        return $null
    }

    # Standalone branch (issue #670), evaluated last and only for an explicit PR number: a
    # PR-specific authorization record bound to the payload session. Its deny keeps the gate
    # token first.
    if ($null -ne $prNumber) {
        $sessionId = [string]$payload.session_id
        $verdict = Test-CodexStandaloneMergeAuthorization -Checkpoints @($child, $epic) -CommandPrNumber $prNumber -SessionId $sessionId
        if ($verdict.Allowed) {
            return $null
        }
        # Docs-only branch (issue #927, OD-1): only when no checkpoint is present at the root.
        $docsOnlySuffix = ''
        if ([string]::IsNullOrWhiteSpace($ChildCheckpointRaw) -and [string]::IsNullOrWhiteSpace($EpicCheckpointRaw)) {
            $docsOnly = Get-DocsOnlyMergeExemption -CommandText $command -PrNumber $prNumber -WorktreeRoot $RepositoryRoot
            if ($docsOnly.Exempt) {
                return $null
            }
            $docsOnlySuffix = ' (docs-only exemption not applied: ' + $docsOnly.Reason + ')'
        }
        $release = Get-EpicMergeGateReleaseDecision -CommandText $command -PrNumber $prNumber -WorktreeRoot $RepositoryRoot -NoRecordingTarget ([string]::IsNullOrWhiteSpace($ChildCheckpointRaw) -and [string]::IsNullOrWhiteSpace($EpicCheckpointRaw)); if ($release.Allowed) { return $null }
        return [ordered]@{
            hookSpecificOutput = [ordered]@{
                hookEventName            = 'PreToolUse'
                permissionDecision       = 'deny'
                permissionDecisionReason = 'EPIC_MERGE_GATE_BLOCKED: ' + $verdict.ReasonCode + ': ' + $verdict.Message + $docsOnlySuffix + $release.Suffix
            }
        }
    }

    return [ordered]@{
        hookSpecificOutput = [ordered]@{
            hookEventName            = 'PreToolUse'
            permissionDecision       = 'deny'
            permissionDecisionReason = 'EPIC_MERGE_GATE_BLOCKED: a pull-request merge or merge-queue enqueue (gh pr merge with any method, --auto, or --admin, or a gh api merge or enqueue mutation) requires a safe epic child checkpoint or a successful final epic CI gate with a matching PR number.'
        }
    }
}

function Test-CodexStandalonePositiveInteger {
    <#
    .SYNOPSIS
        Report whether a parsed JSON value is an integer greater than zero; a digit string fails.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value)

    return (($Value -is [int] -or $Value -is [long]) -and $Value -gt 0)
}

function Test-CodexStandaloneText {
    <#
    .SYNOPSIS
        Report whether a value is a string whose trimmed length reaches a minimum.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([AllowNull()] $Value, [int] $MinimumLength = 1)

    return ($Value -is [string] -and $Value.Trim().Length -ge $MinimumLength)
}

function Get-CodexStandaloneField {
    <#
    .SYNOPSIS
        Read a named field off a parsed record, or $null; the unary comma keeps a
        one-element array from unrolling into its scalar.
    #>
    [CmdletBinding()]
    [OutputType([object], [object[]])]
    param([Parameter(Mandatory)] $Record, [Parameter(Mandatory)][string] $Name)

    $property = $Record.PSObject.Properties[$Name]
    if ($null -eq $property) {
        return $null
    }
    return , $property.Value
}

function Get-CodexStandaloneRecordFailure {
    <#
    .SYNOPSIS
        Return the first failing field of a matched record, or $null when every check passes.
    .DESCRIPTION
        Uses the same fixed order as the Claude helpers file: pr_url, issue_num, branch_name,
        authorized_by, authorized_at, basis, run_slug, session_id. branch_name is checked for
        presence only. A blank payload session fails closed.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] $Record, [AllowNull()][AllowEmptyString()][string] $SessionId)

    $prUrl = Get-CodexStandaloneField -Record $Record -Name 'pr_url'
    if (-not (Test-CodexStandaloneText -Value $prUrl) -or
        -not $prUrl.EndsWith('/pull/' + [string]$Record.pr_number, [System.StringComparison]::Ordinal)) {
        return 'pr_url'
    }
    if (-not (Test-CodexStandalonePositiveInteger -Value (Get-CodexStandaloneField -Record $Record -Name 'issue_num'))) {
        return 'issue_num'
    }
    foreach ($name in @('branch_name', 'authorized_by')) {
        if (-not (Test-CodexStandaloneText -Value (Get-CodexStandaloneField -Record $Record -Name $name))) {
            return $name
        }
    }
    $authorizedAt = Get-CodexStandaloneField -Record $Record -Name 'authorized_at'
    $parsedAt = [DateTime]::MinValue
    $timestampValid = $authorizedAt -is [DateTime] -or $authorizedAt -is [DateTimeOffset]
    if (-not $timestampValid -and (Test-CodexStandaloneText -Value $authorizedAt)) {
        $timestampValid = [DateTime]::TryParse(
            $authorizedAt,
            [System.Globalization.CultureInfo]::InvariantCulture,
            [System.Globalization.DateTimeStyles]::AdjustToUniversal -bor [System.Globalization.DateTimeStyles]::AssumeUniversal,
            [ref] $parsedAt)
    }
    if (-not $timestampValid) {
        return 'authorized_at'
    }
    if (-not (Test-CodexStandaloneText -Value (Get-CodexStandaloneField -Record $Record -Name 'basis') -MinimumLength 20)) {
        return 'basis'
    }
    if ($null -ne $Record.PSObject.Properties['run_slug'] -and
        -not (Test-CodexStandaloneText -Value (Get-CodexStandaloneField -Record $Record -Name 'run_slug'))) {
        return 'run_slug'
    }
    $recordSession = Get-CodexStandaloneField -Record $Record -Name 'session_id'
    if (-not (Test-CodexStandaloneText -Value $recordSession) -or
        [string]::IsNullOrWhiteSpace($SessionId) -or
        -not [string]::Equals($recordSession, $SessionId, [System.StringComparison]::Ordinal)) {
        return 'session_id'
    }
    return $null
}

function Test-CodexStandaloneMergeAuthorization {
    <#
    .SYNOPSIS
        Codex counterpart of the Claude standalone-merge authorization predicate.
    .DESCRIPTION
        Evaluates the parsed child and epic checkpoints with the same activation condition
        as the Claude side: a PR-specific record naming CommandPrNumber, with well-formed
        fields and a session_id equal to the payload session. Returns an object whose
        Allowed member is $true on success, or $false with ReasonCode and Message.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [AllowNull()][AllowEmptyCollection()][object[]] $Checkpoints,
        [Parameter(Mandatory)][int] $CommandPrNumber,
        [AllowNull()][AllowEmptyString()][string] $SessionId
    )

    $key = 'standalone_merge_authorizations'
    $present = $false
    $specific = $true
    $match = $null
    foreach ($checkpoint in @($Checkpoints)) {
        if ($checkpoint -isnot [System.Management.Automation.PSCustomObject] -or
            $null -eq $checkpoint.PSObject.Properties[$key]) {
            continue
        }
        $present = $true
        $block = $checkpoint.PSObject.Properties[$key].Value
        if ($block -isnot [System.Array] -or $block.Count -eq 0) {
            $specific = $false
            continue
        }
        foreach ($entry in $block) {
            $number = $null
            if ($entry -is [System.Management.Automation.PSCustomObject]) {
                $number = Get-CodexStandaloneField -Record $entry -Name 'pr_number'
            }
            if (-not (Test-CodexStandalonePositiveInteger -Value $number)) {
                $specific = $false
            } elseif ($null -eq $match -and $number -eq $CommandPrNumber) {
                $match = $entry
            }
        }
    }

    if (-not $present) {
        $code = $script:CodexStandaloneAbsentReasonCode
        $message = 'no orchestrator checkpoint carries an authorization record, but an authorized standalone merge path exists.'
    } elseif (-not $specific) {
        $code = $script:CodexStandaloneNotPrSpecificReasonCode
        $message = 'an orchestrator checkpoint carries the authorization key but names no specific pull request; a blanket flag is not an authorization record.'
    } elseif ($null -eq $match) {
        $code = $script:CodexStandalonePrMismatchReasonCode
        $message = "authorization records exist, but none names pull request $CommandPrNumber."
    } else {
        $field = Get-CodexStandaloneRecordFailure -Record $match -SessionId $SessionId
        if ($null -eq $field) {
            return [pscustomobject]@{ Allowed = $true; ReasonCode = $null; Message = $null }
        }
        $code = $script:CodexStandaloneMalformedReasonCode
        $message = "the matched authorization record has an invalid '$field'."
    }

    return [pscustomobject]@{
        Allowed    = $false
        ReasonCode = $code
        Message    = "$message To authorize a standalone merge, write a $key record naming this pull request and the current session_id into an orchestrator checkpoint, as described in .claude/rules/orchestrator-state.md."
    }
}

if ($MyInvocation.InvocationName -eq '.') {
    return
}
if ($script:HookDependencyGuardLoadFailed) { [Console]::Error.WriteLine('EPIC_MERGE_GATE_BLOCKED: hook-dependency-guard.ps1 failed to load; the gate fails closed.'); exit 2 }
$dependencyDecision = Get-HookDependencyFailureDecision -HookEvent PreToolUse -ReasonPrefix 'EPIC_MERGE_GATE_BLOCKED:'
if ($null -ne $dependencyDecision) { $dependencyDecision | ConvertTo-Json -Compress -Depth 5 | Write-Output; exit 0 }

try {
    $payloadRaw = [Console]::In.ReadToEnd()
    $repositoryRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $childPath = Join-Path $repositoryRoot 'artifacts/orchestration/orchestrator-state.json'
    $epicPath = Join-Path $repositoryRoot 'artifacts/orchestration/epic-orchestrator-state.json'
    $childRaw = if (Test-Path -LiteralPath $childPath -PathType Leaf) { Get-Content -Raw -LiteralPath $childPath } else { '' }
    $epicRaw = if (Test-Path -LiteralPath $epicPath -PathType Leaf) { Get-Content -Raw -LiteralPath $epicPath } else { '' }
    $readEpic = { param($Root) $p = Join-Path $Root 'artifacts/orchestration/epic-orchestrator-state.json'; if (Test-Path -LiteralPath $p -PathType Leaf) { Get-Content -Raw -LiteralPath $p } else { $null } }
    $readChild = { param($Root) $p = Join-Path $Root 'artifacts/orchestration/orchestrator-state.json'; if (Test-Path -LiteralPath $p -PathType Leaf) { Get-Content -Raw -LiteralPath $p } else { $null } }
    $decision = Invoke-CodexEpicMergeDecision -PayloadRaw $payloadRaw -ChildCheckpointRaw $childRaw -EpicCheckpointRaw $epicRaw -RepositoryRoot $repositoryRoot -ReadEpicCheckpointText $readEpic -ReadChildCheckpointText $readChild
    if ($null -ne $decision) {
        $decision | ConvertTo-Json -Compress -Depth 5 | Write-Output
    }
    exit 0
} catch {
    [Console]::Error.WriteLine([string]$_)
    exit 2
}
