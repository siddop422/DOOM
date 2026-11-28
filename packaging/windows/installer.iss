#define MyAppName "DOOM"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "siddop422"
#define MyAppExeName "DOOM.exe"
#ifndef SourceDir
  #define SourceDir "..\..\build\stage"
#endif

[Setup]
AppId={{B85A2D5A-4A5B-4D08-9A30-D00000000001}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\DOOM
DefaultGroupName=DOOM
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\..\release
OutputBaseFilename=DOOM-Setup
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\DOOM.exe
ArchitecturesInstallIn64BitMode=x64
ArchitecturesAllowed=x64

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\DOOM"; Filename: "{app}\DOOM.exe"; WorkingDir: "{app}"
Name: "{group}\DOOM Configuration"; Filename: "{app}\DOOM-Configuration.exe"; WorkingDir: "{app}"
Name: "{autodesktop}\DOOM"; Filename: "{app}\DOOM.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\DOOM.exe"; Description: "Launch DOOM"; Flags: postinstall nowait skipifsilent; WorkingDir: "{app}"
