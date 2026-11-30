# Checklist Gratuita Anti-Falso Positivo AV — Release Windows

Questa guida raccoglie i passaggi **100% gratuiti** per evitare falsi positivi comportamentali (es. Kaspersky `PDM:Exploit.Win32.Generic` e avvisi Windows SmartScreen/Defender) sui PC di tutti gli utenti finali, mantenendo `Whisper Studio` completamente **portatile**.

---

## 1. Attivazione Una Tantum: Firma Digitale Authenticode Gratuita (SignPath.io Foundation)

Un eseguibile `.exe` firmato con certificato **Authenticode** riconosciuto elimina quasi totalmente i blocchi euristici di Kaspersky PDM e Windows SmartScreen.

1. Vai su **[SignPath Foundation (Open Source)](https://about.signpath.io/product/open-source)** e richiedi l'account gratuito per il repository **`Ritolino/WhisperStudio`** (licenza MIT).
2. Una volta approvato il progetto su SignPath:
   - Crea l'**Artifact Configuration** (`windows-portable-zip`) per estrarre e firmare `WhisperStudio.exe` dentro `WhisperStudio-Windows-x64.zip`.
   - Crea la **Signing Policy** (`release-signing`) collegata al workflow `.github/workflows/windows-release.yml`.
3. Nel repository GitHub (`Settings → Secrets and variables → Actions`):
   - **Secrets**:
     - `SIGNPATH_API_TOKEN`
     - `SIGNPATH_ORG_ID`
   - **Variables**:
     - `SIGNPATH_ENABLED` = `true`
     - *(opzionali se diversi dai default)* `SIGNPATH_PROJECT_SLUG`, `SIGNPATH_SIGNING_POLICY_SLUG`, `SIGNPATH_ARTIFACT_CONFIG_SLUG`.
4. Da quel momento, ogni tag `v*` (o avvio manuale da Actions) compila e firma automaticamente `WhisperStudio.exe` con timestamp RFC 3161.

---

## 2. Checklist Gratuita per Ogni Nuova Release Pubblica

Dopo aver scaricato `WhisperStudio-Windows-x64.zip` firmato da GitHub Actions/Release:

### A. Verifica preliminare su VirusTotal
1. Vai su **https://www.virustotal.com/** e carica `WhisperStudio.exe` (o verifica l'hash SHA-256).
2. Controlla che nessun motore segnali falsi positivi.

### B. Whitelisting gratuito su Kaspersky (OpenTIP)
1. Vai su **https://opentip.kaspersky.com/**.
2. Carica `WhisperStudio.exe` (o l'archivio `.zip`) per l'analisi.
3. Se compare qualsiasi rilevamento o stato sconosciuto, clicca **Submit to reanalyze** / segnala come **False Positive** indicando che è un'applicazione desktop open-source firmata (`https://github.com/Ritolino/WhisperStudio`).
4. Una volta confermato pulito da Kaspersky Lab, il verdetto viene propagato globalmente tramite **Kaspersky Security Network (KSN)** a tutti gli utenti Kaspersky.

### C. Whitelisting gratuito su Microsoft Defender / SmartScreen (WDSI)
1. Vai su **https://www.microsoft.com/en-us/wdsi/filesubmission**.
2. Accedi con un account Microsoft e seleziona **Software developer**.
3. Carica `WhisperStudio.exe`, seleziona il prodotto **Microsoft Defender SmartScreen** / **Microsoft Defender Antivirus** e indica *Incorrectly detected / False positive* (o richiesta di analisi pre-release).
4. Questo accelera la reputazione SmartScreen per tutti gli utenti Windows 10/11.
