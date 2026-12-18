class_name Response
extends RefCounted

var m_text : String
var m_orientation : Enums.Orientation
var m_impact : int
var m_trustLevelChange : float
var m_moneyEarned : float
var m_feedback : String

func _init(text: String, orientation : String, impact: int, trustLevelChange : float, moneyEarned : float = 0.0, feedback : String = "") :
	m_text = text
	m_orientation = Enums.Orientation.get(orientation, Enums.Orientation.NEUTRAL)
	m_impact = impact
	m_trustLevelChange = trustLevelChange
	m_moneyEarned = moneyEarned
	m_feedback = feedback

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

func getFeedback() -> String:
	return m_feedback
