class_name Training
extends Action
## Une formation que le joueur peut suivre.
## Elle coûte de l'argent et du temps. Après la lecture, le joueur répond à un Quiz :
## son score décide de la progression de la Skill associée.

var _id: int
var _title: String
var _source: String
var _source_url: String
var _orientation: Enums.Orientation
var _cost: float
var _duration: int
var _skill: Skill
var _quiz: Quiz

## Crée la formation. orientation est un nom comme "SENSITIZE" et url peut valoir null.
func _init(id: int, title: String, source: String, url: Variant, orientation: String, cost: float, duration: int, skill: Skill, quiz: Quiz) -> void:
	_id = id
	_title = title
	_source = source
	_source_url = _text_or_empty(url)
	_orientation = _to_enum(Enums.Orientation, orientation, Enums.Orientation.NEUTRAL) as Enums.Orientation
	_cost = cost
	_duration = duration
	_skill = skill
	_quiz = quiz

func get_time_used() -> int:
	return _duration
##Le prix de la formation.
func get_money_used() -> float:
	return _cost
## Une formation ne rapporte pas d'argent.
func get_money_earned() -> float:
	return 0.0

## Le joueur paie le prix et passe le temps de la formation.
## La compétence est donnée plus tard après le quiz avec method create_skill.
## Les types Player et Community seront ajoutés quand ces classes seront fusionnées.
func execute(player, _community) -> void:
	player.use_money(_cost)
	player.use_time(_duration)


## Fait progresser la compétence selon le [param score] du quiz (entre 0.0 et 1.0)
## et la renvoie, pour que le joueur puisse l'ajouter à ses compétences.
func create_skill(score: float) -> Skill:
	_skill.increase_rate(score)
	return _skill

func get_id() -> int:
	return _id
func get_title() -> String:
	return _title

##La description de la source des documents.
func get_source() -> String:
	return _source

##Le lien de la source(texte vide s'il n'y en a pas).
func get_source_url() -> String:
	return _source_url

##radicaliser, sensibiliser ou neutre
func get_orientation() -> Enums.Orientation:
	return _orientation

func get_cost() -> float:
	return _cost

##la durée de la formation en heures.
func get_duration() -> int:
	return _duration
##La compétence associée.
func get_skill() -> Skill:
	return _skill
func get_quiz() -> Quiz:
	return _quiz

##Transforme un nom(ex. "SENSITIZE")en valeur d'énumération.
##Si le nom n'existe pas, affiche un avertissement et renvoie fallback.
static func _to_enum(enum_dict: Dictionary, key: String, fallback: int) -> int:
	if enum_dict.has(key):
		return enum_dict[key]
	push_warning("Training : valeur inconnue \"%s\" dans le fichier de données" % key)
	return fallback

##Transforme une valeur du JSON en texte
static func _text_or_empty(value: Variant) -> String:
	if value == null:
		return ""
	return str(value)
