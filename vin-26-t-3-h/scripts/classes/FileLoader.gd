class_name FileLoader

const MESSAGE_VIEWERS_JSON_PATH = "res://content/messages_viewers.json"
const MESSAGE_RADICALIZATION_JSON_PATH = "res://content/messages_parties_radicalisation.json"
const MESSAGE_SENSITIZATION_JSON_PATH = "res://content/messages_parties_sensibilisation.json"
const TRAININGS_SENSITIZATION_JSON_PATH = "res://content/formations_sensibilisation.json"
const TRAININGS_RADICALIZATION_JSON_PATH = "res://content/formations_radicalisation.json"
const STREAM_SUBJECTS_JSON_PATH = "res://content/stream_subjects.json"
const STREAM_CHAT_JSON_PATH = "res://content/stream_chat.json"

var m_messages: Array[Dictionary]
var m_trainings: Array[Dictionary]
var m_streamChats: Dictionary
var m_streamSubjects: Array[Dictionary]



func _init() -> void:
	_loadMessages()
	_loadTrainings()
	_loadStreamChat()
	_loadStreamSubjects()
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

func _loadStreamChat():
	var streamChat :FileAccess = FileAccess.open(STREAM_CHAT_JSON_PATH, FileAccess.READ)
	
	if streamChat != null :
		var jsonString : String = streamChat.get_as_text()
		var json = JSON.new()
		var error := json.parse(jsonString)
		if error == OK:
			m_streamChats = json.data
		streamChat.close()
			
func _loadStreamSubjects():
	var streamSubjects :FileAccess = FileAccess.open(STREAM_SUBJECTS_JSON_PATH, FileAccess.READ)
	
	if streamSubjects != null :
		var jsonString : String = streamSubjects.get_as_text()
		var json = JSON.new()
		var error := json.parse(jsonString)
		if error == OK:
			if typeof(json.data) != TYPE_ARRAY:
				printerr("Le fichier ", streamSubjects.get_path(), " n'est pas du bon format. Doit commencer par un tableau mais commance par ", jsonString[0])
				return
			m_streamSubjects.append_array(json.data)
		streamSubjects.close()
			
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
				float(res.get("moneyEarned", 0.0)),
			)
			responsesObj.push_front(responseObj)
		return Message.new(randomMessage.sender, randomMessage.text, responsesObj)
	pass


func getMessagesBySender(senderType : Enums.SenderType, count : int = 4) -> Array[Message]:
	var targetSender : String = Enums.SenderType.keys()[senderType]
	var matching : Array[Dictionary] = []
	for msg : Dictionary in m_messages:
		if msg.get("sender", "") == targetSender:
			matching.append(msg)
	matching.shuffle()
	var result : Array[Message] = []
	for i in range(min(count, matching.size())):
		var raw : Dictionary = matching[i]
		var responsesObj : Array[Response] = []
		if typeof(raw.get("responses", null)) == TYPE_ARRAY:
			for res in raw.responses:
				responsesObj.append(Response.new(
					res.text,
					res.orientation,
					int(res.impact),
					float(res.trustLevelChange),
					float(res.get("moneyEarned", 0.0)),
					str(res.get("feedback", ""))
				))
		result.append(Message.new(raw.sender, raw.text, responsesObj))
	return result


func getRandomPseudos(count : int) -> Array[String]:
	var pool : Array = m_streamChats.get("pseudos", ["Viewer"]).duplicate()
	pool.shuffle()
	var pseudos : Array[String] = []
	for i in range(count):
		if pool.is_empty():
			pseudos.append("Viewer_" + str(i + 1))
		else:
			pseudos.append(str(pool[i % pool.size()]))
	return pseudos
	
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
			var skill = Skill.new(training.skill.name, training.skill.description, training.skill.effect, float(training.skill.get("bonus", 0.0)), float(training.skill.get("timeReduction", 0.0)))
			var questions : Array[Question]= []
			for question in training.quiz.questions:
				questions.append(Question.new(question.text, question.choices, question.correct))
			 
			var quiz = Quiz.new(training.quiz.title, questions)
			return Training.new(id, title, source, sourceUrl, orientation,cost, duration, skill, quiz)
	return null
	
func getStreamRoundCount() -> int:
	return m_streamSubjects.size()

func getStreamRound(id : int) -> Array[Stream]:
	var streams : Array[Stream] = []
	for streamRound : Dictionary in m_streamSubjects:
		if int(streamRound.id) == id:
			for s in streamRound.subjects:
				streams.append(Stream.new(s.subject, s.description, s.orientation, int(s.baseImpact), int(s.duration), float(s.donationRate), float(s.get("followersGain", 0.0)), str(s.get("type", ""))))
	return streams
	
func getRandomGeneralChat() -> ChatMessage:
	var pseudo = m_streamChats.pseudos.pick_random()
	var content = m_streamChats.chat.GENERAL.pick_random()
	return ChatMessage.new(pseudo, content)

	
func getRandomSensitizedChat() -> ChatMessage:
	var pseudo = m_streamChats.pseudos.pick_random()
	var content = m_streamChats.chat.SENSITIZE.pick_random()
	return ChatMessage.new(pseudo, content)

	
func getRandomRadicalizedChat() -> ChatMessage:
	var pseudo = m_streamChats.pseudos.pick_random()
	var content = m_streamChats.chat.RADICALIZE.pick_random()
	return ChatMessage.new(pseudo, content)

	
func getRandomNeutralChat() -> ChatMessage:
	var pseudo = m_streamChats.pseudos.pick_random()
	var content = m_streamChats.chat.NEUTRAL.pick_random()
	return ChatMessage.new(pseudo, content)


func getRandomChat(orientation : Enums.Orientation) -> ChatMessage:
	match orientation:
		Enums.Orientation.RADICALIZE:
			return getRandomRadicalizedChat()
		Enums.Orientation.SENSITIZE:
			return getRandomSensitizedChat()
		_:
			return getRandomNeutralChat()


func getRandomDonation(orientation : Enums.Orientation, amount : float) -> ChatMessage:
	var pseudo = m_streamChats.pseudos.pick_random()
	var key : String = Enums.Orientation.keys()[orientation]
	var template : String = m_streamChats.donations.get(key, ["{pseudo} a donné {amount} €"]).pick_random()
	var content : String = template.replace("{pseudo}", pseudo).replace("{amount}", "%.2f" % amount)
	return ChatMessage.new(pseudo, content)
