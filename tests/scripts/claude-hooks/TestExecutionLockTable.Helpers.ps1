<#
.SYNOPSIS
    In-memory model of the machine test-suite lock directory for tests (issue #1339).

.DESCRIPTION
    Get-TestExecutionLockTable returns a table of files and open handles. Get-TestExecutionLockTableSeam
    returns the state-file seams of one simulated process (its owner) over that table. The table enforces
    share modes and raises System.IO.IOException on a conflict, also for a delete of an open file, which
    is the stricter Windows rule. Invoke-TestExecutionLockTableKill closes every handle of an owner, which
    models a killed process. No function touches the file system, starts a process, or waits.

    Table members for a test:
    - File: path to text, in creation order. Handle: id to open handle. Event: "<operation> <name>" in order,
      where a run record is named run and a ticket wait.
    - After: event text to a script block that runs once, directly after that event. A second simulated
      launcher started there gives a fixed interleaving.
    - Fail: event text to an exception that the operation throws instead of running.
#>

function Get-TestExecutionLockTable {
    <#
    .SYNOPSIS
        Return a new, empty lock directory table.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param()

    $table = @{ File = [ordered]@{}; Handle = @{}; Event = [System.Collections.Generic.List[string]]::new(); After = @{}; Fail = @{}; NextId = 0 }
    $table.Key = { param([string] $Path) $Path.Replace('\', '/') }
    $table.Name = {
        param([string] $Path)
        $leaf = ($Path.Replace('\', '/') -split '/')[-1]
        if ($leaf -like 'run.*.json') { return 'run' }
        if ($leaf -like 'wait.*.json') { return 'wait' }
        return $leaf
    }
    $table.Start = {
        # Throw the configured failure of an operation, if any.
        param([hashtable] $Table, [string] $EventText)
        if ($Table.Fail.ContainsKey($EventText)) { throw $Table.Fail[$EventText] }
    }
    $table.Done = {
        # Record an operation, then run its one-time follower.
        param([hashtable] $Table, [string] $EventText)
        $Table.Event.Add($EventText)
        if ($Table.After.ContainsKey($EventText)) {
            $follower = $Table.After[$EventText]
            $Table.After.Remove($EventText)
            $null = & $follower
        }
    }
    $table.Conflict = {
        # True when an open handle on the path and the requested access or share exclude each other.
        param([hashtable] $Table, [string] $Key, [bool] $Writes, [string] $Share)
        foreach ($handle in @($Table.Handle.Values | Where-Object { $_.Key -ceq $Key })) {
            if ($Share -ne 'ReadWrite') { return $true }
            if ($handle.Share -eq 'None') { return $true }
            if ($Writes -and $handle.Share -ne 'ReadWrite') { return $true }
        }
        return $false
    }
    $table.Open = {
        param([hashtable] $Table, [string] $Owner, [string] $Path, [string] $Mode, [string] $Share)
        $key = & $Table.Key $Path
        $name = & $Table.Name $Path
        & $Table.Start $Table "open $name"
        $exists = $Table.File.Contains($key)
        if ($Mode -eq 'Open' -and -not $exists) { throw [System.IO.FileNotFoundException]::new("no file $key") }
        if ($Mode -eq 'CreateNew' -and $exists) { throw [System.IO.IOException]::new("file exists $key") }
        # Every handle of the state files reads and writes, so any other open handle must share both ways.
        if (& $Table.Conflict $Table $key $true $Share) { throw [System.IO.IOException]::new("sharing violation $key") }
        if (-not $exists) { $Table.File[$key] = '' }
        $Table.NextId++
        $stream = [pscustomobject]@{ Table = $Table; Id = $Table.NextId; Key = $key; Name = $name; Owner = $Owner; Share = $Share }
        $stream | Add-Member -MemberType ScriptMethod -Name Write -Value { param($Bytes, $Offset, $Count) $this.Table.File[$this.Key] += [System.Text.Encoding]::UTF8.GetString($Bytes, $Offset, $Count) }
        $stream | Add-Member -MemberType ScriptMethod -Name Flush -Value { & $this.Table.Done $this.Table "flush $($this.Name)" }
        $stream | Add-Member -MemberType ScriptMethod -Name Dispose -Value {
            if (-not $this.Table.Handle.ContainsKey($this.Id)) { return }
            $this.Table.Handle.Remove($this.Id)
            & $this.Table.Done $this.Table "close $($this.Name)"
        }
        $Table.Handle[$Table.NextId] = $stream
        & $Table.Done $Table "open $name"
        return $stream
    }
    $table.List = {
        param([hashtable] $Table, [string] $Directory, [string] $Pattern)
        $prefix = (& $Table.Key $Directory).TrimEnd('/') + '/'
        $found = @($Table.File.Keys | Where-Object { $_.StartsWith($prefix) -and -not $_.Substring($prefix.Length).Contains('/') -and $_.Substring($prefix.Length) -like $Pattern })
        & $Table.Done $Table "list $(($Pattern -split '\.')[0])"
        return $found
    }
    $table.Read = {
        param([hashtable] $Table, [string] $Path)
        $key = & $Table.Key $Path
        $name = & $Table.Name $Path
        & $Table.Start $Table "read $name"
        if (-not $Table.File.Contains($key)) { return $null }
        if (& $Table.Conflict $Table $key $false 'ReadWrite') { throw [System.IO.IOException]::new("sharing violation $key") }
        return $Table.File[$key]
    }
    $table.WriteText = {
        param([hashtable] $Table, [string] $Path, [string] $Content)
        $key = & $Table.Key $Path
        $name = & $Table.Name $Path
        & $Table.Start $Table "write $name"
        if (& $Table.Conflict $Table $key $true 'Read') { throw [System.IO.IOException]::new("sharing violation $key") }
        $Table.File[$key] = $Content
        & $Table.Done $Table "write $name"
    }
    $table.Delete = {
        param([hashtable] $Table, [string] $Path)
        $key = & $Table.Key $Path
        $name = & $Table.Name $Path
        & $Table.Start $Table "delete $name"
        if (-not $Table.File.Contains($key)) { return }
        if (@($Table.Handle.Values | Where-Object { $_.Key -ceq $key }).Count -gt 0) { throw [System.IO.IOException]::new("file in use $key") }
        $Table.File.Remove($key)
        & $Table.Done $Table "delete $name"
    }
    return $table
}

function Get-TestExecutionLockTableSeam {
    <#
    .SYNOPSIS
        Return the five state-file seams of the simulated process Owner over Table.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)][hashtable] $Table, [string] $Owner = 'first')

    $target = $Table
    $process = $Owner
    return @{
        OpenStream = { param([string] $Path, [string] $Mode, [string] $Share) & $target.Open $target $process $Path $Mode $Share }.GetNewClosure()
        ListFile   = { param([string] $Directory, [string] $Pattern) & $target.List $target $Directory $Pattern }.GetNewClosure()
        ReadText   = { param([string] $Path) & $target.Read $target $Path }.GetNewClosure()
        WriteText  = { param([string] $Path, [string] $Content) & $target.WriteText $target $Path $Content }.GetNewClosure()
        DeleteFile = { param([string] $Path) & $target.Delete $target $Path }.GetNewClosure()
    }
}

function Invoke-TestExecutionLockTableKill {
    <#
    .SYNOPSIS
        Close every handle of Owner without running its release code, as the OS does for a killed process.
    #>
    [CmdletBinding()]
    [OutputType([void])]
    param([Parameter(Mandatory)][hashtable] $Table, [Parameter(Mandatory)][string] $Owner)

    foreach ($id in @($Table.Handle.Keys)) { if ($Table.Handle[$id].Owner -ceq $Owner) { $Table.Handle.Remove($id) } }
}

function Get-TestExecutionLockTableRecord {
    <#
    .SYNOPSIS
        Return the parsed run records (Kind run) or tickets (Kind wait) of Table.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)][hashtable] $Table, [ValidateSet('run', 'wait')][string] $Kind = 'run')

    foreach ($key in @($Table.File.Keys)) {
        if ((& $Table.Name $key) -ceq $Kind) { ConvertFrom-Json -InputObject $Table.File[$key] -AsHashtable }
    }
}
