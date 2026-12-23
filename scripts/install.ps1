<#
.SYNOPSIS
    Installs Midnight Library into an Obsidian vault for development.

.DESCRIPTION
    By default this creates a directory junction from the vault's themes folder
    back to this repository, so saving theme.css here updates the vault at once.
    Obsidian notices the change and reloads the theme without a restart.

    Use -Copy to copy the files instead, which is what you want for a plain
    install or when the vault lives on a different drive.

.PARAMETER VaultPath
    Path to the vault's root, the folder that contains .obsidian.
    If omitted, the script reads Obsidian's own vault list and asks.

.PARAMETER Copy
    Copy the files instead of linking.

.EXAMPLE
    .\scripts\install.ps1
    .\scripts\install.ps1 -VaultPath 'D:\Obsidian\My Obsidian Vault'
    .\scripts\install.ps1 -VaultPath 'D:\Obsidian\My Obsidian Vault' -Copy
#>

[CmdletBinding()]
param(
    [string] $VaultPath,
    [switch] $Copy
)

$ErrorActionPreference = 'Stop'

$RepoRoot  = Split-Path -Parent $PSScriptRoot
$ThemeName = (Get-Content (Join-Path $RepoRoot 'manifest.json') -Raw |
              ConvertFrom-Json).name

Write-Host "Theme: $ThemeName" -ForegroundColor Cyan
Write-Host "Repo:  $RepoRoot"

# --- Find the vault ------------------------------------------------------
if (-not $VaultPath) {
    $ObsidianJson = Join-Path $env:APPDATA 'obsidian\obsidian.json'
    if (-not (Test-Path $ObsidianJson)) {
        throw "Could not find Obsidian's vault list. Pass -VaultPath explicitly."
    }

    $Vaults = @(
        (Get-Content $ObsidianJson -Raw | ConvertFrom-Json).vaults.PSObject.Properties |
        ForEach-Object { $_.Value.path }
    )

    if ($Vaults.Count -eq 0) { throw "No vaults found. Pass -VaultPath explicitly." }

    if ($Vaults.Count -eq 1) {
        $VaultPath = $Vaults[0]
    }
    else {
        Write-Host "`nVaults found:" -ForegroundColor Yellow
        for ($i = 0; $i -lt $Vaults.Count; $i++) {
            Write-Host ("  [{0}] {1}" -f $i, $Vaults[$i])
        }
        $Choice = Read-Host "`nWhich vault? (number)"
        $Index  = 0
        if (-not [int]::TryParse($Choice, [ref] $Index) -or
            $Index -lt 0 -or $Index -ge $Vaults.Count) {
            throw "Not a valid choice."
        }
        $VaultPath = $Vaults[$Index]
    }
}

if (-not (Test-Path (Join-Path $VaultPath '.obsidian'))) {
    throw "No .obsidian folder in '$VaultPath'. Is that a vault root?"
}

$ThemesDir = Join-Path $VaultPath '.obsidian\themes'
$Target    = Join-Path $ThemesDir $ThemeName

if (-not (Test-Path $ThemesDir)) {
    New-Item -ItemType Directory -Path $ThemesDir -Force | Out-Null
}

Write-Host "Vault: $VaultPath"

# --- Clear anything already there ---------------------------------------
if (Test-Path $Target) {
    $Existing = Get-Item $Target -Force
    $IsLink   = $Existing.LinkType -in @('Junction', 'SymbolicLink')
    $What     = if ($IsLink) { "link" } else { "folder" }

    Write-Host "`nAn existing $What is at:" -ForegroundColor Yellow
    Write-Host "  $Target"
    if (-not $IsLink) {
        Write-Host "  It will be deleted along with anything inside it." -ForegroundColor Yellow
    }
    if ((Read-Host "Replace it? (y/N)") -notmatch '^(y|yes)$') {
        Write-Host "Left alone. Nothing changed." -ForegroundColor Yellow
        return
    }

    if ($IsLink) { $Existing.Delete() }
    else { Remove-Item $Target -Recurse -Force }
}

# --- Install -------------------------------------------------------------
if ($Copy) {
    New-Item -ItemType Directory -Path $Target -Force | Out-Null
    Copy-Item (Join-Path $RepoRoot 'theme.css')    $Target
    Copy-Item (Join-Path $RepoRoot 'manifest.json') $Target
    Write-Host "`nCopied theme.css and manifest.json." -ForegroundColor Green
    Write-Host "Re-run this after each edit, or drop -Copy to link instead."
}
else {
    try {
        New-Item -ItemType Junction -Path $Target -Value $RepoRoot | Out-Null
        Write-Host "`nLinked the vault to this repo." -ForegroundColor Green
        Write-Host "Edits to theme.css now show up in Obsidian as you save."
    }
    catch {
        throw ("Could not create the junction: {0}`n" +
               "If the vault is on another drive or filesystem, use -Copy." -f $_.Exception.Message)
    }
}

Write-Host "`nNext: Obsidian -> Settings -> Appearance -> Themes -> $ThemeName"
Write-Host "A new theme only appears after a restart (Ctrl+R reloads the app)."
