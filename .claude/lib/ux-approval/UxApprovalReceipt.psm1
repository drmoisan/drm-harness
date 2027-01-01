<#
.SYNOPSIS
    Approval receipt library of the gated UX workflow (issue #1327): parser, builder, store, writer.

.DESCRIPTION
    A receipt is minted only by a capture hook when the owner types the fixed form
    /ux-approve <gate> <option> (Codex also accepts the $ prefix). It is stored outside the
    repository at <user profile>/.drm-harness/ux-approval/<repository key>/<workflow slug>/
    <gate>.<receipt id>.json, where <receipt id> is the SHA-256 of the file bytes. A receipt is
    written create-new and is never overwritten. The profile path, directory creation, file
    existence, and file write are scriptblock seams; the builder is pure and takes the time as a
    value. No function reads an environment variable for the store location.

    Limit statement (DD-12): the receipt prevents fabrication by assertion.
    It is not cryptographic authentication.
    A process that writes the store directly is not prevented.
    The controls are policy-level.

.NOTES
    CONVENTION: this module fails fast at module scope and imports its siblings with -ErrorAction Stop.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Named constants (DD-2, DD-5, DD-7). Get-UxApprovalReceiptPolicy is the only reader outside this file.
$script:ReceiptLifetimeMinutes = 60
$script:SupportedSchemaVersion = 1
$script:AcceptedCaptureEvent = @{ claude = 'UserPromptExpansion'; codex = 'UserPromptSubmit' }
$script:StoreRelativePath = '.drm-harness/ux-approval'
$script:InstantFormat = 'yyyy-MM-ddTHH:mm:ss.fffffffZ'
$script:DefaultProfileResolver = { [System.Environment]::GetFolderPath([System.Environment+SpecialFolder]::UserProfile) }

function Get-UxApprovalReceiptPolicy {
    <#
    .SYNOPSIS
        Return the receipt lifetime, the supported schema_version, and the accepted capture events.
    .DESCRIPTION
        Read-only accessor (DD-14). The values are read from the module constants at call time.
        It takes no input and reads no file, environment variable, profile, or clock.
    .OUTPUTS
        PSCustomObject with LifetimeMinutes, SchemaVersion, and AcceptedCaptureEvent, a dictionary
        with exactly the keys claude and codex.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    $accepted = [ordered]@{ claude = [string] $script:AcceptedCaptureEvent['claude']; codex = [string] $script:AcceptedCaptureEvent['codex'] }
    return [pscustomobject]@{
        LifetimeMinutes      = [int] $script:ReceiptLifetimeMinutes
        SchemaVersion        = [int] $script:SupportedSchemaVersion
        AcceptedCaptureEvent = $accepted
    }
}

function ConvertFrom-UxApprovalPrompt {
    <#
    .SYNOPSIS
        Parse the fixed approval form and return the gate and the option, or no match.
    .DESCRIPTION
        After trailing whitespace is removed, the whole text must be <prefix>ux-approve <gate> <option>
        on one line, with single spaces, matched case-sensitively (DD-4). The prefix is / on claude and
        / or $ on codex. There is no natural-language variant.
    .PARAMETER Text
        The text to match: the whole prompt on codex, or / + command_name + one space + command_args on claude.
    .PARAMETER Runtime
        claude or codex.
    .PARAMETER EventName
        When supplied, a name that differs from the accepted capture event of the runtime gives no match.
    .OUTPUTS
        PSCustomObject with Matched, Gate, and Option. Gate and Option are null when Matched is false.
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)] [AllowNull()] [AllowEmptyString()] [string] $Text,
        [Parameter(Mandatory)] [ValidateSet('claude', 'codex', IgnoreCase = $false)] [string] $Runtime,
        [AllowNull()] [AllowEmptyString()] [string] $EventName
    )

    $noMatch = [pscustomobject]@{ Matched = $false; Gate = $null; Option = $null }
    if ($PSBoundParameters.ContainsKey('EventName') -and $EventName -cne $script:AcceptedCaptureEvent[$Runtime]) { return $noMatch }
    $prefix = if ($Runtime -ceq 'codex') { '[/$]' } else { '/' }
    $candidate = ([string] $Text).TrimEnd()
    if ($candidate -cnotmatch "^${prefix}ux-approve (G[1-4]) ([a-z0-9][a-z0-9-]{0,63})\z") { return $noMatch }
    return [pscustomobject]@{ Matched = $true; Gate = $Matches[1]; Option = $Matches[2] }
}

function Get-UxApprovalCanonicalRoot {
    <#
    .SYNOPSIS
        Return the canonical form of a repository root.
    .DESCRIPTION
        Restates Get-CodexCanonicalAuthorityPath of .codex/hooks/codex-authority-store.ps1, which
        this module does not import: the full path without a trailing separator, in lower case on
        Windows. The path is resolved lexically and no file is read.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $Path)

    $full = [System.IO.Path]::GetFullPath($Path).TrimEnd([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
    if ($IsWindows) { return $full.ToLowerInvariant() }
    return $full
}

function Get-UxApprovalSha256 {
    <#
    .SYNOPSIS
        Return the lowercase hexadecimal SHA-256 of a byte array.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [AllowEmptyCollection()] [byte[]] $Byte)

    return [System.Convert]::ToHexString([System.Security.Cryptography.SHA256]::HashData($Byte)).ToLowerInvariant()
}

function Get-UxApprovalRepositoryKey {
    <#
    .SYNOPSIS
        Return the repository key of a repository root: 64 lowercase hexadecimal characters.
    .DESCRIPTION
        The one function that computes the key (DD-5, DD-14): the SHA-256 of the UTF-8 bytes of the
        canonical root, by the rule of Get-CodexAuthorityRepositoryKey. It equals the receipt field
        repository_sha256, the key segment of the store path, and the repository value of a UX run.
    .PARAMETER RepositoryRoot
        The root of the worktree whose ux-state.json the capture hook resolved.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)] [string] $RepositoryRoot)

    $canonical = Get-UxApprovalCanonicalRoot -Path $RepositoryRoot
    return Get-UxApprovalSha256 -Byte ([System.Text.Encoding]::UTF8.GetBytes($canonical))
}

function ConvertTo-UxApprovalUtcInstant {
    <#
    .SYNOPSIS
        Return a DateTime as UTC: a local time is converted, and a time without a kind is read as UTC.
    #>
    [CmdletBinding()]
    [OutputType([datetime])]
    param([Parameter(Mandatory)] [datetime] $Value)

    if ($Value.Kind -eq [System.DateTimeKind]::Local) { return $Value.ToUniversalTime() }
    return [datetime]::SpecifyKind($Value, [System.DateTimeKind]::Utc)
}

function New-UxApprovalReceipt {
    <#
    .SYNOPSIS
        Build one receipt from the parsed form, the scope, the session, the runtime, and the time.
    .DESCRIPTION
        Pure: it calls no seam and reads no file or clock. prompt_sha256 is the lowercase hexadecimal
        SHA-256 of the UTF-8 bytes of -Prompt exactly as passed, with no trimming. created_at and
        expires_at are ISO 8601 UTC instants, and expires_at is created_at plus the receipt lifetime.
        receipt_sha256 is not a field: it is the hash of the file bytes (Write-UxApprovalReceipt).
    .PARAMETER Prompt
        The prompt string as delivered by the envelope.
    .PARAMETER Now
        The capture time.
    .PARAMETER PromptId
        The Claude prompt identifier; the field is present only when this is supplied.
    .PARAMETER TurnId
        The Codex turn identifier; the field is present only when this is supplied.
    .OUTPUTS
        Ordered dictionary with the DD-5 fields in their stored order.
    #>
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Pure in-memory factory that changes no system state.')]
    [CmdletBinding()]
    [OutputType([System.Collections.Specialized.OrderedDictionary])]
    param(
        [Parameter(Mandatory)] [ValidatePattern('^G[1-4]\z', Options = 'None')] [string] $Gate,
        [Parameter(Mandatory)] [ValidatePattern('^[a-z0-9][a-z0-9-]{0,63}\z', Options = 'None')] [string] $Option,
        [Parameter(Mandatory)] [string] $RepositoryRoot,
        [Parameter(Mandatory)] [ValidatePattern('^[a-z0-9]+(?:-[a-z0-9]+)*\z', Options = 'None')] [string] $Workflow,
        [Parameter(Mandatory)] [AllowEmptyString()] [string] $Prompt,
        [Parameter(Mandatory)] [string] $SessionId,
        [Parameter(Mandatory)] [ValidateSet('claude', 'codex', IgnoreCase = $false)] [string] $Runtime,
        [Parameter(Mandatory)] [string] $CaptureEvent,
        [Parameter(Mandatory)] [datetime] $Now,
        [string] $PromptId,
        [string] $TurnId
    )

    $created = ConvertTo-UxApprovalUtcInstant -Value $Now
    $receipt = [ordered]@{
        schema_version    = [int] $script:SupportedSchemaVersion
        gate              = $Gate
        option            = $Option
        repository_root   = Get-UxApprovalCanonicalRoot -Path $RepositoryRoot
        repository_sha256 = Get-UxApprovalRepositoryKey -RepositoryRoot $RepositoryRoot
        workflow          = $Workflow
        prompt_sha256     = Get-UxApprovalSha256 -Byte ([System.Text.Encoding]::UTF8.GetBytes($Prompt))
        session_id        = $SessionId
        runtime           = $Runtime
        capture_event     = $CaptureEvent
    }
    if ($PSBoundParameters.ContainsKey('PromptId')) { $receipt['prompt_id'] = $PromptId }
    if ($PSBoundParameters.ContainsKey('TurnId')) { $receipt['turn_id'] = $TurnId }
    $receipt['created_at'] = $created.ToString($script:InstantFormat, [cultureinfo]::InvariantCulture)
    $receipt['expires_at'] = $created.AddMinutes($script:ReceiptLifetimeMinutes).ToString($script:InstantFormat, [cultureinfo]::InvariantCulture)
    return $receipt
}

function Get-UxApprovalReceiptStoreRoot {
    <#
    .SYNOPSIS
        Return the receipt store root, <user profile>/.drm-harness/ux-approval, for a repository.
    .DESCRIPTION
        The user profile comes only from the profile seam; there is no environment override. The
        store root is asserted to lie outside the repository: a root equal to the repository root or
        below it is a terminating error. One store serves both runtimes.
    .PARAMETER RepositoryRoot
        The repository root the store must lie outside of.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path.
    .PARAMETER StoreRoot
        A store root to assert instead of the one derived from the profile seam.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [string] $RepositoryRoot,
        [scriptblock] $ProfileResolver = $script:DefaultProfileResolver,
        [string] $StoreRoot
    )

    if (-not $PSBoundParameters.ContainsKey('StoreRoot')) {
        $userProfile = [string] (& $ProfileResolver)
        if ([string]::IsNullOrWhiteSpace($userProfile)) { throw 'The user profile path is empty, so the receipt store root cannot be derived.' }
        $StoreRoot = $userProfile.TrimEnd('/', '\') + '/' + $script:StoreRelativePath
    }
    $store = (Get-UxApprovalCanonicalRoot -Path $StoreRoot).Replace('\', '/')
    $repository = (Get-UxApprovalCanonicalRoot -Path $RepositoryRoot).Replace('\', '/')
    if ($store -ceq $repository -or $store.StartsWith($repository + '/', [System.StringComparison]::Ordinal)) {
        throw 'The receipt store root lies inside the repository; a receipt is never stored in the repository.'
    }
    return $StoreRoot
}

function Write-UxApprovalReceipt {
    <#
    .SYNOPSIS
        Write one receipt create-new to the store and return its receipt_sha256.
    .DESCRIPTION
        The path is <store root>/<repository key>/<workflow>/<gate>.<receipt id>.json, where the key
        comes from Get-UxApprovalRepositoryKey for the receipt's repository_root and the receipt id is
        the lowercase hexadecimal SHA-256 of the bytes written. The store root passes the
        outside-repository assertion before any seam is called. An existing file is a terminating
        error and no byte is written. Every file operation goes through a seam.
    .PARAMETER Receipt
        The dictionary returned by New-UxApprovalReceipt.
    .PARAMETER ProfileResolver
        Scriptblock that returns the user profile path.
    .PARAMETER DirectoryCreator
        Scriptblock that takes a directory path and creates it with its parents.
    .PARAMETER FileExists
        Scriptblock that takes a file path and returns true when a file exists there.
    .PARAMETER FileWriter
        Scriptblock that takes a file path and a byte array and writes the file create-new.
    .PARAMETER StoreRoot
        A store root to use instead of the one derived from the profile seam.
    .OUTPUTS
        String: receipt_sha256.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)] [System.Collections.IDictionary] $Receipt,
        [Parameter(Mandatory)] [scriptblock] $DirectoryCreator,
        [Parameter(Mandatory)] [scriptblock] $FileExists,
        [Parameter(Mandatory)] [scriptblock] $FileWriter,
        [scriptblock] $ProfileResolver = $script:DefaultProfileResolver,
        [string] $StoreRoot
    )

    $repositoryRoot = [string] $Receipt['repository_root']
    $rootArgument = @{ RepositoryRoot = $repositoryRoot; ProfileResolver = $ProfileResolver }
    if ($PSBoundParameters.ContainsKey('StoreRoot')) { $rootArgument.StoreRoot = $StoreRoot }
    $root = Get-UxApprovalReceiptStoreRoot @rootArgument
    $key = Get-UxApprovalRepositoryKey -RepositoryRoot $repositoryRoot
    if ([string] $Receipt['repository_sha256'] -cne $key) { throw 'The receipt repository_sha256 differs from the repository key of its repository_root.' }

    $byte = [System.Text.UTF8Encoding]::new($false).GetBytes((ConvertTo-Json -InputObject $Receipt -Compress -Depth 4))
    $sha256 = Get-UxApprovalSha256 -Byte $byte
    $directory = $root.TrimEnd('/', '\') + '/' + $key + '/' + [string] $Receipt['workflow']
    $path = $directory + '/' + [string] $Receipt['gate'] + '.' + $sha256 + '.json'
    if (& $FileExists $path) { throw 'A receipt file with this receipt id already exists; a receipt is never overwritten.' }
    & $DirectoryCreator $directory | Out-Null
    & $FileWriter $path $byte | Out-Null
    return $sha256
}

Export-ModuleMember -Function @(
    'ConvertFrom-UxApprovalPrompt', 'New-UxApprovalReceipt', 'Get-UxApprovalRepositoryKey'
    'Get-UxApprovalReceiptStoreRoot', 'Write-UxApprovalReceipt', 'Get-UxApprovalReceiptPolicy'
)
