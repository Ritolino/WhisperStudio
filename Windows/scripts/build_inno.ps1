param(
    [string]$Version = "3.1.1"
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$WinDir = Split-Path -Parent $ScriptDir
$IssPath = Join-Path $WinDir "installer\WhisperStudio.iss"
$DistDir = Join-Path $WinDir "dist\WhisperStudio"
$OutDir = Join-Path $WinDir "dist"

if (-not (Test-Path (Join-Path $DistDir "WhisperStudio.exe"))) {
    throw "WhisperStudio.exe not found in $DistDir. Run build_nuitka.ps1 first."
}

$Iscc = Get-Command "iscc.exe" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $Iscc) {
    $Candidates = @(
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "${env:ProgramFiles}\Inno Setup 6\ISCC.exe",
        "${env:LOCALAPPDATA}\Programs\Inno Setup 6\ISCC.exe"
    )
    foreach ($c in $Candidates) {
        if (Test-Path $c) { $Iscc = $c; break }
    }
}

if (-not $Iscc) {
    throw "Inno Setup 6 (ISCC.exe) not found. Install via: winget install JRSoftware.InnoSetup"
}

Write-Host "==> Building Inno Setup installer v$Version using $Iscc..."
& $Iscc "/DAppVersion=$Version" "/DSourceDir=$DistDir" "/DOutputDir=$OutDir" $IssPath
if ($LASTEXITCODE -ne 0) { throw "ISCC failed with exit code $LASTEXITCODE" }

$SetupExe = Join-Path $OutDir "WhisperStudio-v$Version-Windows-Setup.exe"
if (-not (Test-Path $SetupExe)) { throw "Expected Setup.exe not found at $SetupExe" }
Write-Host "Installer created: $SetupExe"

$Hash = (Get-FileHash -Path $SetupExe -Algorithm SHA256).Hash.ToLowerInvariant()
$FileName = Split-Path -Leaf $SetupExe
$ShaPath = Join-Path $OutDir "SHA256SUMS.txt"
Set-Content -Path $ShaPath -Value "$Hash  $FileName" -Encoding UTF8
Write-Host "SHA-256 written to: $ShaPath ($Hash)"
