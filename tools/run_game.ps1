[CmdletBinding()]
param(
    [string]$GodotPath = "",
    [switch]$Editor
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot "Resolve-Godot.ps1")

$godot = Resolve-GodotExecutable -ExplicitPath $GodotPath

Write-Host "Project: $ProjectRoot"
Write-Host "Godot:   $godot"

$args = @("--path", $ProjectRoot)
if ($Editor) {
    $args += "--editor"
}

& $godot @args
