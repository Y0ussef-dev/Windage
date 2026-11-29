# Records the scripted trailer to builds/trailer/windage_trailer.avi (1920x1080, 60 fps, MJPEG + PCM audio).
# Usage:  powershell -File tools/record_trailer.ps1   (set $env:GODOT to your Godot console exe, or have godot on PATH)
$godot = if ($env:GODOT) { $env:GODOT } else { "godot" }
$proj = Split-Path -Parent $PSScriptRoot
$out = Join-Path $proj "builds\trailer"
New-Item -ItemType Directory -Force $out | Out-Null
$override = Join-Path $proj "override.cfg"
# UTF-8 *without* BOM: Godot's config parser rejects the BOM that PowerShell 5 adds by default
$cfg = "[display]`n`nwindow/stretch/mode=`"canvas_items`"`nwindow/size/window_width_override=1920`nwindow/size/window_height_override=1080`n"
[System.IO.File]::WriteAllText($override, $cfg, (New-Object System.Text.UTF8Encoding($false)))
try {
    Push-Location $proj
    & $godot --path . --resolution 1920x1080 --fixed-fps 60 --write-movie "builds/trailer/windage_trailer.avi" -- --trailer
} finally {
    Pop-Location
    Remove-Item $override -ErrorAction SilentlyContinue  # never leave the override behind: it changes how the game runs
}
