class_name Skill

var m_name : String
var m_description : String
var m_effect : Enums.SkillEffect
var m_obtainedRate: float = 1


func _init(name : String, description : String, effect : String) :
	m_name = name
	m_description = description
	m_effect = Enums.SkillEffect.get(effect, -1) # le -1 c'est dans le cas où le string n'a pas d'enum correspondant

func increaseRate(amount : float):
	m_obtainedRate *= amount

## Sert à definir le taux d'obtention pour la compétence
## Taux en pourcentage
func setRate(newRate : float): 
	m_obtainedRate = newRate
	
func getEffect() -> Enums.SkillEffect:
	return m_effect
	
## Retourne le taux de reussite au quiz pour la formation. 
## Exprimé en pourcetage
func getRate() -> float:
	return m_obtainedRate
