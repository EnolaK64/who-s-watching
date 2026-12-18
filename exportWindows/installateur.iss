; installateur du jeu
; avant de compiler : exporter le jeu depuis godot (preset "Windows Desktop", embed pck coché)
; puis compiler ce fichier avec inno setup (ctrl+f9)

[Setup]
; identifiant fixe : une réinstallation met à jour la même application
AppId={{8F3C2A71-5B4E-4D2A-9C6F-1E7B3D9A4C55}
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
; ferme le jeu s'il est ouvert pendant l'installation
CloseApplications=yes

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktopicon"; Description: "Créer un raccourci sur le bureau"

[InstallDelete]
; supprime l'ancien .pck des anciennes installations (il est maintenant dans le .exe)
Type: files; Name: "{app}\VIN26-T3-H.pck"

[Files]
; le jeu complet (le .pck est intégré dans le .exe)
; ignoreversion : toujours remplacer l'exe, même si sa version n'a pas changé
Source: "VIN26-T3-H.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\VIN26-T3-H"; Filename: "{app}\VIN26-T3-H.exe"; WorkingDir: "{app}"
Name: "{group}\Désinstaller VIN26-T3-H"; Filename: "{uninstallexe}"
Name: "{autodesktop}\VIN26-T3-H"; Filename: "{app}\VIN26-T3-H.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\VIN26-T3-H.exe"; WorkingDir: "{app}"; Description: "Lancer le jeu"; Flags: nowait postinstall skipifsilent