# Whisper Studio (macOS) — Decisions, Risks & Bugs

## Architectural Decisions (`DEC`)
- **DEC-001 (2026-10):** Apple MLX (`mlx-whisper`) over PyTorch/CTranslate2 — 2x throughput, Metal GPU unified memory, low thermal footprint.
- **DEC-002 (2026-10):** Strictly enforce `condition_on_previous_text=False` to eliminate silence hallucination loops.
- **DEC-003/004 (2026-10, Superseded in v3.0.5):** Legacy PyQt6 stdout interceptor & `libtouchbar.dylib` — replaced by native SwiftUI + `NSTouchBar` + JSONL helper (`DEC-011`).
- **DEC-005 (2026-11):** Smart filename parser preserves user titles (`EGI`) and formats generic recorder timestamps.
- **DEC-006/007/008/009 (2026-11):** Async GitHub updater (10s delay, 24h rate-limit, separate 24h snooze vs skip, `.dmg`/`.zip` asset filter), full preferences persistence, native Settings menu (`source`/`custom`/`ask` + progressive `(2)`/`(3)`).
- **DEC-010 (2026-11):** Dedicated `Cancel download` button + `_AbortableTqdm` for `snapshot_download`.
- **DEC-011 (2026-11):** Native Swift 6 (`SwiftUI` + `AppKit`, macOS 26+) rewrite + isolated headless `WhisperEngine` (`Contents/Resources/WhisperEngine/`, JSON Lines IPC, `SIGSTOP`/`SIGCONT` pause, inside-out signing).
- **DEC-012 (2026-11-14):** RAM meter aligned to Pico / Activity Monitor Formula A XNU (`(internal - purgeable + wire + compressor) * vm_kernel_page_size`).
- **DEC-013 (2026-11-14):** `multiprocessing.freeze_support()` + CLI guard in `whisper_engine.py`, `processManager` termination on `fatal_error`, persistent `~/Library/Logs/WhisperStudio/engine.log`.
- **DEC-014 (2026-11-14):** Unified "Apple Squircle Concentrico" design system (`12/10/7pt`), `AppleSegmentedSwitch`, `AppleSwitchToggleStyle` with mutual `.docx`/`.txt` guard.
- **DEC-015 (2026-11-15):** Isolated Python 3.12.16 `arm64` `.venv` (`uv`) for `WhisperEngine` replacing EOL system Python 3.9.6.
- **DEC-016 (2026-11-16):** `hallucination_silence_threshold=2.0` + consecutive short-segment dedup (`<= 3` words) in `whisper_engine.py`.
- **DEC-017 (2026-11-16):** Raised auto-mode threshold for `Large-v3 Standard` to `≥ 24 GB` unified RAM (`< 24 GB` defaults to `Large-v3 Turbo`).
- **DEC-018 (2026-12-21):** Aligned macOS to `3.1.1`, verified Zero-PII hardened release build (`-debug-prefix-map`, `-file-prefix-map`, `strip -x`, `/Users/` check), packaged clean `Whisper-Studio-v3.1.1-macOS.zip` with `SHA256SUMS.txt`.

## Known Risks (`R-MAC`)
- **R-MAC-01 (Gatekeeper):** Unsigned distribution outside App Store → move to `/Applications`, Privacy & Security *Open Anyway* or `xattr -dr com.apple.quarantine`.
- **R-MAC-02 (Memory < 24 GB):** Auto-defaults to `Large-v3 Turbo` on 8/16 GB Macs with amber warning if user forces `Large-v3`.
- **R-MAC-03 (FFmpeg):** Bundled `arm64` binary in `macOS/Resources/ffmpeg` with Homebrew fallback.

## Resolved Bugs (`BUG`)
- **BUG-01..05 (v2.x):** Hallucination loops (`condition_on_previous_text=False`), title preservation (`EGI`), pause-corrected ETA, atomic cancel disconnect, AppleScript quote escaping.
- **2026-11-14 18:18 → 19:00 (Queue drag flicker):** Replaced card-wide drop target with top/bottom drop zones + footer zone in `MainWindowView.swift`.
- **2026-11-14 19:30 → 20:15 (Missing download progress & 0% bar):** Fixed `_AbortableTqdm` (`1_000_000` MB/s window), resolved HF cache symlinks, added `FlatProgressBar` empty at `0%`.
- **2026-11-14 22:13 → 23:16 (`"Empty stdin command"` on Cancel):** Empty/initial `cancel` emits `batch_cancelled`; `AppState` ignores `fatal_error` while `.stopping`.
- **2026-11-14 23:19 → 23:22 (`Codable` ignored `remove_file`/`append_files`):** Changed `let cmd` → `var cmd: String` in `EngineProtocol.swift`.
- **2026-11-14 23:25 → 23:31 (Zombie worker / stdin theft):** Added `multiprocessing.freeze_support()`, killed `processManager` on `fatal_error`, persisted `engine.log`.
- **2026-11-14 23:35 → 23:36 (RAM mismatch & stuck 100% bar):** Adopted Formula A XNU and reset progress/timers when queue becomes empty.
