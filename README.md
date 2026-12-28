# Who's Watching ?

**Un jeu sérieux sur la radicalisation en ligne : tu incarnes un streamer, et chacun de tes choix façonne ta communauté.**

Projet T3 « Streamer politique » — IUT Robert Schuman, Université de Strasbourg — réalisé par l'équipe **MeiMei Std.** (dépôt `VIN26-T3-H`).

![Écran d'accueil](docs/captures/accueil.png)

---

## Sommaire

- [Présentation](#présentation)
- [Captures d'écran](#captures-décran)
- [Téléchargement](#téléchargement)
- [Installation et lancement](#installation-et-lancement)
- [Documentation](#documentation)
- [Poursuivre le développement](#poursuivre-le-développement)
- [Équipe](#équipe)

---

## Présentation

Tu es un streamer qui veut faire grandir sa chaîne. La partie dure **7 jours**, et chaque jour tu as **8 heures** à répartir entre :

- **lancer un stream** : tu choisis un sujet qui **radicalise**, **sensibilise** ou reste **neutre** ;
- **répondre à tes viewers** en message privé, et aux **propositions de partenariat** reçues par mail ;
- **suivre des formations** (avec un quiz à la fin) qui te donnent des compétences.

Tu ne peux pas tout faire : **chaque action coûte du temps**, c'est à toi de choisir. Tes choix s'accumulent : plus ta chaîne grandit, plus chaque stream a d'impact. Radicaliser rapporte vite de l'argent, mais la plateforme cache les chaînes radicales et leur croissance ralentit.

**Le but pédagogique** : comprendre de l'intérieur les mécanismes de manipulation utilisés en ligne (bouc émissaire, complotisme, isolement, algorithmes, chambres d'écho…) et apprendre les bons réflexes pour s'en protéger (signalement Pharos, modération, prébunking, contre-discours…).

Le détail du jeu (objectifs pédagogiques, genre, actions du joueur, informations affichées) est dans **[Description.md](Description.md)**.

---

## Captures d'écran

| Écran d'accueil | Le bureau du streamer |
|---|---|
| ![Écran d'accueil](docs/captures/accueil.png) | ![Bureau](docs/captures/bureau.png) |

| Choix du sujet de stream | Formation et quiz |
|---|---|
| ![Choix du stream](docs/captures/stream.png) | ![Formation](docs/captures/formation.png) |

---

## Téléchargement

Tous les fichiers sont sur la **[page des releases](https://github.com/EnolaK64/who-s-watching/releases/latest)**, dans la partie *Assets* de la dernière version.

| Système | Fichier | Type |
|---|---|---|
| **Windows** (10 / 11, 64 bits) | [`VIN26-T3-H-Windows-Setup.exe`](https://github.com/EnolaK64/who-s-watching/releases/latest/download/VIN26-T3-H-Windows-Setup.exe) | installateur (recommandé) |
| **Windows** (10 / 11, 64 bits) | [`VIN26-T3-H.exe`](https://github.com/EnolaK64/who-s-watching/releases/latest/download/VIN26-T3-H.exe) | exécutable seul, sans installation |
| **Linux** (Debian, Ubuntu, Mint…, 64 bits) | [`VIN26-T3-H.deb`](https://github.com/EnolaK64/who-s-watching/releases/latest/download/VIN26-T3-H.deb) | paquet à installer (distributions basées sur Debian uniquement) |
| **Linux** (toutes distributions, 64 bits) | [`VIN26-T3-H.x86_64`](https://github.com/EnolaK64/who-s-watching/releases/latest/download/VIN26-T3-H.x86_64) | exécutable seul, sans installation |

Le code source est dans ce dépôt.

---

## Installation et lancement

### Windows (installateur)

1. Télécharger **`VIN26-T3-H-Windows-Setup.exe`** depuis la [page des releases](https://github.com/EnolaK64/who-s-watching/releases/latest).
2. Double-cliquer dessus.
   - Si Windows affiche « Windows a protégé votre PC » : cliquer sur **Informations complémentaires** puis **Exécuter quand même** (l'application n'est pas signée, c'est normal pour un projet étudiant).
3. Suivre l'installation (pas besoin de droits administrateur). Le jeu est installé dans `C:\Users\<toi>\AppData\Local\Programs\VIN26-T3-H`.
4. Lancer le jeu depuis le **menu Démarrer** ou le **raccourci sur le bureau**.

**Désinstaller** : Paramètres → Applications → VIN26-T3-H → Désinstaller.

### Windows (exécutable seul, sans installation)

1. Télécharger **`VIN26-T3-H.exe`** depuis la [page des releases](https://github.com/EnolaK64/who-s-watching/releases/latest).
2. Le placer où tu veux (bureau, clé USB…) et double-cliquer dessus.
   - Si Windows affiche « Windows a protégé votre PC » : **Informations complémentaires** puis **Exécuter quand même**.

Rien n'est installé : pour supprimer le jeu, il suffit de supprimer le fichier.

### Linux (paquet .deb, Debian / Ubuntu / Mint…)

Ce paquet ne fonctionne que sur les distributions basées sur Debian. Pour les autres, utiliser l'exécutable seul (section suivante).

1. Télécharger **`VIN26-T3-H.deb`** depuis la [page des releases](https://github.com/EnolaK64/who-s-watching/releases/latest).
2. Installer le paquet :
   ```bash
   sudo apt install ./VIN26-T3-H.deb
   ```
3. Lancer **Who's Watching** depuis le menu des applications (catégorie Jeux), ou en terminal :
   ```bash
   /opt/monjeu/whosWatching.x86_64
   ```

**Désinstaller** : `sudo apt remove whoswatching`

### Linux (exécutable seul, toutes distributions)

1. Télécharger **`VIN26-T3-H.x86_64`** depuis la [page des releases](https://github.com/EnolaK64/who-s-watching/releases/latest).
2. Le rendre exécutable puis le lancer :
   ```bash
   chmod +x VIN26-T3-H.x86_64
   ./VIN26-T3-H.x86_64
   ```
   (ou clic droit → Propriétés → cocher « Autoriser l'exécution », puis double-clic)

Rien n'est installé : pour supprimer le jeu, il suffit de supprimer le fichier.

### Depuis les sources (pour développer)

**Prérequis** : [Godot Engine 4.7](https://godotengine.org/download) (version standard, pas besoin de .NET) et Git.

1. Cloner le dépôt :
   ```bash
   git clone https://github.com/EnolaK64/who-s-watching.git
   ```
2. Ouvrir Godot, cliquer sur **Importer**, puis sélectionner `vin-26-t-3-h/project.godot`.
3. Appuyer sur **F5** (ou ▶) pour lancer le jeu.

### Commandes en jeu

| Action | Commande |
|---|---|
| Ouvrir une application du bureau | clic sur son icône |
| Revenir au bureau | icône ordinateur de la barre des tâches |
| Menu pause (reprendre, recommencer, couper le son, quitter) | **Échap** ou bouton pause |

---

## Documentation

| Document | Contenu |
|---|---|
| [Description.md](Description.md) | objectifs pédagogiques, genre du jeu, actions du joueur, informations renvoyées au joueur |
| [mécaniques de jeu.md](./mécaniques%20de%20jeu.md) | règles détaillées des mécaniques (communauté, jauge, formations, sujets de stream) |
| [tutoGodot.md](tutoGodot.md) | mémo GDScript et **conventions de code** de l'équipe |
| [roles.md](roles.md) | répartition des tâches et des classes |
| [Diagramme de classes](class-diagram.png) · [UML adapté à Godot](uml-godot.png) | architecture du code |
| [Planning (Gantt)](gantt.png) | planning du projet |
| [Matrice de criticité des risques](MatriceDeCriticiteDeRisque.drawio.png) | analyse des risques |

---

## Poursuivre le développement

### Technologies utilisées

| Outil | Rôle |
|---|---|
| **Godot Engine 4.7** | moteur du jeu |
| **GDScript** | langage du code (`scripts/`) |
| **JSON** | tout le contenu du jeu (sujets, messages, formations, quiz) |
| **Inno Setup** | installateur Windows (`exportWindows/installateur.iss`) |
| **dpkg-deb** | paquet Linux (`exportLinux/`) |
| **PlantUML** | diagrammes (`*.puml`) |
| **Git + GitLab** | versions et collaboration |

### Structure du projet

```
vin26-t3-h/
├── vin-26-t-3-h/                  projet Godot
│   ├── project.godot
│   ├── export_presets.cfg         configurations d'export Windows et Linux
│   ├── content/                   données du jeu (JSON), images, musique
│   ├── scenes/                    scènes Godot (.tscn) : bureau, stream, messagerie, formation, menus…
│   └── scripts/
│       ├── GameController.gd      boucle du jeu : jours, temps, actions, fin de partie
│       └── classes/               logique du jeu
│           └── graphics/          scripts des scènes (interface)
├── exportWindows/                 script de l'installateur Windows (l'export n'est pas commité)
├── exportLinux/                   arborescence du paquet .deb
├── docs/captures/                 captures d'écran du README
└── *.md, *.puml, *.png            documentation et diagrammes
```

### Les classes principales

| Classe | Rôle |
|---|---|
| `GameController` | démarre et termine les journées, vérifie le temps, lance les actions |
| `Player` | temps, argent, compétences (et leurs bonus) |
| `Community` | abonnés : neutres, sensibilisés, radicalisés, portée de la chaîne |
| `Action` | classe abstraite d'une action (temps, argent) |
| `Stream` / `StreamResult` | un sujet de stream et ce qu'il rapporte |
| `Message` / `Response` | un message privé ou un mail, et les réponses possibles |
| `Training` / `Skill` / `Quiz` / `Question` | une formation, la compétence qu'elle donne, son quiz |
| `FileLoader` | lit les fichiers JSON de `content/` |
| `FactoryScene` (autoload `SceneLoader`) | crée et ouvre les scènes |
| `FullLog` / `LogData` | données du journal (bilan de chaque jour) |

### Ajouter du contenu (sans toucher au code)

Tout le contenu est dans `vin-26-t-3-h/content/` :

| Pour ajouter… | Fichier | Ce qu'il faut savoir |
|---|---|---|
| une manche de stream | `stream_subjects.json` | une manche = un `id` + 9 sujets (3 orientations `RADICALIZE` / `NEUTRAL` / `SENSITIZE` × 3 types `IMPACT` / `FOLLOWERS` / `MONEY`). Le stream n°1 utilise l'`id` 1, etc. |
| un message de viewer | `messages_viewers.json` | un texte + 3 réponses. `impact` : `1` radicalise 1 % des abonnés, `-1` sensibilise 1 %, `0` neutre. `feedback` s'affiche après la réponse. |
| une proposition de partenariat | `messages_parties_*.json` | même format, `moneyEarned` = somme gagnée en acceptant |
| une formation | `formations_radicalisation.json` / `formations_sensibilisation.json` | `cost`, `duration`, `explanation` (le cours), `streamTip`, `source`, `skill` (`effect`, `bonus`, `timeReduction`) et `quiz` |
| des messages du chat en live | `stream_chat.json` | pseudos, messages et dons par orientation |

Les effets possibles d'une compétence sont dans `scripts/classes/Enums.gd` (`SkillEffect`).

### Régler l'équilibrage

Les valeurs principales sont des constantes en haut des fichiers :

| Constante | Fichier | Rôle |
|---|---|---|
| `MAX_DAYS`, `HOURS_PER_DAY` | `GameController.gd` | durée de la partie |
| `NO_STREAM_DECAY` | `GameController.gd` | abonnés perdus sans stream dans la journée |
| `NIGHT_EFFECT_FACTOR` | `GameController.gd` | force des compétences qui agissent chaque soir |
| `REACH_PER_FOLLOWERS_STREAM` | `Stream.gd` | portée gagnée par stream « Abonnés » |
| `RADICAL_VISIBILITY_PENALTY` | `Stream.gd` | ralentissement des chaînes radicales |
| `MIN_TIME_MULTIPLIER` | `Player.gd` | gain de temps maximum des formations |

### Conventions et organisation Git

- Conventions de code : voir [tutoGodot.md](tutoGodot.md) (classes en `PascalCase`, méthodes et variables en `camelCase`, attributs préfixés `m_`, constantes en `MAJUSCULES`).
- Une branche par fonctionnalité, fusionnée dans `dev`, puis dans `main` pour une version.

### Créer une nouvelle version

**Windows**
1. Dans Godot : **Projet → Exporter → Windows Desktop → Exporter le projet** (crée `exportWindows/VIN26-T3-H.exe`).
2. Ouvrir `exportWindows/installateur.iss` avec [Inno Setup](https://jrsoftware.org/isinfo.php) et cliquer sur **Compile** : on obtient `VIN26-T3-H-Setup.exe`.

**Linux**
1. Dans Godot : **Projet → Exporter → Linux → Exporter le projet** (crée `exportLinux/opt/monjeu/whosWatching.x86_64`).
2. Construire le paquet :
   ```bash
   dpkg-deb --build exportLinux VIN26-T3-H.deb
   ```

Envoyer ensuite les fichiers dans le **Package Registry** sous les noms `VIN26-T3-H-Windows-Setup.exe`, `VIN26-T3-H.exe`, `VIN26-T3-H.deb` et `VIN26-T3-H.x86_64`, puis les ajouter comme liens dans une nouvelle **release** GitLab (*Release assets → Add another link*). Ces fichiers sont ignorés par git (`.gitignore`) : ils ne doivent pas être commités.

---

## Équipe

| Membre | Rôle principal |
|---|---|
| **Alyxiane SAIPHOU** | logique du jeu, stream, contenu des messages et des formations |
| **Kevin VASILESCU** | base de code, menus de départ et de fin, paquet Linux |
| **Khosgerel CHULUUNKHUU** | formations et quiz, journal |
| **Mohamed BIBIT** | messagerie, menu pause, équilibrage, installateur Windows |

Le détail est dans [roles.md](roles.md).
