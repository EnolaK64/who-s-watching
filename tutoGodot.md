# Notions de base et typage

En GDScipt il n'y a pas d'accolades ni de `;`
Comme en Python chaques indentation compte

GDScript support le typage dynamique et le statique. Contrairement au PHP tout peut être typé: variable, parametre de fonctions, sortie de fonctions, tableau...

Exemple

```
# Création variables
# sans type
var nom = val
# avec type
var nom : Type = val
# avec "associtation" du type
var nom := val # ça va prendre le type de val et nom ne pourra plus changer de type
```

### Les constantes

```
const NOM = val
```

### Les Fonctions

```
func nomFunc(arg1 : Type): # indentation INDISPENSABLE comme en python

func nomFunc() -> TypeRetour :
return
```

-# si un type de retour est spécifié (hormis void) alors le return est obligatoire

# Les switchs

`switch` devient `match`
plus de `case:` pour les cas on écrit directement le cas
plus de `break`
le `default` devient `_` (juste un underscore)

Exemple

```java
int val = 0
switch(val){
    case 1:
        // do something...
        break;
    default :
        // do something else...
        break;
}
```

en GDSript ça donnerai cela

```gdscript
var val : int = 0
match val :
    1:
        # do something...
    _:
        # do something else...
```

J'ai mis que les trucs de base le reste est facilement retrouvable sur [la doc](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html#keywords)

# Les classes

_Ce qui suit c'est pas forcément universel à Godot et GDSCript mais c'est les conventions qu'on va adopter pour avoir un code coherent entre nous (je vais être éxigent sur ça)_

**Une classe = Un fichier**

Le nom du fichier doit avoir le même nom que la classe

Nom des classes en anglais et des methodes

Le nom d'une classe doit être en PascalCase (majuscule au debut que chaques mots)

Nom des methodes en camelCase (minuscule au début majuscule à chaques mots)

## Création de classe

Créer le fichier dans le dossier `/scripts/classes/[nom classe].gd`

Par défaut un fichier GDScript est une classe mais annonyme on doit donc lui donner un nom pour pouvoir l'utiliser dans notre projet

Pour cela on utilise `class_name MaClasse`

Pour definir le constructeur on définit la fonction `_init()`. Il ne peut pas retourner de type.

Exemple de classe

```gdscript
class_name [Nom Classe]

# constructeur
func _init() :
    ...
```

Pour instancier une classe on utilise la methode `.new()` avec les arguments du constucteur dans les parenthèses de la methode

#### Exemple

**MaClasse.gd**

```gdscript
class_name MaClasse
func _init(arg1, arg2) :
    #do something...
...
```

**main.gd**

```
var maClasse : MaClasse = MaClasse.new(val1, val2)
...
```

Pour herité d'une classe on utilise `extends Classe`

Attention pas comme en java le `extends` se met la ligne sous le `class_name`

```
class_name MaClasse
extends [classe]
...
```

### Les attributs

Pour crée un attribut on definit une varable dans la classe avec `var`

### Les methodes

Pour crée une methode dans une classe on fait une déclaration de fonction avec `func`

Celles ci sont appelé comme en Java

### Les visibilités

Vu qu'en GDScript il n'y a pas de visibilité comme en C# ou en Java on va dire que touts les attributs sont privé et que les methodes qui commencent par un `_` sont privées.

#### Exemple

**MaClasse.gd**

```
class_name MaClasse

func _init() :
    print("Je suis instancié")

func sayHello() -> void:
    print("Bonjour")

func sayBye(personne : String) -> void:
    print("Aurevoir ", personne)

func sum(a : number)-> int :

```

**main.gd**

```
var maClasse : MaClasse= MaClasse.new()
maClasse.sayHello() # Bonjour
maClasse.sayBye("Mohamed") # Aurevoir Mohamed
```

# Les scènes (classe pour l'affichage)

Jusque là on a vu les classes pour contenir les données qui correspondent à l'uml mais elle n'affiche rien à l'écran

Pour cela on va donc utilisé les noeuds `Control` et le scènes de Godot

## Differences avec les classes

1. Plus de `_init(...)` et de `.new()` utilisation de `preload(...).instantiate()` et de `setup(...)`
2. Hérite toujours de `Control` ou d'une fille de `Control`
3. Interaction avec l'arbre de scène (scene tree)
4. On range les scènes dans `/scenes/`
5. Plus de class_name au début des classes d'affichage

### Instantiation

Jusque là on utilisais les méthodes prévu par Godot pour instancier les classes mais cette façon de faire ne permet pas de charger les noeuds enfants de la scène. On va donc le faire à notre façon.

Déjà il faut déjà charger la scène en mémoire pour cela on utilise `preload("res://scènes/[chemin vers la classe].tscn").instantiate()`

_Note : la méthode `.instantiate()` ne prend aucun argument_

De cette façon on a réussis à instancier la scène avec ses noeuds.

Probleme on ne lui a rien donnée comme "classe de données" (les classes vu au dessus)

Pour cela on va crée notre propre méthode de construction `setup()` Chaque classe d'affichage (soit chaque scène) va avoir cette methode

Notre méthode `setup()' ne va servir qu'à passer en argument la classe nécessaire à la création de la scène

Pour modifier les noeuds fils on le fera quand la fonction par defaut de Godot : `_ready()`

Celle ci est appelé automatique lorsque le noeud est chargé dans la arbre de scène

Enfin pour que tout cela marche corréctement on doit avoir un attribut du type d'une "classe de données"

_Note : L'utilisation des mots "classe de donnée" fait réference aux classes qu'on a vu précedement qui ne vont contenir que des donnée utile à la création des classes d'affichage qui sont celle qu'on est entraint de voir_

### Interaction avec les noeuds de la scène

Une scène c'est comme une `window` en winform ou une page en HTML

Elle contient des elements appelé noeuds. Ces noeuds on des propriétés qu'on peut modifier soit via l'interface soit avec le code.

Prenons l'exemple du noeud `Label`. Il a differents propriété parmis lesquels on retrouve `text` qui comme sont nom l'indique est le text du label.

Imaginons cette hierarchie pour notre scène:

```
rootNode
└── MonLabel
```

On peut modifier notre Label de cette façon

```gdscirpt

@onready var label : Label = $MonLabel
```

Avec $MonLabel pour selectionner notre Label équivalent à `get_node("[NodeName]")`

_Note : le `@onready` indique à godot de charger cette variable seulement quand ready est appelé. **Il est OBLIGATOIRE**_

Pour que se soit plus simple de changer les noms des enfants des scènes s'il le faut on va se mettre d'accord que tout les noeuds vont être utilisé dans l'affichage doivent être déclaré tout au début de la classe juste avant les attributs

On va définir que dans des soucis de dépendances les modifications sur les noeuds ne peuvent être faites **que par les noeuds parents sur leurs fils, petis fils, etc JAMAIS par des noeuds sur leur frères, cousins, etc**. S'il faut qu'un noeuds modifie un autre noeud qui n'est pas un de ses fils on utilisera alors [les signaux](#les-signaux).

_Note : une scène est aussi un noeud et peut donc être ajouté à l'arborescence d'une autre scène. On utilisera des methodes sur cette scène pour modifer ce qu'on veut jamais d'accès au elements d'une scène depuis une autre_

### Afficher une scène

C'est bien beau d'avoir une scène toute belle avec ses constructeurs mais il faut encore l'afficher

Pour cela on va établir que ça sera une classe factory qui va instancier nos classes d'affichage.

Exemple

**MaFactory.gd**

```gdscript
# pas de construteur pour une factory
# toutes les fonctions sont statiques
static func getMaClasseAffichage(maClasse : MaClasse):
    var maClasseAffichage = preload("res://scenes/MaClasseAffichage.tscn").instantiate()
    maClasseAffichage.setup(maClasse)
    return maClasseAffichage
```

\
**MaClasse.gd**

```
class_name MaClasse

var m_text : String

func _init(text : String):
    m_text = text

func getText() -> String:
    return m_text

```

_arborescence MaClasseAffichage.tscn_

```
rootNode
    └── Label
```

\
**MaClasseAffichage.gd**

```
extends Control

@onready var label = $Label
var m_maClasse : MaClasse
func _ready() -> void:
    label.text = m_maClasse.getText()

# constructeur custom
func setup(maClasse : MaClasse) -> void:
    m_maClasse = maClasse

```

\
**main.gd**

```
var maClasse : MaClasse = MaClasse.new("salut")
var maClasseAffichage = MaFactory.getMaClasseAffichage(maClasse)

# gestion de l'ajout à l'arborecence par le script instantiateur

```

# Les signaux

Les signaux sont l'implémentation du conception pattern Observer dans godot

Il en existe des préehistant mais on peut aussi en créer avec `signal nomSignal`

_Note : on utilisera le camelCase pour nommer les signaux_

Les signaux peuvent aussi prendrent des paramètres comme ceci `signal nomSignal(arg1, arg2, ...)`

Pour réagir à un signal on utilise soit l'interface soit le code (je recommande d'utiliser le code plutot que l'interface mais aucune obligation). Pour le faire via le code on utilise la methode `.connect(nomFonctionÀAppeler)` sur le signal.

_Note : dans la methode `.connect()` on ne donne que le nom de la fonction qu'on veut appeler sans ses parenthèses_

Pour plus de détails allez voir [la doc](https://docs.godotengine.org/fr/4.x/getting_started/step_by_step/signals.html)

# Notions de base et typage

En GDScipt il n'y a pas d'accolades ni de `;`
Comme en Python chaques indentation compte

GDScript support le typage dynamique et le statique. Contrairement au PHP tout peut être typé: variable, parametre de fonctions, sortie de fonctions, tableau...

Exemple

```
# Création variables
# sans type
var nom = val
# avec type
var nom : Type = val
# avec "associtation" du type
var nom := val # ça va prendre le type de val et nom ne pourra plus changer de type
```

### Les constantes

```
const NOM = val
```

### Les Fonctions

```
func nomFunc(arg1 : Type): # indentation INDISPENSABLE comme en python

func nomFunc() -> TypeRetour :
return
```

-# si un type de retour est spécifié (hormis void) alors le return est obligatoire

# Les switchs

`switch` devient `match`
plus de `case:` pour les cas on écrit directement le cas
plus de `break`
le `default` devient `_` (juste un underscore)

Exemple

```java
int val = 0
switch(val){
    case 1:
        // do something...
        break;
    default :
        // do something else...
        break;
}
```

en GDSript ça donnerai cela

```gdscript
var val : int = 0
match val :
    1:
        # do something...
    _:
        # do something else...
```

J'ai mis que les trucs de base le reste est facilement retrouvable sur [la doc](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html#keywords)

# Les classes

_Ce qui suit c'est pas forcément universel à Godot et GDSCript mais c'est les conventions qu'on va adopter pour avoir un code coherent entre nous (je vais être éxigent sur ça)_

**Une classe = Un fichier**

Le nom du fichier doit avoir le même nom que la classe

Nom des classes en anglais et des methodes

Le nom d'une classe doit être en PascalCase (majuscule au debut que chaques mots)

Nom des methodes en camelCase (minuscule au début majuscule à chaques mots)

## Création de classe

Créer le fichier dans le dossier `/scripts/classes/[nom classe].gd`

Par défaut un fichier GDScript est une classe mais annonyme on doit donc lui donner un nom pour pouvoir l'utiliser dans notre projet

Pour cela on utilise `class_name MaClasse`

Pour definir le constructeur on définit la fonction `_init()`. Il ne peut pas retourner de type.

Exemple de classe

```gdscript
class_name [Nom Classe]

# constructeur
func _init() :
    return ...
```

Pour instancier une classe on utilise la methode `.new()` avec les arguments du constucteur dans les parenthèses de la methode

#### Exemple

**MaClasse.gd**

```
class_name MaClasse
func _init(arg1, arg2) :
    #do something...
...
```

**main.gd**

```
var maClasse : MaClasse = MaClasse.new(val1, val2)
...
```

Pour herité d'une classe on utilise `extends Classe`

Attention pas comme en java le `extends` se met la ligne sous le `class_name`

```
class_name MaClasse
extends [classe]
...
```

### Les attributs

Pour crée un attribut on definit une varable dans la classe avec `var`

### Les methodes

Pour crée une methode dans une classe on fait une déclaration de fonction avec `func`

Celles ci sont appelé comme en Java

### Les visibilités

Vu qu'en GDScript il n'y a pas de visibilité comme en C# ou en Java on va dire que touts les attributs sont privé et que les methodes qui commencent par un `_` sont privées.

#### Exemple

**MaClasse.gd**

```
class_name MaClasse

func _init() :
    print("Je suis instancié")

func sayHello() -> void:
    print("Bonjour")

func sayBye(personne : String) -> void:
    print("Aurevoir ", personne)

func sum()
```

**main.gd**

```
var maClasse : MaClasse= MaClasse.new()
maClasse.sayHello() # Bonjour
maClasse.sayBye("Mohamed") # Aurevoir Mohamed
```

# Les scènes (classe pour l'affichage)

Jusque là on a vu les classes pour contenir les données qui correspondent à l'uml mais elle n'affiche rien à l'écran

Pour cela on va donc utilisé les noeuds `Control` et le scènes de Godot

## Differences avec les classes

1. Plus de `_init(...)` et de `.new()` utilisation de `preload(...).instantiate()` et de `setup(...)`
2. Hérite toujours de `Control` ou d'une fille de `Control`
3. Interaction avec l'arbre de scène (scène tree)
4. On range les scènes dans `/scènes/`
5. Plus de class_name au début des classes d'affichage

### Instantiation

Jusque là on utilisais les méthodes prévu par Godot pour instancier les classes mais cette façon de faire ne permet pas de charger les noeuds enfants de la scène. On va donc le faire à notre façon.

Déjà il faut déjà charger la scène en mémoire pour cela on utilise `preload("res://scènes/[chemin vers la classe].tscn").instantiate()`

_Note : la méthode `.instantiate()` ne prend aucun argument_

De cette façon on a réussis à instancier la scène avec ses noeuds.

Probleme on ne lui a rien donnée comme "classe de données" (les classes vu au dessus)

Pour cela on va crée notre propre méthode de construction `setup()` Chaque classe d'affichage (soit chaque scène) va avoir cette methode

Notre méthode `setup()' ne va servir qu'à passer en argument la classe nécessaire à la création de la scène

Pour modifier les noeuds fils on le fera quand la fonction par defaut de Godot : `_ready()`

Celle ci est appelé automatique lorsque le noeud est chargé dans la arbre de scène

Enfin pour que tout cela marche corréctement on doit avoir un attribut du type d'une "classe de données"

_Note : L'utilisation des mots "classe de donnée" fait réference aux classes qu'on a vu précedement qui ne vont contenir que des donnée utile à la création des classes d'affichage qui sont celle qu'on est entraint de voir_

### Interaction avec les noeuds de la scène

Une scène c'est comme une `window` en winform ou une page en HTML

Elle contient des elements appelé noeuds. Ces noeuds on des propriétés qu'on peut modifier soit via l'interface soit avec le code.

Prenons l'exemple du noeud `Label`. Il a differents propriété parmis lesquels on retrouve `text` qui comme sont nom l'indique est le text du label.

Imaginons cette hierarchie pour notre scène:

```
rootNode
└── MonLabel
```

On peut modifier notre Label de cette façon

```gdscirpt

@onready var label : Label = $MonLabel
```

Avec $MonLabel pour selectionner notre Label équivalent à `get_node("[NodeName]")`

_Note : le `@onready` indique à godot de charger cette variable seulement quand ready est appelé. **Il est OBLIGATOIRE**_

Pour que se soit plus simple de changer les noms des enfants des scènes s'il le faut on va se mettre d'accord que tout les noeuds vont être utilisé dans l'affichage doivent être déclaré tout au début de la classe juste avant les attributs

On va définir que dans des soucis de dépendances les modifications sur les noeuds ne peuvent être faites **que par les noeuds parents sur leurs fils, petis fils, etc JAMAIS par des noeuds sur leur frères, cousins, etc**. S'il faut qu'un noeuds modifie un autre noeud qui n'est pas un de ses fils on utilisera alors [les signaux](#les-signaux).

_Note : une scène est aussi un noeud et peut donc être ajouté à l'arborescence d'une autre scène. On utilisera des methodes sur cette scène pour modifer ce qu'on veut jamais d'accès au elements d'une scène depuis une autre_

### Afficher une scène

C'est bien beau d'avoir une scène toute belle avec ses constructeurs mais il faut encore l'afficher

Pour cela on va établir que ça sera une classe factory qui va instancier nos classes d'affichage.

Exemple

**MaFactory.gd**

```gdscript
# pas de construteur pour une factory
# toutes les fonctions sont statiques
static func getMaClasseAffichage(maClasse : MaClasse):
    var maClasseAffichage = preload("res://scenes/MaClasseAffichage.tscn").instantiate()
    maClasseAffichage.setup(maClasse)
    return maClasseAffichage
```

\
**MaClasse.gd**

```
class_name MaClasse

var m_text : String

func _init(text : String):
    m_text = text

func getText() -> String:
    return m_text

```

_arborescence MaClasseAffichage.tscn_

```
rootNode
    └── Label
```

\
**MaClasseAffichage.gd**

```
extends Control

@onready var label = $Label
var m_maClasse : MaClasse
func _ready() -> void:
    label.text = m_maClasse.getText()

# constructeur custom
func setup(maClasse : MaClasse) -> void:
    m_maClasse = maClasse

```

\
**main.gd**

```
var maClasse : MaClasse = MaClasse.new("salut")
var maClasseAffichage = MaClassAffichage.getMaClasseAffichage(maClasse)

# gestion de l'ajout à l'arborecence par le script instantiateur

```

# Les signaux

Les signaux sont l'implémentation du conception pattern Observer dans godot

Il en existe des préehistant mais on peut aussi en créer avec `signal nomSignal`

_Note : on utilisera le camelCase pour nommer les signaux_

Les signaux peuvent aussi prendrent des paramètres comme ceci `signal nomSignal(arg1, arg2, ...)`

Pour réagir à un signal on utilise soit l'interface soit le code (je recommande d'utiliser le code plutot que l'interface mais aucune obligation). Pour le faire via le code on utilise la methode `.connect(nomFonctionÀAppeler)` sur le signal.

_Note : dans la methode `.connect()` on ne donne que le nom de la fonction qu'on veut appeler sans ses parenthèses_

Pour plus de détails allez voir [la doc](https://docs.godotengine.org/fr/4.x/getting_started/step_by_step/signals.html)
