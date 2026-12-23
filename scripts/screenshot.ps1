<#
.SYNOPSIS
    Rebuilds images/screenshot.png, the 512x288 image the directory lists.

.DESCRIPTION
    Crops a full-size capture to 16:9 and scales it down. The community
    directory recommends 512x288, so the listing image is generated rather
    than cropped by hand, to keep it exact.

    Requires Python with Pillow:  python -m pip install pillow

.PARAMETER Source
    The full-size capture to build from. Defaults to images/gallery-reading.png.

.PARAMETER Top
    Pixels to trim from the top, to clear the tab and title bars. Default 95.

.EXAMPLE
    .\scripts\screenshot.ps1
    .\scripts\screenshot.ps1 -Source images/gallery-code.png -Top 90
#>

[CmdletBinding()]
param(
    [string] $Source = 'images/gallery-reading.png',
    [int]    $Top    = 95
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $RepoRoot

try {
    if (-not (Test-Path $Source)) { throw "No such file: $Source" }

    $Script = @"
from PIL import Image
import sys

src, top = sys.argv[1], int(sys.argv[2])
im = Image.open(src).convert('RGB')
W, H = im.size

ratio = 16 / 9
left, right = 0, W
height = int(W / ratio)
bottom = top + height

if bottom > H:
    bottom = H
    height = bottom - top
    new_w = int(height * ratio)
    mid = W // 2
    left, right = mid - new_w // 2, mid + new_w // 2

crop = im.crop((left, top, right, bottom))
crop.resize((512, 288), Image.LANCZOS).save(
    'images/screenshot.png', 'PNG', optimize=True)
print(f'{src} {W}x{H} -> images/screenshot.png 512x288')
"@

    $Temp = Join-Path ([System.IO.Path]::GetTempPath()) "hl-shot-$PID.py"
    try {
        Set-Content -Path $Temp -Value $Script -Encoding utf8
        python $Temp $Source $Top
        if ($LASTEXITCODE -ne 0) {
            throw "Pillow failed. Install it with: python -m pip install pillow"
        }
        Write-Host "Rebuilt images/screenshot.png" -ForegroundColor Green
    }
    finally {
        if (Test-Path $Temp) { Remove-Item $Temp -Force }
    }
}
finally {
    Pop-Location
}
