class_name Message



var m_sender: Enums.SenderType
var m_text: String
var m_response: Array[Response]


func _init(sender: String, text: String, responses: Array[Response]):
	var senderType
	match sender:
		"VIEWER":
			senderType = Enums.SenderType.VIEWER
		"STREAMER":
			senderType = Enums.SenderType.STREAMER
		"PARTY":
			senderType = Enums.SenderType.PARTY

	m_sender = senderType
	m_text = text
	m_response = responses
	pass


func chooseResponse(index: int):
	return m_response[index]


func getText() -> String:
	return m_text
