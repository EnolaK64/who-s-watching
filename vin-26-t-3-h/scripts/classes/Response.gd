class_name Response
extends Node

var m_text : String
var m_orientation : Enums.Orientation
var m_impact : int
var m_trustLevelChange : float

func _init(text: String, orientation : String, impact: int, trustLevelChange : float) :
	m_text = text
	
	var orientationType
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
	
