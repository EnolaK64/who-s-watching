class_name ChatMessage

var m_pseudo : String
var m_content : String

func _init(pseudo : String, content: String) -> void:
	m_pseudo = pseudo
	m_content = content

func getPseudo() -> String:
	return m_pseudo

func getContent() -> String:
	return m_content
