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
3. Interaction avec l'arbre de scene (scene tree)
4. On range les scenes dans `/scenes/`

### Instantiation

Jusque là on utilisais les méthodes prévu par Godot pour instancier les classes mais cette façon de faire ne permet pas de charger les noeuds enfants de la scène. On va donc le faire à notre façon.

Déjà il faut déjà charger la scène en mémoire pour cela on utilise `preload("res://scenes/[chemin vers la classe].tscn").instantiate()`

_Note : la méthode `.instantiate()` ne prend aucun argument_

De cette façon on a réussis à instancier la scène avec ses noeuds.

Probleme on ne lui a rien donnée comme "classe de données" (les classes vu au dessus)

Pour cela on va crée notre propre méthode de construction `setup()` Chaque classe d'affichage (soit chaque scène) va avoir cette methode

Notre méthode `setup()' ne va servir qu'à passer en argument la classe nécessaire à la création de la scène

Pour modifier les noeuds fils on le fera quand la fonction par defaut de Godot : `_ready()`

Celle ci est appelé automatique lorsque le noeud est chargé dans la arbre de scene

Enfin pour que tout cela marche corréctement on doit avoir un attribut du type d'une "classe de données"

_Note : L'utilisation des mots "classe de donnée" fait réference aux classes qu'on a vu précedement qui ne vont contenir que des donnée utile à la création des classes d'affichage qui sont celle qu'on est entraint de voir_

### Interaction avec les noeuds de la scène

Une scene c'est comme une `window` en winform ou une page en HTML

Elle contient des elements appelé noeuds. Ces noeuds on des propriétés qu'on peut modifier soit via l'interface soit avec le code

Prenons l'exemple du noeud `Label`. Il a differents propriété parmis lesquels on retrouve `text` qui comme sont nom l'indique est le text du label.

Imaginons cette hierarchie :

On peut le modifer de cette façon

```gdscirpt

var label : Label = $MonLabel
```
