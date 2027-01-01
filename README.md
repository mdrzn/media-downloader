# <a href="https://github.com/mdrzn/media-downloader/releases"><img align="right" height="20" src="https://img.shields.io/github/downloads/mdrzn/media-downloader/total?label=downloads&amp;color=26af92" alt="Release downloads"></a> <a href="README.it.md" title="Italiano"><img align="right" width="22" height="22" src="https://github.githubassets.com/images/icons/emoji/unicode/1f1ee-1f1f9.png?v8" alt="IT"></a><a href="README.md" title="English"><img align="right" width="22" height="22" src="https://github.githubassets.com/images/icons/emoji/unicode/1f1ec-1f1e7.png?v8" alt="EN"></a>&nbsp; Media Downloader for Windows

[![Windows x64](https://img.shields.io/badge/Windows-x64-2870b8)](https://github.com/mdrzn/media-downloader/releases/latest)
[![License](https://img.shields.io/badge/license-GPL--3.0--or--later-79889a)](LICENSE)

Download video and audio, follow Twitch and Kick channels for new VODs, and generate subtitles on your PC. For long streams, you can turn a subtitle file into chapters and jump to a topic in your video player.

**[Download Media Downloader for Windows x64](https://github.com/mdrzn/media-downloader/releases/latest)** · [Previous .NET edition](https://github.com/mdrzn/media-downloader-dotnet)

![Download and queue](docs/download-en.png)

Choose **System**, **English** or **Italiano** under **Settings → App language**. The system option follows your Windows display language, using Italian for Italian locales and English elsewhere. The change takes effect immediately and is saved for the next launch. Speech recognition has its own language settings.

<a name="installazione"></a>

## Installation

1. Extract the release ZIP. The app is written in Blood and uses Win32. It runs without .NET.
2. Run `Setup.cmd` and choose the components you need. If the .NET edition already has your tools and models, you can skip setup. The Blood edition will reuse them without modifying that installation.
3. Open `MediaDownloaderBlood.exe`. If Windows reports a missing VCRUNTIME140.dll, install the [Visual C++ x64 runtime](https://aka.ms/vs/17/release/vc_redist.x64.exe).

| Setup option | Components | Approx. installed size |
| --- | --- | ---: |
| 1 | yt-dlp, FFmpeg and FFprobe | 356 MiB |
| 2 | Downloads and Cohere Transcribe 2, 2B FP16 | 5.4 GiB |
| 3 | Downloads and Whisper large-v3-turbo | 3.1 GiB |
| 4 | Downloads and both engines | 8.1 GiB |

The ZIP includes the app and setup scripts. Setup downloads the selected components, checks their SHA-256 hashes and installs them in `%LOCALAPPDATA%\MediaDownloaderBlood\tools`. Leave extra space for extraction. To update yt-dlp or add an engine, close the app and run setup again. In PowerShell, use `.\Setup.ps1 -Mode All` or choose `Basic`, `Cohere` or `Whisper`.

Setup offers NVIDIA GPU builds for transcription. Use a CUDA 12 compatible driver. See the [Cohere Transcribe 2](https://huggingface.co/CohereLabs/cohere-transcribe-2.0), [GGUF conversion](https://huggingface.co/handy-computer/cohere-transcribe-2.0-gguf) and [Whisper](https://huggingface.co/ggerganov/whisper.cpp) model pages for their licenses. Only download and process media you have the right to use.

## First download

1. Paste a link in **Download**, select **Video** or **Audio**, then pick a quality or format. Turn off **Subtitles** if you only want the media file.
2. For a file already on disk, choose an engine in the lower left. Click **Transcribe file** or drag the file into the window. **Cohere on Twitch** recognizes Twitch links and files whose names end in a VOD ID like `[v1234]` before the extension. Other sources use Whisper. Select **Cohere 2B** for all sources. For English VODs, set the Cohere language to `en`.
3. Check **History** for results. Click a completed job to open its folder. Use the three-dot menu to retry a job, open its log folder or remove it from history.
4. To cancel an active job, click the cross on its row. Partial downloads and logs may remain in the working folder for a retry.
5. With **Close to system tray** enabled, the window close button hides the app. Press **Ctrl+Q** or choose **Quit** from the tray to exit. The app restores the queue on the next launch.

## Quick view

Hover over the system tray icon to check the queue and the next channel check. Left-click to open the main window. Right-click for quick actions while the window stays hidden.

<img src="docs/quick-en.png" width="420" alt="Quick view with queue status, channels and recent files">

*Example with sample filenames.*

- Select a recent file to highlight it in File Explorer. **CC** means the job produced subtitles.
- Open **Channels** to check for new videos or download a channel’s latest finished VOD. **Open folder** gives you a choice of destinations.
- **Pause queue** keeps new jobs from starting. Active jobs continue.
- Navigate with ↑ and ↓, select with Enter and go back or dismiss with Esc. Choose **Quit** to exit the app.

## Files, channels and privacy

On first launch the app copies compatible preferences from the .NET edition into `%APPDATA%\MediaDownloaderBlood`. Each edition has its own queue, history, channel state and working folder. Output folders can overlap. Avoid downloading the same content in both apps at once.

Clipboard monitoring, Ctrl+Alt+D, cookies and automatic channel checks start disabled. To use cookies, choose a Netscape cookies file under **Settings** and enable it. The downloader uses a temporary copy per job. Your profile may contain media URLs and local paths. Review logs before sharing them.

In **Channels**, add a Twitch or Kick link and enable monitoring. The first check records existing VODs. Later checks download new ones and defer the newest VOD while the channel is live. You can also request the latest finished VOD from the channel menu. Keep automatic monitoring enabled in only one edition to avoid duplicates.

The app writes a language-tagged SRT such as `video.en.srt` and preserves any existing file. For local inputs, embedding creates a copy such as `video.sub.mp4` without re-encoding the video. Disable embedding to save disk space and keep only the SRT alongside your original. New downloads with embedding enabled include a subtitle track. Check **History** if the last step fails.

### Resuming a long transcription

If Cohere hits its output limit, repeats itself or receives too much audio, the app splits the affected clip at a quiet point and retries the shorter sections. If the problem persists, the error shows the time in the recording.

After an interruption, choose **Retry** or select the saved video again. Keep the same Cohere language and work folder. The `.cohere-resume` subfolder stores words and timestamps for completed clips. The app reuses clips with identical audio, rebuilds the SRT in order and removes the checkpoints it used once the SRT is saved. If you abandon a job, you can delete leftover checkpoints while the app is closed.

## Topic chapters

In **Settings → Chapters**, select a provider, choose a model and click **Save**. You can switch providers without losing saved model preferences.

![Choosing an OpenRouter model](docs/chapters-en.png)

| Provider | Configuration |
| --- | --- |
| Claude Code | Install the CLI in your default WSL distribution and sign in. Choose an alias such as `sonnet` or leave the field blank for the CLI default. |
| Codex | Sign in from WSL. Choose a model available to your account or leave the field blank for the default. |
| OpenRouter | Click **Load models**, type part of a name to filter and use **Choose model**. Enter an [OpenRouter key](https://openrouter.ai/keys). |
| Compatible API | Enter the full Chat Completions URL and model ID. Use HTTPS or a local server such as `http://127.0.0.1:8080/v1/chat/completions`. Leave the key blank for a server without authentication. |

API key support requires Windows curl 8.3 or later. Windows Credential Manager stores each key under its provider URL. Save a new key to replace the current one, or click **Remove** to delete it.

Click **Choose video** on the Chapters page or **Generate chapters** on a video in History. The app looks for a matching SRT next to the video. You can choose one if the subtitle file is missing or several languages are available. Review the file and destination before confirming. Speech recognition runs locally. Chapter generation sends timestamped text excerpts to the selected provider and may incur charges. The OpenRouter catalog loads on request.

The app writes a separate file such as `video.chapters.mp4` next to the original without re-encoding the video. Allow space for the copy. Existing copies are preserved. Model-generated chapter titles and timings can be inaccurate.

## Keyboard shortcuts

| Keys | Action |
| --- | --- |
| Ctrl+V | Paste a link |
| Ctrl+L | Select the link field |
| Ctrl+O | Choose a local file to transcribe |
| Ctrl+1 / 2 / 3 / 4 / 5 | Download, History, Channels, Settings, Chapters |
| Ctrl+, | Open Settings |
| Ctrl+Alt+D | Show the app and paste from the clipboard when enabled |
| Ctrl+Q | Quit |

To start in the notification area at sign-in, add `--tray` to your startup shortcut. If Windows cannot create the tray icon, the main window opens.

These PowerShell commands also work with a running instance.

```powershell
.\MediaDownloaderBlood.exe --tray
.\MediaDownloaderBlood.exe --settings
.\MediaDownloaderBlood.exe --download "https://example.org/clip.mp4"
.\MediaDownloaderBlood.exe --audio "https://example.org/clip.mp4"
.\MediaDownloaderBlood.exe --transcribe "E:\Video\clip.mp4"
.\MediaDownloaderBlood.exe --pause
.\MediaDownloaderBlood.exe --resume
.\MediaDownloaderBlood.exe --check
.\MediaDownloaderBlood.exe --latest channelName
.\MediaDownloaderBlood.exe --quit
```

## Building and testing

Use Blood 0.0.24 for Windows x64 with a compatible Windows linker. The build script stages a temporary copy so you can keep the source on another drive. If the app is running, add `-OutputDirectory .\dist` to the build command and use the executable in that directory.

```powershell
.\tools\build.ps1 -Test
.\MediaDownloaderBlood.exe --diagnose | Out-String
python tests\smoke.py
python tests\chapters.py
python tests\recovery.py
python tests\gpu.py "E:\Video\clip.mp4" --mode cohere --seconds 90
```

The optional `recovery.py` test also requires LLVM Clang and LLD for Windows. It uses an isolated test DLL to check retries and resume without a GPU.

Only the integration tests need Python. The smoke and chapter tests use synthetic files and local HTTP servers. The GPU test extracts a temporary clip and verifies SRT timings, the embedded track language and the original clip’s integrity. Use English speech for this test. Available modes are `cohere`, `whisper` and `download`.

## License

GPL-3.0-or-later. The drawing and window components derived from Doppler include the MIT license in LICENSE-Doppler.txt. Blood runtime notices are included in this repository.
