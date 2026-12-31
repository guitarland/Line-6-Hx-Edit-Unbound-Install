#define MyAppName "HX Edit Unbound"
#define MyAppVersion "1.2"
#define MyAppPublisher "HX Edit Unbound"
#define MyAppExeName "HX-Edit-Unbound.exe"
#ifndef PythonBase
	#error Build with build-inno.ps1 to supply a portable Python runtime.
#endif
#ifndef PythonSitePackages
	#error Build with build-inno.ps1 to supply the Python dependencies.
#endif
#ifndef LauncherPath
	#error Build with build-inno.ps1 to supply the launcher.
#endif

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
french.desktopicon=Créer un raccourci sur le Bureau
english.desktopicon=Create a desktop shortcut
french.startmenuicon=Créer un raccourci dans le menu Démarrer
english.startmenuicon=Create a Start Menu shortcut
french.shortcutsgroup=Raccourcis supplémentaires:
english.shortcutsgroup=Additional shortcuts:
french.optionalgroup=Modules optionnels:
english.optionalgroup=Optional modules:
french.launchapp=Démarrer {#MyAppName}
english.launchapp=Launch {#MyAppName}
french.installmanual=Installer le manuel utilisateur (PDF anglais)
english.installmanual=Install User Manual (English PDF)
french.openmanual=Ouvrir le manuel utilisateur (EN)
english.openmanual=Open User Manual (EN)

[Tasks]
Name: "desktopicon"; Description: "{cm:desktopicon}"; GroupDescription: "{cm:shortcutsgroup}"; Flags: checkedonce
Name: "startmenuicon"; Description: "{cm:startmenuicon}"; GroupDescription: "{cm:shortcutsgroup}"; Flags: checkedonce
Name: "installmanual"; Description: "{cm:installmanual}"; GroupDescription: "{cm:optionalgroup}"; Flags: checkedonce
Name: "namtraining"; Description: "{cm:namtraining}"; GroupDescription: "{cm:optionalgroup}"; Flags: unchecked

[Files]
Source: "{#LauncherPath}"; DestDir: "{app}"; DestName: "{#MyAppExeName}"; Flags: ignoreversion
Source: "HX-Edit-Unbound.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "start.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "demo-workbench.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "setup.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "install-nam-training.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "requirements-train.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "requirements-dev.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "docs\guide\HX-Edit-Unbound-Manual-EN.pdf"; DestDir: "{app}\docs"; Tasks: installmanual; Flags: ignoreversion
Source: "src\*"; DestDir: "{app}\src"; Excludes: "__pycache__\*,build\*,*-old"; Flags: ignoreversion recursesubdirs createallsubdirs
; Copy the base interpreter and libraries, never the developer .venv (whose pyvenv.cfg/python launcher
; embeds the build machine Python path). This runtime runs from {app}\runtime after relocation.
Source: "{#PythonBase}\python*.exe"; DestDir: "{app}\runtime"; Flags: ignoreversion
Source: "{#PythonBase}\*.dll"; DestDir: "{app}\runtime"; Flags: ignoreversion
Source: "{#PythonBase}\LICENSE.txt"; DestDir: "{app}\runtime"; Flags: ignoreversion
Source: "{#PythonBase}\DLLs\*"; DestDir: "{app}\runtime\DLLs"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#PythonBase}\Lib\*"; DestDir: "{app}\runtime\Lib"; Excludes: "site-packages\*,__pycache__\*,test\*"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#PythonBase}\tcl\*"; DestDir: "{app}\runtime\tcl"; Excludes: "*.lib,*.sh,nmake\*"; Flags: ignoreversion recursesubdirs createallsubdirs skipifsourcedoesntexist
Source: "{#PythonSitePackages}\*"; DestDir: "{app}\runtime\Lib\site-packages"; Excludes: "__pycache__\*,*.pyc"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\helix-lt-nam\*"; DestDir: "{app}\helix-lt-nam"; Excludes: ".git\*,__pycache__\*"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\hx-unbound-floor\*"; DestDir: "{app}\hx-unbound-floor"; Excludes: ".git\*,__pycache__\*,helix-floor\build\*"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\HX-Edit-Unbound.ico"; Tasks: desktopicon
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\HX-Edit-Unbound.ico"; Tasks: startmenuicon
Name: "{autoprograms}\{#MyAppName} - User Manual (EN)"; Filename: "{app}\docs\HX-Edit-Unbound-Manual-EN.pdf"; Tasks: startmenuicon and installmanual

[Run]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{app}\install-nam-training.ps1"" -BasePython ""{app}\runtime\python.exe"""; Description: "{cm:namtraining}"; Tasks: namtraining; Flags: postinstall
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:launchapp}"; Flags: shellexec nowait postinstall skipifsilent
Filename: "{app}\docs\HX-Edit-Unbound-Manual-EN.pdf"; Description: "{cm:openmanual}"; Tasks: installmanual; Flags: shellexec nowait postinstall skipifsilent unchecked
