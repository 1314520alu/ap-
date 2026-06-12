#define MyAppName "AP Copter Analyzer"
#define MyAppVersion "0.1.0"
#define MyAppPublisher "Chenlu"
#define MyAppExeName "launch.bat"

[Setup]
AppId={{0F8B70A4-9AC7-4C17-8B6B-C9142F5D6F01}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\APCopterAnalyzer
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\scripts\launch.bat
OutputDir=output
OutputBaseFilename=APCopterAnalyzer-Setup
Compression=lzma
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "..\..\backend\*"; DestDir: "{app}\app\backend"; Flags: recursesubdirs ignoreversion
Source: "install.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "scripts\launch.bat"; DestDir: "{app}\scripts"; Flags: ignoreversion
Source: "scripts\launch.ps1"; DestDir: "{app}\scripts"; Flags: ignoreversion
Source: "scripts\init_env.bat"; DestDir: "{app}\scripts"; Flags: ignoreversion
Source: "scripts\check_runtime.ps1"; DestDir: "{app}\scripts"; Flags: ignoreversion

[Dirs]
Name: "{app}\runtime"
Name: "{app}\logs"
Name: "{app}\data"

[Icons]
Name: "{autodesktop}\AP Copter Analyzer"; Filename: "{app}\scripts\launch.bat"; WorkingDir: "{app}\scripts"
Name: "{group}\AP Copter Analyzer"; Filename: "{app}\scripts\launch.bat"; WorkingDir: "{app}\scripts"

[Run]
Filename: "powershell.exe"; Parameters: "-ExecutionPolicy Bypass -File ""{app}\install.ps1"" -InstallDir ""{app}"""; Flags: runhidden waituntilterminated

[UninstallDelete]
Type: filesandordirs; Name: "{app}\app"
Type: filesandordirs; Name: "{app}\runtime"
Type: filesandordirs; Name: "{app}\scripts"
