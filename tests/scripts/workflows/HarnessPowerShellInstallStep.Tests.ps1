#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.4.0' }
Set-StrictMode -Version Latest

<#
.SYNOPSIS
    Runs the text of the 'Install Pester and PSScriptAnalyzer' step of harness-powershell.yml against
    stubbed gallery and module commands (issue #1368).

.DESCRIPTION
    The step text is read from the workflow and run as a script block. The PowerShellGet commands are
    replaced with test-scope stubs and mocks and Get-Module is mocked, so no case reaches the network,
    installs a module, or starts a process. A mock simulates the exit of a native command by assigning
    $global:LASTEXITCODE, which each case saves and restores.
#>

BeforeAll {
    . (Join-Path $PSScriptRoot 'HarnessSelfTestWorkflow.Helpers.ps1')
    $script:StepName = 'Install Pester and PSScriptAnalyzer'
    $workflowPath = Join-Path $PSScriptRoot '../../../.github/workflows/harness-powershell.yml'
    $lines = [string[]] @(Get-Content -LiteralPath $workflowPath)
    $script:Steps = @(Get-HstwStep -JobBlock (Get-HstwJob -Line $lines -Job 'powershell') | Where-Object { $_.Name -ceq $script:StepName })
    $script:StepText = if ($script:Steps.Count -eq 1) { (Get-HstwRunLine -StepLine $script:Steps[0].Line) -join "`n" } else { '' }

    # A function takes precedence over the PowerShellGet command of the same name, so Pester never
    # builds mock metadata from the real command.
    function Get-PSRepository {
        [CmdletBinding()]
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidOverwritingBuiltInCmdlets', '', Justification = 'Test stub that keeps the step from reaching PowerShellGet.')]
        param([string] $Name)
        $null = $Name
    }
    function Register-PSRepository {
        [CmdletBinding()]
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidOverwritingBuiltInCmdlets', '', Justification = 'Test stub that keeps the step from reaching PowerShellGet.')]
        param([switch] $Default)
        $null = $Default
    }
    function Set-PSRepository {
        [CmdletBinding(SupportsShouldProcess)]
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidOverwritingBuiltInCmdlets', '', Justification = 'Test stub that keeps the step from reaching PowerShellGet.')]
        param([string] $Name, [string] $InstallationPolicy)
        if ($PSCmdlet.ShouldProcess($Name, $InstallationPolicy)) { $null = $Name }
    }
    function Install-Module {
        [CmdletBinding()]
        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidOverwritingBuiltInCmdlets', '', Justification = 'Test stub that keeps the step from reaching PowerShellGet.')]
        param([string] $Name, [string] $RequiredVersion, [string] $Scope, [switch] $Force, [switch] $SkipPublisherCheck)
        $null = $Name, $RequiredVersion, $Scope, $Force, $SkipPublisherCheck
    }

    # Runs the step text as the runner does, with terminating errors, and returns its warnings.
    function Invoke-InstallStep {
        [CmdletBinding()]
        param()
        $ErrorActionPreference = 'Stop'
        $block = [scriptblock]::Create($script:StepText)
        & $block 3>&1 | Where-Object { $_ -is [System.Management.Automation.WarningRecord] } | ForEach-Object { $_.Message }
    }
}

Describe 'harness-powershell install step (issue #1368)' {
    BeforeEach {
        $script:SavedExitCode = Get-Variable -Name LASTEXITCODE -Scope Global -ValueOnly -ErrorAction Ignore
        $global:LASTEXITCODE = 5
        $script:GalleryPresent = $true
        $script:PresentVersion = @{ Pester = @('6.2.0'); PSScriptAnalyzer = @('1.25.0') }

        Mock Get-PSRepository { if ($script:GalleryPresent) { [pscustomobject]@{ Name = 'PSGallery' } } }
        Mock Register-PSRepository { }
        Mock Set-PSRepository { }
        Mock Install-Module { }
        Mock Get-Module {
            $moduleName = [string] $Name
            foreach ($version in $script:PresentVersion[$moduleName]) {
                [pscustomobject]@{ Name = $moduleName; Version = [version] $version }
            }
        }
    }

    AfterEach {
        $global:LASTEXITCODE = $script:SavedExitCode
    }

    It 'WF01 finds the install step in job powershell' {
        $script:Steps.Count | Should -Be 1
        $script:StepText | Should -Match 'Install-Module'
        $script:StepText | Should -Not -Match 'PoshQC' -Because 'copy mode has no PoshQC'
    }

    It 'WF02 registers an absent gallery, trusts it, and resets the exit code' {
        $script:GalleryPresent = $false
        Mock Register-PSRepository { $global:LASTEXITCODE = 1 }

        $null = Invoke-InstallStep

        Should -Invoke Register-PSRepository -Times 1 -Exactly
        Should -Invoke Set-PSRepository -Times 1 -Exactly -ParameterFilter { $Name -eq 'PSGallery' -and $InstallationPolicy -eq 'Trusted' }
        $global:LASTEXITCODE | Should -Be 0
    }

    It 'WF03 does not register a gallery that is present' {
        $null = Invoke-InstallStep

        Should -Invoke Register-PSRepository -Times 0 -Exactly
    }

    It 'WF04 warns and succeeds when registration throws' {
        $script:GalleryPresent = $false
        Mock Register-PSRepository { throw 'registration failed' }

        $warnings = @(Invoke-InstallStep)

        @($warnings | Where-Object { $_ -like '*registration failed*' }).Count | Should -Be 1
        $global:LASTEXITCODE | Should -Be 0
    }

    It 'WF05 warns and succeeds when the trust change fails' {
        Mock Set-PSRepository { throw 'trust denied' }

        $warnings = @(Invoke-InstallStep)

        Should -Invoke Set-PSRepository -Times 1 -Exactly
        @($warnings | Where-Object { $_ -like '*trust denied*' }).Count | Should -Be 1
        $global:LASTEXITCODE | Should -Be 0
    }

    It 'WF06 warns with the error text when the Pester install throws' {
        Mock Install-Module { throw 'pester install failed' } -ParameterFilter { $Name -eq 'Pester' }

        $warnings = @(Invoke-InstallStep)

        @($warnings | Where-Object { $_ -like '*pester install failed*' }).Count | Should -Be 1
        Should -Invoke Install-Module -Times 1 -Exactly -ParameterFilter { $Name -eq 'Pester' -and $PesterBoundParameters['ErrorAction'] -eq 'Stop' }
        Should -Invoke Install-Module -Times 1 -Exactly -ParameterFilter { $Name -eq 'PSScriptAnalyzer' -and $PesterBoundParameters['ErrorAction'] -eq 'Stop' }
        $global:LASTEXITCODE | Should -Be 0
    }

    It 'WF07 warns with the error text when the PSScriptAnalyzer install throws' {
        Mock Install-Module { throw 'analyzer install failed' } -ParameterFilter { $Name -eq 'PSScriptAnalyzer' }

        $warnings = @(Invoke-InstallStep)

        @($warnings | Where-Object { $_ -like '*analyzer install failed*' }).Count | Should -Be 1
        $global:LASTEXITCODE | Should -Be 0
    }

    It 'WF08 throws naming a missing PSScriptAnalyzer' {
        $script:PresentVersion.PSScriptAnalyzer = @()

        { Invoke-InstallStep } | Should -Throw -ExpectedMessage '*PSScriptAnalyzer*'

        $global:LASTEXITCODE | Should -Be 5
    }

    It 'WF09 throws naming a missing Pester' {
        $script:PresentVersion.Pester = @()

        { Invoke-InstallStep } | Should -Throw -ExpectedMessage '*Pester*'

        $global:LASTEXITCODE | Should -Be 5
    }

    It 'WF10 throws naming Pester when only 7.0.0 is present' {
        $script:PresentVersion.Pester = @('7.0.0')

        { Invoke-InstallStep } | Should -Throw -ExpectedMessage '*Pester*'

        $global:LASTEXITCODE | Should -Be 5
    }

    It 'WF11 throws naming PSScriptAnalyzer when only 1.24.0 is present' {
        $script:PresentVersion.PSScriptAnalyzer = @('1.24.0')

        { Invoke-InstallStep } | Should -Throw -ExpectedMessage '*PSScriptAnalyzer*'

        $global:LASTEXITCODE | Should -Be 5
    }

    It 'WF12 contains no exit statement' {
        $parseErrors = $null
        $tree = [System.Management.Automation.Language.Parser]::ParseInput($script:StepText, [ref] $null, [ref] $parseErrors)

        $parseErrors | Should -BeNullOrEmpty
        @($tree.FindAll({ param($node) $node -is [System.Management.Automation.Language.ExitStatementAst] }, $true)).Count | Should -Be 0
    }

    It 'WF13 accepts newer supported versions and requests the pinned versions' {
        $script:PresentVersion = @{ Pester = @('6.9.0'); PSScriptAnalyzer = @('1.26.0') }

        { Invoke-InstallStep } | Should -Not -Throw

        Should -Invoke Install-Module -Times 1 -Exactly -ParameterFilter { $Name -eq 'Pester' -and $RequiredVersion -eq '6.2.0' }
        Should -Invoke Install-Module -Times 1 -Exactly -ParameterFilter { $Name -eq 'PSScriptAnalyzer' -and $RequiredVersion -eq '1.25.0' }
    }

    It 'WF14 throws naming Pester when only 6.1.0 is present' {
        $script:PresentVersion.Pester = @('6.1.0')

        { Invoke-InstallStep } | Should -Throw -ExpectedMessage '*Pester*'

        $global:LASTEXITCODE | Should -Be 5
    }
}
