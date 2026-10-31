class_name FileLoader

const MESSAGE_VIEWERS_JSON_PATH = "res://content/messages_viewers.json"
const MESSAGE_RADICALIZATION_JSON_PATH = "res://content/messages_parties_radicalisation.json"
const MESSAGE_SENSITIZATION_JSON_PATH = "res://content/messages_parties_sensibilisation.json"
const TRAININGS_SENSITIZATION_JSON_PATH = "res://content/formations_sensibilisation.json"
const TRAININGS_RADICALIZATION_JSON_PATH = "res://content/formations_radicalisation.json"

var m_messages: Array[Dictionary]
var m_trainings: Array[Dictionary]


func _init() -> void:
	_loadMessages()
	_loadTrainings()
	pass


func _loadMessages():
	var messageViewer :FileAccess = FileAccess.open(MESSAGE_VIEWERS_JSON_PATH, FileAccess.READ)
	var messageRadicalization :FileAccess = FileAccess.open(MESSAGE_RADICALIZATION_JSON_PATH, FileAccess.READ)
	var messageSensitization :FileAccess = FileAccess.open(MESSAGE_SENSITIZATION_JSON_PATH, FileAccess.READ)
	
	var files : Array[FileAccess]= [messageViewer, messageRadicalization, messageSensitization]
	
	for file : FileAccess in files :
		if(file  != null):
			var json_string : String = file.get_as_text()
			var json = JSON.new()
			var error := json.parse(json_string)
			if error == OK:
				if typeof(json.data) != TYPE_ARRAY:
					printerr("Le fichier ", file.get_path(), " n'est pas du bon format. Doit commencer par un tableau mais commance par ", json_string[0])
					return
				m_messages.append_array(json.data)
			file.close()

func _loadTrainings():
	var fileRadicalization : FileAccess = FileAccess.open(TRAININGS_RADICALIZATION_JSON_PATH, FileAccess.READ)
	var fileSensitization : FileAccess= FileAccess.open(TRAININGS_SENSITIZATION_JSON_PATH, FileAccess.READ)

	var files : Array[FileAccess] = [fileRadicalization, fileSensitization]
	for file : FileAccess in files :
		var json_string := file.get_as_text()
		var json = JSON.new()
		var error := json.parse(json_string)
		if error == OK:
			if typeof(json.data) != TYPE_ARRAY:
				printerr("Le fichier", file.get_path(), "n'est pas du bon format. Doit commencer par un tableau")
				return
			m_trainings.append_array(json.data)
		file.close()

func getRandomMessage():
	var randomMessage : Dictionary = m_messages.pick_random()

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
	
func getAllTrainingsTitle() -> Array[String]: 
	var trainingTitles : Array[String] = []
	for training : Dictionary in m_trainings:
		trainingTitles.append(training.title)
	return trainingTitles
	
func getTrainingDetails(title : String) -> Training:
	for training: Dictionary in m_trainings:
		if training.title == title:
			var id = training.id
			var source = training.source.description
			var sourceUrl = training.source.url
			var orientation = training.orientation
			var cost = training.cost
			var duration = training.duration
			var skill = Skill.new(training.skill.name, training.skill.description, training.skill.effect)
			var questions : Array[Question]= []
			for question in training.quiz:
				questions.append(Question.new(question.text, question.choices, question.correct))
			 
			var quiz = Quiz.new(training.quiz.title, questions)
			return Training.new(id, title, source, sourceUrl, orientation,cost, duration, skill, quiz)
	return null
