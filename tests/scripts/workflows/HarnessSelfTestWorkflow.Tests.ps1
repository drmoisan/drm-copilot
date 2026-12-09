#Requires -Version 7.0
Set-StrictMode -Version Latest

<#
.SYNOPSIS
    Contract table W of issue #1247 over .github/workflows/_harness-self-test.yml, the harness-self-test job
    of ci.yml, and the packaging steps of _drm-harness-extension-tests.yml.
.DESCRIPTION
    Each row of table W is written literally as a list of checks: a key map at one indent of a block (exact
    keys and values), or the lines of a block. The completeness check runs in both directions over the
    scope table W states, with an in-memory negative case. Workflows are read in place; nothing is written.
#>

BeforeDiscovery {
    $c = { param($Path, $Indent, $Map, $Step = $null, $Sub = $null) @{ Path = $Path; Indent = $Indent; Map = $Map; Step = $Step; Sub = $Sub } }
    $jobRow = {
        param($Id, $Job, $Stem, $With)
        @{ Id = $Id; File = '_harness-self-test.yml'; Checks = @(
                (& $c @('jobs:', "  ${Job}:") 4 ([ordered]@{ needs = 'select'; if = "`${{ needs.select.outputs.$Stem == 'true' }}"; uses = "./.github/workflows/harness-$Stem.yml"; with = '' }))
                (& $c @('jobs:', "  ${Job}:", '    with:') 6 $With)
            ) }
    }
    $download = {
        param($Id, $Job, $Artifact)
        @{ Id = $Id; File = '_harness-self-test.yml'; Checks = @(
                (& $c @('jobs:', '  verify:') 8 ([ordered]@{ name = "Download $Artifact"; if = "`${{ needs.$Job.result == 'success' }}"; 'continue-on-error' = 'true'; uses = 'actions/download-artifact@v8'; with = '' }) "Download $Artifact")
                (& $c @('jobs:', '  verify:') 10 ([ordered]@{ name = $Artifact; path = "artifacts/harness-self-test/$Artifact" }) "Download $Artifact" '        with:')
            ) }
    }
    $script:TableW = @(
        @{ Id = 'W01'; File = '_harness-self-test.yml'; Checks = @((& $c @('on:', '  workflow_call:') 4 ([ordered]@{ inputs = '' }))) }
        @{ Id = 'W02'; File = '_harness-self-test.yml'; Checks = @((& $c @('on:', '  workflow_call:', '    inputs:', '      select-all:') 8 ([ordered]@{ description = 'Run every harness job regardless of the changed paths.'; type = 'boolean'; default = 'false'; required = 'false' }))) }
        @{ Id = 'W03'; File = '_harness-self-test.yml'; Checks = @((& $c @('on:', '  workflow_dispatch:') 4 ([ordered]@{}))) }
        @{ Id = 'W04'; File = '_harness-self-test.yml'; Lines = @('on:', '  schedule:'); Expected = @('- cron: "17 5 * * 1"') }
        @{ Id = 'W05'; File = '_harness-self-test.yml'; Checks = @((& $c @('permissions:') 2 ([ordered]@{ contents = 'read' })), (& $c @('on:') 2 ([ordered]@{ workflow_call = ''; workflow_dispatch = ''; schedule = '' }))) }
        @{ Id = 'W06'; File = '_harness-self-test.yml'; Checks = @(
                (& $c @('jobs:', '  select:') 4 ([ordered]@{ 'runs-on' = 'ubuntu-latest'; outputs = ''; steps = '' }))
                (& $c @('jobs:', '  select:', '    outputs:') 6 ([ordered]@{ dotnet = '${{ steps.select.outputs.dotnet }}'; powershell = '${{ steps.select.outputs.powershell }}'; python = '${{ steps.select.outputs.python }}'; typescript = '${{ steps.select.outputs.typescript }}' }))
            ) }
        @{ Id = 'W07'; File = '_harness-self-test.yml'; Checks = @(
                (& $c @('jobs:', '  select:') 8 ([ordered]@{ name = 'Check out repository'; uses = 'actions/checkout@v7'; with = '' }) 'Check out repository')
                (& $c @('jobs:', '  select:') 10 ([ordered]@{ 'fetch-depth' = '0'; 'persist-credentials' = 'false' }) 'Check out repository' '        with:')
            ) }
        @{ Id = 'W08'; File = '_harness-self-test.yml'; RunJob = 'select'; RunStep = 'Select stems'; RunContains = "./scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode Select -SelectAll:(`$env:SELECT_ALL -eq 'true')"; Checks = @(
                (& $c @('jobs:', '  select:') 8 ([ordered]@{ name = 'Select stems'; id = 'select'; shell = 'pwsh'; env = ''; run = '|' }) 'Select stems')
                (& $c @('jobs:', '  select:') 10 ([ordered]@{ SELECT_ALL = '${{ inputs.select-all == true }}' }) 'Select stems' '        env:')
            ) }
        (& $jobRow 'W09' 'dotnet-modern' 'dotnet' ([ordered]@{ variant = 'modern'; working_directory = 'tests/fixtures/harness-ci/dotnet-modern'; artifact_name = 'dotnet-coverage' }))
        (& $jobRow 'W10' 'dotnet-legacy' 'dotnet' ([ordered]@{ variant = 'legacy'; working_directory = 'tests/fixtures/harness-ci/dotnet-legacy'; artifact_name = 'dotnet-coverage-legacy' }))
        (& $jobRow 'W11' 'python' 'python' ([ordered]@{ working_directory = 'tests/fixtures/harness-ci/python'; artifact_name = 'python-coverage-self-test' }))
        (& $jobRow 'W12' 'typescript' 'typescript' ([ordered]@{ working_directory = 'tests/fixtures/harness-ci/typescript' }))
        (& $jobRow 'W13' 'powershell-reference' 'powershell' ([ordered]@{ poshqc = 'true'; harness_repository = '${{ github.repository }}'; harness_ref = '${{ github.sha }}'; working_directory = 'tests/fixtures/harness-ci/powershell'; artifact_name = 'powershell-coverage' }))
        (& $jobRow 'W14' 'powershell-copy' 'powershell' ([ordered]@{ poshqc = 'false'; working_directory = 'tests/fixtures/harness-ci/powershell'; artifact_name = 'powershell-coverage-copy' }))
        @{ Id = 'W15'; File = '_harness-self-test.yml'; Checks = @((& $c @('jobs:', '  verify:') 4 ([ordered]@{ needs = '[select, dotnet-modern, dotnet-legacy, python, typescript, powershell-reference, powershell-copy]'; if = '${{ always() }}'; 'runs-on' = 'ubuntu-latest'; steps = '' }))) }
        @{ Id = 'W16'; File = '_harness-self-test.yml'; Checks = @(
                (& $c @('jobs:', '  verify:') 8 ([ordered]@{ name = 'Check out repository'; uses = 'actions/checkout@v7'; with = '' }) 'Check out repository')
                (& $c @('jobs:', '  verify:') 10 ([ordered]@{ 'persist-credentials' = 'false' }) 'Check out repository' '        with:')
            ) }
        (& $download 'W17' 'dotnet-modern' 'dotnet-coverage')
        (& $download 'W18' 'dotnet-legacy' 'dotnet-coverage-legacy')
        (& $download 'W19' 'python' 'python-coverage-self-test')
        (& $download 'W20' 'typescript' 'typescript-coverage')
        (& $download 'W21' 'powershell-reference' 'powershell-coverage')
        (& $download 'W22' 'powershell-copy' 'powershell-coverage-copy')
        @{ Id = 'W23'; File = '_harness-self-test.yml'; RunJob = 'verify'; RunStep = 'Verify self-test artifacts'; RunContains = './scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode VerifyArtifacts -NeedsJson $env:NEEDS_JSON -ArtifactRoot artifacts/harness-self-test'; Checks = @(
                (& $c @('jobs:', '  verify:') 8 ([ordered]@{ name = 'Verify self-test artifacts'; shell = 'pwsh'; env = ''; run = '|' }) 'Verify self-test artifacts')
                (& $c @('jobs:', '  verify:') 10 ([ordered]@{ NEEDS_JSON = '${{ toJSON(needs) }}' }) 'Verify self-test artifacts' '        env:')
            ) }
    )

    # The table W scope of _harness-self-test.yml, from the rows above.
    $script:SelfTestScope = [string[]] @(
        'trigger:workflow_call', 'trigger:workflow_dispatch', 'trigger:schedule', 'input:select-all', 'permission:contents',
        'job:select', 'job:select:outputs', 'step:select:Check out repository', 'step:select:Select stems'
        foreach ($job in 'dotnet-modern', 'dotnet-legacy', 'python', 'typescript', 'powershell-reference', 'powershell-copy') { "job:$job"; "job:${job}:needs"; "job:${job}:if"; "job:${job}:uses"; "job:${job}:with" }
        'job:verify', 'job:verify:needs', 'job:verify:if', 'step:verify:Check out repository'
        foreach ($artifact in 'dotnet-coverage', 'dotnet-coverage-legacy', 'python-coverage-self-test', 'typescript-coverage', 'powershell-coverage', 'powershell-coverage-copy') { "step:verify:Download $artifact" }
        'step:verify:Verify self-test artifacts'
    )
}

BeforeAll {
    . (Join-Path -Path $PSScriptRoot -ChildPath 'HarnessSelfTestWorkflow.Helpers.ps1')
    $script:RepoRoot = (Resolve-Path -LiteralPath (Join-Path -Path $PSScriptRoot -ChildPath '../../..')).ProviderPath
    Import-Module (Join-Path -Path $script:RepoRoot -ChildPath 'scripts/ci/HarnessSelfTest.psm1') -Force
    $script:Workflow = @{}
    foreach ($name in '_harness-self-test.yml', 'ci.yml', '_drm-harness-extension-tests.yml') {
        $script:Workflow[$name] = [string[]] (Get-Content -Raw -LiteralPath (Join-Path -Path $script:RepoRoot -ChildPath ".github/workflows/$name")).Replace("`r`n", "`n").Split("`n")
    }

    function Get-HstwCheckBlock {
        <#
        .SYNOPSIS
            Returns the block a check names: the nested headers, then optionally one step and one header inside it.
        #>
        [CmdletBinding()]
        [OutputType([object[]])]
        param([Parameter(Mandatory = $true)][AllowEmptyString()][string[]] $Line, [Parameter(Mandatory = $true)][hashtable] $Check)

        $block = $Line
        foreach ($header in $Check.Path) { $block = Get-HstwBlock -Line $block -Header $header }
        if ($null -ne $Check.Step) {
            $step = @(Get-HstwStep -JobBlock $block | Where-Object { $_.Name -ceq $Check.Step })
            if ($step.Count -ne 1) { return , @() }
            $block = $step[0].Line
            if ($null -ne $Check.Sub) { $block = Get-HstwBlock -Line $block -Header $Check.Sub }
        }
        return , [string[]] $block
    }

    function Assert-HstwRow {
        <#
        .SYNOPSIS
            Asserts every check of one table W row against a workflow line array.
        #>
        [CmdletBinding()]
        param([Parameter(Mandatory = $true)][AllowEmptyString()][string[]] $Line, [Parameter(Mandatory = $true)][hashtable] $Row)

        foreach ($check in @($Row['Checks'] | Where-Object { $null -ne $_ })) {
            $actual = Get-HstwKeyMap -Block (Get-HstwCheckBlock -Line $Line -Check $check) -Indent $check.Indent
            (@($actual.Keys) -join ',') | Should -BeExactly (@($check.Map.Keys) -join ',') -Because "$($Row.Id) requires exactly these keys at $($check.Path -join ' > ') $($check.Step)"
            foreach ($key in $check.Map.Keys) { $actual[$key] | Should -BeExactly $check.Map[$key] -Because "$($Row.Id) requires $key" }
        }
        if ($Row.ContainsKey('Lines')) {
            $block = $Line
            foreach ($header in $Row.Lines) { $block = Get-HstwBlock -Line $block -Header $header }
            (@($block | Where-Object { $_.Trim().Length -gt 0 } | ForEach-Object { $_.Trim() }) -join '|') | Should -BeExactly ($Row.Expected -join '|')
        }
        if ($Row.ContainsKey('RunContains')) {
            $step = @(Get-HstwStep -JobBlock (Get-HstwJob -Line $Line -Job $Row.RunJob) | Where-Object { $_.Name -ceq $Row.RunStep })
            $run = Get-HstwRunLine -StepLine $step[0].Line
            ($run -join "`n").Contains($Row.RunContains) | Should -BeTrue -Because "$($Row.Id) requires the run call"
            $run[-1] | Should -BeExactly 'exit $LASTEXITCODE'
        }
    }
}

Describe '_harness-self-test.yml contract (table W)' {
    It '_harness-self-test.yml matches contract row <Id>' -ForEach $script:TableW {
        Assert-HstwRow -Line $script:Workflow[$File] -Row $_
    }

    It '_harness-self-test.yml has no trigger, input, permission, job, needs, if, output, uses, with, name, or step outside table W' -ForEach @(@{ Scope = $script:SelfTestScope }) {
        $result = Compare-HstwScope -Actual (Get-HstwSelfTestScope -Line $script:Workflow['_harness-self-test.yml']) -Expected $Scope
        $result.Extra | Should -BeNullOrEmpty
        $result.Removed | Should -BeNullOrEmpty
    }

    It 'completeness check reports an extra job and a removed row in an in-memory _harness-self-test.yml' -ForEach @(@{ Scope = $script:SelfTestScope }) {
        $text = ($script:Workflow['_harness-self-test.yml'] -join "`n").Replace('  typescript:', '  extra-job:')

        $result = Compare-HstwScope -Actual (Get-HstwSelfTestScope -Line $text.Split("`n")) -Expected $Scope

        $result.Extra | Should -Contain 'job:extra-job'
        $result.Removed | Should -Contain 'job:typescript'
    }

    It 'Get-HarnessSelfTestMatrix equals the six rows of the normative self-test table' {
        $rows = @(Get-HarnessSelfTestMatrix)
        $jobs = @((Get-HstwKeyMap -Block (Get-HstwBlock -Line $script:Workflow['_harness-self-test.yml'] -Header 'jobs:') -Indent 2).Keys)

        @($rows | ForEach-Object { $_.Job }) | Should -Be @($jobs | Where-Object { $_ -cnotin @('select', 'verify') })
        foreach ($row in $rows) {
            $with = Get-HstwKeyMap -Block (Get-HstwBlock -Line (Get-HstwJob -Line $script:Workflow['_harness-self-test.yml'] -Job $row.Job) -Header '    with:') -Indent 6
            $with['working_directory'] | Should -BeExactly $row.FixtureFolder
            (Get-HstwKeyMap -Block (Get-HstwJob -Line $script:Workflow['_harness-self-test.yml'] -Job $row.Job) -Indent 4)['uses'] | Should -BeExactly "./$($row.Workflow)"
            if ($with.Contains('artifact_name')) { $with['artifact_name'] | Should -BeExactly $row.ArtifactName } else { $row.ArtifactName | Should -BeExactly 'typescript-coverage' }
        }
    }

    It '_harness-self-test.yml reads no github.event, github.base_ref, or github.head_ref expression' {
        $pattern = 'github\.(event|base_ref|head_ref)'
        @($script:Workflow['_harness-self-test.yml'] | Where-Object { $_ -match $pattern }).Count | Should -Be 0
        @($script:Workflow['_harness-self-test.yml'] | Where-Object { $_ -match '^\s*(paths|paths-ignore):' }).Count | Should -Be 0
        @('        if: ${{ github.event.pull_request.base.sha }}' | Where-Object { $_ -match $pattern }).Count | Should -Be 1 -Because 'the check fails for an in-memory line that reads the event'
    }

    It 'every pwsh run block in _harness-self-test.yml ends with an explicit exit' {
        $missing = {
            param([string[]] $Line)
            foreach ($job in (Get-HstwKeyMap -Block (Get-HstwBlock -Line $Line -Header 'jobs:') -Indent 2).Keys) {
                foreach ($step in @(Get-HstwStep -JobBlock (Get-HstwJob -Line $Line -Job $job))) {
                    if ((Get-HstwKeyMap -Block $step.Line -Indent 8)['shell'] -ceq 'pwsh') {
                        $run = Get-HstwRunLine -StepLine $step.Line
                        if ($run.Count -eq 0 -or $run[-1] -notmatch '^exit ') { "${job}: $($step.Name)" }
                    }
                }
            }
        }

        @(& $missing $script:Workflow['_harness-self-test.yml']) | Should -BeNullOrEmpty
        $broken = ($script:Workflow['_harness-self-test.yml'] -join "`n").Replace("-ArtifactRoot artifacts/harness-self-test`n          exit `$LASTEXITCODE", '-ArtifactRoot artifacts/harness-self-test')
        @(& $missing $broken.Split("`n")) | Should -Be @('verify: Verify self-test artifacts')
    }
}

Describe 'ci.yml harness-self-test contract (table W)' {
    It 'ci.yml matches contract row <Id>' -ForEach @(
        @{ Id = 'W24'; Checks = @(
                @{ Path = @('jobs:', '  harness-self-test:'); Indent = 4; Step = $null; Sub = $null; Map = [ordered]@{ needs = 'changes'; if = "`${{ !cancelled() && needs.changes.outputs.code != 'false' }}"; permissions = ''; uses = './.github/workflows/_harness-self-test.yml' } }
                @{ Path = @('jobs:', '  harness-self-test:', '    permissions:'); Indent = 6; Step = $null; Sub = $null; Map = [ordered]@{ contents = 'read' } }
            ) }
        @{ Id = 'W25'; Lines = @('jobs:', '  ci-required-gate:', '    needs:'); Contains = '- harness-self-test' }
    ) {
        if ($_.ContainsKey('Contains')) {
            $block = $script:Workflow['ci.yml']
            foreach ($header in $_.Lines) { $block = Get-HstwBlock -Line $block -Header $header }
            @($block | ForEach-Object { $_.Trim() }) | Should -Contain $_.Contains
        } else {
            Assert-HstwRow -Line $script:Workflow['ci.yml'] -Row $_
        }
    }

    It 'names every key of the harness-self-test job in table W and no other' {
        $keys = @((Get-HstwKeyMap -Block (Get-HstwJob -Line $script:Workflow['ci.yml'] -Job 'harness-self-test') -Indent 4).Keys)

        $result = Compare-HstwScope -Actual $keys -Expected @('needs', 'if', 'permissions', 'uses')

        $result.Extra | Should -BeNullOrEmpty
        $result.Removed | Should -BeNullOrEmpty
    }

    It 'completeness check reports an extra with key in an in-memory harness-self-test job' {
        $text = ($script:Workflow['ci.yml'] -join "`n").Replace("    uses: ./.github/workflows/_harness-self-test.yml`n", "    with:`n      select-all: true`n")
        $keys = @((Get-HstwKeyMap -Block (Get-HstwJob -Line $text.Split("`n") -Job 'harness-self-test') -Indent 4).Keys)

        $result = Compare-HstwScope -Actual $keys -Expected @('needs', 'if', 'permissions', 'uses')

        $result.Extra | Should -Be @('with')
        $result.Removed | Should -Be @('uses')
    }
}

Describe '_drm-harness-extension-tests.yml packaging contract (table W)' {
    BeforeAll {
        $script:PackagingIf = "`${{ inputs.run-heavy && matrix.os == 'ubuntu-latest' }}"

        function Get-HstwStepAfterTest {
            <#
            .SYNOPSIS
                Returns the step names after step "Run extension unit/integration tests".
            #>
            [CmdletBinding()]
            [OutputType([object[]])]
            param([Parameter(Mandatory = $true)][AllowEmptyString()][string[]] $Line)

            $names = @(Get-HstwStep -JobBlock (Get-HstwJob -Line $Line -Job 'drm-harness-extension-tests') | ForEach-Object { $_.Name })
            $index = [Array]::IndexOf($names, 'Run extension unit/integration tests')
            return , [string[]] @($names | Select-Object -Skip ($index + 1))
        }
    }

    It '_drm-harness-extension-tests.yml matches contract row <Id>' -ForEach @(
        @{ Id = 'W26'; Step = 'Compile extension for packaging'; Keys = @('name', 'if', 'shell', 'run'); WorkingDirectory = $null; Contains = 'npm --prefix extensions/drm-harness run compile' }
        @{ Id = 'W27'; Step = 'Package extension VSIX'; Keys = @('name', 'if', 'shell', 'working-directory', 'run'); WorkingDirectory = 'extensions/drm-harness'; Contains = 'npx --yes @vscode/vsce package --out ../../artifacts/vsix/ci-check.vsix' }
        @{ Id = 'W28'; Step = 'Verify packaged harness workflows'; Keys = @('name', 'if', 'shell', 'run'); WorkingDirectory = $null; Contains = './scripts/ci/Invoke-HarnessSelfTest.ps1 -Mode VerifyPackage -VsixPath artifacts/vsix/ci-check.vsix' }
        @{ Id = 'W29'; Order = @('Compile extension for packaging', 'Package extension VSIX', 'Verify packaged harness workflows') }
    ) {
        $line = $script:Workflow['_drm-harness-extension-tests.yml']
        if ($_.ContainsKey('Order')) {
            (Get-HstwStepAfterTest -Line $line) | Should -Be $_.Order
            return
        }
        $found = @(Get-HstwStep -JobBlock (Get-HstwJob -Line $line -Job 'drm-harness-extension-tests') | Where-Object { $_.Name -ceq $Step })
        $found.Count | Should -Be 1
        $map = Get-HstwKeyMap -Block $found[0].Line -Indent 8
        (@($map.Keys) -join ',') | Should -BeExactly ($Keys -join ',')
        $map['if'] | Should -BeExactly $script:PackagingIf
        $map['shell'] | Should -BeExactly 'pwsh'
        if ($null -ne $WorkingDirectory) { $map['working-directory'] | Should -BeExactly $WorkingDirectory }
        $run = Get-HstwRunLine -StepLine $found[0].Line
        ($run -join "`n").Contains($Contains) | Should -BeTrue
        $run[-1] | Should -BeExactly 'exit $LASTEXITCODE'
        if ($Id -ceq 'W27') { $run[0] | Should -BeExactly 'New-Item -ItemType Directory -Force -Path ../../artifacts/vsix | Out-Null' }
    }

    It 'completeness check reports an extra step after the test step in an in-memory _drm-harness-extension-tests.yml' {
        $expected = @('Compile extension for packaging', 'Package extension VSIX', 'Verify packaged harness workflows')
        $text = ($script:Workflow['_drm-harness-extension-tests.yml'] -join "`n").Replace('      - name: Package extension VSIX', '      - name: Upload VSIX')
        $text = $text + "`n      - name: Extra step`n        run: echo extra`n"

        $result = Compare-HstwScope -Actual (Get-HstwStepAfterTest -Line $text.Split("`n")) -Expected $expected

        $result.Extra | Should -Be @('Upload VSIX', 'Extra step')
        $result.Removed | Should -Be @('Package extension VSIX')
        (Compare-HstwScope -Actual (Get-HstwStepAfterTest -Line $script:Workflow['_drm-harness-extension-tests.yml']) -Expected $expected).Extra | Should -BeNullOrEmpty
    }
}
