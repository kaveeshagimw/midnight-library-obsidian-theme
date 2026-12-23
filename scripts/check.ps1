<#
.SYNOPSIS
    Checks the theme against Obsidian's community theme guidelines.

.DESCRIPTION
    Run this before tagging a release. It verifies the repository has what the
    community directory requires, and flags the CSS mistakes that most often
    hold a submission up.

.EXAMPLE
    .\scripts\check.ps1
#>

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot

$Problems = [System.Collections.Generic.List[string]]::new()
$Warnings = [System.Collections.Generic.List[string]]::new()

function Test-Problem { param([string] $Message) $script:Problems.Add($Message) }
function Test-Warning { param([string] $Message) $script:Warnings.Add($Message) }

Write-Host "Checking $RepoRoot`n" -ForegroundColor Cyan

# --- Required files ------------------------------------------------------
foreach ($File in 'theme.css', 'manifest.json', 'README.md', 'LICENSE') {
    if (Test-Path (Join-Path $RepoRoot $File)) {
        Write-Host "  found    $File" -ForegroundColor DarkGray
    }
    else {
        Test-Problem "Missing required file: $File"
    }
}

# A screenshot is required by the directory. 512x288 is recommended.
$Shots = @(Get-ChildItem (Join-Path $RepoRoot 'images') -Filter '*.png' -ErrorAction SilentlyContinue)
if ($Shots.Count -eq 0) {
    Test-Problem "No screenshot found in images/. The directory requires one (512x288 recommended)."
}
else {
    Write-Host "  found    images/$($Shots[0].Name)" -ForegroundColor DarkGray
}

# --- manifest.json -------------------------------------------------------
$ManifestPath = Join-Path $RepoRoot 'manifest.json'
if (Test-Path $ManifestPath) {
    try {
        $Manifest = Get-Content $ManifestPath -Raw | ConvertFrom-Json
    }
    catch {
        Test-Problem "manifest.json is not valid JSON: $($_.Exception.Message)"
        $Manifest = $null
    }

    if ($Manifest) {
        foreach ($Key in 'name', 'version', 'minAppVersion', 'author') {
            if (-not $Manifest.PSObject.Properties[$Key] -or
                [string]::IsNullOrWhiteSpace($Manifest.$Key)) {
                Test-Problem "manifest.json is missing the required field '$Key'."
            }
        }

        if ($Manifest.version -and $Manifest.version -notmatch '^\d+\.\d+\.\d+$') {
            Test-Problem "version must be x.y.z, found '$($Manifest.version)'."
        }

        # Theme names may not contain 'Theme', nor 'Obsidian' or variants.
        if ($Manifest.name -match '(?i)\btheme\b') {
            Test-Problem "Theme names may not contain the word 'Theme'. Found '$($Manifest.name)'."
        }
        if ($Manifest.name -match '(?i)obsi') {
            Test-Problem "Theme names may not contain 'Obsidian' or variants. Found '$($Manifest.name)'."
        }
        if ($Manifest.name -match '[^A-Za-z0-9 \-\+\(\)]') {
            Test-Warning "'$($Manifest.name)' has characters outside letters, digits, spaces, - + ( )."
        }

        # 'description' is a plugin field; themes do not use it.
        if ($Manifest.PSObject.Properties['description']) {
            Test-Warning "manifest.json has 'description', which is a plugin-only field. Harmless, but not used."
        }

        if ($Manifest.authorUrl -match 'YOUR-GITHUB-USERNAME') {
            Test-Problem "authorUrl still holds the placeholder. Put your real URL in, or remove the field."
        }

        if ($Manifest.name) {
            Write-Host "  manifest $($Manifest.name) $($Manifest.version)" -ForegroundColor DarkGray
        }
    }
}

# --- theme.css -----------------------------------------------------------
$CssPath = Join-Path $RepoRoot 'theme.css'
if (Test-Path $CssPath) {
    $Css   = Get-Content $CssPath -Raw
    $Lines = Get-Content $CssPath

    # No network calls: all assets must be bundled.
    $Remote = @(
        $Lines | Select-String -Pattern '@import\s+url\(|url\(\s*["'']?https?://|src:\s*url\(\s*["'']?https?://' |
        ForEach-Object { "line $($_.LineNumber): $($_.Line.Trim())" }
    )
    if ($Remote.Count -gt 0) {
        Test-Problem ("Remote assets are not allowed; everything must be bundled:`n      " +
                      ($Remote -join "`n      "))
    }

    # !important blocks users' own snippets.
    $Important = @(
        $Lines | Select-String -Pattern '!important' |
        ForEach-Object { "line $($_.LineNumber)" }
    )
    if ($Important.Count -gt 0) {
        Test-Warning ("!important found at $($Important -join ', '). " +
                      "It stops users overriding the theme with snippets.")
    }

    # The directory's review flags the text-decoration longhands as only
    # partially supported. The single-value shorthand (none, underline) is fine.
    $Decoration = @(
        $Lines | Select-String -Pattern '^\s*text-decoration-(color|style|thickness|line)\s*:' |
        ForEach-Object { "line $($_.LineNumber)" }
    )
    if ($Decoration.Count -gt 0) {
        Test-Problem ("text-decoration longhands at $($Decoration -join ', ') are flagged by " +
                      "the directory's review. Use the Obsidian --link-* variables instead.")
    }

    # Both schemes should be supported eventually.
    if ($Css -notmatch '\.theme-light') {
        Test-Warning "No .theme-light block. Light mode is unsupported; fine for now, but worth adding."
    }
    if ($Css -notmatch '\.theme-dark') {
        Test-Problem "No .theme-dark block found."
    }

    # Balanced braces, the cheapest way to catch a truncated file.
    $Open  = ([regex]::Matches($Css, '\{')).Count
    $Close = ([regex]::Matches($Css, '\}')).Count
    if ($Open -ne $Close) {
        Test-Problem "Unbalanced braces in theme.css: $Open '{' against $Close '}'."
    }

    Write-Host "  css      $($Lines.Count) lines, braces balanced: $($Open -eq $Close)" -ForegroundColor DarkGray
}

# --- Report --------------------------------------------------------------
Write-Host ""
foreach ($Warning in $Warnings) { Write-Host "WARN  $Warning" -ForegroundColor Yellow }
foreach ($Problem in $Problems) { Write-Host "FAIL  $Problem" -ForegroundColor Red }

if ($Problems.Count -gt 0) {
    Write-Host "`n$($Problems.Count) problem(s) to fix before releasing." -ForegroundColor Red
    exit 1
}

if ($Warnings.Count -gt 0) {
    Write-Host "`nNo blocking problems. $($Warnings.Count) warning(s) above." -ForegroundColor Yellow
}
else {
    Write-Host "All checks passed." -ForegroundColor Green
}
exit 0
