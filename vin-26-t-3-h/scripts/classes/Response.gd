class_name Response
extends RefCounted

var m_text : String
var m_orientation : Enums.Orientation
var m_impact : int
var m_trustLevelChange : float
var m_moneyEarned : float

func _init(text: String, orientation : String, impact: int, trustLevelChange : float, moneyEarned : float = 0.0) :
	m_text = text

	var orientationType : Enums.Orientation = Enums.Orientation.NEUTRAL
	match orientation :
		"RADICALIZE":
			orientationType = Enums.Orientation.RADICALIZE
		"SENSITIZE":
			orientationType = Enums.Orientation.SENSITIZE
		"NEUTRAL":
			orientationType = Enums.Orientation.NEUTRAL

	m_orientation = orientationType
	m_impact = impact
	m_trustLevelChange = trustLevelChange
	m_moneyEarned = moneyEarned

func getText() -> String:
	return m_text

func getOrientation() -> Enums.Orientation:
	return m_orientation

func getImpact() -> int:
	return m_impact

func getTrustLevelChange() -> float:
	return m_trustLevelChange

func getMoneyEarned() -> float:
	return m_moneyEarned
