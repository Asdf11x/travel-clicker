function Resolve-GodotExecutable {
    param(
        [string]$ExplicitPath = ""
    )

    if ($ExplicitPath -and (Test-Path -LiteralPath $ExplicitPath)) {
        return (Resolve-Path -LiteralPath $ExplicitPath).Path
    }

    if ($env:GODOT -and (Test-Path -LiteralPath $env:GODOT)) {
        return (Resolve-Path -LiteralPath $env:GODOT).Path
    }

    foreach ($commandName in @("godot", "godot4", "Godot_v4.6-stable_win64.exe", "Godot_v4.5-stable_win64.exe")) {
        $command = Get-Command $commandName -ErrorAction SilentlyContinue
        if ($command) {
            return $command.Source
        }
    }

    $searchRoots = @(
        "$env:LOCALAPPDATA\Programs\Godot",
        "$env:USERPROFILE\Downloads",
        "$env:USERPROFILE\Desktop",
        "$env:USERPROFILE\scoop\apps\godot\current",
        "C:\Program Files\Godot",
        "C:\Godot",
        "C:\dev\tools",
        "C:\dev\Godot"
    )

    foreach ($root in $searchRoots) {
        if (-not (Test-Path -LiteralPath $root)) {
            continue
        }

        $match = Get-ChildItem -LiteralPath $root -Filter "Godot*.exe" -Recurse -Depth 4 -ErrorAction SilentlyContinue |
            Select-Object -First 1

        if ($match) {
            return $match.FullName
        }
    }

    throw @"
Could not find a Godot executable.

Set GODOT to your editor binary, or pass -GodotPath, for example:
  `$env:GODOT = 'C:\path\to\Godot_v4.6-stable_win64.exe'
  .\tools\run_game.ps1 -GodotPath `$env:GODOT
"@
}
