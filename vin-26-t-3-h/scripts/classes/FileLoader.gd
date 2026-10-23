class_name FileLoader

const MESSAGE_JSON_PATH = "res://content/messages.json"
const TRAININGS_JSON_PATH = "res://content/trainings.json"

var m_messages: Variant
var m_trainings: Variant


func _init() -> void:
	_loadMessages()
	pass


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _loadMessages():
	var file := FileAccess.open(MESSAGE_JSON_PATH, FileAccess.READ)
	var json_string := file.get_as_text()
	var json = JSON.new()
	var error := json.parse(json_string)
	if error == OK:
		m_messages = json.data
		if typeof(m_messages) != TYPE_ARRAY:
			printerr("message n'est pas du bon format. Doit commencer par un tableau")
	file.close()
	pass


func _loadTrainings():
	var file := FileAccess.open(TRAININGS_JSON_PATH, FileAccess.READ)
	var json_string := file.get_as_text()
	var json = JSON.new()
	var error := json.parse(json_string)
	if error == OK:
		m_trainings = json.data
		if typeof(m_trainings) == TYPE_ARRAY:
			assert(
				m_trainings == TYPE_ARRAY,
				"message n'est pas du bon format. Doit commencer par un tableau",
			)
	file.close()
	pass


func getRandomMessage():
	var randomIndex = randi_range(0, m_messages.size() - 1)
	var randomMessage = m_messages[randomIndex]

	if typeof(randomMessage.responses) == TYPE_ARRAY:
		var responses = randomMessage.responses
		var responsesObj: Array[Response] = []
		for res in responses:
			var responseObj = Response.new(
				res.text,
				res.orientation,
				res.impact,
				res.trustLevelChange,
			)
			responsesObj.push_front(responseObj)
		return Message.new(randomMessage.sender, randomMessage.text, responsesObj)

	pass
