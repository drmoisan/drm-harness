#Requires -Version 7.0
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0' }

<#
.SYNOPSIS
    Tests of Get-UxApprovalReceiptByHash and Get-UxApprovalReceiptLookup (issue #1327, DD-14).

.DESCRIPTION
    Every receipt is a synthetic fixture built in memory and served by a fixture byte reader that
    logs every path it is given. No file is created and no real profile is read.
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

    function Invoke-FixtureByHash {
        <# .SYNOPSIS Call Get-UxApprovalReceiptByHash for the fixture request; Extra overrides arguments. #>
        param([hashtable] $Store, [string] $ReceiptSha256, [hashtable] $Extra = @{}, [switch] $UseProfile)
        $argument = @{
            ReceiptSha256 = $ReceiptSha256; Session = 'fixture-session-1'; RepositoryRoot = $script:FixtureRoot
            Repository = (Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot); WorkflowSlug = 'fixture-flow'
            ByteReader = $Store.ByteReader
        }
        if ($UseProfile) { $userProfile = $script:FixtureProfile; $argument.ProfileResolver = { $userProfile }.GetNewClosure() } else { $argument.StoreRoot = $Store.Root }
        foreach ($key in $Extra.Keys) { $argument[$key] = $Extra[$key] }
        return Get-UxApprovalReceiptByHash @argument
    }
}

AfterAll {
    Remove-Module -Name UxApprovalReceiptLookup -Force -ErrorAction SilentlyContinue
    Remove-Module -Name UxApprovalReceipt -Force -ErrorAction SilentlyContinue
}

Describe 'ux-approval library surface' {
    It 'exports the eight API functions and the policy accessor' {
        $expected = 'ConvertFrom-UxApprovalPrompt', 'Find-UxApprovalReceipt', 'Get-UxApprovalReceiptByHash', 'Get-UxApprovalReceiptLookup',
        'Get-UxApprovalReceiptPolicy', 'Get-UxApprovalReceiptStoreRoot', 'Get-UxApprovalRepositoryKey', 'New-UxApprovalReceipt', 'Write-UxApprovalReceipt'
        $exported = @((Get-Module -Name UxApprovalReceipt).ExportedFunctions.Keys) + @((Get-Module -Name UxApprovalReceiptLookup).ExportedFunctions.Keys)

        @($exported | Sort-Object) | Should -Be $expected
    }

    It 'declares no clock, replay, list, or write parameter' {
        $common = [System.Management.Automation.PSCmdlet]::CommonParameters + [System.Management.Automation.PSCmdlet]::OptionalCommonParameters
        $byHash = @((Get-Command -Name Get-UxApprovalReceiptByHash).Parameters.Keys | Where-Object { $common -notcontains $_ } | Sort-Object)
        $lookup = @((Get-Command -Name Get-UxApprovalReceiptLookup).Parameters.Keys | Where-Object { $common -notcontains $_ } | Sort-Object)

        $byHash | Should -Be @('ByteReader', 'ProfileResolver', 'ReceiptSha256', 'Repository', 'RepositoryRoot', 'Session', 'StoreRoot', 'WorkflowSlug')
        $lookup | Should -Be @('ByteReader', 'ProfileResolver', 'Repository', 'RepositoryRoot', 'StoreRoot', 'WorkflowSlug')
        foreach ($name in 'Now', 'Clock', 'NotBefore', 'UsedReceiptSha256', 'DirectoryLister', 'FileWriter', 'DirectoryCreator', 'Receipt') {
            $byHash | Should -Not -Contain $name
            $lookup | Should -Not -Contain $name
        }
    }

    It 'reads no environment variable for the store location' {
        $token = $null
        $null = [System.Management.Automation.Language.Parser]::ParseFile((Join-Path $script:LibraryRoot 'UxApprovalReceiptLookup.psm1'), [ref] $token, [ref] $null)
        $code = (@($token | Where-Object { $_.Kind -ne [System.Management.Automation.Language.TokenKind]::Comment }) | ForEach-Object { $_.Text }) -join ' '

        foreach ($forbidden in '$env:', 'Env:', 'GetEnvironmentVariable') {
            $code.Contains($forbidden) | Should -BeFalse -Because "the lookup module must not read the environment ($forbidden)"
        }
    }
}

Describe 'Get-UxApprovalReceiptByHash' {
    It 'returns exactly the eight properties as strings' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store -Edit @{ turn_id = 'fixture-turn-1' }

        $result = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256

        $result | Should -BeOfType ([pscustomobject])
        @($result.PSObject.Properties.Name) | Should -Be @('gate', 'option', 'repository', 'workflow_slug', 'receipt_sha256', 'session', 'recorded_at', 'expires_at')
        foreach ($property in $result.PSObject.Properties) { $property.Value | Should -BeOfType ([string]) }
    }

    It 'maps <Property> from <Source>' -ForEach @(
        @{ Property = 'gate'; Source = 'gate'; Expected = 'G2' }
        @{ Property = 'option'; Source = 'option'; Expected = 'fixture-option-b' }
        @{ Property = 'repository'; Source = 'repository_sha256'; Expected = '<key>' }
        @{ Property = 'workflow_slug'; Source = 'workflow'; Expected = 'fixture-flow' }
        @{ Property = 'receipt_sha256'; Source = 'the hash of the bytes read'; Expected = '<hash>' }
        @{ Property = 'session'; Source = 'session_id'; Expected = 'fixture-session-1' }
        @{ Property = 'recorded_at'; Source = 'created_at'; Expected = '2027-01-01T10:00:00Z' }
        @{ Property = 'expires_at'; Source = 'the effective expiry'; Expected = '2027-01-01T11:00:00.0000000Z' }
    ) {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store
        $want = switch ($Expected) {
            '<key>' { Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot }
            '<hash>' { $sha256 }
            default { $Expected }
        }

        (Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256).$Property | Should -BeExactly $want
    }

    It 'returns the lookup-by-hash fixture of the spec' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store

        $result = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256
        $other = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256 -Extra @{ Session = 'fixture-session-2' }

        $store.File.Keys | Should -Contain "$($script:FixtureStoreRoot)/$(Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot)/fixture-flow/G2.$sha256.json"
        $result.gate | Should -BeExactly 'G2'
        $result.option | Should -BeExactly 'fixture-option-b'
        $result.repository | Should -BeExactly (Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot)
        $result.workflow_slug | Should -BeExactly 'fixture-flow'
        $result.session | Should -BeExactly 'fixture-session-1'
        $result.recorded_at | Should -BeExactly '2027-01-01T10:00:00Z'
        (ConvertTo-FixtureInstant -Text $result.expires_at) | Should -Be (ConvertTo-FixtureInstant -Text '2027-01-01T11:00:00Z')
        $other | Should -BeNullOrEmpty
    }

    It 'omits the stored-only fields' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store -Edit @{ prompt_id = 'fixture-prompt-1'; turn_id = 'fixture-turn-1' }

        $name = @((Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256).PSObject.Properties.Name)

        foreach ($stored in 'repository_root', 'prompt_sha256', 'runtime', 'capture_event', 'prompt_id', 'turn_id', 'schema_version') {
            $name -ccontains $stored | Should -BeFalse -Because "$stored is a stored-only field"
        }
    }

    It 'AC-68 returns the hash of the supplied bytes, which hold no receipt_sha256 field' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store
        $byte = [byte[]] $store.File["$($store.Directory)/G2.$sha256.json"]

        $result = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256

        $result.receipt_sha256 | Should -BeExactly (Get-FixtureSha256 -Byte $byte)
        $result.receipt_sha256 | Should -BeExactly $sha256
        [System.Text.Encoding]::UTF8.GetString($byte).Contains('receipt_sha256') | Should -BeFalse
    }

    It 'AC-68 returns the hash of the bytes when the file holds a receipt_sha256 field of another value' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store -Edit @{ receipt_sha256 = 'e' * 64 }

        $result = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256

        $result.receipt_sha256 | Should -BeExactly $sha256
        $result.receipt_sha256 | Should -Not -BeExactly ('e' * 64)
    }

    It 'AC-69 returns created_at plus the lifetime for a later stored expires_at' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store -Edit @{ expires_at = '2027-01-02T10:00:00Z' }

        (Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256).expires_at | Should -BeExactly '2027-01-01T11:00:00.0000000Z'
    }

    It 'AC-69 returns the stored expires_at when it is earlier' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store -Edit @{ expires_at = '2027-01-01T10:10:00.5Z' }

        (Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256).expires_at | Should -BeExactly '2027-01-01T10:10:00.5000000Z'
    }

    It 'renders expires_at in the seven-fraction-digit UTC form' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store

        (Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256).expires_at | Should -MatchExactly '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{7}Z\z'
    }

    It 'derives the effective expiry from the lifetime constant in the by-hash lookup' {
        $module = Get-Module -Name UxApprovalReceipt
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store
        try {
            & $module { $script:ReceiptLifetimeMinutes = 20 }

            (Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256).expires_at | Should -BeExactly '2027-01-01T10:20:00.0000000Z'
        } finally {
            & $module { $script:ReceiptLifetimeMinutes = 60 }
        }
        (Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256).expires_at | Should -BeExactly '2027-01-01T11:00:00.0000000Z'
    }

    It 'returns null for <Condition>' -ForEach @(
        @{ Condition = 'no fixture file at any candidate path'; Setup = 'none' }
        @{ Condition = 'unparseable fixture bytes'; Raw = '{fixture not json' }
        @{ Condition = 'a missing required field'; Edit = @{ prompt_sha256 = '$REMOVED' } }
        @{ Condition = 'an unsupported schema_version'; Edit = @{ schema_version = 2 } }
        @{ Condition = 'a capture_event that is not the accepted event of the runtime'; Edit = @{ capture_event = 'UserPromptSubmit' } }
        @{ Condition = 'a created_at not in the accepted form'; Edit = @{ created_at = '2027-01-01T10:00:00+00:00' } }
        @{ Condition = 'an expires_at not in the accepted form'; Edit = @{ expires_at = '2027-01-01 11:00:00' } }
        @{ Condition = 'fixture bytes whose hash differs from the requested hash'; Edit = @{}; FileId = 'a' * 64; Request = 'a' * 64 }
        @{ Condition = 'a session_id that differs from the session'; Edit = @{ session_id = 'fixture-session-2' } }
        @{ Condition = 'a workflow that differs from the workflow slug'; Edit = @{ workflow = 'fixture-other-flow' } }
        @{ Condition = 'a repository_sha256 that differs'; Edit = @{ repository_sha256 = 'f' * 64 } }
        @{ Condition = 'a repository_root that differs'; Edit = @{ repository_root = '/synthetic-worktrees/fixture-other-app' } }
        @{ Condition = 'a fixture receipt stored under another repository key'; Edit = @{}; OtherKey = $true }
        @{ Condition = 'a gate field that differs from the gate of the file name'; Edit = @{ gate = 'G3' }; FileGate = 'G2' }
        @{ Condition = 'a repository value that differs from the key of the root'; Edit = @{}; Extra = @{ Repository = 'fixture-owner/fixture-app' } }
        @{ Condition = 'a requested hash with an uppercase character'; Edit = @{}; Upper = $true }
        @{ Condition = 'a requested hash of 63 characters'; Edit = @{}; Short = $true }
        @{ Condition = 'an empty session'; Edit = @{}; Extra = @{ Session = '' } }
        @{ Condition = 'a workflow slug that is not kebab-case'; Edit = @{}; Extra = @{ WorkflowSlug = 'Fixture_Flow' } }
        @{ Condition = 'a fixture byte reader that throws'; Edit = @{}; Throw = $true }
    ) {
        $store = Get-FixtureReceiptStore
        $argument = @{ Store = $store }
        foreach ($name in 'Raw', 'Edit', 'FileId', 'FileGate') { if ($_.ContainsKey($name)) { $argument[$name] = $_[$name] } }
        if ($_.ContainsKey('OtherKey')) { $argument.Directory = "$($script:FixtureStoreRoot)/$('9' * 64)/fixture-flow" }
        $sha256 = if ($_.ContainsKey('Setup')) { '0' * 64 } else { Add-FixtureReceipt @argument }
        $request = if ($_.ContainsKey('Request')) { $Request } elseif ($_.ContainsKey('Upper')) { $sha256.ToUpperInvariant() } elseif ($_.ContainsKey('Short')) { $sha256.Substring(1) } else { $sha256 }
        $extra = if ($_.ContainsKey('Extra')) { $Extra } else { @{} }
        if ($_.ContainsKey('Throw')) { $extra = @{ ByteReader = { param($Path) throw "fixture reader failure for $Path" } } }

        $result = $null
        { $script:ByHashResult = Invoke-FixtureByHash -Store $store -ReceiptSha256 $request -Extra $extra } | Should -Not -Throw
        $result = $script:ByHashResult

        $result | Should -BeNullOrEmpty
    }

    It 'reads only the four candidate paths in gate order' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store -Edit @{ gate = 'G3' } -FileGate 'G3'
        $missing = '0' * 64

        $null = Invoke-FixtureByHash -Store $store -ReceiptSha256 $missing
        $miss = @($store.Read)
        $store.Read.Clear()
        $hit = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256

        $miss | Should -Be @('G1', 'G2', 'G3', 'G4' | ForEach-Object { "$($store.Directory)/$_.$missing.json" })
        $hit.gate | Should -BeExactly 'G3'
        @($store.Read) | Should -Be @('G1', 'G2', 'G3' | ForEach-Object { "$($store.Directory)/$_.$sha256.json" })
        $store.Listed | Should -BeNullOrEmpty
    }

    It 'returns a fixture receipt of a past year' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store -Edit @{ created_at = '2001-01-01T10:00:00Z'; expires_at = '2001-01-01T11:00:00Z' }

        $result = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256

        $result.recorded_at | Should -BeExactly '2001-01-01T10:00:00Z'
        $result.expires_at | Should -BeExactly '2001-01-01T11:00:00.0000000Z'
    }

    It 'uses the default store root from the fixture profile' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store

        $result = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256 -UseProfile

        $result.receipt_sha256 | Should -BeExactly $sha256
        $store.Read[0] | Should -BeExactly "$($script:FixtureProfile)/.drm-harness/ux-approval/$(Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot)/fixture-flow/G1.$sha256.json"
    }

    It 'AC-75 returns the repository key as repository and as the path segment' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot

        $result = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256

        $result.repository | Should -BeExactly $key
        ($store.Read[0] -split '/')[-3] | Should -BeExactly $key
    }
}

Describe 'Get-UxApprovalReceiptLookup' {
    It 'returns the by-hash result from the lookup scriptblock' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot

        $lookup = Get-UxApprovalReceiptLookup -RepositoryRoot $script:FixtureRoot -Repository $key -WorkflowSlug 'fixture-flow' -ByteReader $store.ByteReader -StoreRoot $store.Root
        $hit = & $lookup $sha256 'fixture-session-1'
        $miss = & $lookup $sha256 'fixture-session-2'
        $direct = Invoke-FixtureByHash -Store $store -ReceiptSha256 $sha256

        $lookup | Should -BeOfType ([scriptblock])
        @($lookup.Ast.ParamBlock.Parameters.Name.VariablePath.UserPath) | Should -Be @('ReceiptSha256', 'Session')
        ($hit | ConvertTo-Json -Compress) | Should -BeExactly ($direct | ConvertTo-Json -Compress)
        $miss | Should -BeNullOrEmpty
    }

    It 'passes the fixture profile seam to the by-hash lookup' {
        $store = Get-FixtureReceiptStore
        $sha256 = Add-FixtureReceipt -Store $store
        $key = Get-UxApprovalRepositoryKey -RepositoryRoot $script:FixtureRoot
        $userProfile = $script:FixtureProfile

        $lookup = Get-UxApprovalReceiptLookup -RepositoryRoot $script:FixtureRoot -Repository $key -WorkflowSlug 'fixture-flow' -ByteReader $store.ByteReader -ProfileResolver { $userProfile }.GetNewClosure()

        (& $lookup $sha256 'fixture-session-1').receipt_sha256 | Should -BeExactly $sha256
    }
}
