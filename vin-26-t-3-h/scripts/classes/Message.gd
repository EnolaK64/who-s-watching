extends Node
class_name Message

enum SenderType {
	PARTY,
	VIEWER,
	STREAMER
	}

var m_sender := SenderType
var m_text : String
var m_response : Array[Response]

func _init(sender: SenderType, text: String, responses: Array[Response]):
	m_sender = sender
	m_text = text
	m_response = responses
	pass


func chooseResponse(index: int): 
	return m_response[index]
	
