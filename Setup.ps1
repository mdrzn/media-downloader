[CmdletBinding()]
param([ValidateSet("Basic","Cohere","Whisper","All")][string]$Mode="Basic",
      [string]$Root=(Join-Path $env:LOCALAPPDATA "MediaDownloaderBlood\tools"))
$ErrorActionPreference="Stop"
$ProgressPreference="SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem
$stage=Join-Path $Root (".setup-"+[guid]::NewGuid().ToString("N"))
$curl = Join-Path $env:WINDIR 'System32\curl.exe'
[IO.Directory]::CreateDirectory($stage) | Out-Null
function Get-VerifiedAsset($url,$hash,$name) {
    if ($hash -notmatch '^[a-f0-9]{64}$') { throw "Missing SHA-256 for $name" }
    Write-Host "Downloading $name"
    $path=Join-Path $stage $name
    & $curl --disable --proto '=https' --proto-redir '=https' --fail --location --retry 3 --progress-bar --output $path $url
    if ($LASTEXITCODE -ne 0) { throw "Download failed for $name" }
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $hash) { throw "Incorrect SHA-256 for $name" }
    return $path
}
function Get-GitHubAsset($repo,$tag,$name) {
    $meta=Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/$tag" -Headers @{ 'User-Agent'='MediaDownloader-Setup' }
    $asset=@($meta.assets | Where-Object name -eq $name)
    if ($asset.Count -ne 1 -or $asset[0].digest -notlike 'sha256:*') { throw "Missing GitHub release digest for $name" }
    Get-VerifiedAsset $asset[0].browser_download_url $asset[0].digest.Substring(7) $name
}
function Expand-Selected($path,$dir,$pattern,$prefix) {
    [IO.Directory]::CreateDirectory($dir) | Out-Null
    $zip=[IO.Compression.ZipFile]::OpenRead($path)
    try {
        foreach ($entry in $zip.Entries) {
            $name=$entry.Name
            if ($name -match '^LICENSE') { $name="$prefix-$name" }
            elseif ($name -notmatch $pattern) { continue }
            if ($name -notmatch '^[\w. +-]+$' -or $name -in @('.','..')) { throw 'Invalid filename' }
            $file=Join-Path $dir $name
            if (!(Test-Path -LiteralPath $file)) { [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$file,$false) }
        }
    } finally { $zip.Dispose() }
}
function Set-Tool($name,$file) {
    $dest=Join-Path $Root $name
    [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest)) | Out-Null
    if (Test-Path -LiteralPath $dest) { [IO.File]::Replace($file,$dest,(Join-Path $stage ([guid]::NewGuid().ToString("N")))) }
    else { [IO.File]::Move($file,$dest) }
}
function Set-Model($name,$url,$hash) {
    $model=Join-Path $Root "models\$name"
    if ((Test-Path -LiteralPath $model) -and (Get-FileHash -LiteralPath $model).Hash -eq $hash) { return }
    Set-Tool "models\$name" (Get-VerifiedAsset $url $hash $name)
}
try {
    Set-Tool 'yt-dlp.exe' (Get-GitHubAsset 'yt-dlp/yt-dlp' 'latest' 'yt-dlp.exe')
    if (!(Test-Path "$Root\ffmpeg.exe") -or !(Test-Path "$Root\ffprobe.exe")) {
        $path=Get-GitHubAsset 'yt-dlp/FFmpeg-Builds' 'tags/latest' 'ffmpeg-master-latest-win64-gpl.zip'
        Expand-Selected $path $stage '^ff(mpeg|probe)\.exe$' 'ffmpeg'
        foreach ($file in 'ffmpeg.exe','ffprobe.exe') { Set-Tool $file "$stage\$file" }
    }
    if ($Mode -in 'Cohere','All') {
        $libs="cohere-0.6.0-cu12"
        $data=Get-Content -LiteralPath "$PSScriptRoot\cohere-packages.json" -Raw | ConvertFrom-Json
        foreach ($package in $data) {
            $zip=Get-VerifiedAsset $package.url $package.sha256 ($package.id+".zip")
            Expand-Selected $zip "$stage\$libs" $package.files $package.id
        }
        foreach ($file in 'transcribe.dll','ggml.dll','ggml-base.dll','ggml-cpu.dll','ggml-cuda.dll','cudart64_12.dll','cublas64_12.dll','cublasLt64_12.dll') {
            if (!(Test-Path -LiteralPath "$stage\$libs\$file")) { throw "Missing $file" }
        }
        foreach ($file in (Get-ChildItem "$stage\$libs" -File)) { Set-Tool "$libs\$($file.Name)" $file.FullName }
        $model="cohere-transcribe-2.0-F16.gguf"
        Set-Model $model "https://huggingface.co/handy-computer/cohere-transcribe-2.0-gguf/resolve/c5ee570b152bafdede71a08da15a10526d889209/$model" "f5a2c13d6c99ec4f86a9107c997b776bb025c934f4b517985b409b26e8bee3f2"
    }
    if ($Mode -in 'Whisper','All') {
        $zip=Get-GitHubAsset 'ggml-org/whisper.cpp' 'tags/b5907' 'whisper-bin-win-cuda-12.4.0-x64.zip'
        Expand-Selected $zip "$stage\whisper" '^(whisper-cli\.exe|.*\.dll)$' 'whisper'
        if (!(Test-Path "$stage\whisper\whisper-cli.exe")) { throw "Missing whisper-cli.exe" }
        foreach ($file in (Get-ChildItem "$stage\whisper" -File)) { Set-Tool "whisper\$($file.Name)" $file.FullName }
        Set-Model 'ggml-large-v3-turbo.bin' 'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin' '1fc70f774d38eb169993ac391eea357ef47c88757ef72ee5943879b7e8e2bc69'
    }
    Write-Host "Ready. Launch MediaDownloaderBlood.exe. Tools are in $Root"
} finally { Remove-Item -LiteralPath $stage -Recurse -Force }
