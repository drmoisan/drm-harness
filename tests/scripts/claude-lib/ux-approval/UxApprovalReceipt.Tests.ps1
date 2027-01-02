#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of the approval receipt parser, builder, store root, and writer (issue #1327).

.DESCRIPTION
    Every prompt, receipt, profile, and repository root is a synthetic fixture and carries the
    word fixture in its data. No file is created: the profile path, directory creation, file
    existence, and file write pass through scriptblock seams that record their arguments.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:LibraryRoot = Join-Path $script:RepoRoot '.claude/lib/ux-approval'
    Import-Module (Join-Path $script:LibraryRoot 'UxApprovalReceipt.psm1') -Force -ErrorAction Stop
    . (Join-Path $script:RepoRoot '.codex/hooks/codex-authority-store.ps1')

    $script:FixtureRoot = '/synthetic-worktrees/fixture-app'
    $script:FixtureProfile = '/synthetic-profiles/fixture-user'
    $script:FixturePrompt = '/ux-approve G2 fixture-option-b'
    $script:FixtureNow = [datetime]::new(2027, 1, 1, 10, 0, 0, [System.DateTimeKind]::Utc)

    function Get-FixtureSha256 {
        <# .SYNOPSIS Return the lowercase hexadecimal SHA-256 of a byte array. #>
        param([byte[]] $Byte)
        return [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($Byte)).ToLowerInvariant()
    }

    function Get-FixtureReceipt {
        <# .SYNOPSIS Build one fixture receipt; Extra overrides or adds builder arguments. #>
        param([hashtable] $Extra = @{})
        $argument = @{
            Gate = 'G2'; Option = 'fixture-option-b'; RepositoryRoot = $script:FixtureRoot; Workflow = 'fixture-flow'
            Prompt = $script:FixturePrompt; SessionId = 'fixture-session-1'; Runtime = 'claude'
            CaptureEvent = 'UserPromptExpansion'; Now = $script:FixtureNow
        }
        foreach ($key in $Extra.Keys) { $argument[$key] = $Extra[$key] }
        return New-UxApprovalReceipt @argument
    }

    function Get-FixtureStore {
        <# .SYNOPSIS Return recording seams of a fixture store that holds the listed existing paths. #>
        param([string[]] $Existing = @(), [string] $ProfilePath = $script:FixtureProfile)
        $log = @{
            Directory = [System.Collections.Generic.List[string]]::new()
            Exists    = [System.Collections.Generic.List[string]]::new()
            Path      = [System.Collections.Generic.List[string]]::new()
            Byte      = [System.Collections.Generic.List[object]]::new()
        }
        $present = $Existing
        $userProfile = $ProfilePath
        return @{
            Log  = $log
            Seam = @{
                ProfileResolver  = { $userProfile }.GetNewClosure()
                DirectoryCreator = { param($Path) $log.Directory.Add($Path) }.GetNewClosure()
                FileExists       = { param($Path) $log.Exists.Add($Path); return ($present -ccontains $Path) }.GetNewClosure()
                FileWriter       = { param($Path, $Byte) $log.Path.Add($Path); $log.Byte.Add($Byte) }.GetNewClosure()
            }
        }
    }
}

AfterAll {
    Remove-Module -Name UxApprovalReceipt -Force -ErrorAction SilentlyContinue
}

Describe 'ConvertFrom-UxApprovalPrompt' {
    It 'AC-03 accepts gate <Gate>' -ForEach @(
        @{ Gate = 'G1' }, @{ Gate = 'G2' }, @{ Gate = 'G3' }, @{ Gate = 'G4' }
    ) {
        $result = ConvertFrom-UxApprovalPrompt -Text "/ux-approve $Gate fixture-option-b" -Runtime claude

        $result.Matched | Should -BeTrue
        $result.Gate | Should -BeExactly $Gate
    }

    It 'AC-03 rejects <Case>' -ForEach @(
        @{ Case = 'gate G0'; Text = '/ux-approve G0 fixture-option-b' }
        @{ Case = 'gate G5'; Text = '/ux-approve G5 fixture-option-b' }
        @{ Case = 'a lowercase gate'; Text = '/ux-approve g2 fixture-option-b' }
        @{ Case = 'a missing gate'; Text = '/ux-approve fixture-option-b' }
        @{ Case = 'a missing option'; Text = '/ux-approve G2' }
        @{ Case = 'a doubled space'; Text = '/ux-approve G2  fixture-option-b' }
        @{ Case = 'a tab as a separator'; Text = "/ux-approve G2`tfixture-option-b" }
        @{ Case = 'a leading space'; Text = ' /ux-approve G2 fixture-option-b' }
        @{ Case = 'text before the form'; Text = 'fixture text /ux-approve G2 fixture-option-b' }
        @{ Case = 'text after the option'; Text = '/ux-approve G2 fixture-option-b fixture-extra' }
        @{ Case = 'a second line with content'; Text = "/ux-approve G2 fixture-option-b`nfixture second line" }
        @{ Case = 'an uppercase command name'; Text = '/UX-APPROVE G2 fixture-option-b' }
    ) {
        foreach ($runtime in 'claude', 'codex') {
            $result = ConvertFrom-UxApprovalPrompt -Text $Text -Runtime $runtime

            $result.Matched | Should -BeFalse -Because "the fixture text must not match on $runtime"
            $result.Gate | Should -BeNullOrEmpty
            $result.Option | Should -BeNullOrEmpty
        }
    }

    It 'AC-03 rejects a natural-language approval' {
        foreach ($text in 'approve G2 fixture-option-b', '/approve G2 fixture-option-b', '$approve G2 fixture-option-b', 'I approve G2 fixture-option-b') {
            (ConvertFrom-UxApprovalPrompt -Text $text -Runtime codex).Matched | Should -BeFalse -Because "'$text' is not the fixed form"
        }
    }

    It 'AC-03 accepts trailing whitespace' {
        foreach ($text in '/ux-approve G2 fixture-option-b   ', "/ux-approve G2 fixture-option-b`n", "/ux-approve G2 fixture-option-b `r`n") {
            (ConvertFrom-UxApprovalPrompt -Text $text -Runtime claude).Matched | Should -BeTrue
        }
    }

    It 'AC-03 returns the gate and the option of a match' {
        $result = ConvertFrom-UxApprovalPrompt -Text '/ux-approve G3 fixture-option-a' -Runtime claude

        $result.Matched | Should -BeTrue
        $result.Gate | Should -BeExactly 'G3'
        $result.Option | Should -BeExactly 'fixture-option-a'
    }

    It 'AC-04 accepts option <Case>' -ForEach @(
        @{ Case = 'of 1 character'; Option = 'f' }
        @{ Case = 'of 64 characters'; Option = 'fixture-' + ('a' * 56) }
        @{ Case = 'with a leading digit'; Option = '1-fixture' }
        @{ Case = 'with an inner hyphen'; Option = 'fixture-option-b' }
    ) {
        $result = ConvertFrom-UxApprovalPrompt -Text "/ux-approve G2 $Option" -Runtime claude

        $result.Matched | Should -BeTrue
        $result.Option | Should -BeExactly $Option
    }

    It 'AC-04 rejects option <Case>' -ForEach @(
        @{ Case = 'of 65 characters'; Option = 'fixture-' + ('a' * 57) }
        @{ Case = 'with a leading hyphen'; Option = '-fixture' }
        @{ Case = 'with an uppercase letter'; Option = 'Fixture-option' }
        @{ Case = 'with an underscore'; Option = 'fixture_option' }
        @{ Case = 'with an inner space'; Option = 'fixture option' }
    ) {
        (ConvertFrom-UxApprovalPrompt -Text "/ux-approve G2 $Option" -Runtime claude).Matched | Should -BeFalse
    }

    It 'AC-05 claude accepts the slash prefix' {
        (ConvertFrom-UxApprovalPrompt -Text '/ux-approve G2 fixture-option-b' -Runtime claude).Matched | Should -BeTrue
    }

    It 'AC-05 claude rejects the dollar prefix' {
        (ConvertFrom-UxApprovalPrompt -Text '$ux-approve G2 fixture-option-b' -Runtime claude).Matched | Should -BeFalse
    }

    It 'AC-05 codex <Outcome> prefix <Prefix>' -ForEach @(
        @{ Outcome = 'accepts'; Prefix = 'slash'; Text = '/ux-approve G2 fixture-option-b'; Expected = $true }
        @{ Outcome = 'accepts'; Prefix = 'dollar'; Text = '$ux-approve G2 fixture-option-b'; Expected = $true }
        @{ Outcome = 'rejects'; Prefix = 'hash'; Text = '#ux-approve G2 fixture-option-b'; Expected = $false }
        @{ Outcome = 'rejects'; Prefix = 'exclamation'; Text = '!ux-approve G2 fixture-option-b'; Expected = $false }
        @{ Outcome = 'rejects'; Prefix = 'none'; Text = 'ux-approve G2 fixture-option-b'; Expected = $false }
    ) {
        (ConvertFrom-UxApprovalPrompt -Text $Text -Runtime codex).Matched | Should -Be $Expected
    }

    It 'rejects a runtime outside claude and codex' {
        foreach ($runtime in 'copilot', 'Claude', 'CODEX', '') {
            { ConvertFrom-UxApprovalPrompt -Text '/ux-approve G2 fixture-option-b' -Runtime $runtime } | Should -Throw
            { Get-FixtureReceipt -Extra @{ Runtime = $runtime } } | Should -Throw
        }
    }

    It 'AC-07 <Runtime> matches with the accepted event name and with none' -ForEach @(
        @{ Runtime = 'claude'; EventName = 'UserPromptExpansion'; Other = 'UserPromptSubmit' }
        @{ Runtime = 'codex'; EventName = 'UserPromptSubmit'; Other = 'UserPromptExpansion' }
    ) {
        $text = '/ux-approve G2 fixture-option-b'

        (ConvertFrom-UxApprovalPrompt -Text $text -Runtime $Runtime -EventName $EventName).Matched | Should -BeTrue
        (ConvertFrom-UxApprovalPrompt -Text $text -Runtime $Runtime).Matched | Should -BeTrue
        (ConvertFrom-UxApprovalPrompt -Text $text -Runtime $Runtime -EventName $Other).Matched | Should -BeFalse
        (ConvertFrom-UxApprovalPrompt -Text $text -Runtime $Runtime -EventName 'PreToolUse').Matched | Should -BeFalse
        (ConvertFrom-UxApprovalPrompt -Text $text -Runtime $Runtime -EventName $EventName.ToLowerInvariant()).Matched | Should -BeFalse
        (ConvertFrom-UxApprovalPrompt -Text $text -Runtime $Runtime -EventName '').Matched | Should -BeFalse
    }

    It 'reads the accepted event from the module constant' {
        $module = Get-Module -Name UxApprovalReceipt
        $text = '/ux-approve G2 fixture-option-b'
        try {
            & $module { $script:AcceptedCaptureEvent = @{ claude = 'FixtureEvent'; codex = 'UserPromptSubmit' } }

            (ConvertFrom-UxApprovalPrompt -Text $text -Runtime claude -EventName 'FixtureEvent').Matched | Should -BeTrue
            (ConvertFrom-UxApprovalPrompt -Text $text -Runtime claude -EventName 'UserPromptExpansion').Matched | Should -BeFalse
        } finally {
            & $module { $script:AcceptedCaptureEvent = @{ claude = 'UserPromptExpansion'; codex = 'UserPromptSubmit' } }
        }
        (ConvertFrom-UxApprovalPrompt -Text $text -Runtime claude -EventName 'UserPromptExpansion').Matched | Should -BeTrue
    }
}

Describe 'New-UxApprovalReceipt' {
    It 'builds field <Field>' -ForEach @(
        @{ Field = 'schema_version'; Expected = 1 }
        @{ Field = 'gate'; Expected = 'G2' }
        @{ Field = 'option'; Expected = 'fixture-option-b' }
        @{ Field = 'repository_root'; Expected = '<canonical>' }
        @{ Field = 'repository_sha256'; Expected = '<key>' }
        @{ Field = 'workflow'; Expected = 'fixture-flow' }
        @{ Field = 'prompt_sha256'; Expected = '<prompt-hash>' }
        @{ Field = 'session_id'; Expected = 'fixture-session-1' }
        @{ Field = 'runtime'; Expected = 'claude' }
        @{ Field = 'capture_event'; Expected = 'UserPromptExpansion' }
        @{ Field = 'created_at'; Expected = '2027-01-01T10:00:00.0000000Z' }
        @{ Field = 'expires_at'; Expected = '2027-01-01T11:00:00.0000000Z' }
    ) {
        $receipt = Get-FixtureReceipt
        $want = switch ($Expected) {
            '<canonical>' { Get-CodexCanonicalAuthorityPath -Path $script:FixtureRoot }
            '<key>' { Get-CodexAuthorityRepositoryKey -RepositoryRoot $script:FixtureRoot }
            '<prompt-hash>' { Get-FixtureSha256 -Byte ([System.Text.Encoding]::UTF8.GetBytes($script:FixturePrompt)) }
            default { $Expected }
        }

        $receipt.Contains($Field) | Should -BeTrue
        $receipt[$Field] | Should -BeExactly $want
    }

    It 'builds field <Field> only when it is supplied' -ForEach @(
        @{ Field = 'prompt_id'; Parameter = 'PromptId'; Value = 'fixture-prompt-1' }
        @{ Field = 'turn_id'; Parameter = 'TurnId'; Value = 'fixture-turn-1' }
    ) {
        $with = Get-FixtureReceipt -Extra @{ $Parameter = $Value }
        $without = Get-FixtureReceipt

        $with[$Field] | Should -BeExactly $Value
        $without.Contains($Field) | Should -BeFalse
    }

    It 'holds exactly the DD-5 fields' {
        $receipt = Get-FixtureReceipt -Extra @{ PromptId = 'fixture-prompt-1'; TurnId = 'fixture-turn-1' }
        $expected = 'schema_version', 'gate', 'option', 'repository_root', 'repository_sha256', 'workflow', 'prompt_sha256',
        'session_id', 'runtime', 'capture_event', 'prompt_id', 'turn_id', 'created_at', 'expires_at'

        @($receipt.Keys) | Should -Be $expected
    }

    It 'AC-76 stores no field named <Name>' -ForEach @(
        @{ Name = 'receipt_sha256' }, @{ Name = 'repository' }, @{ Name = 'workflow_slug' }, @{ Name = 'session' }, @{ Name = 'recorded_at' }
    ) {
        $receipt = Get-FixtureReceipt -Extra @{ PromptId = 'fixture-prompt-1'; TurnId = 'fixture-turn-1' }

        @($receipt.Keys) -ccontains $Name | Should -BeFalse
    }

    It 'builds the receipt without calling a seam' {
        $command = Get-Command -Name New-UxApprovalReceipt
        $seam = @($command.Parameters.Values | Where-Object { $_.ParameterType -eq [scriptblock] })

        $seam | Should -BeNullOrEmpty
        $command.Parameters['Now'].ParameterType | Should -Be ([datetime])
        (Get-FixtureReceipt)['created_at'] | Should -BeExactly (Get-FixtureReceipt)['created_at']
    }

    It 'writes instants as ISO 8601 UTC' {
        $local = [datetime]::new(2027, 1, 1, 10, 0, 0, [System.DateTimeKind]::Local)
        $receipt = Get-FixtureReceipt -Extra @{ Now = $local }
        $pattern = '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{7}Z\z'

        $receipt['created_at'] | Should -MatchExactly $pattern
        $receipt['expires_at'] | Should -MatchExactly $pattern
        $receipt['created_at'] | Should -BeExactly $local.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffffffZ', [cultureinfo]::InvariantCulture)
    }

    It 'AC-06 hashes the untrimmed UTF-8 bytes' {
        $trimmed = '/ux-approve G2 fixture-option-b'
        $padded = "/ux-approve G2 fixture-option-b `n"
        $first = Get-FixtureReceipt -Extra @{ Prompt = $trimmed }
        $second = Get-FixtureReceipt -Extra @{ Prompt = $padded }

        $first['prompt_sha256'] | Should -Not -BeExactly $second['prompt_sha256']
        $first['prompt_sha256'] | Should -BeExactly (Get-FixtureSha256 -Byte ([System.Text.Encoding]::UTF8.GetBytes($trimmed)))
        $second['prompt_sha256'] | Should -BeExactly (Get-FixtureSha256 -Byte ([System.Text.Encoding]::UTF8.GetBytes($padded)))
        $first['prompt_sha256'] | Should -MatchExactly '^[0-9a-f]{64}\z'
        $second['prompt_sha256'] | Should -MatchExactly '^[0-9a-f]{64}\z'
        (ConvertFrom-UxApprovalPrompt -Text $trimmed -Runtime claude).Matched | Should -BeTrue
        (ConvertFrom-UxApprovalPrompt -Text $padded -Runtime claude).Matched | Should -BeTrue
    }

    It 'AC-11 expires_at is created_at plus 60 minutes' {
        $clock = { [datetime]::new(2027, 1, 1, 10, 30, 0, [System.DateTimeKind]::Utc) }
        $receipt = Get-FixtureReceipt -Extra @{ Now = (& $clock) }

        $receipt['created_at'] | Should -BeExactly '2027-01-01T10:30:00.0000000Z'
        $receipt['expires_at'] | Should -BeExactly '2027-01-01T11:30:00.0000000Z'
    }

    It 'derives expires_at from the lifetime constant' {
        $module = Get-Module -Name UxApprovalReceipt
        try {
            & $module { $script:ReceiptLifetimeMinutes = 15 }

            (Get-FixtureReceipt)['expires_at'] | Should -BeExactly '2027-01-01T10:15:00.0000000Z'
        } finally {
            & $module { $script:ReceiptLifetimeMinutes = 60 }
        }
        (Get-FixtureReceipt)['expires_at'] | Should -BeExactly '2027-01-01T11:00:00.0000000Z'
    }
}

Describe 'Get-UxApprovalReceiptPolicy' {
    It 'returns the module constants through the policy accessor' {
        $module = Get-Module -Name UxApprovalReceipt
        try {
            & $module {
                $script:ReceiptLifetimeMinutes = 5
                $script:SupportedSchemaVersion = 2
                $script:AcceptedCaptureEvent = @{ claude = 'FixtureEventA'; codex = 'FixtureEventB' }
            }
            $policy = Get-UxApprovalReceiptPolicy

            $policy.LifetimeMinutes | Should -Be 5
            $policy.SchemaVersion | Should -Be 2
            $policy.AcceptedCaptureEvent['claude'] | Should -BeExactly 'FixtureEventA'
            $policy.AcceptedCaptureEvent['codex'] | Should -BeExactly 'FixtureEventB'
        } finally {
            & $module {
                $script:ReceiptLifetimeMinutes = 60
                $script:SupportedSchemaVersion = 1
                $script:AcceptedCaptureEvent = @{ claude = 'UserPromptExpansion'; codex = 'UserPromptSubmit' }
            }
        }
        (Get-UxApprovalReceiptPolicy).LifetimeMinutes | Should -Be 60
    }

    It 'declares no parameter on the policy accessor and returns exactly the three named properties' {
        $command = Get-Command -Name Get-UxApprovalReceiptPolicy
        $common = [System.Management.Automation.PSCmdlet]::CommonParameters + [System.Management.Automation.PSCmdlet]::OptionalCommonParameters
        $policy = Get-UxApprovalReceiptPolicy

        @($command.Parameters.Keys | Where-Object { $common -notcontains $_ }) | Should -BeNullOrEmpty
        @($policy.PSObject.Properties.Name | Sort-Object) | Should -Be @('AcceptedCaptureEvent', 'LifetimeMinutes', 'SchemaVersion')
        $policy.LifetimeMinutes | Should -Be 60
        $policy.SchemaVersion | Should -Be 1
        @($policy.AcceptedCaptureEvent.Keys | Sort-Object) | Should -Be @('claude', 'codex')
        $policy.AcceptedCaptureEvent['claude'] | Should -BeExactly 'UserPromptExpansion'
        $policy.AcceptedCaptureEvent['codex'] | Should -BeExactly 'UserPromptSubmit'
    }
}

Describe 'Get-UxApprovalRepositoryKey and Get-UxApprovalReceiptStoreRoot' {
    It 'matches Get-CodexAuthorityRepositoryKey for a fixture root' {
        foreach ($root in $script:FixtureRoot, '/synthetic-worktrees/fixture-other-app') {
            Get-UxApprovalRepositoryKey -RepositoryRoot $root | Should -BeExactly (Get-CodexAuthorityRepositoryKey -RepositoryRoot $root)
        }
    }

    It 'AC-11 repository_sha256 equals the key segment' {
        $store = Get-FixtureStore
        $seam = $store.Seam
        $receipt = Get-FixtureReceipt
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot

        $null = Write-UxApprovalReceipt -Receipt $receipt @seam

        $receipt['repository_sha256'] | Should -BeExactly $key
        $key | Should -MatchExactly '^[0-9a-f]{64}\z'
        ($store.Log.Path[0] -split '/')[-3] | Should -BeExactly $key
        Get-UxApprovalRepositoryKey -RepositoryRoot ($script:FixtureRoot + '/') | Should -BeExactly $key
        Get-UxApprovalRepositoryKey -RepositoryRoot '/synthetic-worktrees/fixture-other-app' | Should -Not -BeExactly $key
    }

    It 'AC-10 derives the store root from the fixture profile' {
        foreach ($userProfile in '/synthetic-profiles/fixture-user', '/synthetic-profiles/fixture-second-user') {
            $root = Get-UxApprovalReceiptStoreRoot -RepositoryRoot $script:FixtureRoot -ProfileResolver { $userProfile }.GetNewClosure()

            $root | Should -BeExactly "$userProfile/.drm-harness/ux-approval"
        }
    }

    It 'AC-10 fails the assertion for a store root <Case>' -ForEach @(
        @{ Case = 'inside the fixture repository root'; StoreRoot = '/synthetic-worktrees/fixture-app/.drm-harness/ux-approval' }
        @{ Case = 'equal to the fixture repository root'; StoreRoot = '/synthetic-worktrees/fixture-app' }
        @{ Case = 'equal to the fixture repository root with a trailing separator'; StoreRoot = '/synthetic-worktrees/fixture-app/' }
        @{ Case = 'inside the fixture repository root through a dot-dot segment'; StoreRoot = '/synthetic-worktrees/fixture-other/../fixture-app/store' }
    ) {
        $store = Get-FixtureStore
        $seam = $store.Seam

        { Get-UxApprovalReceiptStoreRoot -RepositoryRoot $script:FixtureRoot -StoreRoot $StoreRoot } | Should -Throw -ExpectedMessage '*inside the repository*'
        { Write-UxApprovalReceipt -Receipt (Get-FixtureReceipt) -StoreRoot $StoreRoot @seam } | Should -Throw -ExpectedMessage '*inside the repository*'
        $store.Log.Path.Count | Should -Be 0
        $store.Log.Directory.Count | Should -Be 0
    }

    It 'AC-10 fails the assertion when the fixture profile is the repository root' {
        $store = Get-FixtureStore -ProfilePath $script:FixtureRoot
        $seam = $store.Seam

        { Write-UxApprovalReceipt -Receipt (Get-FixtureReceipt) @seam } | Should -Throw -ExpectedMessage '*inside the repository*'
        $store.Log.Path.Count | Should -Be 0
    }

    It 'AC-10 passes for a sibling root with a shared name prefix' {
        $sibling = '/synthetic-worktrees/fixture-app-store'

        Get-UxApprovalReceiptStoreRoot -RepositoryRoot $script:FixtureRoot -StoreRoot $sibling | Should -BeExactly $sibling
    }

    It 'fails when the fixture profile path is empty' {
        { Get-UxApprovalReceiptStoreRoot -RepositoryRoot $script:FixtureRoot -ProfileResolver { '' } } | Should -Throw -ExpectedMessage '*profile path is empty*'
    }

    It 'reads no environment variable for the store location' {
        $module = @(Get-ChildItem -LiteralPath $script:LibraryRoot -Filter '*.psm1' -File)

        $module.Count | Should -BeGreaterThan 0
        foreach ($file in $module) {
            $token = $null
            $null = [System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref] $token, [ref] $null)
            $code = (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '
            foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
                $code.Contains($forbidden) | Should -BeFalse -Because "$($file.Name) must not read the environment ($forbidden)"
            }
        }
    }
}

Describe 'Write-UxApprovalReceipt' {
    It 'writes at the DD-5 path' {
        $store = Get-FixtureStore
        $seam = $store.Seam
        $receipt = Get-FixtureReceipt

        $sha256 = Write-UxApprovalReceipt -Receipt $receipt @seam

        $directory = "$($script:FixtureProfile)/.drm-harness/ux-approval/$($receipt['repository_sha256'])/fixture-flow"
        $store.Log.Path | Should -HaveCount 1
        $store.Log.Path[0] | Should -BeExactly "$directory/G2.$sha256.json"
        $store.Log.Directory | Should -HaveCount 1
        $store.Log.Directory[0] | Should -BeExactly $directory
    }

    It 'AC-08 returns the hash of the written bytes as the file-name id' {
        $store = Get-FixtureStore
        $seam = $store.Seam

        $sha256 = Write-UxApprovalReceipt -Receipt (Get-FixtureReceipt) @seam

        $sha256 | Should -MatchExactly '^[0-9a-f]{64}\z'
        $sha256 | Should -BeExactly (Get-FixtureSha256 -Byte ([byte[]] $store.Log.Byte[0]))
        ($store.Log.Path[0] -split '/')[-1] | Should -BeExactly "G2.$sha256.json"
    }

    It 'writes the DD-5 fields as JSON without a receipt_sha256 field' {
        $store = Get-FixtureStore
        $seam = $store.Seam
        $receipt = Get-FixtureReceipt -Extra @{ TurnId = 'fixture-turn-1' }

        $null = Write-UxApprovalReceipt -Receipt $receipt @seam
        $stored = ConvertFrom-Json -InputObject ([System.Text.Encoding]::UTF8.GetString([byte[]] $store.Log.Byte[0])) -AsHashtable -DateKind String

        @($stored.Keys | Sort-Object) | Should -Be @($receipt.Keys | Sort-Object)
        $stored['created_at'] | Should -BeExactly $receipt['created_at']
        $stored['turn_id'] | Should -BeExactly 'fixture-turn-1'
        $stored.ContainsKey('receipt_sha256') | Should -BeFalse
    }

    It 'AC-09 writes no bytes when the file exists' {
        $probe = Get-FixtureStore
        $probeSeam = $probe.Seam
        $sha256 = Write-UxApprovalReceipt -Receipt (Get-FixtureReceipt) @probeSeam
        $store = Get-FixtureStore -Existing @($probe.Log.Path[0])
        $seam = $store.Seam

        { Write-UxApprovalReceipt -Receipt (Get-FixtureReceipt) @seam } | Should -Throw -ExpectedMessage '*never overwritten*'
        $store.Log.Exists | Should -Contain "$($script:FixtureProfile)/.drm-harness/ux-approval/$((Get-FixtureReceipt)['repository_sha256'])/fixture-flow/G2.$sha256.json"
        $store.Log.Path.Count | Should -Be 0
        $store.Log.Byte.Count | Should -Be 0
    }

    It 'refuses a fixture receipt whose repository_sha256 is not the key of its root' {
        $store = Get-FixtureStore
        $seam = $store.Seam
        $receipt = Get-FixtureReceipt
        $receipt['repository_sha256'] = 'f' * 64

        { Write-UxApprovalReceipt -Receipt $receipt @seam } | Should -Throw -ExpectedMessage '*repository key*'
        $store.Log.Path.Count | Should -Be 0
    }

    It 'exports exactly the six functions of the receipt module' {
        $expected = 'ConvertFrom-UxApprovalPrompt', 'Get-UxApprovalReceiptPolicy', 'Get-UxApprovalReceiptStoreRoot', 'Get-UxApprovalRepositoryKey', 'New-UxApprovalReceipt', 'Write-UxApprovalReceipt'

        @((Get-Module -Name UxApprovalReceipt).ExportedFunctions.Keys | Sort-Object) | Should -Be $expected
    }
}
