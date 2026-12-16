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
var m_desktop = null
var m_pauseMenu = null

func _ready() -> void:
	add_to_group("game")
	m_player = Player.new(HOURS_PER_DAY, START_MONEY)
	m_community = Community.new(START_VIEWERS)
	m_log = FullLog.new()
	m_loader = FileLoader.new()
	m_desktop = SceneLoader.getBaseDesktop(m_player, m_community, m_day, MAX_DAYS)
	m_desktop.streamClicked.connect(openStream)
	m_desktop.homeClicked.connect(_onHomeClicked)
	m_desktop.pauseClicked.connect(openPauseMenu)
	m_desktop.powerClicked.connect(_onPowerClicked)
	m_desktop.messageClicked.connect(func() -> void: print("TODO : ouvrir les messages"))
	m_desktop.trainingClicked.connect(func() -> void: print("TODO : ouvrir les formations"))
	m_desktop.appearanceClicked.connect(openAppearance)
	m_desktop.mailClicked.connect(func() -> void: print("TODO : ouvrir les mails"))
	add_child(m_desktop)
	startDay()



func startDay() -> void:
	m_player.setTime(HOURS_PER_DAY)
	m_desktop.setDay(m_day)
	m_dayStartMoney = m_player.getMoney()
	m_dayStartFollowers = m_community.getFollowers()
	m_dayStartSensitized = m_community.getSensitizedCount()
	m_dayStartRadicalized = m_community.getRadicalizedCount()
	print("Jour ", m_day, " : ", HOURS_PER_DAY, " h disponibles")
	# Le joueur choisit son action en cliquant sur une icône du bureau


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
	if m_desktop.hasOpenedApp():
		return
	var roundCount : int = m_loader.getStreamRoundCount()
	if roundCount == 0:
		printerr("Aucun sujet de stream")
		return
	var subjects : Array[Stream] = m_loader.getStreamRound(min(m_streamNumber + 1, roundCount))
	if not subjects.any(func(stream : Stream) -> bool: return checkTime(stream.getTimeUsed())):
		endDay()
		return
	m_streamNumber += 1

	m_streamView = SceneLoader.getStreamView(subjects, m_loader, m_player, m_community)
	m_streamView.subjectChosen.connect(_onActionChosen)
	m_streamView.streamFinished.connect(_onStreamFinished)
	m_desktop.openApp(m_streamView)  


func _onStreamFinished() -> void:
	m_streamView.queue_free()
	m_streamView = null
	# on revient sur le bureau, le joueur choisit sa prochaine action
	if m_player.getTime() <= 0:
		endDay()


# Icône ordi de la barre des tâches : on ferme l'appli ouverte et on revient au bureau
func _onHomeClicked() -> void:
	if m_streamView != null:
		_onStreamFinished()
	else:
		m_desktop.closeApp()


# Appli Apparence : choix du fond d'écran du bureau
func openAppearance() -> void:
	if m_desktop.hasOpenedApp():
		return
	var appearanceView = SceneLoader.getAppearanceView()
	appearanceView.wallpaperChosen.connect(_onWallpaperChosen)
	m_desktop.openApp(appearanceView)


func _onWallpaperChosen(texture : Texture2D) -> void:
	m_desktop.setWallpaper(texture)
	m_desktop.closeApp()


# Bouton power : on "éteint" l'ordi, la partie est mise en pause et on revient au menu principal
func _onPowerClicked() -> void:
	m_desktop.visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().root.add_child(SceneLoader.getMainMenuScene())


# Appelée par le menu principal quand on reclique sur Jouer
func resume() -> void:
	process_mode = Node.PROCESS_MODE_INHERIT
	m_desktop.visible = true


func _input(event : InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and m_desktop.visible and m_pauseMenu == null:
		get_viewport().set_input_as_handled()
		openPauseMenu()


func openPauseMenu() -> void:
	if m_pauseMenu != null:
		return
	get_tree().paused = true
	m_pauseMenu = SceneLoader.getPauseMenu(true)
	m_pauseMenu.resumeRequested.connect(_onPauseResume)
	m_pauseMenu.restartRequested.connect(_onPauseRestart)
	m_pauseMenu.quitRequested.connect(_onPauseQuit)
	get_tree().root.add_child(m_pauseMenu)


func _onPauseResume() -> void:
	get_tree().paused = false
	if m_pauseMenu != null:
		m_pauseMenu.queue_free()
		m_pauseMenu = null


func _onPauseRestart() -> void:
	_onPauseResume()
	remove_from_group("game")
	if m_desktop != null:
		m_desktop.queue_free()
		m_desktop = null
	var newGame := Node.new()
	newGame.name = "Game"
	newGame.set_script(load("res://scripts/GameController.gd"))
	get_tree().root.add_child(newGame)
	queue_free()


func _onPauseQuit() -> void:
	get_tree().paused = false
	get_tree().quit()
