$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $env:GOOS = 'windows'; $env:GOARCH = 'amd64'; $env:CGO_ENABLED = '0'
    $flags = '-s -w -H=windowsgui'
    if ($env:RT_UPDATE_PUBLIC_KEY) {
        if ($env:RT_UPDATE_PUBLIC_KEY -cnotmatch '^[0-9a-f]{64}$') { throw 'RT_UPDATE_PUBLIC_KEY must be the lowercase hex Ed25519 public key.' }
        $flags += ' -X main.releasePublicKey=' + $env:RT_UPDATE_PUBLIC_KEY
    } else { Write-Warning 'No release public key configured: online updates disabled in this preview.' }
    go build -trimpath -ldflags $flags -o setup/RobloxTool.exe ./launcher
    if ($LASTEXITCODE -ne 0) { throw 'Portable executable build failed.' }
    go vet ./...
    if ($LASTEXITCODE -ne 0) { throw 'Go vet failed.' }
    New-Item -ItemType Directory -Path dist -Force | Out-Null
    Copy-Item -LiteralPath setup/RobloxTool.exe -Destination dist/RobloxTool.exe -Force
    Copy-Item -LiteralPath setup/RobloxTool.exe -Destination dist/RobloxTool-V44.1-Preview-Portable.exe -Force
    go build -trimpath -ldflags '-s -w -H=windowsgui' -o dist/RobloxTool-V44.1-Preview-Setup.exe ./setup
    if ($LASTEXITCODE -ne 0) { throw 'Setup build failed.' }
    Write-Host 'Build complete: dist/'
} finally { Pop-Location }
