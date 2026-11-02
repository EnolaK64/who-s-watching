class_name Partyss

var m_name : String
var m_trustLevel : float  


func _init(name : String = "Groupe inconnu", trustLevel : float = 0.5) -> void:
	m_name = name
	m_trustLevel = clampf(trustLevel, 0.0, 1.0)


func changeTrust(amount : float) -> void:
	m_trustLevel = clampf(m_trustLevel + amount, 0.0, 1.0)


func getTrustLevel() -> float:
	return m_trustLevel


func getName() -> String:
	return m_name
