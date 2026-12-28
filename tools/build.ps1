[CmdletBinding()]
param([string] $Blood = 'blood.exe', [switch] $Test, [string] $OutputDirectory)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (!$OutputDirectory) { $OutputDirectory = $root }
$OutputDirectory = [IO.Path]::GetFullPath($OutputDirectory)
[IO.Directory]::CreateDirectory($OutputDirectory) | Out-Null
$compiler = (Get-Command $Blood -CommandType Application -ErrorAction Stop).Source
$oldCpu = $env:BLOOD_CPU

# Link on the Windows temp volume. Some non-system drives fail to publish
# the linked executable across filesystems in Blood 0.0.24.
$stage = Join-Path ([IO.Path]::GetTempPath()) ("mdb-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $stage | Out-Null
Push-Location $stage
try {
    Copy-Item -LiteralPath (Join-Path $root 'workspace.blood') -Destination $stage
    Copy-Item -LiteralPath (Join-Path $root 'app') -Destination $stage -Recurse
    $env:BLOOD_CPU = 'x86-64'
    if ($Test) {
        & $compiler check
        if ($LASTEXITCODE -ne 0) { throw "Blood check failed" }
        & $compiler test
        if ($LASTEXITCODE -ne 0) { throw "Tests failed" }
    }
    & $compiler build --release app.main -o MediaDownloaderBlood.exe
    if ($LASTEXITCODE -ne 0) { throw "Windows build failed" }
    $target = Join-Path $OutputDirectory 'MediaDownloaderBlood.exe'
    Copy-Item -LiteralPath (Join-Path $stage 'MediaDownloaderBlood.exe') -Destination $target -Force
    Get-Item -LiteralPath $target | Select-Object Name, Length
} finally {
    $env:BLOOD_CPU = $oldCpu
    Pop-Location
    Remove-Item -LiteralPath $stage -Recurse -Force
}
