[CmdletBinding()]
param(
    [string]$GodotPath = "",
    [ValidateSet("all", "forest", "city", "ocean")]
    [string]$Biome = "all",
    [string]$Scroll = "0,75,200",
    [switch]$WithWindow,
    [string]$OutDir = ""
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot "Resolve-Godot.ps1")

$godot = Resolve-GodotExecutable -ExplicitPath $GodotPath

$groundW = 928
$groundH = 422

if (-not $OutDir) {
    $OutDir = Join-Path $ProjectRoot "screenshots"
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$userArgs = @(
    "--biome=$Biome",
    "--scroll=$Scroll",
    "--out-dir=$OutDir"
)
if ($WithWindow) {
    $userArgs += "--with-window"
}

Write-Host "Project:  $ProjectRoot"
Write-Host "Godot:    $godot"
Write-Host "Output:   $OutDir"
Write-Host "Biome:    $Biome"
Write-Host "Scroll:   $Scroll"

& $godot `
    --path $ProjectRoot `
    --windowed `
    --resolution "${groundW}x${groundH}" `
    --position -24000,-24000 `
    --scene "res://scenes/parallax_screenshot.tscn" `
    -- `
    @userArgs

$exitCode = $LASTEXITCODE
if ($null -ne $exitCode -and $exitCode -ne 0) {
    throw "Godot exited with code $exitCode"
}

$manifestPath = Join-Path $OutDir "manifest.json"
if (Test-Path -LiteralPath $manifestPath) {
    Write-Host ""
    Write-Host "Manifest:"
    Get-Content -LiteralPath $manifestPath
}

Write-Host ""
Write-Host "Screenshots saved to $OutDir"
