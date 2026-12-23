<#
.SYNOPSIS
    Prepares a release: bumps the version, tags it, and pushes.

.DESCRIPTION
    Obsidian installs a theme by downloading manifest.json and theme.css from
    the GitHub release whose tag matches the version in manifest.json, so the
    tag and the manifest must agree exactly. This script keeps them in step.

    It runs check.ps1 first and stops if anything fails.

.PARAMETER Version
    The new version, as x.y.z.

.PARAMETER Push
    Push the commit and tag to the remote. Without this the script stops after
    committing and tagging locally, so you can look it over first.

.EXAMPLE
    .\scripts\release.ps1 -Version 1.0.1
    .\scripts\release.ps1 -Version 1.1.0 -Push
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^\d+\.\d+\.\d+$')]
    [string] $Version,

    [switch] $Push
)

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $RepoRoot

try {
    # --- Pre-flight ------------------------------------------------------
    Write-Host "Running checks...`n" -ForegroundColor Cyan
    & (Join-Path $PSScriptRoot 'check.ps1')
    if ($LASTEXITCODE -ne 0) {
        throw "check.ps1 reported problems. Fix them before releasing."
    }

    if (git status --porcelain) {
        git status --short
        throw "The working tree is dirty. Commit or stash first."
    }

    $ExistingTag = git tag --list $Version
    if ($ExistingTag) {
        throw "Tag '$Version' already exists. Pick a new version."
    }

    # --- Bump the manifest ----------------------------------------------
    $ManifestPath = Join-Path $RepoRoot 'manifest.json'
    $Manifest = Get-Content $ManifestPath -Raw | ConvertFrom-Json
    $OldVersion = $Manifest.version

    if ($OldVersion -eq $Version) {
        Write-Host "manifest.json is already at $Version." -ForegroundColor Yellow
    }
    else {
        Write-Host "`nVersion: $OldVersion -> $Version" -ForegroundColor Cyan

        # Rewrite the version in place rather than round-tripping through
        # ConvertTo-Json, which reformats the file. The bytes are written
        # directly: Set-Content -Encoding utf8 adds a BOM on Windows
        # PowerShell 5.1, and a BOM breaks the JSON parsers that read this
        # file, both in CI and in Obsidian itself.
        $Text = [System.IO.File]::ReadAllText($ManifestPath)
        $Text = [regex]::Replace(
            $Text,
            '("version"\s*:\s*")[^"]*(")',
            "`${1}$Version`${2}",
            1)
        $Utf8NoBom = New-Object System.Text.UTF8Encoding $false
        [System.IO.File]::WriteAllText($ManifestPath, $Text, $Utf8NoBom)

        # Confirm it still parses, and that the version really changed.
        $Check = Get-Content $ManifestPath -Raw | ConvertFrom-Json
        if ($Check.version -ne $Version) {
            throw "Failed to set the version in manifest.json; it still reads '$($Check.version)'."
        }

        git add manifest.json
        git commit -q -m "Release $Version"
    }

    # --- Tag -------------------------------------------------------------
    git tag -a $Version -m "Release $Version"
    Write-Host "Tagged $Version." -ForegroundColor Green

    if ($Push) {
        $Branch = git rev-parse --abbrev-ref HEAD
        git push origin $Branch
        git push origin $Version
        Write-Host "`nPushed the commit and the tag." -ForegroundColor Green
        Write-Host @"

Now, on GitHub:
  1. Draft a new release against the tag $Version.
  2. Attach manifest.json and theme.css as binary attachments.
     Obsidian downloads these two files from the release, so a release
     without them cannot be installed.
  3. Publish it.
"@
    }
    else {
        Write-Host "`nNothing pushed. To push:" -ForegroundColor Yellow
        Write-Host "  git push origin HEAD && git push origin $Version"
    }
}
finally {
    Pop-Location
}
