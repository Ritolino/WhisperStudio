#ifndef AppVersion
  #define AppVersion "3.1.0"
#endif
#ifndef SourceDir
  #define SourceDir "..\dist\WhisperStudio"
#endif
#ifndef OutputDir
  #define OutputDir "..\dist"
#endif

[Setup]
AppId={{7D8A3C4E-9F12-4A6B-8C21-5E9D3B4A1001}
AppName=Whisper Studio
AppVersion={#AppVersion}
AppVerName=Whisper Studio v{#AppVersion}
AppPublisher=Ritolino
AppPublisherURL=https://github.com/Ritolino/WhisperStudio
AppSupportURL=https://github.com/Ritolino/WhisperStudio/issues
AppUpdatesURL=https://github.com/Ritolino/WhisperStudio/releases
DefaultDirName={autopf}\Whisper Studio
DefaultGroupName=Whisper Studio
AllowNoIcons=yes
LicenseFile=..\..\LICENSE
OutputDir={#OutputDir}
OutputBaseFilename=WhisperStudio-v{#AppVersion}-Windows-Setup
SetupIconFile=..\resources\wispr.ico
UninstallDisplayIcon={app}\WhisperStudio.exe
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
CloseApplications=yes
RestartApplications=no
VersionInfoVersion={#AppVersion}.0
VersionInfoCompany=Ritolino
VersionInfoProductName=Whisper Studio
VersionInfoProductVersion={#AppVersion}.0
VersionInfoDescription=Whisper Studio — Offline Audio & Video Transcription
VersionInfoCopyright=Copyright (c) Ritolino — MIT License

[Languages]
Name: "italian"; MessagesFile: "compiler:Languages\Italian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
; Clean up legacy PyInstaller _internal directory if upgrading in-place over an old portable folder
Type: filesandordirs; Name: "{app}\_internal"

[Icons]
Name: "{group}\Whisper Studio"; Filename: "{app}\WhisperStudio.exe"; IconFilename: "{app}\resources\wispr.ico"
Name: "{group}\{cm:UninstallProgram,Whisper Studio}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Whisper Studio"; Filename: "{app}\WhisperStudio.exe"; IconFilename: "{app}\resources\wispr.ico"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\WhisperStudio\WhisperStudioWindows"; ValueType: string; ValueName: "models_dir"; ValueData: "{code:GetModelsDir}"; Flags: uninsdeletekey

[Run]
Filename: "{app}\WhisperStudio.exe"; Description: "{cm:LaunchProgram,Whisper Studio}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{app}"
Type: filesandordirs; Name: "{localappdata}\WhisperStudio"

[Code]
var
  ModelsDirPage: TInputDirWizardPage;

procedure InitializeWizard;
var
  TitleText, SubTitleText, DescText: string;
  ExistingModelsDir: string;
begin
  if ActiveLanguage = 'italian' then
  begin
    TitleText := 'Cartella Modelli AI';
    SubTitleText := 'Scegli dove salvare i modelli di trascrizione Whisper.';
    DescText := 'I modelli AI (Large-v3 / Turbo) occupano circa 1,5 - 3 GB ciascuno. Puoi lasciarli nella cartella predefinita o scegliere un altro disco/cartella (modificabile anche in seguito dalle Impostazioni dell''app).';
  end
  else
  begin
    TitleText := 'AI Models Folder';
    SubTitleText := 'Choose where to store Whisper transcription models.';
    DescText := 'AI models (Large-v3 / Turbo) take about 1.5 - 3 GB each. You can keep the default folder or choose another drive/folder (also changeable later from the app Settings).';
  end;

  ModelsDirPage := CreateInputDirPage(wpSelectDir, TitleText, SubTitleText, DescText, False, '');
  ModelsDirPage.Add('');

  if RegQueryStringValue(HKCU, 'Software\WhisperStudio\WhisperStudioWindows', 'models_dir', ExistingModelsDir) and (ExistingModelsDir <> '') then
    ModelsDirPage.Values[0] := ExistingModelsDir
  else
    ModelsDirPage.Values[0] := ExpandConstant('{localappdata}\WhisperStudio\models');
end;

function GetModelsDir(Param: string): string;
begin
  Result := ModelsDirPage.Values[0];
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  CustomModelsDir: string;
begin
  if CurUninstallStep = usUninstall then
  begin
    if RegQueryStringValue(HKCU, 'Software\WhisperStudio\WhisperStudioWindows', 'models_dir', CustomModelsDir) then
    begin
      if (CustomModelsDir <> '') and DirExists(CustomModelsDir) then
        DelTree(CustomModelsDir, True, True, True);
    end;
  end
  else if CurUninstallStep = usPostUninstall then
  begin
    RegDeleteKeyIncludingSubkeys(HKCU, 'Software\WhisperStudio');
  end;
end;
