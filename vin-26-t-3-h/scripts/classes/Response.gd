class_name Response
extends Node

enum Orientation {
	RADICALIZE,
	SENSITIZE,
	NEUTRAL
}

var m_text : String
var m_orientation : Orientation
var m_impact : int
var m_trustLevelChange : float

func _init(text: String, orientation : String, impact: int, trustLevelChange : float) :
	m_text = text
	
	var orientationType
	match orientation :
		"RADICALIZE":
			orientationType = Orientation.RADICALIZE 
		"SENSITIZE":
			orientationType = Orientation.SENSITIZE
		"NEUTRAL":
			orientationType = Orientation.NEUTRAL
		
	
	m_orientation = orientationType
	m_impact = impact
	m_trustLevelChange = trustLevelChange
	
