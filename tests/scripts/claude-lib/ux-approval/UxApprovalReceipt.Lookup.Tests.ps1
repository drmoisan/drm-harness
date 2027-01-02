#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of Find-UxApprovalReceipt, the receipt lookup by gate and option (issue #1327, DD-7).

.DESCRIPTION
    Every receipt is a synthetic fixture built in memory and served by a fixture byte reader and a
    fixture directory lister. No file is created and no real profile is read.
#>

BeforeAll {
    $script:RepoRoot = (Resolve-Path "$PSScriptRoot/../../../..").Path
    $script:LibraryRoot = Join-Path $script:RepoRoot '.claude/lib/ux-approval'
    Import-Module (Join-Path $script:LibraryRoot 'UxApprovalReceipt.psm1') -Force -ErrorAction Stop
    Import-Module (Join-Path $script:LibraryRoot 'UxApprovalReceiptLookup.psm1') -Force -ErrorAction Stop
    $script:FixtureRoot = '/synthetic-worktrees/fixture-app'
    $script:FixtureProfile = '/synthetic-profiles/fixture-user'
    $script:FixtureStoreRoot = '/synthetic-profiles/fixture-user/.drm-harness/ux-approval'
    $script:FixtureRemoved = '$REMOVED'

    function ConvertTo-FixtureInstant {
        <# .SYNOPSIS Parse an ISO 8601 UTC instant text into a UTC DateTime. #>
        param([string] $Text)
        return [datetimeoffset]::Parse($Text, [cultureinfo]::InvariantCulture).UtcDateTime
    }

    function Get-FixtureSha256 {
        <# .SYNOPSIS Return the lowercase hexadecimal SHA-256 of a byte array. #>
        param([byte[]] $Byte)
        return [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($Byte)).ToLowerInvariant()
    }

    function Get-FixtureReceiptStore {
        <# .SYNOPSIS Return an in-memory fixture receipt store with a logging byte reader and directory lister. #>
        param([string] $RepositoryRoot = $script:FixtureRoot, [string] $Workflow = 'fixture-flow')
        $store = @{
            Root      = $script:FixtureStoreRoot
            Directory = "$($script:FixtureStoreRoot)/$(Get-UxApprovalRepositoryKey -RepositoryRoot $RepositoryRoot)/$Workflow"
            File      = @{}
            Read      = [System.Collections.Generic.List[string]]::new()
            Listed    = [System.Collections.Generic.List[string]]::new()
            Used      = @()
            Absent    = $false
        }
        $store.ByteReader = {
            param($Path)
            $store.Read.Add($Path)
            if ($store.File.ContainsKey($Path)) { return , ([byte[]] $store.File[$Path]) }
            return $null
        }.GetNewClosure()
        $store.DirectoryLister = {
            param($Path)
            $store.Listed.Add($Path)
            if ($store.Absent) { return $null }
            $prefix = "$Path/"
            return @($store.File.Keys | Where-Object { $_.StartsWith($prefix, [System.StringComparison]::Ordinal) } | ForEach-Object { $_.Substring($prefix.Length) } | Sort-Object)
        }.GetNewClosure()
        return $store
    }

    function Add-FixtureReceipt {
        <#
        .SYNOPSIS
            Add one fixture receipt file to a fixture store and return the SHA-256 of its bytes.
        .DESCRIPTION
            Edit sets or removes ($REMOVED) stored fields before the bytes are built. Raw replaces
            the file text. FileGate, FileId, and Suffix change the file name only.
        #>
        param(
            [hashtable] $Store, [hashtable] $Edit = @{}, [string] $Raw, [string] $FileGate, [string] $FileId,
            [string] $Suffix = '.json', [string] $Directory
        )
        $receipt = New-UxApprovalReceipt -Gate 'G2' -Option 'fixture-option-b' -RepositoryRoot $script:FixtureRoot -Workflow 'fixture-flow' `
            -Prompt '/ux-approve G2 fixture-option-b' -SessionId 'fixture-session-1' -Runtime 'claude' -CaptureEvent 'UserPromptExpansion' `
            -Now (ConvertTo-FixtureInstant -Text '2027-01-01T10:00:00Z')
        $receipt['created_at'] = '2027-01-01T10:00:00Z'
        $receipt['expires_at'] = '2027-01-01T11:00:00Z'
        foreach ($name in $Edit.Keys) {
            if ($Edit[$name] -is [string] -and $Edit[$name] -ceq $script:FixtureRemoved) { $receipt.Remove($name) } else { $receipt[$name] = $Edit[$name] }
        }
        $text = if ($PSBoundParameters.ContainsKey('Raw')) { $Raw } else { ConvertTo-Json -InputObject $receipt -Compress -Depth 4 }
        $byte = [System.Text.UTF8Encoding]::new($false).GetBytes($text)
        $sha256 = Get-FixtureSha256 -Byte $byte
        $gate = if ($FileGate) { $FileGate } elseif ($receipt.Contains('gate') -and $receipt['gate'] -is [string] -and $receipt['gate'] -cmatch '^G[1-4]\z' -and -not $Edit.ContainsKey('gate')) { $receipt['gate'] } else { 'G2' }
        $id = if ($FileId) { $FileId } else { $sha256 }
        $folder = if ($Directory) { $Directory } else { $Store.Directory }
        $Store.File["$folder/$gate.$id$Suffix"] = $byte
        return $sha256
    }

    function Invoke-FixtureLookup {
        <# .SYNOPSIS Call Find-UxApprovalReceipt for the fixture request against a fixture store. #>
        param([hashtable] $Store, [datetime] $Now = (ConvertTo-FixtureInstant -Text '2027-01-01T10:30:00Z'), [datetime] $NotBefore, [switch] $OmitOptional, [switch] $UseProfile)
        $argument = @{
            Gate = 'G2'; Option = 'fixture-option-b'; RepositoryRoot = $script:FixtureRoot; Workflow = 'fixture-flow'; Now = $Now
            ByteReader = $Store.ByteReader; DirectoryLister = $Store.DirectoryLister
        }
        if ($UseProfile) { $userProfile = $script:FixtureProfile; $argument.ProfileResolver = { $userProfile }.GetNewClosure() } else { $argument.StoreRoot = $Store.Root }
        if (-not $OmitOptional) { $argument.UsedReceiptSha256 = [string[]] @($Store.Used) }
        if ($PSBoundParameters.ContainsKey('NotBefore')) { $argument.NotBefore = $NotBefore }
        return Find-UxApprovalReceipt @argument
    }

    function Get-FixtureStatusStore {
        <# .SYNOPSIS Return a fixture store that holds one candidate of the named status. #>
        param([string] $Status)
        $store = Get-FixtureReceiptStore
        switch ($Status) {
            'Found' { $null = Add-FixtureReceipt -Store $store }
            'Expired' { $null = Add-FixtureReceipt -Store $store -Edit @{ created_at = '2027-01-01T08:00:00Z'; expires_at = '2027-01-01T09:00:00Z' } }
            'UnrelatedScope' { $null = Add-FixtureReceipt -Store $store -Edit @{ workflow = 'fixture-other-flow' } }
            'Malformed' { $null = Add-FixtureReceipt -Store $store -Edit @{ schema_version = 2 } }
            'Replayed' { $store.Used = @(Add-FixtureReceipt -Store $store) }
            default { }
        }
        return $store
    }
}

AfterAll {
    Remove-Module -Name UxApprovalReceiptLookup -Force -ErrorAction SilentlyContinue
    Remove-Module -Name UxApprovalReceipt -Force -ErrorAction SilentlyContinue
}

Describe 'Find-UxApprovalReceipt surface' {
    It 'declares the DD-7 parameters' {
        $parameter = (Get-Command -Name Find-UxApprovalReceipt).Parameters

        foreach ($name in 'Gate', 'Option', 'RepositoryRoot', 'Workflow', 'Now', 'NotBefore', 'UsedReceiptSha256', 'ByteReader', 'DirectoryLister', 'StoreRoot') {
            $parameter.ContainsKey($name) | Should -BeTrue -Because "the parameter -$name is part of the DD-7 contract"
        }
        foreach ($name in 'NotBefore', 'UsedReceiptSha256', 'StoreRoot') {
            $parameter[$name].Attributes.Where({ $_ -is [System.Management.Automation.ParameterAttribute] }).Mandatory | Should -Not -Contain $true
        }
        foreach ($name in 'Gate', 'Option', 'RepositoryRoot', 'Workflow', 'Now', 'ByteReader', 'DirectoryLister') {
            $parameter[$name].Attributes.Where({ $_ -is [System.Management.Automation.ParameterAttribute] }).Mandatory | Should -Contain $true
        }
        $parameter['ByteReader'].ParameterType | Should -Be ([scriptblock])
        $parameter['DirectoryLister'].ParameterType | Should -Be ([scriptblock])
    }

    It 'returns only the six Status values' {
        $seen = foreach ($status in 'Found', 'Missing', 'Expired', 'UnrelatedScope', 'Malformed', 'Replayed') {
            (Invoke-FixtureLookup -Store (Get-FixtureStatusStore -Status $status)).Status
        }

        @($seen | Sort-Object) | Should -Be @('Expired', 'Found', 'Malformed', 'Missing', 'Replayed', 'UnrelatedScope')
    }

    It 'AC-24 has no receipt-by-value parameter' {
        $parameter = (Get-Command -Name Find-UxApprovalReceipt).Parameters

        $parameter.ContainsKey('Receipt') | Should -BeFalse
        @($parameter.Values | Where-Object { $_.ParameterType -in [hashtable], [System.Collections.IDictionary], [pscustomobject], [object], [byte[]] }) | Should -BeNullOrEmpty
    }

    It 'AC-24 exports no other receipt writer' {
        $exported = @((Get-Module -Name UxApprovalReceipt).ExportedCommands.Values) + @((Get-Module -Name UxApprovalReceiptLookup).ExportedCommands.Values)
        $writer = @($exported | Where-Object { $_.Parameters.ContainsKey('FileWriter') -or $_.Parameters.ContainsKey('DirectoryCreator') })

        @($writer.Name) | Should -Be @('Write-UxApprovalReceipt')
        @((Get-Module -Name UxApprovalReceiptLookup).ExportedFunctions.Keys | Where-Object { $_ -match '^(Write|Set|Add|New|Out|Save)-' }) | Should -BeNullOrEmpty
    }
}

Describe 'Find-UxApprovalReceipt results' {
    It 'AC-16 returns Found with the parsed receipt and its hash' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store

        $result = Invoke-FixtureLookup -Store $store -OmitOptional

        $result.Status | Should -BeExactly 'Found'
        $result.Reason | Should -BeNullOrEmpty
        $result.Receipt['receipt_sha256'] | Should -BeExactly $sha256
        $result.Receipt['gate'] | Should -BeExactly 'G2'
        $result.Receipt['option'] | Should -BeExactly 'fixture-option-b'
        $result.Receipt['session_id'] | Should -BeExactly 'fixture-session-1'
        $result.Receipt['workflow'] | Should -BeExactly 'fixture-flow'
    }

    It 'AC-16 returns the same Found result on a second call' {
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store

        $first = Invoke-FixtureLookup -Store $store
        $second = Invoke-FixtureLookup -Store $store

        $second.Status | Should -BeExactly 'Found'
        $second.Receipt['receipt_sha256'] | Should -BeExactly $first.Receipt['receipt_sha256']
    }

    It 'lists the default store directory from the fixture profile' {
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store

        $result = Invoke-FixtureLookup -Store $store -UseProfile

        $result.Status | Should -BeExactly 'Found'
        $store.Listed | Should -HaveCount 1
        $store.Listed[0] | Should -BeExactly "$($script:FixtureProfile)/.drm-harness/ux-approval/$(Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot)/fixture-flow"
    }

    It 'ignores a file of another gate name and a file without the json suffix' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store -FileGate 'G3'
        $null = Add-FixtureReceipt -Store $store -Suffix '.txt' -Edit @{ session_id = 'fixture-session-9' }

        $result = Invoke-FixtureLookup -Store $store

        $result.Status | Should -BeExactly 'Missing'
        $store.Read | Should -Not -Contain "$($store.Directory)/G3.$sha256.json"
        $store.Read | Should -BeNullOrEmpty
    }

    It 'AC-17 returns Missing for <Case>' -ForEach @(
        @{ Case = 'an empty fixture store'; Setup = 'empty' }
        @{ Case = 'an absent fixture store'; Setup = 'absent' }
        @{ Case = 'fixture candidates of another option only'; Setup = 'other-option' }
    ) {
        $store = Get-FixtureReceiptStore
        if ($Setup -ceq 'absent') { $store.Absent = $true }
        if ($Setup -ceq 'other-option') { $null = Add-FixtureReceipt -Store $store -Edit @{ option = 'fixture-option-a' } }

        $result = Invoke-FixtureLookup -Store $store

        $result.Status | Should -BeExactly 'Missing'
        $result.Receipt | Should -BeNullOrEmpty
        $result.Reason | Should -Not -BeNullOrEmpty
    }

    It 'AC-17 keeps Found beside a later candidate of another option' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store
        $null = Add-FixtureReceipt -Store $store -Edit @{ option = 'fixture-option-a'; created_at = '2027-01-01T10:20:00Z'; expires_at = '2027-01-01T11:20:00Z' }

        $result = Invoke-FixtureLookup -Store $store

        $result.Status | Should -BeExactly 'Found'
        $result.Receipt['receipt_sha256'] | Should -BeExactly $sha256
        $result.Receipt['option'] | Should -BeExactly 'fixture-option-b'
    }

    It 'AC-18 <Outcome> at <Instant>' -ForEach @(
        @{ Outcome = 'Expired'; Instant = 'created_at plus 60 minutes'; Edit = @{}; Now = '2027-01-01T11:00:00Z'; Tick = 0 }
        @{ Outcome = 'Found'; Instant = 'one tick before created_at plus 60 minutes'; Edit = @{}; Now = '2027-01-01T11:00:00Z'; Tick = -1 }
        @{ Outcome = 'Expired'; Instant = 'created_at plus 60 minutes with a later stored expires_at'; Edit = @{ expires_at = '2027-01-02T10:00:00Z' }; Now = '2027-01-01T11:00:00Z'; Tick = 0 }
        @{ Outcome = 'Found'; Instant = 'one tick before created_at plus 60 minutes with a later stored expires_at'; Edit = @{ expires_at = '2027-01-02T10:00:00Z' }; Now = '2027-01-01T11:00:00Z'; Tick = -1 }
        @{ Outcome = 'Expired'; Instant = 'an earlier stored expires_at'; Edit = @{ expires_at = '2027-01-01T10:10:00Z' }; Now = '2027-01-01T10:10:00Z'; Tick = 0 }
        @{ Outcome = 'Found'; Instant = 'one tick before an earlier stored expires_at'; Edit = @{ expires_at = '2027-01-01T10:10:00Z' }; Now = '2027-01-01T10:10:00Z'; Tick = -1 }
    ) {
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store -Edit $Edit

        $result = Invoke-FixtureLookup -Store $store -Now (ConvertTo-FixtureInstant -Text $Now).AddTicks($Tick)

        $result.Status | Should -BeExactly $Outcome
    }

    It 'derives the effective expiry from the lifetime constant' {
        $module = Get-Module -Name UxApprovalReceipt
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store
        try {
            & $module { $script:ReceiptLifetimeMinutes = 10 }

            (Invoke-FixtureLookup -Store $store -Now (ConvertTo-FixtureInstant -Text '2027-01-01T10:10:00Z')).Status | Should -BeExactly 'Expired'
            (Invoke-FixtureLookup -Store $store -Now (ConvertTo-FixtureInstant -Text '2027-01-01T10:10:00Z').AddTicks(-1)).Status | Should -BeExactly 'Found'
        } finally {
            & $module { $script:ReceiptLifetimeMinutes = 60 }
        }
        (Invoke-FixtureLookup -Store $store -Now (ConvertTo-FixtureInstant -Text '2027-01-01T10:10:00Z')).Status | Should -BeExactly 'Found'
    }

    It 'AC-19 UnrelatedScope: <Field>' -ForEach @(
        @{ Field = 'gate'; Edit = @{ gate = 'G3' } }
        @{ Field = 'repository_sha256'; Edit = @{ repository_sha256 = 'f' * 64 } }
        @{ Field = 'repository_root'; Edit = @{ repository_root = '/synthetic-worktrees/fixture-other-app' } }
        @{ Field = 'workflow'; Edit = @{ workflow = 'fixture-other-flow' } }
    ) {
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store -Edit $Edit -FileGate 'G2'

        $result = Invoke-FixtureLookup -Store $store

        $result.Status | Should -BeExactly 'UnrelatedScope'
        $result.Receipt | Should -BeNullOrEmpty
        $result.Reason | Should -Match ([regex]::Escape($Field))
    }

    It 'AC-20 Malformed: <Condition>' -ForEach @(
        @{ Condition = 'unparseable text'; Raw = '{fixture not json'; Match = 'not a JSON object' }
        @{ Condition = 'a JSON array'; Raw = '["fixture"]'; Match = 'not a JSON object' }
        @{ Condition = 'schema_version missing'; Edit = @{ schema_version = '$REMOVED' }; Match = 'schema_version' }
        @{ Condition = 'gate missing'; Edit = @{ gate = '$REMOVED' }; Match = 'gate' }
        @{ Condition = 'option missing'; Edit = @{ option = '$REMOVED' }; Match = 'option' }
        @{ Condition = 'repository_root missing'; Edit = @{ repository_root = '$REMOVED' }; Match = 'repository_root' }
        @{ Condition = 'repository_sha256 missing'; Edit = @{ repository_sha256 = '$REMOVED' }; Match = 'repository_sha256' }
        @{ Condition = 'workflow missing'; Edit = @{ workflow = '$REMOVED' }; Match = 'workflow' }
        @{ Condition = 'prompt_sha256 missing'; Edit = @{ prompt_sha256 = '$REMOVED' }; Match = 'prompt_sha256' }
        @{ Condition = 'session_id missing'; Edit = @{ session_id = '$REMOVED' }; Match = 'session_id' }
        @{ Condition = 'runtime missing'; Edit = @{ runtime = '$REMOVED' }; Match = 'runtime' }
        @{ Condition = 'capture_event missing'; Edit = @{ capture_event = '$REMOVED' }; Match = 'capture_event' }
        @{ Condition = 'created_at missing'; Edit = @{ created_at = '$REMOVED' }; Match = 'created_at' }
        @{ Condition = 'expires_at missing'; Edit = @{ expires_at = '$REMOVED' }; Match = 'expires_at' }
        @{ Condition = 'a gate that is a number'; Edit = @{ gate = 2 }; Match = 'gate' }
        @{ Condition = 'a session_id that is an object'; Edit = @{ session_id = @{ fixture = $true } }; Match = 'session_id' }
        @{ Condition = 'a schema_version that is a string'; Edit = @{ schema_version = '1' }; Match = 'schema_version' }
        @{ Condition = 'a turn_id that is a number'; Edit = @{ turn_id = 7 }; Match = 'turn_id' }
        @{ Condition = 'a created_at that is not an instant'; Edit = @{ created_at = '2027-01-01 10:00' }; Match = 'created_at' }
        @{ Condition = 'an unsupported schema_version'; Edit = @{ schema_version = 2 }; Match = 'schema_version' }
        @{ Condition = 'a file-name id that differs from the hash of the bytes'; Edit = @{}; FileId = 'a' * 64; Match = 'receipt id' }
        @{ Condition = 'runtime claude with capture_event UserPromptSubmit'; Edit = @{ runtime = 'claude'; capture_event = 'UserPromptSubmit' }; Match = 'capture_event' }
        @{ Condition = 'runtime codex with capture_event UserPromptExpansion'; Edit = @{ runtime = 'codex'; capture_event = 'UserPromptExpansion' }; Match = 'capture_event' }
        @{ Condition = 'a runtime outside claude and codex'; Edit = @{ runtime = 'copilot' }; Match = 'runtime' }
        @{ Condition = 'a runtime in another letter case'; Edit = @{ runtime = 'Claude' }; Match = 'runtime' }
        @{ Condition = 'a created_at later than Now'; Edit = @{ created_at = '2027-01-01T10:30:00.0000001Z'; expires_at = '2027-01-01T11:30:00Z' }; Match = 'created_at' }
    ) {
        $store = Get-FixtureReceiptStore
        $argument = @{ Store = $store }
        if ($_.ContainsKey('Raw')) { $argument.Raw = $Raw } else { $argument.Edit = $Edit }
        if ($_.ContainsKey('FileId')) { $argument.FileId = $FileId }
        $null = Add-FixtureReceipt @argument

        $result = Invoke-FixtureLookup -Store $store

        $result.Status | Should -BeExactly 'Malformed'
        $result.Receipt | Should -BeNullOrEmpty
        $result.Reason | Should -Match ([regex]::Escape($Match))
    }

    It 'AC-20 accepts created_at equal to Now' {
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store -Edit @{ created_at = '2027-01-01T10:30:00Z'; expires_at = '2027-01-01T11:30:00Z' }

        (Invoke-FixtureLookup -Store $store).Status | Should -BeExactly 'Found'
    }

    It 'checks capture_event against the accepted-event constant' {
        $module = Get-Module -Name UxApprovalReceipt
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store -Edit @{ capture_event = 'FixtureEvent' }
        try {
            & $module { $script:AcceptedCaptureEvent = @{ claude = 'FixtureEvent'; codex = 'UserPromptSubmit' } }

            (Invoke-FixtureLookup -Store $store).Status | Should -BeExactly 'Found'
        } finally {
            & $module { $script:AcceptedCaptureEvent = @{ claude = 'UserPromptExpansion'; codex = 'UserPromptSubmit' } }
        }
        (Invoke-FixtureLookup -Store $store).Status | Should -BeExactly 'Malformed'
    }

    It 'AC-21 Replayed: <Case>' -ForEach @(
        @{ Case = 'a used fixture hash'; Used = $true; NotBefore = $null }
        @{ Case = 'a fixture created_at earlier than NotBefore'; Used = $false; NotBefore = '2027-01-01T10:00:00.0000001Z' }
    ) {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store
        if ($Used) { $store.Used = @(('0' * 64), $sha256) }
        $argument = @{ Store = $store }
        if ($NotBefore) { $argument.NotBefore = ConvertTo-FixtureInstant -Text $NotBefore }

        $result = Invoke-FixtureLookup @argument

        $result.Status | Should -BeExactly 'Replayed'
        $result.Receipt | Should -BeNullOrEmpty
        $result.Reason | Should -Not -BeNullOrEmpty
    }

    It 'AC-21 accepts created_at equal to NotBefore' {
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store

        (Invoke-FixtureLookup -Store $store -NotBefore (ConvertTo-FixtureInstant -Text '2027-01-01T10:00:00Z')).Status | Should -BeExactly 'Found'
    }

    It 'classifies a used and expired candidate as Replayed' {
        $store = Get-FixtureReceiptStore
        $store.Used = @(Add-FixtureReceipt -Store $store -Edit @{ created_at = '2027-01-01T08:00:00Z'; expires_at = '2027-01-01T09:00:00Z' })

        (Invoke-FixtureLookup -Store $store).Status | Should -BeExactly 'Replayed'
    }

    It 'classifies an unsupported version in another workflow as Malformed' {
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store -Edit @{ schema_version = 2; workflow = 'fixture-other-flow' }

        (Invoke-FixtureLookup -Store $store).Status | Should -BeExactly 'Malformed'
    }

    It 'classifies a used candidate of another workflow as UnrelatedScope' {
        $store = Get-FixtureReceiptStore
        $store.Used = @(Add-FixtureReceipt -Store $store -Edit @{ workflow = 'fixture-other-flow' })

        (Invoke-FixtureLookup -Store $store).Status | Should -BeExactly 'UnrelatedScope'
    }

    It 'AC-22 returns the latest Found' {
        $store = Get-FixtureReceiptStore
        $null = Add-FixtureReceipt -Store $store -Edit @{ session_id = 'fixture-session-early' }
        $latest = Add-FixtureReceipt -Store $store -Edit @{ created_at = '2027-01-01T10:20:00Z'; expires_at = '2027-01-01T11:20:00Z'; session_id = 'fixture-session-late' }
        $null = Add-FixtureReceipt -Store $store -Edit @{ created_at = '2027-01-01T10:10:00Z'; expires_at = '2027-01-01T11:10:00Z'; session_id = 'fixture-session-middle' }

        $result = Invoke-FixtureLookup -Store $store

        $result.Status | Should -BeExactly 'Found'
        $result.Receipt['receipt_sha256'] | Should -BeExactly $latest
        $result.Receipt['session_id'] | Should -BeExactly 'fixture-session-late'
    }

    It 'AC-22 prefers <First> over <Second>' -ForEach @(
        @{ First = 'Replayed'; Second = 'Expired' }
        @{ First = 'Expired'; Second = 'UnrelatedScope' }
        @{ First = 'UnrelatedScope'; Second = 'Malformed' }
    ) {
        $edit = @{
            Replayed       = @{ session_id = 'fixture-session-used' }
            Expired        = @{ created_at = '2027-01-01T08:00:00Z'; expires_at = '2027-01-01T09:00:00Z' }
            UnrelatedScope = @{ workflow = 'fixture-other-flow' }
            Malformed      = @{ schema_version = 2 }
        }
        foreach ($order in @($First, $Second), @($Second, $First)) {
            $store = Get-FixtureReceiptStore
            foreach ($status in $order) {
                $sha256 = Add-FixtureReceipt -Store $store -Edit $edit[$status]
                if ($status -ceq 'Replayed') { $store.Used = @($sha256) }
            }

            (Invoke-FixtureLookup -Store $store).Status | Should -BeExactly $First -Because "the candidates were added in the order $($order -join ', ')"
        }
    }

    It 'AC-22 returns Malformed when it is the only status' {
        (Invoke-FixtureLookup -Store (Get-FixtureStatusStore -Status 'Malformed')).Status | Should -BeExactly 'Malformed'
    }

    It 'AC-22 returns Found beside every other status' {
        $store = Get-FixtureReceiptStore
        $used = Add-FixtureReceipt -Store $store -Edit @{ session_id = 'fixture-session-used' }
        $store.Used = @($used)
        $null = Add-FixtureReceipt -Store $store -Edit @{ created_at = '2027-01-01T08:00:00Z'; expires_at = '2027-01-01T09:00:00Z' }
        $null = Add-FixtureReceipt -Store $store -Edit @{ workflow = 'fixture-other-flow' }
        $null = Add-FixtureReceipt -Store $store -Edit @{ schema_version = 2 }
        $found = Add-FixtureReceipt -Store $store

        $result = Invoke-FixtureLookup -Store $store

        $result.Status | Should -BeExactly 'Found'
        $result.Receipt['receipt_sha256'] | Should -BeExactly $found
    }

    It 'AC-22 gives a Reason for status <Status>' -ForEach @(
        @{ Status = 'Missing' }, @{ Status = 'Expired' }, @{ Status = 'UnrelatedScope' }, @{ Status = 'Malformed' }, @{ Status = 'Replayed' }
    ) {
        $result = Invoke-FixtureLookup -Store (Get-FixtureStatusStore -Status $Status)

        $result.Status | Should -BeExactly $Status
        $result.Reason | Should -Not -BeNullOrEmpty
        $result.Receipt | Should -BeNullOrEmpty
    }

    It 'AC-23 calls no write or directory-creation seam for status <Status>' -ForEach @(
        @{ Status = 'Found' }, @{ Status = 'Missing' }, @{ Status = 'Expired' }, @{ Status = 'UnrelatedScope' }, @{ Status = 'Malformed' }, @{ Status = 'Replayed' }
    ) {
        Mock -ModuleName UxApprovalReceiptLookup -CommandName Write-UxApprovalReceipt -MockWith { throw 'fixture: the lookup must not write a receipt' }
        Mock -ModuleName UxApprovalReceiptLookup -CommandName New-Item -MockWith { throw 'fixture: the lookup must not create a directory' }
        Mock -ModuleName UxApprovalReceiptLookup -CommandName Set-Content -MockWith { throw 'fixture: the lookup must not write a file' }
        $store = Get-FixtureStatusStore -Status $Status
        $before = @($store.File.Keys | Sort-Object)

        $result = Invoke-FixtureLookup -Store $store

        $result.Status | Should -BeExactly $Status
        Should -Invoke -ModuleName UxApprovalReceiptLookup -CommandName Write-UxApprovalReceipt -Times 0 -Exactly
        Should -Invoke -ModuleName UxApprovalReceiptLookup -CommandName New-Item -Times 0 -Exactly
        Should -Invoke -ModuleName UxApprovalReceiptLookup -CommandName Set-Content -Times 0 -Exactly
        @($store.File.Keys | Sort-Object) | Should -Be $before
    }
}
