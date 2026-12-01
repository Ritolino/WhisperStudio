param(
    [ValidateSet("mingw64", "msvc")]
    [string]$Compiler = "mingw64",
    [string]$Version = "3.1.0",
    [string]$PythonExe = ""
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$WinDir = Split-Path -Parent $ScriptDir
$SrcFile = Join-Path $WinDir "src\whisper_studio.py"
$ResDir = Join-Path $WinDir "resources"
$IconFile = Join-Path $ResDir "wispr.ico"
$OutRoot = Join-Path $WinDir "dist"
$DistName = "whisper_studio.dist"
$FinalDir = Join-Path $OutRoot "WhisperStudio"

if (-not $PythonExe) {
    $VenvPy = Join-Path $WinDir ".venv\Scripts\python.exe"
    if (Test-Path $VenvPy) {
        $PythonExe = $VenvPy
    } else {
        $PythonExe = "python"
    }
}

Write-Host "==> [1/4] Verifying Python syntax..."
& $PythonExe -m py_compile $SrcFile

if (Test-Path $FinalDir) { Remove-Item -Path $FinalDir -Recurse -Force }
$RawDist = Join-Path $OutRoot $DistName
if (Test-Path $RawDist) { Remove-Item -Path $RawDist -Recurse -Force }
New-Item -ItemType Directory -Path $OutRoot -Force | Out-Null

$CompilerFlag = if ($Compiler -eq "msvc") { "--msvc=latest" } else { "--mingw64" }
$PeVersion = "$Version.0"

Write-Host "==> [2/4] Compiling WhisperStudio.exe with Nuitka ($Compiler, v$PeVersion)..."
$NuitkaArgs = @(
    "-m", "nuitka",
    "--standalone",
    $CompilerFlag,
    "--assume-yes-for-downloads",
    "--windows-console-mode=disable",
    "--enable-plugin=pyqt6",
    "--include-package=av",
    "--include-package-data=faster_whisper",
    "--include-package-data=docx",
    "--include-data-dir=$ResDir=resources",
    "--nofollow-import-to=tkinter",
    "--nofollow-import-to=customtkinter",
    "--nofollow-import-to=tkinterdnd2",
    "--windows-icon-from-ico=$IconFile",
    "--company-name=Ritolino",
    "--product-name=Whisper Studio",
    "--file-version=$PeVersion",
    "--product-version=$PeVersion",
    "--file-description=Whisper Studio - Offline Audio & Video Transcription",
    "--copyright=Copyright (c) Ritolino - MIT License",
    "--output-filename=WhisperStudio.exe",
    "--output-dir=$OutRoot",
    $SrcFile
)

& $PythonExe @NuitkaArgs
if ($LASTEXITCODE -ne 0) { throw "Nuitka compilation failed with exit code $LASTEXITCODE" }

if (-not (Test-Path $RawDist)) {
    throw "Expected Nuitka output directory not found: $RawDist"
}
Move-Item -Path $RawDist -Destination $FinalDir -Force

Write-Host "==> [3/4] Collecting and deduplicating NVIDIA CUDA 12 / cuDNN 9 DLLs..."
$SiteDirs = & $PythonExe -c "import site, sysconfig; dirs = list(site.getsitepackages()); p = sysconfig.get_paths().get('purelib'); dirs.append(p) if p and p not in dirs else None; print('\n'.join(dirs))"
if ($LASTEXITCODE -ne 0) { throw "Failed to query Python site-packages" }

$SeenDlls = @{}
Get-ChildItem -Path $FinalDir -Filter "*.dll" -File | ForEach-Object {
    $SeenDlls[$_.Name.ToLowerInvariant()] = $true
}

$CopiedCount = 0
foreach ($Sp in ($SiteDirs -split "`r?`n")) {
    if (-not $Sp) { continue }
    foreach ($Sub in @("cublas", "cudnn", "cuda_nvrtc")) {
        $CudaBin = Join-Path $Sp "nvidia\$Sub\bin"
        if (Test-Path $CudaBin) {
            Get-ChildItem -Path $CudaBin -Filter "*.dll" -File | ForEach-Object {
                $Key = $_.Name.ToLowerInvariant()
                if (-not $SeenDlls.ContainsKey($Key)) {
                    Copy-Item -Path $_.FullName -Destination (Join-Path $FinalDir $_.Name) -Force
                    $SeenDlls[$Key] = $true
                    $CopiedCount++
                }
            }
        }
    }
}
Write-Host "Copied $CopiedCount CUDA/cuDNN DLLs into $FinalDir"

# Ensure qt.conf exists so Qt6 always resolves PyQt6\Qt6\plugins
$QtConfPath = Join-Path $FinalDir "qt.conf"
if (-not (Test-Path $QtConfPath) -and (Test-Path (Join-Path $FinalDir "PyQt6\Qt6\plugins"))) {
    "[Paths]`r`nPlugins = PyQt6/Qt6/plugins`r`n" | Set-Content -Path $QtConfPath -Encoding ASCII
}

Write-Host "==> [4/4] Verifying PE VersionInfo on WhisperStudio.exe..."
$ExePath = Join-Path $FinalDir "WhisperStudio.exe"
if (-not (Test-Path $ExePath)) { throw "WhisperStudio.exe missing at $ExePath" }
(Get-Item $ExePath).VersionInfo | Format-List CompanyName, ProductName, FileVersion, ProductVersion, FileDescription, LegalCopyright
Write-Host "Build ready: $FinalDir"
