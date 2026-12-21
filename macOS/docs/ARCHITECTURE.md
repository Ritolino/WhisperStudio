# Whisper Studio (macOS) — Architecture & Design System (v3.1.1)

## Stack & Build
- **Target:** macOS 26.0+ Tahoe, Apple Silicon (`arm64`, M1–M5).
- **Native UI (`macOS/App/`):** Swift 6 (`SwiftUI` + `AppKit`, SwiftPM), `@Observable`, `UserDefaults` (`AppPreferences`), `URLSession` (`UpdateCheckerService`), `UNUserNotificationCenter`, native `NSTouchBar` (`TouchBarController`), single `Window` with pruned menu bar (`Whisper Studio | File | Language | Settings | Window | Help`).
- **Isolated Engine (`macOS/Engine/`):** Headless Python 3.12.16 (`arm64` `.venv`) + Apple MLX (`mlx-whisper`), bundled via PyInstaller `--onedir` (no Qt/Tk) into `Contents/Resources/WhisperEngine/`, with bundled `arm64` `macOS/Resources/ffmpeg`.
- **Build & Signing:** `macOS/Scripts/build_and_install_app.sh` builds `WhisperEngine` + `swift build -c release --arch arm64` (with `-debug-prefix-map` / `-file-prefix-map` + `strip -x` + post-build `/Users/` Zero-PII check), copies `macOS/Resources/*`, signs inside-out, and installs `/Applications/Whisper Studio.app`.

## IPC, Memory & Models
- **IPC Protocol:** JSON Lines over `stdin` / `sys.__stdout__` (`sys.stderr` for logs persisted to `~/Library/Logs/WhisperStudio/engine.log`, 512 KB rotation). Supports `--probe`, `--check-cache`, `start_batch`, `download_model`, `remove_file`, `append_files`, `reorder_files`, `cancel`.
- **RAM Telemetry & Auto Threshold:** `SystemMemoryService` uses Activity Monitor / Pico **Formula A XNU** (`(internal - purgeable + wire + compressor) * vm_kernel_page_size`). Auto mode: `≥ 24 GB` → `mlx-community/whisper-large-v3-mlx`; `< 24 GB` (8/16 GB Macs) → `mlx-community/whisper-large-v3-turbo`.
- **Execution & Anti-Hallucination:** Pause/Resume via `SIGSTOP`/`SIGCONT` on helper process group (pause duration subtracted from ETA). `condition_on_previous_text=False`, `hallucination_silence_threshold=2.0`, consecutive short-segment dedup (`<= 3` words). Full memory reclaim via `mx.clear_cache()` + helper exit.
- **Formats & Updater:** Input `mp3, m4a, wav, mp4, mov, mkv, aac, ogg, webm, flac, opus, alac, aiff, wma`; atomic `.txt`/`.docx` with collision-safe `(2)`/`(3)` and smart title preservation (`EGI`). Non-blocking GitHub Releases updater (24h rate-limit, 24h snooze, skip version).

## Design System ("Apple Squircle Concentrico" — `AppTheme.swift`)
- **Geometry (`.continuous`):** `cardRadius = 12pt` (cards, rows, drop zone), `controlRadius = 10pt` (buttons, segmented outer, `36×20pt` switches), `innerControlRadius = 7pt` (segmented active thumb, badges). Springs: `dampingFraction: 1.0`, `response: 0.22–0.24s`.
- **Palette:** `windowBg #121214`, `sidebarBg #18181b`, `panelBg #161618`, `cardWaitingBg #1f1f23`, `buttonToggleBg #222226`; primary `indigo #818cf8` (hover `#6d78f5`); semantic `emerald #10b981`, `amber #f59e0b`, `danger #ef4444`.
- **Components:** `AppleSegmentedSwitch` (2-way Model & Audio Lang), `AppleSwitchToggleStyle` (mutual `.docx`/`.txt` guard), `FlatProgressBar` (`6pt` RAM/rows, `10pt` dock, empty at `0%`), native `.alert` for manual-mode confirmation.
