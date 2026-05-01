# windows-11-deshittification-scripts

Interactive Windows 11 tweaks + bloat replacement. All changes reversible.

Repo: <https://github.com/MoreeZ/windows-11-deshittification-scripts>

## Run

**Double-click `run.bat`** — picks a menu of what to do:

- **1. Apply tweaks** — registry tweaks + remove pre-installed bloatware apps (69 items)
- **2. Undo tweaks** — revert applied tweaks
- **3. Replace default apps** — installs your choice of browser / video / image viewer and sets them as default automatically

Or run individual launchers under `bin/` directly.

## Apply tweaks

Pick `1` from the menu (or run `bin\apply.bat`). You'll see a 69-item checklist grouped by category. Commands:

- **number(s)** to toggle (e.g. `5 12 33`)
- **`cat <name>`** to toggle a whole category (e.g. `cat games`, `cat apps`, `cat ai`)
- **`all`** / **`none`** — select / deselect everything
- **`view`** — show only currently-selected items (review before applying)
- **`go`** — apply selected
- **`q`** — quit without changes

The script applies user-level tweaks first, then asks for **one UAC prompt** for system-wide policies. Pick **Yes**.

When done, answer **y** to restart Explorer — most UI changes need that or a reboot.

A timestamped log goes to `logs/apply-YYYYMMDD-HHMMSS.log`.

## Undo tweaks

Pick `2` from the menu. Same checklist — pick what to revert.

## Replace default apps

Pick `3` from the menu. Installs your chosen apps via `winget` and **sets them as default automatically** — no Settings clicks needed.

Pick one from each:

| Replaces | Choose from |
|---|---|
| Microsoft Edge | Chrome / Firefox / Opera |
| Movies & TV / Windows Media Player | VLC / MPC-HC |
| Photos | ImageGlass / IrfanView |

> **How does it bypass Win11's UserChoice protection?** Two layers:
> 1. **The hash:** Win11 expects a per-extension hash on every UserChoice value. The bundled [`scripts/_sfta.ps1`](scripts/_sfta.ps1) ([DanysysTeam/PS-SFTA](https://github.com/DanysysTeam/PS-SFTA), MIT-licensed) reproduces the algorithm.
> 2. **UCPD (User Choice Protection Driver):** a kernel-mode filter introduced in Win11 22H2 that blocks UserChoice writes for `http`, `https`, `.pdf`, etc. The script self-elevates (one UAC prompt), tries `Stop-Service` then `sc.exe stop UCPD` to halt the driver, performs the writes, and restarts UCPD on exit.

### Bypass UCPD permanently (Win11 24H2+)

On 24H2 and later, Microsoft hardened UCPD so it can no longer be stopped at runtime. File extensions (`.mp4`, `.png`, etc.) still get set correctly, but **protocols (`http`, `https`) and `.pdf` will fail**. To fix that, disable UCPD at boot once:

```powershell
# Run as administrator:
reg add "HKLM\SYSTEM\CurrentControlSet\Services\UCPD" /v Start /t REG_DWORD /d 4 /f
schtasks /Change /TN "\Microsoft\Windows\AppxDeploymentClient\UCPD velocity" /Disable
shutdown /r /t 0
```

After the reboot UCPD is off, re-run `replace-apps` and all associations stick. To re-enable UCPD after you're done:

```powershell
reg add "HKLM\SYSTEM\CurrentControlSet\Services\UCPD" /v Start /t REG_DWORD /d 1 /f
schtasks /Change /TN "\Microsoft\Windows\AppxDeploymentClient\UCPD velocity" /Enable
```
(then reboot)

## What's included in the tweaks

**Registry tweaks (45)**

| Group | Examples |
|---|---|
| Right-click menu | Restore Win10 context menu |
| File Explorer | Show extensions / hidden files, open to *This PC*, hide OneDrive sidebar |
| Taskbar | Left-aligned, clock seconds, hide Widgets / Chat / Task View, search shrunk to icon, *End Task* in right-click |
| Theme | Dark mode, transparency off, animations off |
| Privacy / ads | Advertising ID, suggested content, lock-screen tips, Suggested Actions |
| Game Bar / DVR | All off |
| **AI features (24H2+)** | Recall, Copilot, Click to Do, Search Highlights, Start "Recommended" section, "Finish setting up" nag |
| Admin (HKLM) | Telemetry, Cortana, Bing in Start, News & Interests, Edge startup boost / background mode |

**Pre-installed apps removed (24)**

| Group | Apps |
|---|---|
| Games | Solitaire Collection |
| Xbox | Xbox app, Game Bar overlay, Game Overlay, Identity Provider, Speech to Text |
| Media | Movies & TV, Groove / Media Player, Clipchamp |
| Communication | Teams (consumer), Phone Link, OneNote (UWP), People, Mail & Calendar |
| 3D | Paint 3D, 3D Viewer, Mixed Reality Portal |
| Bing | News, Weather, Maps |
| Microsoft other | Get Help, Tips, Office Hub (promo), Feedback Hub |

App removal uses `Remove-AppxPackage -AllUsers` plus `Remove-AppxProvisionedPackage` so the apps don't reinstall for new users. **Reinstalling a removed app: search the Microsoft Store** — the script can't cleanly re-add Appx packages once removed.

Open `scripts/_tweaks.ps1` for the full list of all 69 entries.

## Notes

- Tested on Windows 11 24H2 / 25H2.
- Each tweak is a single `reg add` / `reg delete`.
- If a write hits "Access denied" but the value is already correct (e.g. policy-locked), the script reports `ALREADY SET` instead of `FAILED`.
- If you cancel UAC, HKCU tweaks still apply; admin ones are skipped — re-run to retry.
