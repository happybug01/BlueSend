; Inno Setup script pour l'installateur Windows de BlueSend
; Prérequis : compiler l'application sur un hôte Windows :
;   flutter build windows --release
; Puis compiler cet installateur avec Inno Setup 6 (http://www.jrsoftware.org/isinfo.php)

[Setup]
AppName=BlueSend
AppVersion=0.1.0
AppPublisher=BlueSend
DefaultDirName={autopf}\BlueSend
DefaultGroupName=BlueSend
UninstallDisplayIcon={app}\bluesend.exe
OutputBaseFilename=BlueSend-0.1.0-setup
Compression=lzma2
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs

[Icons]
Name: "{group}\BlueSend"; Filename: "{app}\bluesend.exe"
Name: "{userdesktop}\BlueSend"; Filename: "{app}\bluesend.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "Créer un raccourci sur le bureau"

[Run]
Filename: "{app}\bluesend.exe"; Description: "Lancer BlueSend"; Flags: nowait postinstall skipifsilent
