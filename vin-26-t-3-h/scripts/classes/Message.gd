class_name Message

enum SenderType {
	PARTY,
	VIEWER,
	STREAMER,
}

var m_sender: SenderType
var m_text: String
var m_response: Array[Response]


func _init(sender: String, text: String, responses: Array[Response]):
	var senderType
	match sender:
		"VIEWER":
			senderType = SenderType.VIEWER
		"STREAMER":
			senderType = SenderType.STREAMER
		"PARTY":
			senderType = SenderType.PARTY

	m_sender = senderType


func _init(sender: String, text: String, responses: Array[Response]):
	var senderType
	match sender:
		"VIEWER":
			senderType = SenderType.VIEWER
		"STREAMER":
			senderType = SenderType.STREAMER
		"PARTY":
			senderType = SenderType.PARTY

	m_sender = senderType
	m_text = text
	m_response = responses
	pass


func chooseResponse(index: int):
	return m_response[index]


func getText() -> String:
	return m_text
