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

| Système | Fichier | Lien |
|---|---|---|
| **Windows** (10 / 11, 64 bits) | `VIN26-T3-H-Setup.exe` (installateur) | [Page des releases](https://git.unistra.fr/meimei-std/vin26-t3-h/-/releases) |
| **Linux** (Debian, Ubuntu…, 64 bits) | `whoswatching.deb` (paquet) | [Page des releases](https://git.unistra.fr/meimei-std/vin26-t3-h/-/releases) |
| **Code source** | — | [Dépôt GitLab](https://git.unistra.fr/meimei-std/vin26-t3-h) |

---

## Installation et lancement

### Windows (installateur)

1. Télécharger **`VIN26-T3-H-Setup.exe`** depuis la [page des releases](https://git.unistra.fr/meimei-std/vin26-t3-h/-/releases).
2. Double-cliquer dessus.
   - Si Windows affiche « Windows a protégé votre PC » : cliquer sur **Informations complémentaires** puis **Exécuter quand même** (l'application n'est pas signée, c'est normal pour un projet étudiant).
3. Suivre l'installation (pas besoin de droits administrateur). Le jeu est installé dans `C:\Users\<toi>\AppData\Local\Programs\VIN26-T3-H`.
4. Lancer le jeu depuis le **menu Démarrer** ou le **raccourci sur le bureau**.

**Désinstaller** : Paramètres → Applications → VIN26-T3-H → Désinstaller.

### Linux (paquet .deb)

1. Télécharger **`whoswatching.deb`** depuis la [page des releases](https://git.unistra.fr/meimei-std/vin26-t3-h/-/releases).
2. Installer le paquet :
   ```bash
   sudo apt install ./whoswatching.deb
   ```
3. Lancer **Who's Watching** depuis le menu des applications (catégorie Jeux), ou en terminal :
   ```bash
   /opt/monjeu/whosWatching.x86_64
   ```

**Désinstaller** : `sudo apt remove whoswatching`

### Depuis les sources (pour développer)

**Prérequis** : [Godot Engine 4.7](https://godotengine.org/download) (version standard, pas besoin de .NET) et Git.

1. Cloner le dépôt :
   ```bash
   git clone https://git.unistra.fr/meimei-std/vin26-t3-h.git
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
├── exportWindows/                 export Windows + script de l'installateur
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
   dpkg-deb --build exportLinux whoswatching.deb
   ```

Déposer ensuite les deux fichiers dans une nouvelle **release** GitLab.

---

## Équipe

| Membre | Rôle principal |
|---|---|
| **Alyxiane SAIPHOU** | logique du jeu, stream, contenu des messages et des formations |
| **Kevin VASILESCU** | base de code, menus de départ et de fin, paquet Linux |
| **Khosgerel CHULUUNKHUU** | formations et quiz, journal |
| **Mohamed BIBIT** | messagerie, menu pause, équilibrage, installateur Windows |

Le détail est dans [roles.md](roles.md).
