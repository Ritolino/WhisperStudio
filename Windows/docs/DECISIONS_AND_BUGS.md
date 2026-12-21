# Whisper Studio (Windows) — Decisions, Risks & Bugs

## Architectural Decisions (`DEC`)
- **DEC-001 (2026-10):** Faster-Whisper (CTranslate2) over vanilla PyTorch Whisper — 4x faster, lower VRAM (`float16`), fast CPU `int8`.
- **DEC-002 (2026-10):** Bundle NVIDIA CUDA 12 / cuDNN 9 DLLs directly in app dir for out-of-the-box GPU without CUDA Toolkit install.
- **DEC-003 (2026-10):** Custom `QPainter` vector flags (`create_flag_icon`) because Windows Segoe UI Emoji renders region letters instead of flags.
- **DEC-004 (2026-10):** Auto-increment filename `(1)`, `(2)` on `PermissionError` when `.docx` is locked open in Word.
- **DEC-005 (2026-11):** Smart filename parser preserves custom user titles (`EGI`) and only formats generic timestamp recordings.
- **DEC-006 (2026-11):** Persist `export_txt`, `export_docx`, `audio_lang_idx` in `QSettings("WhisperStudio", "WhisperStudioWindows")`.
- **DEC-007 (2026-11):** Privacy phrasing "100% Local Transcription" (reflecting optional GitHub version check).
- **DEC-008 (2026-11):** Native `Settings` menu with `Save transcriptions to` (`source`/`custom`/`ask`) and `resolve_unique_output_paths`.
- **DEC-009 (2026-11):** Dedicated model download UI (`Cancel download` instead of misleading Pause during HTTP stream).
- **DEC-010 (2026-11):** Hardened `UpdateDialog`: `html.escape` markdown, `select_platform_asset_url`, separate 24h snooze vs skip version.
- **DEC-011 (2026-11):** `ModelDownloadWorker` (empty-queue pre-download, resumable `.part` Pause vs Cancel cleanup), `AnimatedSegmentedSwitch`, mutual `.txt`/`.docx` guard.
- **DEC-012 (2026-11):** Isolated Python 3.12 x64 `.venv` + CUDA 12 / cuDNN 9 (`nvidia-cublas-cu12`, `nvidia-cuda-nvrtc-cu12`, `nvidia-cudnn-cu12`).
- **DEC-013 (2026-11):** Anti-repetition filters (`repetition_penalty=1.1`, `no_repeat_ngram_size=4`, `hallucination_silence_threshold=2.0`) + short-segment dedup (`<= 3` words).
- **DEC-014 (2026-11-16):** Visual alignment with macOS "Apple Squircle Concentrico" (`12/10/7` radii, flat layout, single dock button at rest).
- **DEC-015 (2026-11-16):** Pure-Qt internal drag-and-drop (no `QDrag.exec()` OLE modal loop, no `SetWindowsHookExW`), cached `nvml.dll`, pause polling/update checks during model downloads.
- **DEC-016 (2026-11-16, Backlog):** Future option to split lightweight CPU base from on-demand CUDA runtime download.
- **DEC-017 (2026-11-30):** Migrate PyInstaller → **Nuitka (`--standalone`)** + **Inno Setup 6 (`Setup.exe`)**; drop portable mode; keep Microsoft Store (MSIX) parked for future to preserve Zero-PII without ID verification. User chooses app folder & models folder (`%LOCALAPPDATA%\WhisperStudio\models` default, editable in-app), 100% clean uninstall, `os.add_dll_directory` without `ctypes.CDLL`, modular `Windows/` layout.

## Known Risks (`R-WIN`)
- **R-WIN-01 (Old NVIDIA Drivers):** CUDA 12 load failure falls back cleanly to CPU `int8`.
- **R-WIN-02 (Word File Lock):** Handled via progressive filename suffixes.
- **R-WIN-03 (AV False Positives — `PDM:Exploit.Win32.Generic` / SmartScreen):** Mitigated by Nuitka native C build, PE `VersionInfo` (`Ritolino`), zero Win32 hooks, zero startup `ctypes.CDLL`, cached `nvml.dll`, GitHub Actions MSVC builds, and post-release `RELEASE_AV_CHECKLIST.md` (VirusTotal, Kaspersky OpenTIP, Microsoft WDSI).

## Resolved Bugs (`BUG`)
- **BUG-01:** Flag emojis rendered as letters → fixed with `QPainter` (`create_flag_icon`).
- **BUG-02:** User custom title overwritten → fixed in smart filename parser.
- **BUG-03 (`2026-11-16 00:45`):** Mouse wheel blocked during queue drag (`QDrag.exec()` OLE loop) → replaced with pure-Qt ghost-card drag + wheel forwarding + edge auto-scroll.
- **BUG-04 (`2026-11-30 18:36`):** Nuitka startup crash `0xc0000409` in `Qt6Core.dll` (missing `platforms\qwindows.dll` lookup) → set `QT_PLUGIN_PATH` to `PyQt6\Qt6\plugins` before `import PyQt6` + generate `qt.conf` in `build_nuitka.ps1`.
- **BUG-05 (`2026-11-30 18:55`):** `ModuleNotFoundError: No module named 'av._cyutil'` in Nuitka transcription thread → added `--include-package=av` in `build_nuitka.ps1` + global `sys.excepthook`/`threading.excepthook`/`faulthandler` logging.
