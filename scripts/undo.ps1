# windows-11-deshittification-scripts / undo.ps1
# Interactive Windows 11 tweaks reverter. Same UI as apply.ps1.

#Requires -Version 5.1

[CmdletBinding()]
param(
    [switch]$ElevatedPhase,
    [string]$SelectionsFile,
    [string]$ElevatedLogFile
)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '_tweaks.ps1')

if ($ElevatedPhase -and $ElevatedLogFile) {
    $script:LogFile = $ElevatedLogFile
} else {
    $script:LogFile = New-LogFile 'undo'
}

function Log {
    param([string]$msg = '', [string]$color = 'Gray')
    $stamped = if ($msg) { "[$(Get-Date -Format 'HH:mm:ss')] $msg" } else { '' }
    if ($msg) { Write-Host $stamped -ForegroundColor $color } else { Write-Host '' }
    try { Add-Content -Path $script:LogFile -Value $stamped -Encoding UTF8 -ErrorAction Stop } catch {}
}

function Undo-Tweak($t) {
    $kind = if ($t.PSObject.Properties.Name -contains 'Kind' -and $t.Kind) { $t.Kind } else { 'Reg' }
    if ($kind -eq 'Appx') { return Undo-AppxRemoval $t }

    $label = "[{0,3}] {1}" -f $t.Id, $t.Desc
    Write-Host -NoNewline ("    {0,-60} " -f $label)

    $output = & cmd /c $t.Undo 2>&1
    $code = $LASTEXITCODE
    $msg = ($output | Out-String).Trim()

    # Deleting a value/key that doesn't exist is fine - treat as already-undone.
    if ($code -eq 0) {
        Write-Host 'OK' -ForegroundColor Green
        Add-Content $script:LogFile -Value "  $label -> OK" -Encoding UTF8
        return 'OK'
    }
    if ($msg -match 'unable to find|cannot find|not found|does not exist|specified registry key does not exist') {
        Write-Host 'NOT PRESENT (already undone)' -ForegroundColor DarkGreen
        Add-Content $script:LogFile -Value "  $label -> NOT-PRESENT" -Encoding UTF8
        return 'NOT-PRESENT'
    }
    Write-Host 'FAILED' -ForegroundColor Red
    Write-Host ("        {0}" -f $msg) -ForegroundColor DarkRed
    Add-Content $script:LogFile -Value "  $label -> FAILED: $msg" -Encoding UTF8
    return 'FAILED'
}

function Undo-AppxRemoval($t) {
    # Removed Appx packages can't be cleanly re-added by script.
    # Tell the user how to get it back via the Microsoft Store.
    $label = "[{0,3}] {1}" -f $t.Id, $t.Desc
    Write-Host -NoNewline ("    {0,-60} " -f $label)
    Write-Host ('reinstall manually via Microsoft Store') -ForegroundColor Yellow
    Add-Content $script:LogFile -Value "  $label -> MANUAL: search Microsoft Store for `"$($t.Desc)`"" -Encoding UTF8
    return 'NOT-PRESENT'
}

# ============================================================
# Phase 2: Elevated
# ============================================================

if ($ElevatedPhase) {
    if (-not (Test-Path $SelectionsFile)) {
        Write-Host 'ERROR: selections file missing.' -ForegroundColor Red
        Read-Host 'Press Enter to close'
        exit 1
    }
    $ids = Get-Content $SelectionsFile | Where-Object { $_ -match '^\d+$' } | ForEach-Object { [int]$_ }
    $todo = @($Tweaks | Where-Object { $_.Id -in $ids })

    Clear-Host
    Write-Host ''
    Write-Host '  windows-11-deshittification-scripts - admin undo phase' -ForegroundColor Cyan
    Write-Host ('  Reverting {0} system-wide tweaks...' -f $todo.Count) -ForegroundColor DarkGray
    Write-Host ''

    $stats = @{ 'OK'=0; 'NOT-PRESENT'=0; 'FAILED'=0 }
    foreach ($t in $todo) { $stats[(Undo-Tweak $t)]++ }

    Write-Host ''
    Write-Host ('  Admin undo: {0} ok, {1} not present, {2} failed' -f $stats['OK'], $stats['NOT-PRESENT'], $stats['FAILED']) -ForegroundColor Cyan
    Write-Host ''
    Write-Host '  Press Enter to close...' -ForegroundColor Yellow
    Read-Host | Out-Null
    exit ($(if ($stats['FAILED'] -gt 0) { 1 } else { 0 }))
}

# ============================================================
# Phase 1: Interactive selection (default = all selected)
# ============================================================

$selected = @{}
foreach ($t in $Tweaks) { $selected[$t.Id] = $true }

function Show-Menu {
    Clear-Host
    Write-Host ''
    Write-Host '  windows-11-deshittification-scripts  -  undo tweaks' -ForegroundColor Cyan
    Write-Host ('  log: {0}' -f $script:LogFile) -ForegroundColor DarkGray
    Write-Host ''

    $lastCat = $null
    foreach ($t in $Tweaks) {
        if ($t.Cat -ne $lastCat) {
            Write-Host ''
            Write-Host ("  -- {0} --" -f $t.Cat) -ForegroundColor Yellow
            $lastCat = $t.Cat
        }
        $check = if ($selected[$t.Id]) { '[x]' } else { '[ ]' }
        $color = if ($selected[$t.Id]) { 'White' } else { 'DarkGray' }
        Write-Host ('    {0} {1,3}. {2}' -f $check, $t.Id, $t.Desc) -ForegroundColor $color
    }

    $count = ($selected.Values | Where-Object { $_ }).Count
    $hkcu  = @($Tweaks | Where-Object { $selected[$_.Id] -and $_.Hive -eq 'HKCU' }).Count
    $hklm  = @($Tweaks | Where-Object { $selected[$_.Id] -and $_.Hive -eq 'HKLM' }).Count

    Write-Host ''
    Write-Host ('  {0} of {1} selected to revert  ({2} user, {3} admin)' -f $count, $Tweaks.Count, $hkcu, $hklm) -ForegroundColor Cyan
    Write-Host ''
    Write-Host '  Commands:' -ForegroundColor DarkGray
    Write-Host '    5 12 33      toggle items by number' -ForegroundColor DarkGray
    Write-Host '    cat <name>   toggle whole category (e.g. "cat games", "cat apps")' -ForegroundColor DarkGray
    Write-Host '    all / none   select / deselect everything' -ForegroundColor DarkGray
    Write-Host '    view         show only currently-selected items' -ForegroundColor DarkGray
    Write-Host '    go           apply         q   quit' -ForegroundColor DarkGray
}

function Show-SelectedView {
    Clear-Host
    Write-Host ''
    Write-Host '  Currently selected to revert:' -ForegroundColor Cyan
    Write-Host ''
    $picked = @($Tweaks | Where-Object { $selected[$_.Id] })
    if ($picked.Count -eq 0) {
        Write-Host '    (nothing selected)' -ForegroundColor Yellow
    } else {
        $lastCat = $null
        foreach ($t in $picked) {
            if ($t.Cat -ne $lastCat) {
                Write-Host ''
                Write-Host ("  -- {0} --" -f $t.Cat) -ForegroundColor Yellow
                $lastCat = $t.Cat
            }
            Write-Host ('    {0,3}. {1}' -f $t.Id, $t.Desc)
        }
        Write-Host ''
        Write-Host ("  Total: {0} items" -f $picked.Count) -ForegroundColor Cyan
    }
    Write-Host ''
    Read-Host '  Press Enter to return to menu' | Out-Null
}

while ($true) {
    Show-Menu
    $line = Read-Host '  > '
    if ($null -eq $line) { continue }
    $cmd = $line.Trim().ToLower()
    if ([string]::IsNullOrEmpty($cmd)) { continue }

    if ($cmd -in @('q','quit','exit')) { Log 'Cancelled by user.' 'Yellow'; exit 0 }
    if ($cmd -in @('go','apply','a','y','yes')) { break }
    if ($cmd -eq 'all')  { foreach ($t in $Tweaks) { $selected[$t.Id] = $true };  continue }
    if ($cmd -eq 'none') { foreach ($t in $Tweaks) { $selected[$t.Id] = $false }; continue }
    if ($cmd -eq 'view') { Show-SelectedView; continue }

    if ($cmd -match '^cat\s+(.+)$') {
        $pattern = $Matches[1].Trim()
        $hits = @($Tweaks | Where-Object { $_.Cat.ToLower() -like "*$pattern*" })
        if ($hits.Count -eq 0) {
            Write-Host ('  ! no category matches "{0}"' -f $pattern) -ForegroundColor Yellow
            Start-Sleep -Milliseconds 1500
            continue
        }
        $anyOff = $hits | Where-Object { -not $selected[$_.Id] }
        if ($anyOff) {
            $hits | ForEach-Object { $selected[$_.Id] = $true }
        } else {
            $hits | ForEach-Object { $selected[$_.Id] = $false }
        }
        continue
    }

    if ($cmd -match '^[\d ,]+$') {
        $nums = $cmd -split '[ ,]+' | Where-Object { $_ -match '^\d+$' }
        $bad  = @()
        foreach ($n in $nums) {
            $id = [int]$n
            if ($selected.ContainsKey($id)) { $selected[$id] = -not $selected[$id] }
            else { $bad += $id }
        }
        if ($bad.Count -gt 0) {
            Write-Host ('  ! unknown id(s): {0}' -f ($bad -join ', ')) -ForegroundColor Yellow
            Start-Sleep -Milliseconds 1500
        }
        continue
    }

    Write-Host '  ! invalid input - try again' -ForegroundColor Red
    Start-Sleep -Milliseconds 1200
}

# ============================================================
# Apply undo
# ============================================================

$picked = @($Tweaks | Where-Object { $selected[$_.Id] })
$hkcu   = @($picked | Where-Object { $_.Hive -eq 'HKCU' })
$hklm   = @($picked | Where-Object { $_.Hive -eq 'HKLM' })

Clear-Host
Log ('Reverting {0} tweaks ({1} user, {2} admin)...' -f $picked.Count, $hkcu.Count, $hklm.Count) 'Cyan'
Log ''

if ($picked.Count -eq 0) {
    Log 'Nothing selected. Exiting.' 'Yellow'
    Read-Host 'Press Enter to close'
    exit 0
}

$totalStats = @{ 'OK'=0; 'NOT-PRESENT'=0; 'FAILED'=0 }

if ($hkcu.Count -gt 0) {
    Log ('User-level revert ({0}):' -f $hkcu.Count) 'Yellow'
    foreach ($t in $hkcu) { $totalStats[(Undo-Tweak $t)]++ }
    Log ''
}

if ($hklm.Count -gt 0) {
    if (Test-IsAdmin) {
        Log ('System-wide revert (already elevated, {0}):' -f $hklm.Count) 'Yellow'
        foreach ($t in $hklm) { $totalStats[(Undo-Tweak $t)]++ }
    } else {
        Log ('Requesting admin to revert {0} system-wide tweaks...' -f $hklm.Count) 'Yellow'
        Log 'A UAC prompt will appear - click Yes to continue.'

        $selFile = Join-Path $env:TEMP "bw11-undo-sel-$PID.txt"
        @($hklm | ForEach-Object { $_.Id }) -join "`n" | Set-Content -Path $selFile -Encoding ASCII

        $argList = @(
            '-NoProfile'
            '-ExecutionPolicy', 'Bypass'
            '-File', "`"$PSCommandPath`""
            '-ElevatedPhase'
            '-SelectionsFile',   "`"$selFile`""
            '-ElevatedLogFile',  "`"$script:LogFile`""
        ) -join ' '

        try {
            $p = Start-Process powershell -Verb RunAs -ArgumentList $argList -Wait -PassThru -ErrorAction Stop
            Log ('Admin undo phase exited (code {0})' -f $p.ExitCode) 'Cyan'
        } catch {
            Log ('Admin phase cancelled or failed: {0}' -f $_.Exception.Message) 'Red'
        } finally {
            Remove-Item $selFile -ErrorAction SilentlyContinue
        }
    }
}

Log ''
Log ('User-phase summary: {0} ok, {1} not present, {2} failed' -f `
    $totalStats['OK'], $totalStats['NOT-PRESENT'], $totalStats['FAILED']) 'Cyan'

Log ''
$resp = Read-Host 'Restart Explorer now to apply UI changes? [y/N]'
if ($resp -match '^(y|yes)$') {
    Log 'Restarting Explorer...' 'Yellow'
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) {
        Start-Process explorer
    }
    Log 'Explorer restarted.' 'Green'
}

Log ''
Log ('Full log: {0}' -f $script:LogFile) 'Cyan'
Read-Host 'Press Enter to close' | Out-Null
