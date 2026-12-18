# Who's Watching ? — Description du jeu

Ce document décrit le jeu : les **objectifs pédagogiques** que nous avons choisis, le **genre** du jeu, les **actions du joueur** et les **informations que le jeu lui renvoie**.
Pour installer et lancer le jeu, voir le [README](README.md).

---

## Sommaire

1. [Fiche d'identité](#1-fiche-didentité)
2. [Objectifs pédagogiques choisis](#2-objectifs-pédagogiques-choisis)
3. [Description du jeu](#3-description-du-jeu)
4. [Actions du joueur](#4-actions-du-joueur)
5. [Informations renvoyées au joueur](#5-informations-renvoyées-au-joueur)
6. [Règles et calculs](#6-règles-et-calculs)
7. [Sources](#7-sources)

---

## 1. Fiche d'identité

| | |
|---|---|
| **Titre** | Who's Watching ? |
| **Genre** | Jeu sérieux — simulation de gestion au tour par tour (une journée = un tour) avec choix narratifs |
| **Thème** | La radicalisation en ligne, vue depuis la place d'un streamer |
| **Public visé** | Adolescents et jeunes adultes qui regardent des streams, et les adultes qui les accompagnent (enseignants, animateurs) |
| **Joueurs** | 1 joueur |
| **Plateformes** | Windows (installateur), Linux (paquet .deb) |
| **Moteur** | Godot 4.7 (GDScript) |
| **Durée d'une partie** | 7 journées de jeu |

---

## 2. Objectifs pédagogiques choisis

Parmi tous les objectifs possibles sur le thème de la radicalisation, nous avons choisi ce **sous-ensemble**. Pour chacun, le tableau indique **où et comment** le jeu le traite.

| # | Objectif pédagogique | Comment le jeu le traite |
|---|---|---|
| 1 | **Comprendre les techniques de manipulation** utilisées pour radicaliser : bouc émissaire, complotisme, « nous contre eux », mots-codes, stratégie des petits pas, isolement et emprise, chambres d'écho, discours masculinistes, gamification | Les **formations « radicalisation »** expliquent chaque technique (cours + quiz). Les **sujets de stream radicaux** les mettent en scène : le joueur les utilise lui-même et voit leur effet sur sa communauté. |
| 2 | **Reconnaître un contenu radicalisant**, même quand il n'est pas évident | À chaque stream, 9 sujets sont proposés. Au fil des 20 manches, les sujets radicaux deviennent **de moins en moins évidents** (mèmes, « humour », réaction à l'actu…). |
| 3 | **Comprendre le rôle des algorithmes et de l'économie de l'attention** : la colère et la provocation font des vues et de l'argent | Les sujets radicaux rapportent plus de **dons** ; la formation sur les algorithmes augmente la croissance des abonnés. En contrepartie, **la plateforme cache les chaînes radicales** : leur croissance ralentit. |
| 4 | **Repérer les signaux d'alerte chez une personne** qui commence à se radicaliser (isolement, rejet des proches, « je suis le seul à comprendre ») | Les **messages privés des viewers** racontent ces situations. Le joueur choisit sa réponse, puis reçoit une **explication** (feedback) sur ce qu'elle provoque. |
| 5 | **Connaître les bons réflexes et les outils de protection** : signalement **Pharos**, modération (**DSA**), **signaleurs de confiance** (e-Enfance, Point de contact), **prébunking**, **contre-discours**, débat encadré, écoute bienveillante | Les **formations « sensibilisation »** les présentent, avec leurs sources officielles. Chacune donne une **compétence** qui a un effet concret dans le jeu (signaler fait baisser la radicalisation, la modération bloque une partie de la propagande…). |
| 6 | **Prendre conscience de la responsabilité d'un créateur de contenu** envers sa communauté | Chaque choix du joueur pousse sa communauté vers la **radicalisation** ou la **sensibilisation**, et la **jauge** le montre en permanence. Le bilan de fin de partie montre combien de personnes il a influencées. |

**Comment on vérifie que le joueur a appris** : chaque formation se termine par un **quiz**. Le score obtenu fixe la **force de la compétence** (100 % de bonnes réponses = compétence complète, 50 % = compétence à moitié). Le joueur a donc intérêt à lire le cours.

---

## 3. Description du jeu

### Le principe

Le joueur incarne un **streamer** qui veut faire grandir sa chaîne. Tout se passe sur **le bureau de son ordinateur** : il ouvre des applications (Stream, Message, Mail, Formation…) comme sur un vrai PC.

![Le bureau du streamer](docs/captures/bureau.png)

### Le déroulement d'une partie

1. La partie dure **7 jours**. Chaque jour, le joueur dispose de **8 heures**.
2. Chaque action **coûte du temps** (et parfois de l'argent). **Il est impossible de tout faire** : il faut choisir.
3. Quand le temps est écoulé, la journée se termine. Pendant la nuit, certaines compétences agissent toutes seules, puis une nouvelle journée commence.
4. Après le 7ᵉ jour, l'**écran de fin** fait le bilan de la partie.

### Le dilemme au cœur du jeu

| Radicaliser… | Sensibiliser… |
|---|---|
| rapporte **plus d'argent** (dons des fans) | rapporte un peu moins d'argent |
| fait **ralentir la croissance** : la plateforme cache les chaînes radicales | fait **grandir la chaîne plus vite** sur la durée |
| pousse la jauge vers « Radicalisés » | pousse la jauge vers « Sensibilisés » |

Les choix **s'accumulent** : les gains d'abonnés sont des pourcentages, donc plus la chaîne est grande, plus chaque stream compte. Une formation suivie le premier jour profite à toute la semaine ; la même formation suivie le dernier jour ne sert presque à rien.

---

## 4. Actions du joueur

| Action | Où | Coût | Ce qu'elle fait |
|---|---|---|---|
| **Lancer un stream** | application **Stream** | 2 à 4 h (moins avec des compétences) | Le joueur choisit **1 sujet parmi 9** : 3 orientations (**Radicalise**, **Neutre**, **Sensibilise**) × 3 types (**Impact fort**, **Abonnés**, **Argent**). Le live dure quelques secondes : chat en direct, nombre de spectateurs, dons. Ensuite, un bilan s'affiche. |
| **Répondre à un viewer** | application **Message** | 1 h par réponse (moins avec des compétences) | 4 messages par jour. Pour chacun, **3 réponses** possibles : une qui radicalise, une qui sensibilise, une neutre. |
| **Répondre à un partenaire** | application **Mail** | 1 h par réponse | 3 mails par jour, envoyés par des groupes militants ou des associations qui proposent un **partenariat**. **3 réponses** possibles : refuser en le signalant, refuser simplement, ou accepter. Accepter un partenariat militant rapporte de l'**argent** (ex. 150 €) mais radicalise la communauté. |
| **Suivre une formation** | application **Formation** | de 50 à 200 € + 2 à 4 h, **+ 0,5 h de quiz** | Le joueur lit le cours, puis passe le **quiz**. Le score donne une **compétence** plus ou moins forte. On peut **repasser** une formation (à moitié prix) pour améliorer son score. |
| **Consulter le journal** | menu principal (bouton **Power** du bureau) | gratuit | Bilan de chaque journée et compétences acquises. |
| **Changer de fond d'écran** | application **Apparence** | gratuit | Personnalisation du bureau. |
| **Mettre en pause** | **Échap** ou bouton pause | gratuit | Reprendre, recommencer, couper le son, quitter. |

![Choix du sujet de stream](docs/captures/stream.png)

### Les 20 formations

| Formations « radicalisation » (10) | Formations « sensibilisation » (10) |
|---|---|
| Comprendre les codes et le langage des groupes radicaux | Modérer son chat avec le DSA |
| Le mécanisme du bouc émissaire | Décoder une fake news et un complot |
| Comment les algorithmes poussent vers l'extrême | Construire un contre-discours |
| L'emprise : isoler pour mieux contrôler | Repérer les signaux de radicalisation |
| Les discours masculinistes en ligne | Travailler avec un signaleur de confiance |
| Quand la radicalisation devient un jeu | Signaler un contenu sur Pharos |
| Le recrutement sur les plateformes de gaming | Le prébunking : se vacciner contre la désinformation |
| Les théories du complot et leur pouvoir | Rediriger les recherches extrémistes |
| La stratégie des petits pas | Animer un débat sur un sujet qui divise |
| Propagande et chambres d'écho | Réfuter une fausse information |

![Une formation](docs/captures/formation.png)

---

## 5. Informations renvoyées au joueur

| Où | Ce que le joueur voit |
|---|---|
| **Barre du haut** (toujours visible) | **Jour** (ex. 1 / 7), **temps restant**, **argent**, **nombre d'abonnés** |
| **Jauge verticale** (à gauche, toujours visible) | l'équilibre de la communauté entre **Radicalisés** (haut) et **Sensibilisés** (bas) ; le curseur bouge après chaque action |
| **Cartes des sujets de stream** | avant de choisir : **prévision** des radicalisés ou sensibilisés, des abonnés gagnés, de l'argent, et la **durée** |
| **Pendant le live** | le sujet et son orientation, le **nombre de spectateurs**, le **chat** des viewers (qui réagit selon le sujet), les **dons** |
| **Bilan du stream** | abonnés gagnés, abonnés perdus, abonnés radicalisés, abonnés sensibilisés, dons reçus |
| **Messagerie** | le message du viewer, la réponse choisie, puis un **feedback** qui explique l'effet de cette réponse ; le coût en temps par réponse |
| **Formations** | coût, durée, description, **cours**, **sources** ; si le joueur ne peut pas la suivre : « Pas assez d'argent » ou « Pas assez de temps » |
| **Quiz** | le **score** (ex. 4 / 5, 80 %) et la **compétence obtenue** avec sa description |
| **Journal** | pour chaque jour : abonnés gagnés et perdus, radicalisés, sensibilisés, argent gagné ; la liste des **compétences** et leur niveau |
| **Écran de fin** | nombre d'abonnés influencés, nombre final d'abonnés, radicalisés, sensibilisés, et la position finale de la jauge |

---

## 6. Règles et calculs

Résumé des règles, pour comprendre ce qui se passe derrière les chiffres affichés.

### La communauté

Les abonnés sont **neutres**, **sensibilisés** ou **radicalisés**. Au début : 100 abonnés neutres et 100 €.

### Les streams

| Effet | Calcul |
|---|---|
| Viewers radicalisés ou sensibilisés | `abonnés × impact du sujet (%) × bonus des compétences` |
| Abonnés gagnés | `abonnés × gain du sujet (%) × portée × bonus audience × pénalité radicale` |
| Abonnés perdus | si le sujet va **contre** l'orientation actuelle de la communauté |
| Dons | proportionnels au nombre d'abonnés |

- **La portée** commence à 1 et augmente à chaque stream « Abonnés » : la croissance accélère.
- **La pénalité radicale** : plus la communauté est radicalisée, plus la plateforme cache la chaîne (jusqu'à −50 % de croissance).
- **Les nouveaux abonnés** arrivent dans les mêmes proportions que la communauté (une chaîne radicale attire des gens radicaux).
- Une journée **sans stream** fait perdre 5 % des abonnés.

### Les messages

Une réponse déplace **1 % des abonnés** vers les radicalisés ou les sensibilisés (plus avec des compétences de messagerie).

### Les compétences

| Effet | Ce qu'il fait |
|---|---|
| Impact des streams | plus de viewers déplacés par les streams de son orientation |
| Audience | plus d'abonnés gagnés |
| Dons | plus d'argent par stream |
| Messages | plus de viewers déplacés par message, ou messages plus rapides |
| AutoModération | les streams radicaux radicalisent moins |
| Chambre d'écho | chaque nuit, des neutres se radicalisent tout seuls |
| Prébunking | chaque nuit, des neutres deviennent sensibilisés |
| Pharos / signaleur de confiance | chaque nuit, des radicalisés deviennent sensibilisés |

**Toutes** les formations font aussi gagner du temps sur les actions (jusqu'à 25 %).

Les valeurs exactes sont des constantes dans le code (voir la section « Régler l'équilibrage » du [README](README.md#régler-léquilibrage)).

---

## 7. Sources

Le contenu du jeu (sujets de stream, formations, quiz) s'appuie sur des sources réelles, citées dans le jeu :

- **UNESCO** (2017), *Les jeunes et l'extrémisme violent dans les médias sociaux*
- **ISD** (2021), *Gaming and Extremism: The Extreme Right on Twitch*
- **CNCDH** (2017), *Avis sur la prévention de la radicalisation*
- **Fondation Jean-Jaurès / Conspiracy Watch**, *Comment s'informent les complotistes ?*
- **RUSI**, *The Online Gaming Ecosystem*
- **Règlement européen sur les services numériques (DSA)**, règlement (UE) 2022/2065
- Webinaires du **CRPRS**
- Dispositifs officiels : **Pharos**, **e-Enfance**, **Point de contact**, **Internet Sans Crainte**
