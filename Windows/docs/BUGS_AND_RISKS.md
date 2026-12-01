# Whisper Windows — Registro Rischi, Bug Noti & Soluzioni

## 1. Rischi Noti & Mitigazioni

### R-WIN-01: Driver NVIDIA Non Aggiornati
- **Descrizione:** Se i driver della scheda video NVIDIA sono troppo vecchi, le DLL CUDA 12 non possono dialogare con il driver kernel.
- **Mitigazione:** Il codice gestisce l'eccezione all'inizializzazione del modello ed esegue un fallback pulito su CPU in modalità multithreading `int8`, notificando l'utente nei log senza bloccare l'app.

### R-WIN-02: Blocco File su Documenti Word Aperti
- **Descrizione:** In ambiente Windows, aprire un `.docx` in Microsoft Word impedisce la scrittura o sovrascrittura da parte di altri processi.
- **Mitigazione:** Il modulo `safe_save_transcription` tenta il salvataggio: in caso di blocco, genera automaticamente un file incrementale `(1)`, `(2)`, ecc.

### R-WIN-03: Falsi Positivi Antivirus (`PDM:Exploit.Win32.Generic.nblk`)
- **Descrizione:** Gli eseguibili non firmati digitalmente (in particolare generati con PyInstaller) possono innescare falsi allarmi comportamentali (es. Kaspersky `PDM:Exploit.Win32.Generic.nblk` o avvisi SmartScreen) sui PC degli utenti finali, soprattutto in assenza di metadati PE `VersionInfo` o in presenza di chiamate manuali `ctypes.CDLL` all'avvio.
- **Mitigazione (`v3.1.0`):**
  - Migrazione completa da PyInstaller a **Nuitka (`--standalone`)** in C nativo con metadati Windows PE `VersionInfo` completi (`CompanyName: Ritolino`, Zero-PII) e distribuzione tramite **Installer `Setup.exe` (Inno Setup 6)**.
  - Rimozione del precaricamento manuale `ctypes.CDLL` in `_preload_cuda_libraries()` (sostituito da `os.add_dll_directory` con handle persistenti in `_DLL_DIR_HANDLES` + `PATH`).
  - Caching dell'handle `nvml.dll`, sospensione polling memoria e check GitHub durante il download modelli, ed eliminazione hook Win32 (`SetWindowsHookExW`).
  - Pipeline GitHub Actions (`.github/workflows/windows-release.yml`) per build pulite x64 e procedura di whitelisting gratuito in `Windows/docs/RELEASE_AV_CHECKLIST.md` (VirusTotal, Kaspersky OpenTIP e Microsoft WDSI).

---

## 2. Bug Risolti
- **BUG-01 (Flag Emoji Disegnate come Lettere):** Risolto implementando `create_flag_icon` con disegno vettoriale in `QPainter`.
- **BUG-02 (Cancellazione Titolo Personalizzato Utente):** Risolto integrando il parser semantico che mantiene il nome utente e pulisce solo i registratori generici.
- **BUG-03 (Scroll con Rotellina Bloccato Durante Drag & Drop nella Coda — 2026-11-16 00:45):**
  - **Sintomo:** Trascinando una card (`QueueItemCard`) nella coda (`QueueListWidget`) per riordinarla, la rotellina del mouse non scorreva la lista, rendendo impossibile raggiungere gli elementi fuori dallo schermo in liste lunghe.
  - **Causa Radice:** Su Windows, `QDrag.exec()` avvia il loop modale OLE `DoDragDrop()` che cattura l'input del mouse e non inoltra `WM_MOUSEWHEEL` a `QListWidget.wheelEvent()`; inoltre l'uso iniziale di `SetWindowsHookExW` poteva risultare sospetto ai moduli comportamentali antivirus. (`DEC-015`).
  - **Soluzione:** Sostituito `QDrag.exec()` per il riordino interno con un drag-and-drop puro Qt (`QueueItemCard` + `QueueListWidget`: overlay ghost `QLabel` trasparente agli eventi mouse, forwarding diretto di `wheelEvent` tramite `handle_drag_wheel` / `scroll_during_drag` e auto-scroll fluido ai bordi superiore/inferiore tramite `QTimer`), senza alcun hook Win32 (`SetWindowsHookExW`). Il drop di file esterni da Esplora Risorse resta gestito da `setAcceptDrops(True)`.
- **BUG-04 (Crash `0xc0000409` in `Qt6Core.dll` su Build Nuitka — 2026-11-30 18:36):**
  - **Sintomo:** Avviando `WhisperStudio.exe` compilato con Nuitka (`--standalone`), il processo terminava immediatamente con eccezione `0xc0000409` in `Qt6Core.dll` senza scrivere log applicativi.
  - **Causa Radice:** Nuitka posiziona i plugin Qt6 in `PyQt6\Qt6\plugins`, ma senza `qt.conf` o `QT_PLUGIN_PATH`, `Qt6Core.dll` non trovava `platforms\qwindows.dll` all'avvio e invocava `qFatal`.
  - **Soluzione:** Impostato `QT_PLUGIN_PATH` a `PyQt6\Qt6\plugins` prima di `import PyQt6` in `Windows/src/whisper_studio.py` quando compilato, e aggiunto `qt.conf` automatico in `Windows/scripts/build_nuitka.ps1`.
- **BUG-05 (`ModuleNotFoundError: No module named 'av._cyutil'` su Build Nuitka — 2026-11-30 18:55):**
  - **Sintomo:** Avviando la trascrizione su `WhisperStudio.exe` compilato con Nuitka, la UI restava bloccata su *"Caricamento modello in corso: attendere..."* perché il `QThread` terminava con `ModuleNotFoundError: No module named 'av._cyutil'`.
  - **Causa Radice:** Il modulo Cython `av.logging` di PyAV importa dinamicamente `av._cyutil`, non rilevato dall'analisi statica predefinita di Nuitka.
  - **Soluzione:** Aggiunto `--include-package=av` in `Windows/scripts/build_nuitka.ps1` e aggiunto logger globale (`sys.excepthook`, `threading.excepthook`, `faulthandler`) in `Windows/src/whisper_studio.py`.
