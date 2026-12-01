# Whisper Studio (Edizione Windows)

[![Piattaforma](https://img.shields.io/badge/Piattaforma-Windows%2010%20%2F%2011%20(64--bit)-blue?logo=windows&logoColor=white)](https://github.com/Ritolino/WhisperStudio)
[![Motore](https://img.shields.io/badge/Motore-NVIDIA%20CUDA%20%2F%20CPU-green?logo=nvidia)](https://developer.nvidia.com/cuda-toolkit)
[![Interfaccia](https://img.shields.io/badge/UI-PyQt6%20Modern%20Dark-purple)](https://riverbankcomputing.com/software/pyqt/)
[![Versione](https://img.shields.io/badge/Versione-v3.1.0-orange)](https://github.com/Ritolino/WhisperStudio/releases/tag/v3.1.0)

Applicazione di trascrizione audio e video standalone e con elaborazione 100% locale per **Windows 10/11**, basata sul motore Faster-Whisper (CTranslate2) con accelerazione GPU NVIDIA CUDA 12 e fallback multithread su CPU Intel/AMD.

---

## ⚡ Caratteristiche Principali
- **Trascrizione 100% Locale e Riservata:** Nessun file audio o testo trascritto viene mai inviato su server o cloud: tutto rimane rigorosamente sul tuo PC (con controllo aggiornamenti facoltativo e non bloccante via API di GitHub).
- **Accelerazione Hardware Ibrida:** Precaricamento automatico delle librerie dinamiche cuBLAS 12 / cuDNN 9 per inferenza GPU in `float16`, con passaggio automatico a CPU multithreading in quantizzazione `INT8` se non è presente una scheda NVIDIA.
- **Zero Allucinazioni & Anti-Ripetizione:** Filtro Silero VAD, `condition_on_previous_text=False`, `repetition_penalty=1.1`, `no_repeat_ngram_size=4`, `hallucination_silence_threshold=2.0` e deduplica dei segmenti brevi consecutivi per trascrizioni più pulite su **Turbo** e **Large-v3**.
- **Installer Dedicato (`Setup.exe`):** Compilato in C nativo con Nuitka (`--standalone`) e impacchettato con Inno Setup — scegli liberamente sia la cartella di installazione sia la cartella dei modelli AI (default `%LOCALAPPDATA%\WhisperStudio\models`, modificabile anche in-app), con disinstallazione 100% pulita.
- **Doppia Esportazione con Protezione Blocco File:** File `.txt` e `.docx` salvati accanto ai file sorgente, con sistema di auto-incremento se il documento è aperto in Word.
- **Gestione Automatica Modelli:** Rileva la GPU e la memoria video (GPU NVIDIA con ≥6 GB VRAM: Large-v3 Standard; altri sistemi: Large-v3 Turbo).
- **Interfaccia Bilingue:** Selettore dinamico **Italiano 🇮🇹** e **Inglese 🇬🇧** con bandiere vettoriali nitide.
- **Denominazione Intelligente dei File:** Preserva intatti i titoli personalizzati (es. `EGI 12 novembre.m4a` ➔ `Trascrizione EGI 12 novembre.docx`) e pulisce automaticamente i nomi generici dei registratori vocali.

---

## 🚀 Esecuzione da Codice Sorgente
```powershell
python -m pip install -r requirements.txt
python src/whisper_studio.py
```

## 📦 Compilazione Eseguibile Standalone & Installer
```powershell
.\scripts\build_nuitka.ps1 -Compiler msvc -Version 3.1.0
.\scripts\build_inno.ps1 -Version 3.1.0
```
L'app compilata e `WhisperStudio-v3.1.0-Windows-Setup.exe` saranno generati in `Windows/dist/`.
