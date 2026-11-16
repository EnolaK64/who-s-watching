class_name Training
extends Action
## Une formation que le joueur peut suivre.
## Elle coûte de l'argent et du temps. Après la lecture, le joueur répond à un Quiz :
## son score décide de la progression de la Skill associée.

var m_id: int
var m_title: String
var m_source: String
var m_sourceUrl: String
var m_orientation: Enums.Orientation
var m_cost: float
var m_duration: int
var m_skill: Skill
var m_quiz: Quiz

## Crée la formation. orientation est un nom comme "SENSITIZE" et url peut valoir null.
func _init(id: int, title: String, source: String, url: Variant, orientation: String, cost: float, duration: int, skill: Skill, quiz: Quiz) -> void:
	m_id = id
	m_title = title
	m_source = source
	m_sourceUrl = Training._textOrEmpty(url)
	m_orientation = Training._toEnum(Enums.Orientation, orientation, Enums.Orientation.NEUTRAL) as Enums.Orientation
	m_cost = cost
	m_duration = duration
	m_skill = skill
	m_quiz = quiz

func getTimeUsed() -> int:
	return m_duration
##Le prix de la formation.
func getMoneyUsed() -> float:
	return m_cost
## Une formation ne rapporte pas d'argent.
func getMoneyEarned() -> float:
	return 0.0

## Le joueur paie le prix et passe le temps de la formation.
## La compétence est donnée plus tard après le quiz avec method create_skill.
## Les types Player et Community seront ajoutés quand ces classes seront fusionnées.
func execute(player, _community) -> void:
	player.useMoney(m_cost)
	player.useTime(m_duration)


## Fait progresser la compétence selon le [param score] du quiz (entre 0.0 et 1.0)
## et la renvoie, pour que le joueur puisse l'ajouter à ses compétences.
func createSkill(score: float) -> Skill:
	m_skill.increaseRate(score)
	return m_skill

func getId() -> int:
	return m_id
func getTitle() -> String:
	return m_title

##La description de la source des documents.
func getSource() -> String:
	return m_source

##Le lien de la source(texte vide s'il n'y en a pas).
func getSourceUrl() -> String:
	return m_sourceUrl

##radicaliser, sensibiliser ou neutre
func getOrientation() -> Enums.Orientation:
	return m_orientation

func getCost() -> float:
	return m_cost

##la durée de la formation en heures.
func getDuration() -> int:
	return m_duration
##La compétence associée.
func getSkill() -> Skill:
	return m_skill
func getQuiz() -> Quiz:
	return m_quiz

##Transforme un nom(ex. "SENSITIZE")en valeur d'énumération.
##Si le nom n'existe pas, affiche un avertissement et renvoie fallback.
static func _toEnum(enum_dict: Dictionary, key: String, fallback: int) -> int:
	if enum_dict.has(key):
		return enum_dict[key]
	push_warning("Training : valeur inconnue \"%s\" dans le fichier de données" % key)
	return fallback

##Transforme une valeur du JSON en texte
static func _textOrEmpty(value: Variant) -> String:
	if value == null:
		return ""
	return str(value)
