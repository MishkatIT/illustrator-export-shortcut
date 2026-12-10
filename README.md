# Illustrator Ctrl+F3 export shortcut

One key press in Adobe Illustrator (Windows) exports the open file as:

| Format | Notes |
|---|---|
| JPG | full artboard, 300 ppi, exact file name (no `-01`) |
| PNG | Export As |
| PDF | Save As |
| EPS | Save As |
| SVG | Save As |

and then closes the document. Everything is saved to one folder (default `D:\FIVERR\Exported`).

## Install on a new PC

1. Download or clone this repo.
2. Right-click `install.ps1` > **Run with PowerShell** (or run `.\install.ps1` in a terminal).
   - To use another folder: `.\install.ps1 -ExportFolder "E:\Exports"`
3. Accept the admin prompt (needed to copy the script into Illustrator's Scripts folder).

The installer closes nothing by itself. If Illustrator is open it asks you to close it, then reopens it and loads the action.

If PowerShell blocks the script, run once: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

## Files

- `Export Shortcut.aia` – the action set (action **Export**, shortcut **Ctrl+F3**)
- `Export JPG Artboard.jsx` – the JPG step. Illustrator's own *Export As* adds `-01` when it keeps the artboard size, so this script does the JPG export instead.
- `install.ps1` – installer

## Manual install

1. Copy `Export JPG Artboard.jsx` to `C:\Program Files\Adobe\Adobe Illustrator <version>\Presets\en_US\Scripts\` and restart Illustrator.
2. Actions panel menu > **Load Actions...** > `Export Shortcut.aia`.
3. The folder inside the action is `D:\FIVERR\Exported`; the installer is the easy way to change it.

Tested with Illustrator 2022 (v26).
