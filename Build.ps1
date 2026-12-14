$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    $env:GOOS = 'windows'; $env:GOARCH = 'amd64'; $env:CGO_ENABLED = '0'
    go build -trimpath -ldflags '-s -w -H=windowsgui' -o setup/RobloxTool.exe ./launcher
    if ($LASTEXITCODE -ne 0) { throw 'Portable executable build failed.' }
    go vet ./...
    if ($LASTEXITCODE -ne 0) { throw 'Go vet failed.' }
    New-Item -ItemType Directory -Path dist -Force | Out-Null
    Copy-Item -LiteralPath setup/RobloxTool.exe -Destination dist/RobloxTool-V44-Preview-Portable.exe -Force
    go build -trimpath -ldflags '-s -w -H=windowsgui' -o dist/RobloxTool-V44-Preview-Setup.exe ./setup
    if ($LASTEXITCODE -ne 0) { throw 'Setup build failed.' }
    Write-Host 'Build complete: dist/'
} finally { Pop-Location }
