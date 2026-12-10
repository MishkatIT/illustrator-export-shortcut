<#
Installs the Ctrl+F3 export shortcut into Adobe Illustrator (Windows).

  - Copies "Export JPG Artboard.jsx" into Illustrator's Scripts folder (asks for admin).
  - Loads the "Export Shortcut" action set (Ctrl+F3) into Illustrator.

Usage (right-click > Run with PowerShell, or from a terminal):
  .\install.ps1                               # exports go to D:\FIVERR\Exported
  .\install.ps1 -ExportFolder "E:\Exports"    # choose another folder
#>
param([string]$ExportFolder = 'D:\FIVERR\Exported')

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ExportFolder = $ExportFolder.TrimEnd('\')
New-Item -ItemType Directory -Force -Path $ExportFolder | Out-Null

# --- 1. prepare the script and action with the chosen folder -----------------
$work = Join-Path $env:TEMP 'ai-export-shortcut'
New-Item -ItemType Directory -Force -Path $work | Out-Null

$jsx = Get-Content -Raw -LiteralPath (Join-Path $here 'Export JPG Artboard.jsx')
$jsx = $jsx.Replace("new Folder('D:/FIVERR/Exported')", "new Folder('" + ($ExportFolder -replace '\\', '/') + "')")
$jsxOut = Join-Path $work 'Export JPG Artboard.jsx'
[IO.File]::WriteAllText($jsxOut, $jsx)

function ToHex([string]$s) { -join ([Text.Encoding]::GetEncoding(1252).GetBytes($s) | ForEach-Object { $_.ToString('x2') }) }
$oldPath = 'D:\FIVERR\Exported'
$aia = Get-Content -Raw -LiteralPath (Join-Path $here 'Export Shortcut.aia')
$aia = [regex]::Replace($aia, '\[ ' + $oldPath.Length + '(\s+)' + (ToHex $oldPath), { param($m) '[ ' + $ExportFolder.Length + $m.Groups[1].Value + (ToHex $ExportFolder) })
$aiaOut = Join-Path $work 'Export Shortcut.aia'
[IO.File]::WriteAllText($aiaOut, $aia)

# --- 2. find Illustrator ------------------------------------------------------
$installs = Get-ChildItem 'C:\Program Files\Adobe' -Directory -Filter 'Adobe Illustrator*' -ErrorAction SilentlyContinue | Sort-Object Name -Descending
if (-not $installs) { throw 'Adobe Illustrator was not found in C:\Program Files\Adobe.' }
$ai = $installs[0]
$scriptDirs = Get-ChildItem (Join-Path $ai.FullName 'Presets') -Directory | ForEach-Object { Join-Path $_.FullName 'Scripts' } | Where-Object { Test-Path $_ }
$exe = Join-Path $ai.FullName 'Support Files\Contents\Windows\Illustrator.exe'
Write-Host "Illustrator: $($ai.Name)"

# --- 3. close Illustrator (the Scripts menu is only read at start-up) --------
if (Get-Process Illustrator -ErrorAction SilentlyContinue) {
    Read-Host 'Illustrator is open. Save your work and close it, then press Enter'
    if (Get-Process Illustrator -ErrorAction SilentlyContinue) { throw 'Illustrator is still running. Close it and run the installer again.' }
}

# --- 4. copy the script (admin) ----------------------------------------------
$copy = ($scriptDirs | ForEach-Object { "Copy-Item -LiteralPath '$jsxOut' -Destination '$_' -Force" }) -join '; '
Start-Process powershell -Verb RunAs -Wait -ArgumentList "-NoProfile -Command $copy"
foreach ($d in $scriptDirs) {
    if (-not (Test-Path (Join-Path $d 'Export JPG Artboard.jsx'))) { throw "Could not copy the script to $d" }
}
Write-Host 'Script installed.'

# --- 5. start Illustrator and load the action --------------------------------
Start-Process $exe
$app = $null
for ($i = 0; $i -lt 120 -and -not $app; $i++) {
    Start-Sleep 2
    try { $app = New-Object -ComObject Illustrator.Application; $null = $app.Version } catch { $app = $null }
}
if (-not $app) { throw "Illustrator did not start. Load '$aiaOut' from the Actions panel menu > Load Actions." }
Start-Sleep 5
$p = $aiaOut -replace '\\', '/'
$result = $app.DoJavaScript("try { app.unloadAction('Export Shortcut', ''); } catch (e) {} app.loadAction(new File('$p')); 'loaded';")
Write-Host "Action: $result"
Write-Host ''
Write-Host "Done. Open a file and press Ctrl+F3. Exports go to $ExportFolder"
