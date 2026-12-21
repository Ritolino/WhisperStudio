# Whisper Studio (Windows) — Architecture & Scope (v3.1.0)

## Stack & Packaging
- **Runtime:** Python 3.12 (x64, `Windows/.venv`), Windows 10/11.
- **UI:** PyQt6 (`Windows/src/whisper_studio.py`), dark zinc UI aligned with macOS "Apple Squircle Concentrico", live bilingual IT/EN (`STRINGS`) with custom vector `QPainter` flags.
- **ASR Engine:** `faster-whisper` (CTranslate2): NVIDIA CUDA 12 (`float16`, cuBLAS 12 + cuDNN 9 + NVRTC DLLs bundled & deduplicated) with transparent CPU `int8` fallback. VRAM telemetry via cached `nvml.dll`.
- **Build & Distribution:** **Nuitka (`--standalone`)** via `Windows/scripts/build_nuitka.ps1` (MinGW64 local, MSVC on GitHub Actions) + **Inno Setup 6 (`Setup.exe`)** via `Windows/installer/WhisperStudio.iss` (`lzma2/ultra64`, PE `VersionInfo`: `CompanyName=Ritolino`, zero PII). No portable mode; no Microsoft Store/MSIX for now.

## Processing Flow & Models
- **Formats:** Input `mp3, m4a, wav, mp4, mov, mkv, aac, ogg, webm, flac, opus, alac, aiff, wma` (PyAV). Output `.txt` + `.docx` with collision-safe progressive numbering `(2)`/`(3)` and Word file-lock protection. Smart naming preserves user titles (e.g. `EGI`) and formats generic recorder timestamps (`Trascrizione gg-mm-aa - oo.mm`).
- **Models (`get_models_dir()`):** Default `%LOCALAPPDATA%\WhisperStudio\models`, user-configurable in Inno Setup and in-app (*Settings → AI models folder…*, stored in `QSettings("WhisperStudio", "WhisperStudioWindows")/models_dir`). Auto-migrates legacy `BASE_DIR/models`.
  - Auto mode: NVIDIA GPU `≥ 6 GB` VRAM → `Systran/faster-whisper-large-v3` (~3.08 GB); otherwise → `mobiuslabsgmbh/faster-whisper-large-v3-turbo` (~1.6 GB).
- **Anti-Hallucination & Memory:** `vad_filter=True` (Silero VAD), `condition_on_previous_text=False`, `repetition_penalty=1.1`, `no_repeat_ngram_size=4`, `hallucination_silence_threshold=2.0`, consecutive short-segment dedup (`<= 3` words). Explicit model deallocation + `gc.collect()` after batch/cancel.
- **CUDA & Qt6 Startup:** `_preload_cuda_libraries()` uses persistent `os.add_dll_directory` handles (`_DLL_DIR_HANDLES`) + `PATH` (zero manual `ctypes.CDLL`). `QT_PLUGIN_PATH` + `qt.conf` resolve Nuitka `PyQt6/Qt6/plugins`.
- **Updater & Logging:** Async `UpdateCheckWorker` (10s delay, 24h rate-limit, 24h snooze, skip version, prioritizes Windows `.exe` installer). Logs & global crash hooks (`sys.excepthook`, `threading.excepthook`, `faulthandler`) in `%LOCALAPPDATA%\WhisperStudio\logs\`.
