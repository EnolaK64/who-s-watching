class_name Message



var m_sender: Enums.SenderType
var m_text: String
var m_response: Array[Response]


func _init(sender: String, text: String, responses: Array[Response]):
	m_sender = Enums.SenderType.get(sender)
	m_text = text
	m_response = responses


func chooseResponse(index: int):
	return m_response[index]

func getText() -> String:
	return m_text
