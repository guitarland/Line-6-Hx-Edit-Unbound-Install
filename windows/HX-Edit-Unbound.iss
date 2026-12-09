#define MyAppName "HX Edit Unbound"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "HX Edit Unbound"
#define MyAppExeName "HX-Edit-Unbound.exe"

[Setup]
AppId={{D8D3F4CC-8F35-4E9B-BF5D-7B6E8D9E7C11}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
DisableDirPage=no
AllowNoIcons=no
PrivilegesRequired=lowest
OutputDir=.
OutputBaseFilename=HX-Edit-Unbound-Setup-Inno
Compression=lzma2
SolidCompression=yes
SetupIconFile=HX-Edit-Unbound.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName}
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
french.namtraining=Installer le moteur de conversion NAM (téléchargement Internet, plusieurs centaines de Mo)
english.namtraining=Install NAM conversion engine (Internet download, several hundred MB)

[Tasks]
Name: "desktopicon"; Description: "Créer un raccourci sur le Bureau"; GroupDescription: "Raccourcis supplémentaires:"; Flags: checkedonce
Name: "startmenuicon"; Description: "Créer un raccourci dans le menu Démarrer"; GroupDescription: "Raccourcis supplémentaires:"; Flags: checkedonce
Name: "namtraining"; Description: "{cm:namtraining}"; GroupDescription: "Modules optionnels:"; Flags: unchecked

[Files]
Source: "HX-Edit-Unbound.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "HX-Edit-Unbound.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "start.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "demo-workbench.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "setup.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "install-nam-training.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "src\*"; DestDir: "{app}\src"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: ".venv\*"; DestDir: "{app}\.venv"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\helix-lt-nam\*"; DestDir: "{app}\helix-lt-nam"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\hx-unbound-floor\*"; DestDir: "{app}\hx-unbound-floor"; Excludes: "helix-floor\build\*"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: startmenuicon

[Run]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\install-nam-training.ps1"" -BasePython ""{app}\.venv\Scripts\python.exe"""; Description: "{cm:namtraining}"; Tasks: namtraining; Flags: postinstall
Filename: "{app}\{#MyAppExeName}"; Description: "Démarrer {#MyAppName}"; Flags: nowait postinstall skipifsilent
