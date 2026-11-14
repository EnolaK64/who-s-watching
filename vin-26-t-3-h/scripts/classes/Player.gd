class_name Player

var m_time : int
var m_money : float
var m_skills : Array[Skill]

signal statsChanged()

func _init(time : int, money : float):
	m_time = time
	m_money = money

func useMoney(amount : float):
	m_money -= amount
	statsChanged.emit()

func earnMoney(amount : float):
	m_money += amount
	statsChanged.emit()

func useTime(amount : int):
	m_time -= amount
	statsChanged.emit()
	

func addSkill(skill: Skill):
	m_skills.append(skill)
	statsChanged.emit()
	

func getMultiplier(effect : Enums.SkillEffect) -> float: 
	var mult : float = 1
	
	for skill : Skill in m_skills:
		if skill.getEffect() == effect :
			mult *= skill.getRate()
	return mult
	# NOTE: pas sûr que c'est ça le but de la fonction
 
