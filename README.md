# VIN26-T3-H : jeu de streamer sur la radicalisation en ligne

#mettre image accueil

## Présentation

Tu incarnes un streamer qui fait grandir sa chaîne. Chaque jour, tu disposes de **8 heures** pour choisir tes actions : lancer un stream, répondre aux messages de ta communauté ou suivre des formations.

Chaque choix pousse ta communauté vers la **sensibilisation** ou vers la **radicalisation**. Radicaliser rapporte vite de l'argent et des abonnés, mais si la moitié de tes abonnés sont radicalisés, la partie s'arrête : tu es arrêté par la police.

L'objectif du jeu est de faire comprendre, de l'intérieur, les mécanismes de manipulation utilisés en ligne (bouc émissaire, complotisme, isolement, algorithmes…) et les bons réflexes pour s'en protéger.

## Fonctionnalités

- **Streams** : à chaque stream, trois sujets sur un même thème sont proposés. L'un radicalise, l'autre sensibilise, le dernier est neutre. Au fil de la partie, il devient plus difficile de les distinguer.
- **Messagerie** : discute avec tes viewers et réponds aux propositions de partenariat d'associations ou de groupes militants.
- **Formations** : chaque formation se termine par un quiz. Selon ton score, tu obtiens une compétence qui renforce tes streams et réduit le temps passé sur les messages.
- **Jauge de radicalisation** : la part de radicalisés parmi tes abonnés.
- **Journal** : le bilan de chaque journée (abonnés gagnés ou perdus, argent, radicalisés, sensibilisés).

#mettre image stream

#mettre image formation

## Téléchargement

- **Version jouable** : [page des releases](https://git.unistra.fr/meimei-std/vin26-t3-h/-/releases) *(à compléter avec le lien de l'exécutable)*
- **Code source** : [dépôt GitLab](https://git.unistra.fr/meimei-std/vin26-t3-h)

## Documentation

- [Mécaniques de jeu](./mécaniques%20de%20jeu.md) : règles détaillées (jauge, abonnés, compétences, sujets de stream)
- [Diagramme de classes](./class-diagram.png) et [UML adapté à Godot](./uml-godot.png)
- [Planning (Gantt)](./gantt.png)
- [Répartition des rôles](./roles.md)
- [Mémo GDScript et conventions de code](./tutoGodot.md)

## Installation et lancement

### Jouer à la version compilée

1. Télécharger l'archive correspondant à ton système depuis la [page des releases](https://git.unistra.fr/meimei-std/vin26-t3-h/-/releases).
2. Décompresser l'archive.
3. Lancer l'exécutable (`.exe` sous Windows, `.app` sous macOS, `.x86_64` sous Linux).

### Lancer le projet depuis les sources

**Prérequis** : [Godot Engine 4.7](https://godotengine.org/download) (version standard, pas besoin de .NET).

1. Cloner le dépôt :
   ```
   git clone https://git.unistra.fr/meimei-std/vin26-t3-h.git
   ```
2. Ouvrir Godot, cliquer sur **Importer**, puis sélectionner le fichier `vin-26-t-3-h/project.godot`.
3. Appuyer sur **F5** (ou le bouton ▶) pour lancer le jeu.

## Structure du projet

```
vin26-t3-h/
├── vin-26-t-3-h/          projet Godot
│   ├── content/           données du jeu (JSON) et images
│   ├── scenes/            scènes Godot (.tscn)
│   └── scripts/           code GDScript
│       └── classes/       classes du jeu (Player, Community, Stream, Message, Training…)
├── mécaniques de jeu.md   règles du jeu
├── roles.md               répartition des tâches
└── *.puml / *.png         diagrammes UML et planning
```

## Équipe

- **Alyxiane** : logique du jeu, stream, contenu des messages et des formations
- **Kevin** : base de code, menu principal, menu de fin
- **Khosgerel** : formations et quiz, journal
- **Mohamed** : messagerie, menu pause

Projet réalisé dans le cadre du module VIN26 (Université de Strasbourg).
