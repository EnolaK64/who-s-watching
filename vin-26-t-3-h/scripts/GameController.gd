extends Node

const HOURS_PER_DAY : int = 8
const START_MONEY : float = 100.0
const START_VIEWERS : int = 100
const MAX_DAYS : int = 7
const SUBJECTS_PER_STREAM : int = 3

# chemins provisoires
const STREAM_SUBJECTS_JSON_PATH = "res://content/stream_subjects.json"
const STREAM_CHAT_JSON_PATH = "res://content/stream_chat.json"

var m_day : int = 1
var m_player
var m_community
var m_log
var m_messages : Array = []
var m_view

var m_streamSubjects : Array[Stream] = []
var m_chatData : Dictionary = {}
var m_streamView = null  

func _ready() -> void:
	m_player = Player.new(HOURS_PER_DAY, START_MONEY)
	m_community = Community.new(START_VIEWERS)
	# m_log = FullLog.new()   <- quand Khosgerel l'aura fait
	m_streamSubjects = _loadStreamSubjects()
	m_chatData = _readJson(STREAM_CHAT_JSON_PATH)
	startDay()



func startDay() -> void:
	m_player.setTime(HOURS_PER_DAY)
	print("Jour ", m_day, " : ", HOURS_PER_DAY, " h disponibles")
	# TODO : afficher le menu du jour (écran de Kevin)
	# en attendant, pour tester, on ouvre directement le stream :
	openStream()


func endDay() -> void:
	# TODO : m_log.addDay(LogData.new(...)) quand FullLog existera
	if checkGameOver():
		print("GAME OVER")   # TODO : écran de fin
		return
	m_day += 1
	if m_day > MAX_DAYS:
		print("Fin de la partie")   # TODO : écran de fin
		return
	startDay()


func checkTime(hours : int) -> bool:
	return m_player.getTime() >= hours


func checkGameOver() -> bool:
	return m_community.getRadicalizedCount() > m_community.getFollowers() / 2


func _onActionChosen(action) -> void:
	if not checkTime(action.getTimeUsed()):
		print("Pas assez de temps pour cette action")
		return

	action.execute(m_player, m_community)   
	m_player.useTime(action.getTimeUsed())

	if action is Stream:
		m_streamView.startLive(action, action.getResult())
	# TODO : Training et Message


func openStream() -> void:
	# 3 sujets au hasard
	var subjects : Array[Stream] = m_streamSubjects.duplicate()
	subjects.shuffle()
	subjects = subjects.slice(0, SUBJECTS_PER_STREAM)

	#m_streamView = FactoryScene.getStreamView(subjects, m_chatData)
	m_streamView.subjectChosen.connect(_onActionChosen)
	m_streamView.streamFinished.connect(_onStreamFinished)
	add_child(m_streamView)  


func _onStreamFinished() -> void:
	m_streamView.queue_free()
	m_streamView = null
	# TODO : mettre à jour l'affichage des stats
	if m_player.getTime() <= 0:
		endDay()
	else:
		openStream()  
		

func _loadStreamSubjects() -> Array[Stream]:
	var streams : Array[Stream] = []
	var data : Dictionary = _readJson(STREAM_SUBJECTS_JSON_PATH)
	for s in data.get("subjects", []):
		streams.append(Stream.new(
			s.subject,
			s.description,
			s.orientation,
			int(s.baseImpact),
			int(s.duration),
			float(s.donationRate)
		))
	return streams


func _readJson(path : String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		printerr("Impossible d'ouvrir ", path)
		return {}
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(data) != TYPE_DICTIONARY:
		printerr("Le fichier ", path, " n'est pas du bon format")
		return {}
	return data
