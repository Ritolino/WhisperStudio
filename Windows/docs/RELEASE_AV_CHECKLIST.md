# Checklist Gratuita Anti-Falso Positivo AV — Release Windows

Questa guida raccoglie i passaggi **100% gratuiti** per ridurre i falsi positivi comportamentali (es. Kaspersky `PDM:Exploit.Win32.Generic` e avvisi Windows SmartScreen/Defender) sui binari Windows di `Whisper Studio` (`Setup.exe` / `WhisperStudio.exe`).

---

## Checklist Gratuita per Ogni Nuova Release Pubblica

Dopo aver compilato `WhisperStudio-v*-Windows-Setup.exe` e `WhisperStudio.exe` (via GitHub Actions `.github/workflows/windows-release.yml` con Nuitka + Inno Setup):

### 1. Verifica preliminare su VirusTotal
1. Vai su **https://www.virustotal.com/** e carica `WhisperStudio-v*-Windows-Setup.exe` e/o `WhisperStudio.exe` (o verifica l'hash SHA-256).
2. Controlla quali motori segnalano eventuali falsi positivi.

### 2. Whitelisting gratuito su Kaspersky (OpenTIP)
1. Vai su **https://opentip.kaspersky.com/**.
2. Carica `WhisperStudio-v*-Windows-Setup.exe` / `WhisperStudio.exe` per l'analisi.
3. Se compare qualsiasi rilevamento o stato sconosciuto, clicca **Submit to reanalyze** / segnala come **False Positive** indicando che è un'applicazione desktop open-source (`https://github.com/Ritolino/WhisperStudio`).
4. Una volta confermato pulito da Kaspersky Lab, il verdetto viene propagato globalmente tramite **Kaspersky Security Network (KSN)** a tutti gli utenti Kaspersky.

### 3. Whitelisting gratuito su Microsoft Defender / SmartScreen (WDSI)
1. Vai su **https://www.microsoft.com/en-us/wdsi/filesubmission**.
2. Accedi con un account Microsoft e seleziona **Software developer**.
3. Carica `WhisperStudio-v*-Windows-Setup.exe`, seleziona il prodotto **Microsoft Defender SmartScreen** / **Microsoft Defender Antivirus** e indica *Incorrectly detected / False positive* (o richiesta di analisi pre-release).
4. Questo accelera la reputazione SmartScreen per tutti gli utenti Windows 10/11.
