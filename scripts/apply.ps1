# windows-11-deshittification-scripts / apply.ps1
# Interactive Windows 11 tweaks applier with checklist UI, logging, and edge-case handling.
# Phase 1 (HKCU) runs as the current user. Phase 2 (HKLM) self-elevates via UAC.

#Requires -Version 5.1

[CmdletBinding()]
param(
    [switch]$ElevatedPhase,
    [string]$SelectionsFile,
    [string]$ElevatedLogFile
)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '_tweaks.ps1')

# ============================================================
# Logging
# ============================================================

if ($ElevatedPhase -and $ElevatedLogFile) {
    $script:LogFile = $ElevatedLogFile
} else {
    $script:LogFile = New-LogFile 'apply'
}

function Log {
    param([string]$msg = '', [string]$color = 'Gray', [switch]$NoConsole, [switch]$NoFile)
    $stamped = if ($msg) { "[$(Get-Date -Format 'HH:mm:ss')] $msg" } else { '' }
    if (-not $NoConsole) {
        if ($msg) { Write-Host $stamped -ForegroundColor $color } else { Write-Host '' }
    }
    if (-not $NoFile) {
        try { Add-Content -Path $script:LogFile -Value $stamped -Encoding UTF8 -ErrorAction Stop } catch {}
    }
}

# ============================================================
# Apply (dispatches on Kind: Reg or Appx)
# Returns: 'OK' | 'ALREADY-SET' | 'FAILED'
# ============================================================

function Apply-Tweak($t) {
    $kind = if ($t.PSObject.Properties.Name -contains 'Kind' -and $t.Kind) { $t.Kind } else { 'Reg' }
    if ($kind -eq 'Appx') { return Apply-AppxRemoval $t }
    return Apply-RegTweak $t
}

function Apply-RegTweak($t) {
    $label = "[{0,3}] {1}" -f $t.Id, $t.Desc
    Write-Host -NoNewline ("    {0,-60} " -f $label)

    $output = & cmd /c $t.Apply 2>&1
    $code = $LASTEXITCODE
    $msg = ($output | Out-String).Trim()

    if ($code -eq 0) {
        Write-Host 'OK' -ForegroundColor Green
        Add-Content $script:LogFile -Value "  $label -> OK" -Encoding UTF8
        return 'OK'
    }

    # Edge case: access denied but value already at desired state
    # (e.g. policy-locked HKCU values like TaskbarDa when News & Interests policy is set)
    if ($msg -match 'Access is denied') {
        $target = Get-RegTargetFromCommand $t.Apply
        if ($target -and (Test-RegMatchesTarget $target)) {
            Write-Host 'ALREADY SET (policy-locked)' -ForegroundColor DarkGreen
            Add-Content $script:LogFile -Value "  $label -> ALREADY-SET (write blocked, value already correct)" -Encoding UTF8
            return 'ALREADY-SET'
        }
    }

    Write-Host 'FAILED' -ForegroundColor Red
    Write-Host ("        {0}" -f $msg) -ForegroundColor DarkRed
    Add-Content $script:LogFile -Value "  $label -> FAILED: $msg" -Encoding UTF8
    return 'FAILED'
}

function Apply-AppxRemoval($t) {
    $label = "[{0,3}] {1}" -f $t.Id, $t.Desc
    Write-Host -NoNewline ("    {0,-60} " -f $label)

    try {
        $existing    = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | Where-Object { $_.Name -like $t.AppxName })
        $provisioned = @(Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like $t.AppxName })

        if ($existing.Count -eq 0 -and $provisioned.Count -eq 0) {
            Write-Host 'not present' -ForegroundColor DarkGreen
            Add-Content $script:LogFile -Value "  $label -> NOT-PRESENT" -Encoding UTF8
            return 'ALREADY-SET'
        }

        $errs = @()
        foreach ($pkg in $existing) {
            try { Remove-AppxPackage -AllUsers -Package $pkg.PackageFullName -ErrorAction Stop }
            catch { $errs += "remove $($pkg.PackageFullName): $($_.Exception.Message)" }
        }
        foreach ($prov in $provisioned) {
            try { Remove-AppxProvisionedPackage -Online -PackageName $prov.PackageName -ErrorAction Stop | Out-Null }
            catch { $errs += "deprovision $($prov.PackageName): $($_.Exception.Message)" }
        }

        $remaining = @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue | Where-Object { $_.Name -like $t.AppxName })
        if ($remaining.Count -eq 0) {
            Write-Host 'removed' -ForegroundColor Green
            Add-Content $script:LogFile -Value "  $label -> OK" -Encoding UTF8
            if ($errs.Count -gt 0) { $errs | ForEach-Object { Add-Content $script:LogFile -Value "      note: $_" -Encoding UTF8 } }
            return 'OK'
        }

        Write-Host 'PARTIAL (still present for some users)' -ForegroundColor Yellow
        Add-Content $script:LogFile -Value "  $label -> PARTIAL: $($remaining.Count) instance(s) remain" -Encoding UTF8
        $errs | ForEach-Object { Add-Content $script:LogFile -Value "      $_" -Encoding UTF8 }
        return 'FAILED'
    } catch {
        Write-Host 'FAILED' -ForegroundColor Red
        Write-Host ("        {0}" -f $_.Exception.Message) -ForegroundColor DarkRed
        Add-Content $script:LogFile -Value "  $label -> FAILED: $($_.Exception.Message)" -Encoding UTF8
        return 'FAILED'
    }
}

# ============================================================
# Phase 2: Elevated (HKLM tweaks chosen by user)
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
    Write-Host '  windows-11-deshittification-scripts - admin phase' -ForegroundColor Cyan
    Write-Host ('  Applying {0} system-wide tweaks...' -f $todo.Count) -ForegroundColor DarkGray
    Write-Host ''

    $stats = @{ 'OK'=0; 'ALREADY-SET'=0; 'FAILED'=0 }
    foreach ($t in $todo) { $stats[(Apply-Tweak $t)]++ }

    Write-Host ''
    Write-Host ('  Admin phase: {0} ok, {1} already set, {2} failed' -f $stats['OK'], $stats['ALREADY-SET'], $stats['FAILED']) -ForegroundColor Cyan
    Write-Host ''
    Write-Host '  Press Enter to close...' -ForegroundColor Yellow
    Read-Host | Out-Null
    exit ($(if ($stats['FAILED'] -gt 0) { 1 } else { 0 }))
}

# ============================================================
# Phase 1: Interactive selection
# ============================================================

# Default selection: all checked
$selected = @{}
foreach ($t in $Tweaks) { $selected[$t.Id] = $true }

function Show-Menu {
    Clear-Host
    Write-Host ''
    Write-Host '  windows-11-deshittification-scripts  -  apply tweaks' -ForegroundColor Cyan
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
    Write-Host ('  {0} of {1} selected  ({2} user, {3} admin)' -f $count, $Tweaks.Count, $hkcu, $hklm) -ForegroundColor Cyan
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
    Write-Host '  Currently selected items:' -ForegroundColor Cyan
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

# Selection loop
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

    # cat <pattern> - toggle every tweak whose category contains <pattern>
    if ($cmd -match '^cat\s+(.+)$') {
        $pattern = $Matches[1].Trim()
        $hits = @($Tweaks | Where-Object { $_.Cat.ToLower() -like "*$pattern*" })
        if ($hits.Count -eq 0) {
            Write-Host ('  ! no category matches "{0}"' -f $pattern) -ForegroundColor Yellow
            Start-Sleep -Milliseconds 1500
            continue
        }
        # Toggle: if any are off, turn them all on; otherwise turn them all off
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
# Apply selection
# ============================================================

$picked = @($Tweaks | Where-Object { $selected[$_.Id] })
$hkcu   = @($picked | Where-Object { $_.Hive -eq 'HKCU' })
$hklm   = @($picked | Where-Object { $_.Hive -eq 'HKLM' })

Clear-Host
Log ('Applying {0} tweaks ({1} user, {2} admin)...' -f $picked.Count, $hkcu.Count, $hklm.Count) 'Cyan'
Log ''

if ($picked.Count -eq 0) {
    Log 'Nothing selected. Exiting.' 'Yellow'
    Read-Host 'Press Enter to close'
    exit 0
}

$totalStats = @{ 'OK'=0; 'ALREADY-SET'=0; 'FAILED'=0 }

# --- HKCU phase ---
if ($hkcu.Count -gt 0) {
    Log ('User-level tweaks ({0}):' -f $hkcu.Count) 'Yellow'
    foreach ($t in $hkcu) { $totalStats[(Apply-Tweak $t)]++ }
    Log ''
}

# --- HKLM phase via UAC ---
if ($hklm.Count -gt 0) {
    if (Test-IsAdmin) {
        Log ('System-wide tweaks (already elevated, {0}):' -f $hklm.Count) 'Yellow'
        foreach ($t in $hklm) { $totalStats[(Apply-Tweak $t)]++ }
    } else {
        Log ('Requesting admin to apply {0} system-wide tweaks...' -f $hklm.Count) 'Yellow'
        Log 'A UAC prompt will appear - click Yes to continue.'

        $selFile = Join-Path $env:TEMP "bw11-sel-$PID.txt"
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
            Log ('Admin phase exited (code {0})' -f $p.ExitCode) 'Cyan'
        } catch {
            Log ('Admin phase cancelled or failed: {0}' -f $_.Exception.Message) 'Red'
            Log 'System-wide tweaks were skipped. Re-run the script and approve UAC to apply them.' 'Yellow'
        } finally {
            Remove-Item $selFile -ErrorAction SilentlyContinue
        }
    }
}

# --- Summary (HKCU portion only - elevated phase logs its own summary) ---
Log ''
Log ('User-phase summary: {0} ok, {1} already set, {2} failed' -f `
    $totalStats['OK'], $totalStats['ALREADY-SET'], $totalStats['FAILED']) 'Cyan'

# --- Restart Explorer ---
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
} else {
    Log 'Reboot or restart Explorer manually to see UI changes.'
}

Log ''
Log ('Full log: {0}' -f $script:LogFile) 'Cyan'
Read-Host 'Press Enter to close' | Out-Null
