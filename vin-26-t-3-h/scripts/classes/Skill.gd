class_name Skill

var m_name : String
var m_description : String
var m_effect : Enums.SkillEffect
var m_obtainedRate: float


func _init(name : String, description : String, effect : String, obtainedRate : float) :
	m_name = name
	m_description = description
	m_effect = Enums.SkillEffect.get(effect, -1) # le -1 c'est dans le cas où le string n'a pas d'enum correspondant
	m_obtainedRate = obtainedRate
	pass

func increaseRate(amount : float):
	m_obtainedRate *= amount

func setRate(newRate : float):
	m_obtainedRate = newRate
	
func getEffect() -> Enums.SkillEffect:
	return m_effect
	
func getRate() -> float:
	return m_obtainedRate
