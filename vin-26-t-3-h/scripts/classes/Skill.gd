class_name Skill

var m_name : String
var m_description : String
var m_effect : Enums.SkillEffect
var m_orientation : Enums.Orientation = Enums.Orientation.NEUTRAL
var m_bonus : float
var m_timeReduction : float
var m_score : float = 1.0


func _init(name : String, description : String, effect : String, bonus : float = 0.0, timeReduction : float = 0.0) :
	m_name = name
	m_description = description
	m_effect = Enums.SkillEffect.get(effect, -1)
	m_bonus = bonus
	m_timeReduction = timeReduction

func setScore(score : float) -> void:
	m_score = clampf(score, 0.0, 1.0)

func setOrientation(orientation : Enums.Orientation) -> void:
	m_orientation = orientation

func getImpactMultiplier() -> float:
	return 1.0 + m_bonus * m_score

func getTimeMultiplier() -> float:
	return 1.0 - m_timeReduction * m_score

func getName() -> String:
	return m_name

func getDescription() -> String:
	return m_description

func getEffect() -> Enums.SkillEffect:
	return m_effect

func getOrientation() -> Enums.Orientation:
	return m_orientation

func getBonus() -> float:
	return m_bonus

func getTimeReduction() -> float:
	return m_timeReduction

func getScore() -> float:
	return m_score
