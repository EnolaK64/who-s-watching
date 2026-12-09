
# Comment radicaliser des viewers

La radicalisation se fait de deux manière:

## 1. Par message

Le joueur peut influencer sa communauté en lui parlant par message. Il ne peut parler qu'un une seul personne à la fois. Son objectif final pour que le viewer soit considéré comme "manipulé" il faut que le stream arrive à le convaincre de rejoindre un groupe communautaire. Concrètement, rejoindre le groupe veut dire que l'abonné passe dans le groupe des radicalisés (ou des sensibilisés) de la communauté.

## 2. Par stream

À chaque stream une petite propotion de viewer seront automatiquement sensibilisé ou manipulé selon le sujet de stream abordé. Ces personnes automatiquement manipulé n'ont pas besoin d'être contacté par message.

# Comment gagner de l'argent

## 1. Pendant le stream

Pendant les streams le joueur peut recevoir des dons. Les dons ont une certaine probabilité d'être émis qui dépent du nombre de viewers présent sur le stream.

## 2. À la fin des streams

À l'issue d'un stream le joueur sera payé par la plateforme de streaming propotionnelement au nombre de viewer qu'il à eu pendant le stream.

## 3. Avec les partenariats

Les messages des partis de radicalisation proposent une somme d'argent au joueur pour faire leur publicité en live. Cette somme est indiquée dans le champ `moneyEarned` de la réponse qui accepte (fichier `messages_parties_radicalisation.json`).


Des camps survivalistes ou des partis politiques peuvent contacter le joueur via la messagerie du jeu. Les partenariats donne l'option au joueur de soit accepter le contact soit de le refusé. Si le joueur accepte il sera chargé de faire un stream où il fera la propotion du camp survivaliste. À l'issue du stream proptionnel il recevera la somme promise établis dans le contrat. Le contract de partenariat peut également offrir une certaine somme d'argent pour chaque inscriptions au camp dont à était faite la promotion. Le nombres d'inscriptions est calculé à la fin des stream promotionels.

### Autre

Les sources de revenues peuvent être cumulé. Le stream peut très bien gagner de l'argent à partir des partenariats et des revenue de la plateforme de streaming.

# La messagerie
## L'envoie de messages

L'envoie de messages ce fait via l'interface "Messagerie" du jeu. Elle permet au joueur de parler au viewer de sa chaîne, ou de recevoir des propositions de partenariat. Pour envoyer des messages le joueur à le choix entre trois messages. Chaque messages aura une influence sur la réponse de la personne en face ainsi que son degrés de manipulation s'il sagit d'un viewer.

## L'ajout au groupe

Une fois qu'un niveau de confiance est instauré entre le streamer et son viewer et que le viewer à un degrés de manipulation suffisament élevé, le joueur peut tenté d'invité le viewer à rejoingre un groupe en ligne ce qui le classera définitivement comme radicalisé ou sensibilisé (il compte alors dans la jauge). Selon le degrés de manipulation du viewer et le niveau de compétence du joueur, l'invitation aura plus ou moins de chance d'aboutir sur une réussite

# Les compétences

Le joueur à un temps limité pour faire des actions durant une journée. Pour que le joueur fasse puisse faire plus d'actions par jour il doit prendre moins de temps par actions. C'est là que les compétences rentre en jeu. Elles permettent au joueur d'être plus éfficace et à la fois d'aquérir de vrai connaissances sur l'idée de manupulation. Comment s'y prendre
## Les formations

Les formations peuvent être retrouvé dans le menu "Formations" du jeu. Chaque formations à un prix et débloque un certain type de compétence. 

### Le contenu des formations

Les formations contiennent des informations, basé sur les vrai cas de sensibilisation ou de radicalisation.

Au moment de l'achat de la formation le joueur devra lire attentivement la formations, pour pouvoir répondre correctement aux réponses du quiz présent à la fin de chaques formations. Selon le taux de reussite au quiz le joueur recevera plus ou moins la compétence associé. Par exemple si le joueur à répondu correctement à toutes les questions du quiz il recevera 100% de la compétence à l'inverse s'il n'a répondu qu'a 3/6 questions correctement alors il ne recevera que 50% de la compétence. Ce quiz est là pour s'assurer que le joueur à réellement appris des choses à l'issue de la formation, et n'as pas simplement ignoré les informations de la formation pour recevoir la compétence.

# Les streams

Avant chaque début de stream, le joueur doit choisir un sujet parmis ceux qui lui sont proposé à l'écran. Chaques sujet orientera son stream vers une orientation politique ce qui influencera alors la communauté qui regardera son live. Chaques streams est une action, tout comme les messages et les formations, c'est pour ça donc qu'une stream va consummé une partie du temps que le joueur à de disponible pendant une journée. Et comme toutes actions elle peut être accéléré avec les compétences.
# Les actions

Une actions est, comme sont nom l'indique, une action que le joueur peut effectuer. Toute action consomme du temps. Toute action à la possibilité d'être accélerer avec les competences, afin que le joueur puisse en faire d'avantage par jour.

# La mécanique de temps

Le temps est une variable qui est réintialisé à chaque début de jour. Celle-ci est représenté en heures. Le joueur dispose ainsi de 8h par jour.

# Le journal

Toute les actions effectué par le joueur, tout au long de la partie, sont incrites dans le journal. Celui-ci est accessible via l'interface "Journal". Il contient également des statistiques sur chaques journées tels que :

- Le nombre de viewers radicalisé
- L'argent perçu durant la jourée
- Le nombre de viewers gagné

# Règles de la communauté et de la jauge (validées le 27/11)

## La jauge de radicalisation

Les abonnés sont répartis en trois groupes : **neutres**, **sensibilisés** et **radicalisés**.

La jauge correspond à la part de radicalisés sur le total des abonnés :

```
jauge = radicalisés / total des abonnés
```

Exemple : 10 radicalisés sur 200 abonnés → jauge à 5 %.

- Un stream de **radicalisation** fait passer des abonnés dans le groupe radicalisé → la jauge monte.
- Un stream de **sensibilisation** fait passer des abonnés dans le groupe sensibilisé → la jauge baisse.
- Un stream **neutre** ne déplace personne.
- Un **message** convertit un seul abonné (radicalisé ou sensibilisé selon la réponse choisie).

Convention dans le code et les JSON : un impact **positif = radicaliser**, **négatif = sensibiliser**.

## Fin alternative : arrêté par la police

Si la jauge atteint **50 %** (la moitié des abonnés sont radicalisés), la partie s'arrête : le joueur est arrêté par la police.

## Gagner ou perdre des abonnés

Le but du jeu est de finir avec le plus d'abonnés possible.

Chaque sujet de stream a un impact en pourcentage (champ `baseImpact` de `stream_subjects.json`). On compare le sujet choisi avec le **sens de la commu actuelle** :

- la commu est **radicale** s'il y a plus de radicalisés que de sensibilisés ;
- elle est **sensibilisée** s'il y a plus de sensibilisés que de radicalisés ;
- elle est **neutre** s'il y en a autant (c'est le cas au début de la partie).

| Situation | Effet sur les abonnés |
|---|---|
| Le sujet va dans le sens de la commu | + impact % d'abonnés |
| La commu est neutre | + impact % d'abonnés |
| Le sujet va à contre-sens de la commu | − impact % d'abonnés |
| Sujet neutre | pas de changement |

Exemple : 200 abonnés, sujet avec un impact de 3 %.
- Même sens → 206 abonnés.
- Contre-sens → 194 abonnés.

## Les formations et les compétences

Une formation donne une compétence (skill), plus ou moins forte selon le score au quiz. La compétence a deux effets :

1. **Elle réduit le temps des messages** : `temps du message = temps de base × (1 − réduction × score au quiz)`.
2. **Elle renforce les streams** : `viewers convertis = impact du sujet × (1 + bonus × score au quiz)`. Le bonus ne s'applique qu'aux streams de la même orientation que la formation.

Le multiplicateur doit toujours être **supérieur ou égal à 1** : une compétence ne doit jamais rendre le joueur plus faible.

Chaque formation contient aussi un petit conseil (`streamTip`) pour aider le joueur à reconnaître les sujets de stream qui radicalisent ou sensibilisent.

## Les sujets de stream

Chaque stream propose 3 sujets sur un même thème : un qui radicalise, un qui sensibilise, un neutre. Le stream n°1 utilise l'id 1 de `stream_subjects.json`, le stream n°2 l'id 2, etc. Les sujets deviennent de moins en moins évidents au fil de la partie.
