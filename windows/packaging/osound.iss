; =============================================================================
; Osound installer for Windows (Inno Setup 6).
;
; Built by the CI workflow:
;   iscc /DAppVersion=2.0.0 /DBuildDir=<Release folder> /DOutDir=<dist> osound.iss
;
; Installs for the current user only (no administrator rights needed), in
; %LOCALAPPDATA%\Programs\Osound; Windows lists it in Apps, with an
; uninstaller. Installing a newer version over an older one keeps the
; library and settings (they live in %APPDATA%\On55db\Osound, not here).
; =============================================================================

#ifndef AppVersion
  #error AppVersion is required (/DAppVersion=x.y.z)
#endif

[Setup]
; Never change AppId: Windows uses it to recognize Osound across versions.
AppId={{5D04BC54-2289-4978-B5A6-65B7AEEDE3C3}
AppName=Osound
AppVersion={#AppVersion}
AppVerName=Osound {#AppVersion}
AppPublisher=On55db
AppPublisherURL=https://github.com/On55db-F/Osound
AppSupportURL=https://github.com/On55db-F/Osound/issues
AppUpdatesURL=https://github.com/On55db-F/Osound/releases
DefaultDirName={autopf}\Osound
DefaultGroupName=Osound
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir={#OutDir}
OutputBaseFilename=osound-v{#AppVersion}-windows-setup
SetupIconFile=..\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\osound.exe
UninstallDisplayName=Osound
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; Closes a running Osound before replacing its files.
CloseApplications=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "german"; MessagesFile: "compiler:Languages\German.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Osound"; Filename: "{app}\osound.exe"
Name: "{autodesktop}\Osound"; Filename: "{app}\osound.exe"; Tasks: desktopicon

[UninstallDelete]
; Like on phones, uninstalling removes what Osound stored (library and
; settings). Updating installs over it and keeps everything.
Type: filesandordirs; Name: "{userappdata}\On55db\Osound"

[Run]
Filename: "{app}\osound.exe"; Description: "{cm:LaunchProgram,Osound}"; Flags: nowait postinstall skipifsilent
