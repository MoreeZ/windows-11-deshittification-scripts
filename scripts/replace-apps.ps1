# windows-11-deshittification-scripts / replace-apps.ps1
# Replace bloated Windows 11 default apps (Edge, Photos, Movies & TV, WMP)
# with better alternatives, and set them as default automatically.
#
# Setting defaults uses the SFTA hash technique (DanysysTeam/PS-SFTA, MIT,
# bundled as _sfta.ps1) which writes the correct UserChoice hash that
# Windows 11 accepts. To bypass Win11's UCPD (User Choice Protection Driver),
# the script self-elevates and temporarily stops the UCPD service, restoring
# it on exit.

#Requires -Version 5.1

[CmdletBinding()]
param([switch]$ElevatedPhase)

$ErrorActionPreference = 'Continue'
. (Join-Path $PSScriptRoot '_tweaks.ps1')
. (Join-Path $PSScriptRoot '_sfta.ps1')

# ============================================================
# Self-elevate (need admin to stop the UCPD service)
# ============================================================

if (-not (Test-IsAdmin)) {
    Write-Host ''
    Write-Host '  This script needs admin to bypass Windows 11''s UserChoice' -ForegroundColor Yellow
    Write-Host '  Protection Driver (UCPD). A UAC prompt will appear.' -ForegroundColor Yellow
    Write-Host ''
    Read-Host '  Press Enter to continue' | Out-Null
    try {
        $exe = (Get-Process -Id $PID).Path
        Start-Process $exe -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -ElevatedPhase" -ErrorAction Stop
    } catch {
        Write-Host ''
        Write-Host "  UAC denied or cancelled: $($_.Exception.Message)" -ForegroundColor Red
        Read-Host '  Press Enter to close' | Out-Null
    }
    exit
}

$script:LogFile = New-LogFile 'replace-apps'

function Log {
    param([string]$msg = '', [string]$color = 'Gray')
    $stamped = if ($msg) { "[$(Get-Date -Format 'HH:mm:ss')] $msg" } else { '' }
    if ($msg) { Write-Host $stamped -ForegroundColor $color } else { Write-Host '' }
    try { Add-Content -Path $script:LogFile -Value $stamped -Encoding UTF8 -ErrorAction Stop } catch {}
}

# ============================================================
# UCPD service control
# ============================================================
# UCPD is the kernel-mode filter that blocks UserChoice writes on Win11 22H2+.
# We try to stop it before SFTA writes and restart on exit. We do NOT touch
# its startup config - so if Stop fails, UCPD's boot behavior stays unchanged.
# On Win11 24H2+ Microsoft hardened UCPD against runtime stop; in that case
# protocols (http/https) and a few extensions (.pdf) will fail. Permanent
# bypass requires Start=4 + reboot - documented in the README.

$script:UcpdWasRunning = $false

function Stop-UCPD {
    $svc = Get-Service ucpd -ErrorAction SilentlyContinue
    if (-not $svc) { return }
    if ($svc.Status -ne 'Running') { return }

    Log 'Attempting to stop UCPD service to allow UserChoice writes...' 'Yellow'

    # Attempt 1: Stop-Service (PowerShell SCM wrapper)
    try {
        Stop-Service ucpd -Force -ErrorAction Stop
        $script:UcpdWasRunning = $true
        Log '  stopped via Stop-Service' 'Green'
        Start-Sleep -Milliseconds 500
        return
    } catch {
        Log "  Stop-Service rejected: $($_.Exception.Message)" 'DarkGray'
    }

    # Attempt 2: sc.exe (different SCM path, sometimes works where Stop-Service does not)
    $scOut = & sc.exe stop UCPD 2>&1
    if ($LASTEXITCODE -eq 0) {
        $script:UcpdWasRunning = $true
        Log '  stopped via sc.exe' 'Green'
        Start-Sleep -Milliseconds 500
        return
    }
    Log ("  sc.exe rejected: " + ($scOut -join ' ')) 'DarkGray'

    Log 'UCPD cannot be stopped at runtime on this Windows build (24H2+).' 'Yellow'
    Log 'Most file extensions will still set; http/https/.pdf may fail.' 'Yellow'
    Log 'For full coverage, see "Bypass UCPD permanently" in the README.' 'Yellow'
}

function Restore-UCPD {
    if (-not $script:UcpdWasRunning) { return }
    Log 'Restarting UCPD service...' 'DarkGray'
    try {
        Start-Service ucpd -ErrorAction Stop
    } catch {
        Log "Could not restart UCPD: $($_.Exception.Message)" 'Yellow'
    }
}

# ============================================================
# Sanity: winget present?
# ============================================================

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host ''
    Write-Host '  winget is not installed or not on PATH.' -ForegroundColor Red
    Write-Host '  Install "App Installer" from the Microsoft Store, then re-run.' -ForegroundColor Yellow
    Read-Host '  Press Enter to close' | Out-Null
    exit 1
}

# ============================================================
# Catalog
# ============================================================
#
# RegSearch: pattern to find the app's RegisteredApplications entry
#   (script picks the first match in HKLM, then HKCU)
# CustomProgId: if set, the script registers ProgIds itself (used for ImageGlass)
# Extensions: list of file extensions to bind (only used with CustomProgId)
# Protocols: list of url protocols to bind (browsers)

$Browsers = @(
    [pscustomobject]@{ Key='1'; Name='Mozilla Firefox';            WingetId='Mozilla.Firefox';  RegSearch='Firefox*' }
    [pscustomobject]@{ Key='2'; Name='Brave';                      WingetId='Brave.Brave';      RegSearch='Brave*' }
    [pscustomobject]@{ Key='3'; Name='Opera';                      WingetId='Opera.Opera';      RegSearch='Opera*' }
    [pscustomobject]@{ Key='4'; Name='Google Chrome (please don''t)'; WingetId='Google.Chrome'; RegSearch='*Chrome*' }
    [pscustomobject]@{ Key='5'; Name='(skip)';                     WingetId=$null }
)

$VideoPlayers = @(
    [pscustomobject]@{ Key='1'; Name='VLC media player'; WingetId='VideoLAN.VLC'; RegSearch='VLC*' }
    [pscustomobject]@{ Key='2'; Name='MPC-HC (Media Player Classic)'; WingetId='clsid2.mpc-hc'; RegSearch='MPC-HC*' }
    [pscustomobject]@{ Key='3'; Name='(skip)'; WingetId=$null }
)

$ImageViewers = @(
    [pscustomobject]@{
        Key='1'; Name='ImageGlass'; WingetId='DuongDieuPhap.ImageGlass'
        # ImageGlass does not register itself - we create ProgIds manually
        CustomProgIdPrefix='ImageGlass.AssocFile'
        ExeCandidates=@(
            'C:\Program Files\ImageGlass\ImageGlass.exe'
            "$env:LOCALAPPDATA\Programs\ImageGlass\ImageGlass.exe"
        )
        Extensions=@('.jpg','.jpeg','.png','.gif','.bmp','.webp','.heic','.heif','.avif','.tiff','.tif','.ico','.svg')
    }
    [pscustomobject]@{ Key='2'; Name='IrfanView'; WingetId='IrfanSkiljan.IrfanView'; RegSearch='IrfanView*' }
    [pscustomobject]@{ Key='3'; Name='(skip)'; WingetId=$null }
)

# ============================================================
# Helpers
# ============================================================

function Read-MenuChoice {
    param([string]$prompt, [array]$options)
    Write-Host ''
    Write-Host "  $prompt" -ForegroundColor Yellow
    foreach ($o in $options) { Write-Host ("    {0}. {1}" -f $o.Key, $o.Name) }
    while ($true) {
        $r = (Read-Host '  > ').Trim()
        $match = $options | Where-Object { $_.Key -eq $r }
        if ($match) { return $match }
        Write-Host '  ! pick a number from the list' -ForegroundColor Red
    }
}

function Install-WithWinget {
    param([string]$wingetId, [string]$displayName)
    Write-Host -NoNewline ("  installing {0,-30} " -f $displayName)

    # winget returns -1978335189 (0x8A15002B) for both:
    #   "package already installed" (winget install) and
    #   "no applicable upgrade found" (winget upgrade)
    # i.e. it always means "no work needed".
    $NO_WORK_NEEDED = -1978335189

    $output = & winget install --id $wingetId --source winget --accept-package-agreements --accept-source-agreements --silent 2>&1
    $code = $LASTEXITCODE
    Add-Content $script:LogFile -Value "winget install $wingetId : exit=$code"
    Add-Content $script:LogFile -Value ($output | Out-String)

    if ($code -eq 0) {
        Write-Host 'installed (latest)' -ForegroundColor Green
        return 'OK'
    }

    if ($code -eq $NO_WORK_NEEDED) {
        # Already installed - try upgrade so user lands on latest
        $upOut = & winget upgrade --id $wingetId --source winget --accept-package-agreements --accept-source-agreements --silent 2>&1
        $upCode = $LASTEXITCODE
        Add-Content $script:LogFile -Value "winget upgrade $wingetId : exit=$upCode"
        Add-Content $script:LogFile -Value ($upOut | Out-String)

        if ($upCode -eq 0) {
            Write-Host 'upgraded to latest' -ForegroundColor Green
            return 'OK'
        }
        if ($upCode -eq $NO_WORK_NEEDED) {
            Write-Host 'already at latest version' -ForegroundColor DarkGreen
            return 'OK'
        }
        Write-Host "installed (upgrade exit $upCode)" -ForegroundColor Yellow
        return 'OK'
    }

    Write-Host "FAILED (exit $code)" -ForegroundColor Red
    return 'FAILED'
}

function Find-RegisteredApp {
    param([string]$pattern)
    foreach ($hive in @('HKLM:\SOFTWARE\RegisteredApplications', 'HKCU:\SOFTWARE\RegisteredApplications')) {
        if (-not (Test-Path $hive)) { continue }
        $props = Get-ItemProperty $hive -ErrorAction SilentlyContinue
        $match = $props.PSObject.Properties | Where-Object {
            $_.Name -notlike 'PS*' -and $_.Name -like $pattern
        } | Select-Object -First 1
        if ($match) {
            $prefix = ($hive -split ':')[0]
            return @{ AppName = $match.Name; CapPath = "${prefix}:\$($match.Value)" }
        }
    }
    return $null
}

function Get-Capabilities {
    param([string]$capPath)
    $caps = @{ FileAssociations = @{}; UrlAssociations = @{} }
    foreach ($sub in @('FileAssociations','UrlAssociations')) {
        $p = Join-Path $capPath $sub
        if (Test-Path $p) {
            $vals = Get-ItemProperty $p -ErrorAction SilentlyContinue
            foreach ($prop in $vals.PSObject.Properties) {
                if ($prop.Name -notlike 'PS*') {
                    $caps[$sub][$prop.Name] = $prop.Value
                }
            }
        }
    }
    return $caps
}

function Apply-DefaultsViaCapabilities {
    param([string]$displayName, [string]$pattern)
    $reg = Find-RegisteredApp $pattern
    if (-not $reg) {
        Log "  $displayName : no RegisteredApplications entry found (pattern '$pattern')" 'Yellow'
        return @{ Total=0; Ok=0; Failed=0 }
    }
    Log "  $displayName found as '$($reg.AppName)'" 'DarkGray'
    $caps = Get-Capabilities $reg.CapPath
    $total = $caps.FileAssociations.Count + $caps.UrlAssociations.Count
    $ok = 0; $bad = 0
    foreach ($ext in $caps.FileAssociations.Keys) {
        $progId = $caps.FileAssociations[$ext]
        try {
            Set-FTA -ProgId $progId -Extension $ext | Out-Null
            $verify = Get-FTA $ext
            if ($verify -eq $progId) {
                Write-Host -NoNewline '.' -ForegroundColor Green; $ok++
            } else {
                Write-Host -NoNewline '!' -ForegroundColor Yellow
                Add-Content $script:LogFile "    $ext expected $progId got $verify"; $bad++
            }
        } catch {
            Write-Host -NoNewline 'x' -ForegroundColor Red
            Add-Content $script:LogFile "    $ext FAILED: $($_.Exception.Message)"; $bad++
        }
    }
    foreach ($proto in $caps.UrlAssociations.Keys) {
        $progId = $caps.UrlAssociations[$proto]
        try {
            Set-PTA -ProgId $progId -Protocol $proto | Out-Null
            Write-Host -NoNewline '.' -ForegroundColor Green; $ok++
        } catch {
            Write-Host -NoNewline 'x' -ForegroundColor Red
            Add-Content $script:LogFile "    $proto FAILED: $($_.Exception.Message)"; $bad++
        }
    }
    Write-Host ''
    return @{ Total=$total; Ok=$ok; Failed=$bad }
}

function Apply-DefaultsViaCustomProgIds {
    param([pscustomobject]$app)
    # Locate the exe
    $exe = $app.ExeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $exe) {
        Log "  $($app.Name): exe not found in expected paths - skipping" 'Yellow'
        return @{ Total=0; Ok=0; Failed=0 }
    }
    Log "  $($app.Name) exe: $exe" 'DarkGray'
    $ok = 0; $bad = 0
    foreach ($ext in $app.Extensions) {
        $progId = "$($app.CustomProgIdPrefix)$ext"
        # Create ProgId with shell\open\command pointing at the exe
        $base = "HKCU:\Software\Classes\$progId"
        New-Item -Path "$base\shell\open\command" -Force -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path "$base\shell\open\command" -Name '(default)' -Value "`"$exe`" `"%1`"" -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $base -Name '(default)' -Value "$($app.Name) file" -ErrorAction SilentlyContinue
        New-Item -Path "$base\DefaultIcon" -Force -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path "$base\DefaultIcon" -Name '(default)' -Value "$exe,0" -ErrorAction SilentlyContinue

        try {
            Set-FTA -ProgId $progId -Extension $ext | Out-Null
            $verify = Get-FTA $ext
            if ($verify -eq $progId) {
                Write-Host -NoNewline '.' -ForegroundColor Green; $ok++
            } else {
                Write-Host -NoNewline '!' -ForegroundColor Yellow
                Add-Content $script:LogFile "    $ext expected $progId got $verify"; $bad++
            }
        } catch {
            Write-Host -NoNewline 'x' -ForegroundColor Red
            Add-Content $script:LogFile "    $ext FAILED: $($_.Exception.Message)"; $bad++
        }
    }
    Write-Host ''
    return @{ Total=$app.Extensions.Count; Ok=$ok; Failed=$bad }
}

# ============================================================
# Interactive selection
# ============================================================

Clear-Host
Write-Host ''
Write-Host '  windows-11-deshittification-scripts  -  replace default apps' -ForegroundColor Cyan
Write-Host ('  log: {0}' -f $script:LogFile) -ForegroundColor DarkGray
Write-Host ''
Write-Host '  Pick replacements for the bloated Windows 11 defaults.' -ForegroundColor White
Write-Host '  Each app will be installed and set as default automatically.' -ForegroundColor White

$browser = Read-MenuChoice 'Browser  (replaces Microsoft Edge):' $Browsers
$video   = Read-MenuChoice 'Video player  (replaces Movies & TV / Windows Media Player):' $VideoPlayers
$image   = Read-MenuChoice 'Image viewer  (replaces Photos):' $ImageViewers

$plan = @()
if ($browser.WingetId) { $plan += $browser }
if ($video.WingetId)   { $plan += $video }
if ($image.WingetId)   { $plan += $image }

if ($plan.Count -eq 0) {
    Log 'Nothing selected. Exiting.' 'Yellow'
    Read-Host '  Press Enter to close' | Out-Null
    exit 0
}

Write-Host ''
Write-Host '  You picked:' -ForegroundColor Cyan
$plan | ForEach-Object { Write-Host "    - $($_.Name)" }
Write-Host ''
$go = (Read-Host '  Continue? [Y/n]').Trim().ToLower()
if ($go -in @('n','no')) { Log 'Cancelled.' 'Yellow'; exit 0 }

# ============================================================
# Install + Set defaults (wrapped in try/finally for UCPD restore)
# ============================================================

$totalStats = @{ Total=0; Ok=0; Failed=0 }
$installFailures = @()

try {
    Write-Host ''
    Log 'Phase 1: install' 'Cyan'
    foreach ($app in $plan) {
        $r = Install-WithWinget $app.WingetId $app.Name
        if ($r -eq 'FAILED') { $installFailures += $app.Name }
    }

    if ($installFailures.Count -gt 0) {
        Write-Host ''
        Log ('Some installs failed: {0}' -f ($installFailures -join ', ')) 'Red'
        Log 'Continuing with default-setting for the apps that did install.' 'Yellow'
    }

    Write-Host ''
    Log 'Phase 2: stop UCPD + set defaults' 'Cyan'
    Stop-UCPD
    Write-Host '  (. = ext set ok, ! = unexpected value, x = error)' -ForegroundColor DarkGray
    Write-Host ''

    foreach ($app in $plan) {
        if ($installFailures -contains $app.Name) {
            Log "  $($app.Name): skipped (install failed)" 'Yellow'
            continue
        }
        Log "  $($app.Name)" 'White'

        if ($app.PSObject.Properties.Name -contains 'CustomProgIdPrefix' -and $app.CustomProgIdPrefix) {
            $r = Apply-DefaultsViaCustomProgIds $app
        } else {
            $r = Apply-DefaultsViaCapabilities $app.Name $app.RegSearch
        }
        $totalStats.Total  += $r.Total
        $totalStats.Ok     += $r.Ok
        $totalStats.Failed += $r.Failed
    }
} finally {
    Restore-UCPD
}

# ============================================================
# Wrap up
# ============================================================

Write-Host ''
Log ('Default-setting summary: {0}/{1} associations OK ({2} failed)' -f $totalStats.Ok, $totalStats.Total, $totalStats.Failed) 'Cyan'

if ($totalStats.Failed -gt 0) {
    Write-Host ''
    Write-Host '  Some associations did not stick. This usually means:' -ForegroundColor Yellow
    Write-Host '    * the app does not register a handler for that extension, or' -ForegroundColor Yellow
    Write-Host '    * a Group Policy on this machine is enforcing a specific default.' -ForegroundColor Yellow
    Write-Host '  Check the log for details.' -ForegroundColor Yellow
}

Write-Host ''
$resp = Read-Host '  Restart Explorer to refresh icon cache? [y/N]'
if ($resp -match '^(y|yes)$') {
    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer }
    Log 'Explorer restarted.' 'Green'
}

Write-Host ''
Log ('Full log: {0}' -f $script:LogFile) 'Cyan'
Read-Host '  Press Enter to close' | Out-Null
