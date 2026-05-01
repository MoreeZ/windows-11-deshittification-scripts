# windows-11-deshittification-scripts / _tweaks.ps1
# Shared tweak definitions and helpers. Dot-sourced by apply.ps1 / undo.ps1.

#Requires -Version 5.1

$Tweaks = @(
    # === Right-click menu ===
    [pscustomobject]@{ Id=1; Cat='Right-click menu'; Hive='HKCU'; Desc='Restore legacy context menu (Win10 style)';
        Apply='reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /f /ve';
        Undo ='reg delete "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" /f' }

    # === File Explorer ===
    [pscustomobject]@{ Id=2; Cat='File Explorer'; Hive='HKCU'; Desc='Show file extensions';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v HideFileExt /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v HideFileExt /f' }
    [pscustomobject]@{ Id=3; Cat='File Explorer'; Hive='HKCU'; Desc='Show hidden files';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Hidden /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Hidden /f' }
    [pscustomobject]@{ Id=4; Cat='File Explorer'; Hive='HKCU'; Desc='Open Explorer to This PC';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v LaunchTo /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v LaunchTo /f' }
    [pscustomobject]@{ Id=5; Cat='File Explorer'; Hive='HKCU'; Desc='Hide OneDrive from sidebar (64-bit)';
        Apply='reg add "HKCU\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" /v System.IsPinnedToNameSpaceTree /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" /f' }
    [pscustomobject]@{ Id=6; Cat='File Explorer'; Hive='HKCU'; Desc='Hide OneDrive from sidebar (32-bit)';
        Apply='reg add "HKCU\Software\Classes\Wow6432Node\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" /v System.IsPinnedToNameSpaceTree /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Classes\Wow6432Node\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" /f' }

    # === Taskbar ===
    [pscustomobject]@{ Id=7; Cat='Taskbar'; Hive='HKCU'; Desc='Show seconds in clock';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowSecondsInSystemClock /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowSecondsInSystemClock /f' }
    [pscustomobject]@{ Id=8; Cat='Taskbar'; Hive='HKCU'; Desc='Align taskbar to the left';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAl /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAl /f' }
    [pscustomobject]@{ Id=9; Cat='Taskbar'; Hive='HKCU'; Desc='Hide Widgets button';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa /f' }
    [pscustomobject]@{ Id=10; Cat='Taskbar'; Hive='HKCU'; Desc='Hide Chat button';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarMn /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarMn /f' }
    [pscustomobject]@{ Id=11; Cat='Taskbar'; Hive='HKCU'; Desc='Hide Task View button';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowTaskViewButton /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowTaskViewButton /f' }
    [pscustomobject]@{ Id=12; Cat='Taskbar'; Hive='HKCU'; Desc='Search box -> icon only';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v SearchboxTaskbarMode /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v SearchboxTaskbarMode /f' }
    [pscustomobject]@{ Id=13; Cat='Taskbar'; Hive='HKCU'; Desc='Show End Task in right-click';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" /v TaskbarEndTask /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" /v TaskbarEndTask /f' }

    # === Theme & animations ===
    [pscustomobject]@{ Id=14; Cat='Theme & animations'; Hive='HKCU'; Desc='Apps dark mode';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v AppsUseLightTheme /t REG_DWORD /d 0 /f';
        Undo ='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v AppsUseLightTheme /t REG_DWORD /d 1 /f' }
    [pscustomobject]@{ Id=15; Cat='Theme & animations'; Hive='HKCU'; Desc='System dark mode';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v SystemUsesLightTheme /t REG_DWORD /d 0 /f';
        Undo ='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v SystemUsesLightTheme /t REG_DWORD /d 1 /f' }
    [pscustomobject]@{ Id=16; Cat='Theme & animations'; Hive='HKCU'; Desc='Disable transparency effects';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /f' }
    [pscustomobject]@{ Id=17; Cat='Theme & animations'; Hive='HKCU'; Desc='Visual effects: best performance';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 2 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /f' }
    [pscustomobject]@{ Id=18; Cat='Theme & animations'; Hive='HKCU'; Desc='Disable window minimize animation';
        Apply='reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d 0 /f';
        Undo ='reg delete "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /f' }

    # === Privacy / ads ===
    [pscustomobject]@{ Id=19; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable advertising ID';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v Enabled /f' }
    [pscustomobject]@{ Id=20; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable Settings page suggestions';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SystemPaneSuggestionsEnabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SystemPaneSuggestionsEnabled /f' }
    [pscustomobject]@{ Id=21; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable suggested content (338388)';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338388Enabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338388Enabled /f' }
    [pscustomobject]@{ Id=22; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable suggested content (338389)';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338389Enabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338389Enabled /f' }
    [pscustomobject]@{ Id=23; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable suggested content (353694)';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-353694Enabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-353694Enabled /f' }
    [pscustomobject]@{ Id=24; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable suggested content (353696)';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-353696Enabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-353696Enabled /f' }
    [pscustomobject]@{ Id=25; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable lock screen overlay tips';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v RotatingLockScreenOverlayEnabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v RotatingLockScreenOverlayEnabled /f' }
    [pscustomobject]@{ Id=26; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable lock screen content (338387)';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338387Enabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338387Enabled /f' }
    [pscustomobject]@{ Id=27; Cat='Privacy & ads'; Hive='HKCU'; Desc='Disable Suggested actions (clipboard)';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SmartActionPlatform\SmartClipboard" /v Disabled /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\SmartActionPlatform\SmartClipboard" /v Disabled /f' }

    # === Game Bar / DVR ===
    [pscustomobject]@{ Id=28; Cat='Game Bar / DVR'; Hive='HKCU'; Desc='Game Bar startup panel off';
        Apply='reg add "HKCU\Software\Microsoft\GameBar" /v ShowStartupPanel /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\GameBar" /v ShowStartupPanel /f' }
    [pscustomobject]@{ Id=29; Cat='Game Bar / DVR'; Hive='HKCU'; Desc='Game Bar nexus off';
        Apply='reg add "HKCU\Software\Microsoft\GameBar" /v UseNexusForGameBarEnabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\GameBar" /v UseNexusForGameBarEnabled /f' }
    [pscustomobject]@{ Id=30; Cat='Game Bar / DVR'; Hive='HKCU'; Desc='Game DVR off (user)';
        Apply='reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\System\GameConfigStore" /v GameDVR_Enabled /f' }

    # === HKLM (admin) ===
    [pscustomobject]@{ Id=31; Cat='Admin: System privacy'; Hive='HKLM'; Desc='Disable telemetry';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowTelemetry /f' }
    [pscustomobject]@{ Id=32; Cat='Admin: System privacy'; Hive='HKLM'; Desc='Disable Cortana';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /f' }
    [pscustomobject]@{ Id=33; Cat='Admin: System privacy'; Hive='HKLM'; Desc='Disable Bing in Start search (policy)';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /f' }
    [pscustomobject]@{ Id=34; Cat='Admin: System privacy'; Hive='HKLM'; Desc='Disable Game DVR (policy, system-wide)';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /f' }
    [pscustomobject]@{ Id=35; Cat='Admin: System privacy'; Hive='HKLM'; Desc='Disable News & Interests (policy)';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v AllowNewsAndInterests /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v AllowNewsAndInterests /f' }
    [pscustomobject]@{ Id=36; Cat='Admin: System privacy'; Hive='HKLM'; Desc='Disable advertising ID (policy)';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" /v DisabledByGroupPolicy /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" /v DisabledByGroupPolicy /f' }
    [pscustomobject]@{ Id=37; Cat='Admin: Edge'; Hive='HKLM'; Desc='Edge startup boost off';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v StartupBoostEnabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v StartupBoostEnabled /f' }
    [pscustomobject]@{ Id=38; Cat='Admin: Edge'; Hive='HKLM'; Desc='Edge background mode off';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v BackgroundModeEnabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v BackgroundModeEnabled /f' }

    # === AI features (24H2+) ===
    [pscustomobject]@{ Id=39; Cat='AI features (24H2+)'; Hive='HKLM'; Desc='Disable Windows Recall (AI screenshot snooping)';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v DisableAIDataAnalysis /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v DisableAIDataAnalysis /f' }
    # NOTE: HKCU\Software\Policies\ is admin-only (reserved for Group Policy)
    # so although the value is in HKCU, we route it through the elevated phase.
    [pscustomobject]@{ Id=40; Cat='AI features (24H2+)'; Hive='HKLM'; Desc='Disable Copilot (user policy)';
        Apply='reg add "HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /f' }
    [pscustomobject]@{ Id=41; Cat='AI features (24H2+)'; Hive='HKLM'; Desc='Disable Copilot (system)';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /f' }
    [pscustomobject]@{ Id=42; Cat='AI features (24H2+)'; Hive='HKLM'; Desc='Disable Click to Do (image AI overlay)';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v DisableClickToDo /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v DisableClickToDo /f' }
    [pscustomobject]@{ Id=43; Cat='AI features (24H2+)'; Hive='HKLM'; Desc='Hide Start menu Recommended section';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v HideRecommendedSection /t REG_DWORD /d 1 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v HideRecommendedSection /f' }
    [pscustomobject]@{ Id=44; Cat='AI features (24H2+)'; Hive='HKLM'; Desc='Disable Search Highlights';
        Apply='reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v EnableDynamicContentInWSB /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v EnableDynamicContentInWSB /f' }
    [pscustomobject]@{ Id=45; Cat='AI features (24H2+)'; Hive='HKCU'; Desc='Disable "Finish setting up" nag';
        Apply='reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" /v ScoobeSystemSettingEnabled /t REG_DWORD /d 0 /f';
        Undo ='reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" /v ScoobeSystemSettingEnabled /f' }

    # === Apps to remove (UWP / Appx packages) ===
    # Removal needs admin (Hive=HKLM forces elevated phase). Kind=Appx triggers
    # Get-AppxPackage / Remove-AppxPackage instead of reg commands.
    [pscustomobject]@{ Id=46; Cat='Apps: Games'; Hive='HKLM'; Kind='Appx'; Desc='Microsoft Solitaire Collection';
        AppxName='Microsoft.MicrosoftSolitaireCollection' }

    [pscustomobject]@{ Id=47; Cat='Apps: Xbox'; Hive='HKLM'; Kind='Appx'; Desc='Xbox app';
        AppxName='Microsoft.GamingApp' }
    [pscustomobject]@{ Id=48; Cat='Apps: Xbox'; Hive='HKLM'; Kind='Appx'; Desc='Xbox Game Bar overlay';
        AppxName='Microsoft.XboxGamingOverlay' }
    [pscustomobject]@{ Id=49; Cat='Apps: Xbox'; Hive='HKLM'; Kind='Appx'; Desc='Xbox Game Overlay';
        AppxName='Microsoft.XboxGameOverlay' }
    [pscustomobject]@{ Id=50; Cat='Apps: Xbox'; Hive='HKLM'; Kind='Appx'; Desc='Xbox Identity Provider';
        AppxName='Microsoft.XboxIdentityProvider' }
    [pscustomobject]@{ Id=51; Cat='Apps: Xbox'; Hive='HKLM'; Kind='Appx'; Desc='Xbox Speech to Text';
        AppxName='Microsoft.XboxSpeechToTextOverlay' }

    [pscustomobject]@{ Id=52; Cat='Apps: Media'; Hive='HKLM'; Kind='Appx'; Desc='Movies & TV';
        AppxName='Microsoft.ZuneVideo' }
    [pscustomobject]@{ Id=53; Cat='Apps: Media'; Hive='HKLM'; Kind='Appx'; Desc='Groove Music / Media Player';
        AppxName='Microsoft.ZuneMusic' }
    [pscustomobject]@{ Id=54; Cat='Apps: Media'; Hive='HKLM'; Kind='Appx'; Desc='Clipchamp';
        AppxName='Clipchamp.Clipchamp' }

    [pscustomobject]@{ Id=55; Cat='Apps: Communication'; Hive='HKLM'; Kind='Appx'; Desc='Teams (consumer)';
        AppxName='MicrosoftTeams' }
    [pscustomobject]@{ Id=56; Cat='Apps: Communication'; Hive='HKLM'; Kind='Appx'; Desc='Phone Link';
        AppxName='Microsoft.YourPhone' }
    [pscustomobject]@{ Id=57; Cat='Apps: Communication'; Hive='HKLM'; Kind='Appx'; Desc='OneNote (UWP)';
        AppxName='Microsoft.Office.OneNote' }
    [pscustomobject]@{ Id=58; Cat='Apps: Communication'; Hive='HKLM'; Kind='Appx'; Desc='People';
        AppxName='Microsoft.People' }
    [pscustomobject]@{ Id=59; Cat='Apps: Communication'; Hive='HKLM'; Kind='Appx'; Desc='Mail & Calendar';
        AppxName='microsoft.windowscommunicationsapps' }

    [pscustomobject]@{ Id=60; Cat='Apps: 3D'; Hive='HKLM'; Kind='Appx'; Desc='Paint 3D';
        AppxName='Microsoft.MSPaint' }
    [pscustomobject]@{ Id=61; Cat='Apps: 3D'; Hive='HKLM'; Kind='Appx'; Desc='3D Viewer';
        AppxName='Microsoft.Microsoft3DViewer' }
    [pscustomobject]@{ Id=62; Cat='Apps: 3D'; Hive='HKLM'; Kind='Appx'; Desc='Mixed Reality Portal';
        AppxName='Microsoft.MixedReality.Portal' }

    [pscustomobject]@{ Id=63; Cat='Apps: Bing'; Hive='HKLM'; Kind='Appx'; Desc='News';
        AppxName='Microsoft.BingNews' }
    [pscustomobject]@{ Id=64; Cat='Apps: Bing'; Hive='HKLM'; Kind='Appx'; Desc='Weather';
        AppxName='Microsoft.BingWeather' }
    [pscustomobject]@{ Id=65; Cat='Apps: Bing'; Hive='HKLM'; Kind='Appx'; Desc='Maps';
        AppxName='Microsoft.WindowsMaps' }

    [pscustomobject]@{ Id=66; Cat='Apps: Microsoft other'; Hive='HKLM'; Kind='Appx'; Desc='Get Help';
        AppxName='Microsoft.GetHelp' }
    [pscustomobject]@{ Id=67; Cat='Apps: Microsoft other'; Hive='HKLM'; Kind='Appx'; Desc='Tips';
        AppxName='Microsoft.Getstarted' }
    [pscustomobject]@{ Id=68; Cat='Apps: Microsoft other'; Hive='HKLM'; Kind='Appx'; Desc='Office Hub (promo)';
        AppxName='Microsoft.MicrosoftOfficeHub' }
    [pscustomobject]@{ Id=69; Cat='Apps: Microsoft other'; Hive='HKLM'; Kind='Appx'; Desc='Feedback Hub';
        AppxName='Microsoft.WindowsFeedbackHub' }
)

# ============================================================
# Helpers
# ============================================================

function Test-IsAdmin {
    $p = [Security.Principal.WindowsPrincipal]([Security.Principal.WindowsIdentity]::GetCurrent())
    return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-RegTargetFromCommand($cmdStr) {
    if ($cmdStr -match 'reg add "([^"]+)" /v (\S+) /t (\S+) /d (\S+) /f') {
        return [pscustomobject]@{
            Key   = $matches[1]
            Name  = $matches[2]
            Type  = $matches[3]
            Value = $matches[4]
        }
    }
    if ($cmdStr -match 'reg add "([^"]+)" /f /ve') {
        return [pscustomobject]@{ Key = $matches[1]; Name = '(Default)'; Type = 'REG_SZ'; Value = '' }
    }
    return $null
}

function Test-RegMatchesTarget($target) {
    if (-not $target) { return $false }
    try {
        $args = if ($target.Name -eq '(Default)') { @('query', $target.Key, '/ve') }
                else { @('query', $target.Key, '/v', $target.Name) }
        $out = & reg.exe @args 2>&1
        if ($LASTEXITCODE -ne 0) { return $false }
        $joined = ($out | Out-String)
        if ($target.Type -eq 'REG_DWORD' -and $joined -match 'REG_DWORD\s+0x([0-9a-fA-F]+)') {
            return ([Convert]::ToInt32($matches[1], 16) -eq [int]$target.Value)
        }
        if ($target.Type -eq 'REG_SZ' -and $joined -match 'REG_SZ\s*(.*)') {
            return ($matches[1].Trim() -eq $target.Value.Trim())
        }
        return $false
    } catch { return $false }
}

function New-LogFile($prefix) {
    # If we're inside a "scripts" subfolder, place logs at the project root.
    # Otherwise, alongside the script (back-compat for flat layouts).
    $base = if ((Split-Path -Leaf $PSScriptRoot) -eq 'scripts') {
        Split-Path -Parent $PSScriptRoot
    } else {
        $PSScriptRoot
    }
    $logDir = Join-Path $base 'logs'
    if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
    return (Join-Path $logDir ("{0}-{1}.log" -f $prefix, (Get-Date -Format 'yyyyMMdd-HHmmss')))
}
