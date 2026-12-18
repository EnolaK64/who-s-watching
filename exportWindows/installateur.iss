; installateur du jeu
[Setup]
AppName=VIN26-T3-H
AppVersion=1.0
AppPublisher=Equipe VIN26-T3-H
; installé dans C:\Users\<toi>\AppData\Local\Programs\VIN26-T3-H (pas besoin d'être admin)
DefaultDirName={autopf}\VIN26-T3-H
DefaultGroupName=VIN26-T3-H
OutputDir=.
OutputBaseFilename=VIN26-T3-H-Setup
Compression=lzma2
SolidCompression=yes
PrivilegesRequired=lowest

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktopicon"; Description: "Créer un raccourci sur le bureau"

[Files]
; le moteur du jeu
Source: "VIN26-T3-H.exe"; DestDir: "{app}"
; les données du jeu (scènes, scripts, images), doit être à côté du .exe
Source: "VIN26-T3-H.pck"; DestDir: "{app}"

[Icons]
Name: "{group}\VIN26-T3-H"; Filename: "{app}\VIN26-T3-H.exe"; WorkingDir: "{app}"
Name: "{group}\Désinstaller VIN26-T3-H"; Filename: "{uninstallexe}"
Name: "{autodesktop}\VIN26-T3-H"; Filename: "{app}\VIN26-T3-H.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\VIN26-T3-H.exe"; WorkingDir: "{app}"; Description: "Lancer le jeu"; Flags: nowait postinstall skipifsilent