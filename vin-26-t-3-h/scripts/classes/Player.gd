class_name Player

# les formations font gagner du temps, mais jamais plus de 25 %
const MIN_TIME_MULTIPLIER : float = 0.75

var m_time : float
var m_money : float
var m_skills : Array[Skill]

signal statsChanged()

func _init(time : float, money : float):
	m_time = time
	m_money = money

func useMoney(amount : float):
	m_money -= amount
	statsChanged.emit()

func earnMoney(amount : float):
	m_money += amount
	statsChanged.emit()

func useTime(amount : float):
	m_time = maxf(0.0, m_time - amount)
	statsChanged.emit()

func setTime(time : float):
	m_time = time
	statsChanged.emit()

func getTime() -> float:
	return m_time

func getMoney() -> float:
	return m_money

func addSkill(skill: Skill):
	m_skills.append(skill)
	statsChanged.emit()

func getSkills() -> Array[Skill]:
	return m_skills

func getImpactMultiplier(orientation : Enums.Orientation) -> float:
	var mult : float = 1.0
	if orientation == Enums.Orientation.NEUTRAL:
		return mult
	# seules les compétences STREAM_IMPACT de la même orientation comptent
	for skill : Skill in m_skills:
		if skill.getOrientation() == orientation and skill.getEffect() == Enums.SkillEffect.STREAM_IMPACT:
			mult += skill.getImpactMultiplier() - 1.0
	return mult

func getEffectMultiplier(effect : Enums.SkillEffect) -> float:
	var mult : float = 1.0
	for skill : Skill in m_skills:
		if skill.getEffect() == effect:
			mult += skill.getImpactMultiplier() - 1.0
	return mult

# somme des bonus d'un effet (0 si le joueur ne l'a pas)
func getEffectBonus(effect : Enums.SkillEffect) -> float:
	return getEffectMultiplier(effect) - 1.0

func hasEffect(effect : Enums.SkillEffect) -> bool:
	return getEffectBonus(effect) > 0.0

func getTimeMultiplier() -> float:
	var mult : float = 1.0
	for skill : Skill in m_skills:
		mult *= skill.getTimeMultiplier()
	return maxf(mult, MIN_TIME_MULTIPLIER)
