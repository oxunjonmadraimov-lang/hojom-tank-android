#define MyAppName "HÖJOM TANK"
#define MyAppVersion "1.1.0"
#define MyAppPublisher "HÖJOM TANK"
#define MyAppExeName "Hojom-Tank.exe"

[Setup]
AppId={{A74E24E1-6B83-4D27-9C19-A74E24E16B83}}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\Hojom Tank
DefaultGroupName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
SetupIconFile=windows\icon.ico
OutputDir=dist
OutputBaseFilename=Hojom-Tank-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin

[Tasks]
Name: "desktopicon"; Description: "Ish stolida yorliq yaratish"; GroupDescription: "Qo‘shimcha yorliqlar:"; Flags: checkedonce

[Files]
Source: "dist\Hojom-Tank.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\HÖJOM TANK"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\HÖJOM TANK"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "HÖJOM TANK o‘yinini ishga tushirish"; Flags: postinstall nowait skipifsilent
