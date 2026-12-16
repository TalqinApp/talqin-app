; The Windows installer (Inno Setup 6), for the folder Flutter built: tool/windows/build.ps1 makes it.
; For the user alone, with no administrator's password; a newer version installs over the one there, and what the
; reader has (%APPDATA%\TalqinApp) stays, after an uninstall too.
; (saved as UTF-8 with its mark: the Arabic name)
#define Name "Talqin - تلقين"
#ifndef Version
  #error Version: ISCC /DVersion=1.5.0
#endif

[Setup]
AppId={{6E0B8F1C-3B0E-4B53-9F0A-6C7D1B2E9A45}
AppName={#Name}
AppVersion={#Version}
AppPublisher=TalqinApp
AppPublisherURL=https://talqin.app
AppSupportURL=https://github.com/TalqinApp/talqin-app
DefaultDirName={autopf}\Talqin
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
; Talqin open: a page offers to close it (no AppMutex: its message opened behind Talqin's window)
CloseApplications=yes
RestartApplications=no
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\Talqin.exe
UninstallDisplayName={#Name}
OutputDir=..\..\build\windows
OutputBaseFilename=Talqin-Setup-{#Version}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "ar"; MessagesFile: "compiler:Languages\Arabic.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[InstallDelete]
; an older version's files, so none stays that the new one no longer has
Type: filesandordirs; Name: "{app}\data"
Type: files; Name: "{app}\*.dll"

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\LICENSE"; DestDir: "{app}"; DestName: "LICENSE.txt"; Flags: ignoreversion
Source: "..\..\NOTICE"; DestDir: "{app}"; DestName: "NOTICE.txt"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#Name}"; Filename: "{app}\Talqin.exe"; AppUserModelID: "TalqinApp.Talqin"
Name: "{autodesktop}\{#Name}"; Filename: "{app}\Talqin.exe"; AppUserModelID: "TalqinApp.Talqin"; Tasks: desktopicon

[Registry]
; written by the app itself (windows/runner/notices.cpp): taken away with it
Root: HKCU; Subkey: "Software\Classes\AppUserModelId\TalqinApp.Talqin"; Flags: dontcreatekey uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\CLSID\{{7c1f5a3e-52d4-4c0e-9d0b-3a6e8f21b7c4}"; Flags: dontcreatekey uninsdeletekey

[Run]
Filename: "{app}\Talqin.exe"; Description: "{cm:LaunchProgram,{#Name}}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; closes Talqin if it is open, and cancels the reminders it planned (windows/runner/main.cpp)
Filename: "{app}\Talqin.exe"; Parameters: "--forget"; RunOnceId: "forget"
