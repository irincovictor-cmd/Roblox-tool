$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
foreach ($path in @('Roblox Tool.bat', 'launcher/engine.bat')) {
    $lines = Get-Content -LiteralPath (Join-Path $root $path) -Encoding UTF8
    $i = [Array]::IndexOf($lines, ':PS')
    $j = [Array]::IndexOf($lines, ':POWERSHELL')
    if ($i -lt 0 -or $j -le ($i + 1) -or $j -ge ($lines.Length - 1)) { throw "Invalid engine markers: $path" }
    $sections = @(
        @{ Name = 'dashboard'; Source = ($lines[($i+1)..($j-1)] -join "`r`n") },
        @{ Name = 'launcher'; Source = ($lines[($j+1)..($lines.Length-1)] -join "`r`n") }
    )
    foreach ($section in $sections) {
        $tokens = $null; $errors = $null
        [void][System.Management.Automation.Language.Parser]::ParseInput($section.Source, [ref]$tokens, [ref]$errors)
        if ($errors.Count -gt 0) {
            $errors | ForEach-Object { Write-Host $_.ToString() }
            throw "PowerShell parse failed: $path / $($section.Name)"
        }
        Write-Host "PowerShell parse passed: $path / $($section.Name)"
    }
}
