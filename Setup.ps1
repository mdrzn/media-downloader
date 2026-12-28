[CmdletBinding()]
param([ValidateSet("Basic","Cohere","Whisper","All","Menu")][string]$Mode="Basic",
      [ValidateSet("auto","en","it")][string]$Language="auto",
      [string]$Root=(Join-Path $env:LOCALAPPDATA "MediaDownloaderBlood\tools"))
$ErrorActionPreference="Stop"
$ProgressPreference="SilentlyContinue"
if ($Language -eq 'auto') {
    $config = Join-Path $env:APPDATA 'MediaDownloaderBlood\config.json'
    if (Test-Path -LiteralPath $config) {
        try {
            $saved = (Get-Content -LiteralPath $config -Raw -Encoding UTF8 | ConvertFrom-Json).ui_language
            if ($saved -in 'it','en') { $Language = $saved }
        } catch { Write-Verbose 'Using the Windows display language' }
    }
}
$useItalian = $Language -eq 'it' -or ($Language -eq 'auto' -and [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName -eq 'it')
function Get-SetupText([string]$English, [string]$Italian) {
    if ($useItalian) { return $Italian }
    return $English
}
if ($Mode -eq "Menu") {
    Write-Host "`n  Media Downloader    /    Windows x64`n"
    Write-Host (Get-SetupText '  1   Download video and audio with yt-dlp and FFmpeg' '  1   Download video e audio con yt-dlp e FFmpeg')
    Write-Host (Get-SetupText '  2   Downloads and Cohere 2B subtitles' '  2   Download e sottotitoli con Cohere 2B')
    Write-Host (Get-SetupText '  3   Downloads and Whisper large-v3-turbo subtitles' '  3   Download e sottotitoli con Whisper large-v3-turbo')
    Write-Host (Get-SetupText '  4   Downloads and both transcription engines' '  4   Download ed entrambi i motori di trascrizione')
    Write-Host (Get-SetupText '  0   Exit' '  0   Esci')
    Write-Host ''
    Write-Host (Get-SetupText 'Options 2-4 need several GB and an NVIDIA GPU. See README.md for details.' 'Le opzioni 2-4 richiedono diversi GB e una GPU NVIDIA. Consulta README.it.md.')
    do { $selection = Read-Host (Get-SetupText 'Choose 0-4' 'Scegli da 0 a 4') } until ($selection -match '^[0-4]$')
    if ($selection -eq '0') { exit 0 }
    $Mode = @('Basic','Cohere','Whisper','All')[[int]$selection - 1]
}
[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem
$stage=Join-Path $Root (".setup-"+[guid]::NewGuid().ToString("N"))
$curl = Join-Path $env:WINDIR 'System32\curl.exe'
[IO.Directory]::CreateDirectory($stage) | Out-Null
function Get-VerifiedAsset($url,$hash,$name) {
    if ($hash -notmatch '^[a-f0-9]{64}$') { throw (Get-SetupText "Missing SHA-256 for $name" "SHA-256 mancante per $name") }
    Write-Host (Get-SetupText "Downloading $name" "Download di $name")
    $path=Join-Path $stage $name
    & $curl --disable --proto '=https' --proto-redir '=https' --fail --location --retry 3 --progress-bar --output $path $url
    if ($LASTEXITCODE -ne 0) { throw (Get-SetupText "Download failed for $name" "Download non riuscito per $name") }
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $hash) { throw (Get-SetupText "Incorrect SHA-256 for $name" "SHA-256 errato per $name") }
    return $path
}
function Get-GitHubAsset($repo,$tag,$name) {
    $meta=Invoke-RestMethod -Uri "https://api.github.com/repos/$repo/releases/$tag" -Headers @{ 'User-Agent'='MediaDownloader-Setup' }
    $asset=@($meta.assets | Where-Object name -eq $name)
    if ($asset.Count -ne 1 -or $asset[0].digest -notlike 'sha256:*') { throw (Get-SetupText "Missing GitHub release digest for $name" "Hash GitHub mancante per $name") }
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
            if ($name -notmatch '^[\w. +-]+$' -or $name -in @('.','..')) { throw (Get-SetupText 'Invalid filename' 'Nome file non valido') }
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
            if (!(Test-Path -LiteralPath "$stage\$libs\$file")) { throw (Get-SetupText "Missing $file" "File mancante - $file") }
        }
        foreach ($file in (Get-ChildItem "$stage\$libs" -File)) { Set-Tool "$libs\$($file.Name)" $file.FullName }
        $model="cohere-transcribe-2.0-F16.gguf"
        Set-Model $model "https://huggingface.co/handy-computer/cohere-transcribe-2.0-gguf/resolve/c5ee570b152bafdede71a08da15a10526d889209/$model" "f5a2c13d6c99ec4f86a9107c997b776bb025c934f4b517985b409b26e8bee3f2"
    }
    if ($Mode -in 'Whisper','All') {
        $zip=Get-GitHubAsset 'ggml-org/whisper.cpp' 'tags/b5907' 'whisper-bin-win-cuda-12.4.0-x64.zip'
        Expand-Selected $zip "$stage\whisper" '^(whisper-cli\.exe|.*\.dll)$' 'whisper'
        if (!(Test-Path "$stage\whisper\whisper-cli.exe")) { throw (Get-SetupText "Missing whisper-cli.exe" "File mancante - whisper-cli.exe") }
        foreach ($file in (Get-ChildItem "$stage\whisper" -File)) { Set-Tool "whisper\$($file.Name)" $file.FullName }
        Set-Model 'ggml-large-v3-turbo.bin' 'https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo.bin' '1fc70f774d38eb169993ac391eea357ef47c88757ef72ee5943879b7e8e2bc69'
    }
    Write-Host (Get-SetupText "Ready. Launch MediaDownloaderBlood.exe. Tools are in $Root" "Avvia MediaDownloaderBlood.exe. Strumenti installati in $Root")
} finally { Remove-Item -LiteralPath $stage -Recurse -Force }
