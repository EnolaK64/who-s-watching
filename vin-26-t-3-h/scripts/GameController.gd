extends Node

const HOURS_PER_DAY : int = 8
const START_MONEY : float = 100.0
const START_VIEWERS : int = 100
const MAX_DAYS : int = 7
const GAME_OVER_RATE : float = 0.5


var m_day : int = 1
var m_player
var m_community
var m_log
var m_messages : Array = []
var m_view
var m_dayStartMoney : float = 0.0
var m_dayStartFollowers : int = 0
var m_dayStartSensitized : int = 0
var m_dayStartRadicalized : int = 0

var m_loader : FileLoader
var m_streamNumber : int = 0
var m_streamView = null  

func _ready() -> void:
	m_player = Player.new(HOURS_PER_DAY, START_MONEY)
	m_community = Community.new(START_VIEWERS)
	m_log = FullLog.new()
	m_loader = FileLoader.new()
	startDay()



func startDay() -> void:
	m_player.setTime(HOURS_PER_DAY)
	m_dayStartMoney = m_player.getMoney()
	m_dayStartFollowers = m_community.getFollowers()
	m_dayStartSensitized = m_community.getSensitizedCount()
	m_dayStartRadicalized = m_community.getRadicalizedCount()
	print("Jour ", m_day, " : ", HOURS_PER_DAY, " h disponibles")
	# TODO : afficher le menu du jour (écran de Kevin)
	# en attendant, pour tester, on ouvre directement le stream :
	openStream()


func endDay() -> void:
	m_log.addDay(LogData.new(
		m_day,
		max(0, m_community.getSensitizedCount() - m_dayStartSensitized),
		max(0, m_community.getRadicalizedCount() - m_dayStartRadicalized),
		max(0, m_dayStartFollowers - m_community.getFollowers()),
		maxf(0.0, m_player.getMoney() - m_dayStartMoney)
	))
	if checkGameOver():
		print("GAME OVER")   # TODO : écran de fin
		return
	m_day += 1
	if m_day > MAX_DAYS:
		print("Fin de la partie")   # TODO : écran de fin
		return
	startDay()


func checkTime(hours : float) -> bool:
	return m_player.getTime() >= hours


func checkGameOver() -> bool:
	return m_community.getRadicalizationRate() >= GAME_OVER_RATE


func _onActionChosen(action) -> void:
	if action is Message:
		action.setTimeMultiplier(m_player.getTimeMultiplier())

	if not checkTime(action.getTimeUsed()):
		print("Pas assez de temps pour cette action")
		return

	action.execute(m_player, m_community)   
	m_player.useTime(action.getTimeUsed())

	if action is Stream:
		m_streamView.startLive(action, action.getResult(), m_community.getFollowers())
	# TODO : Training et Message


func openStream() -> void:
	var roundCount : int = m_loader.getStreamRoundCount()
	if roundCount == 0:
		printerr("Aucun sujet de stream")
		return
	var subjects : Array[Stream] = m_loader.getStreamRound(min(m_streamNumber + 1, roundCount))
	if not subjects.any(func(stream : Stream) -> bool: return checkTime(stream.getTimeUsed())):
		endDay()
		return
	m_streamNumber += 1

	m_streamView = FactoryScene.getStreamView(subjects, m_loader)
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
