extends Node

const HOURS_PER_DAY: int = 8
const START_MONEY: float = 100.0
const START_VIEWERS: int = 100
const MAX_DAYS: int = 7
const GAME_OVER_RATE: float = 0.5
const QUIZ_HOURS : float = 0.5
const MESSAGES_PER_DAY: int = 4
const MAILS_PER_DAY: int = 3
# abonnés perdus si aucun stream dans la journée (5 %)
const NO_STREAM_DECAY: float = 0.05
# effets du soir : bonus de la compétence x 10 % (ex : bonus 0.3 -> 3 % par nuit)
const NIGHT_EFFECT_FACTOR: float = 0.1
# seconde chance : la barre redescend à 40 % au lieu de l'arrestation
const SECOND_CHANCE_RATE: float = 0.4


var m_day: int = 1
var m_player
var m_community
var m_log
var m_messages: Array = []
var m_view
var m_dayStartMoney: float = 0.0
var m_dayStartFollowers: int = 0
var m_dayStartSensitized: int = 0
var m_dayStartRadicalized: int = 0
var m_streamedToday: bool = false
var m_secondChanceUsed: bool = false

var m_loader: FileLoader
var m_streamNumber: int = 0
var m_streamView = null
var m_currentStream: Stream = null
var m_desktop = null
var m_dailyViewerMessages: Array[Message] = []
var m_dailyViewerNames: Array[String] = []
var m_dailyPartyMessages: Array[Message] = []
var m_dailyPartyNames: Array[String] = []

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
	m_desktop.trainingClicked.connect(openTraining)
	m_desktop.appearanceClicked.connect(openAppearance)
	m_desktop.messageClicked.connect(openMessages)
	m_desktop.mailClicked.connect(openMails)
	# réduire fait comme fermer pour toutes les applis, sauf le quiz qui gère le sien
	m_desktop.appMinimizeClicked.connect(_onHomeClicked)
	m_desktop.appCloseClicked.connect(_onHomeClicked)
	m_desktop.minimizedAppClicked.connect(_restoreMinimizedApp)
	add_child(m_desktop)
	startDay()


func startDay() -> void:
	m_player.setTime(HOURS_PER_DAY)
	m_streamedToday = false
	m_desktop.setDay(m_day)
	m_dayStartMoney = m_player.getMoney()
	m_dayStartFollowers = m_community.getFollowers()
	m_dayStartSensitized = m_community.getSensitizedCount()
	m_dayStartRadicalized = m_community.getRadicalizedCount()
	m_dailyViewerMessages = m_loader.getMessagesBySender(Enums.SenderType.VIEWER, MESSAGES_PER_DAY)
	m_dailyViewerNames = m_loader.getRandomPseudos(m_dailyViewerMessages.size())
	m_dailyPartyMessages = m_loader.getMessagesBySender(Enums.SenderType.PARTY, MAILS_PER_DAY)
	m_dailyPartyNames.clear()
	for i in range(m_dailyPartyMessages.size()):
		m_dailyPartyNames.append("Partenaire #" + str(i + 1))
	print("Jour ", m_day, " : ", HOURS_PER_DAY, " h disponibles")
	# Le joueur choisit son action en cliquant sur une icône du bureau


func endDay() -> void:
	# pas de stream aujourd'hui = perte d'abonnés
	if not m_streamedToday:
		m_community.gainedFollowers(-roundi(m_community.getFollowers() * NO_STREAM_DECAY))
	_applyNightEffects()
	m_log.addDay(
		LogData.new(
			m_day,
			max(0, m_community.getSensitizedCount() - m_dayStartSensitized),
			max(0, m_community.getRadicalizedCount() - m_dayStartRadicalized),
			max(0, m_dayStartFollowers - m_community.getFollowers()),
			maxf(0.0, m_player.getMoney() - m_dayStartMoney),
			max(0, m_community.getFollowers() - m_dayStartFollowers),
		)
	)
	if checkGameOver():
		print("GAME OVER") # TODO : écran de fin
		SceneLoader.openEndMenu()

		return
	m_day += 1
	if m_day > MAX_DAYS:
		print("Fin de la partie") # TODO : écran de fin
		SceneLoader.openEndMenu()
		return
	startDay()


func checkTime(hours: float) -> bool:
	return m_player.getTime() >= hours


func checkGameOver() -> bool:
	if m_community.getRadicalizationRate() < GAME_OVER_RATE:
		return false
	# signaleur de confiance : une seule fois, on évite l'arrestation
	if m_player.hasEffect(Enums.SkillEffect.PREVENT_GAME_OVER) and not m_secondChanceUsed:
		m_secondChanceUsed = true
		var target: int = roundi(m_community.getFollowers() * SECOND_CHANCE_RATE)
		m_community.deradicalize(m_community.getRadicalizedCount() - target)
		return false
	return true


# effets des compétences qui agissent chaque soir, même sans rien faire
func _applyNightEffects() -> void:
	var neutral: int = m_community.getNeutralCount()
	# chambre d'écho : des neutres se radicalisent
	var drift: int = roundi(neutral * m_player.getEffectBonus(Enums.SkillEffect.PASSIVE_DRIFT) * NIGHT_EFFECT_FACTOR)
	# prébunking : des neutres deviennent résistants (sensibilisés)
	var resist: int = roundi(neutral * m_player.getEffectBonus(Enums.SkillEffect.RESISTANCE) * NIGHT_EFFECT_FACTOR)
	m_community.moveViewers(drift - resist)
	# pharos : des radicalisés sont signalés et sortent de la radicalisation
	var reported: int = roundi(m_community.getRadicalizedCount() * m_player.getEffectBonus(Enums.SkillEffect.REPORT_CONTENT) * NIGHT_EFFECT_FACTOR)
	m_community.deradicalize(reported)


func _onActionChosen(action) -> void:
	if action is Message:
		action.setTimeMultiplier(m_player.getTimeMultiplier())

	if not checkTime(action.getTimeUsed()):
		print("Pas assez de temps pour cette action")
		return

	# Les gains d'un stream ne s'affichent sur le bureau qu'à la fin du live
	var viewersBefore: int = m_community.getFollowers()
	if action is Stream:
		m_streamedToday = true
		m_desktop.setLocked(true)

	action.execute(m_player, m_community)
	m_player.useTime(action.getTimeUsed())

	if action is Stream:
		m_streamView.startLive(action, action.getResult(), viewersBefore)
	# TODO : Training et Message


func openStream() -> void:
	if not _closeOpenedApp():
		return
	if _endDayIfNothingToDo():
		return
	var roundCount: int = m_loader.getStreamRoundCount()
	if roundCount == 0:
		printerr("Aucun sujet de stream")
		return
	var subjects: Array[Stream] = m_loader.getStreamRound(min(m_streamNumber + 1, roundCount))
	for stream: Stream in subjects:
		stream.setTimeMultiplier(m_player.getTimeMultiplier())
	if not _hasEnoughTimeForOneSubject(subjects):
		endDay()
		return
	m_streamNumber += 1

	m_streamView = SceneLoader.getStreamView(subjects, m_loader, m_player, m_community)
	m_streamView.subjectChosen.connect(_onActionChosen)
	m_streamView.liveEnded.connect(m_desktop.setLocked.bind(false))
	m_streamView.streamFinished.connect(_onStreamFinished)
	m_desktop.openApp(m_streamView, "Stream")


# clic sur stream, messages, mails ou formation alors qu'il ne reste plus assez de temps
# pour aucune action : on passe au jour suivant au lieu d'ouvrir l'appli
func _endDayIfNothingToDo() -> bool:
	if _hasTimeForAnyAction():
		return false
	endDay()
	return true


func _hasTimeForAnyAction() -> bool:
	# stream : un des sujets du prochain stream
	var roundCount: int = m_loader.getStreamRoundCount()
	if roundCount > 0:
		var subjects: Array[Stream] = m_loader.getStreamRound(min(m_streamNumber + 1, roundCount))
		for stream: Stream in subjects:
			stream.setTimeMultiplier(m_player.getTimeMultiplier())
		if _hasEnoughTimeForOneSubject(subjects):
			return true
	# messages et mails : un message pas encore répondu
	for message: Message in m_dailyViewerMessages + m_dailyPartyMessages:
		message.setTimeMultiplier(m_player.getTimeMultiplier())
		if not message.isAnswered() and checkTime(message.getTimeUsed()):
			return true
	# formation : formation + quiz, et assez d'argent (moitié prix si déjà acquise)
	for title in m_loader.getAllTrainingsTitle():
		var training: Training = m_loader.getTrainingDetails(title)
		var price: float = training.getCost() / 2.0 if _findSkill(training) != null else training.getCost()
		if checkTime(training.getTimeUsed() + QUIZ_HOURS) and m_player.getMoney() >= price:
			return true
	return false


# Vrai s'il reste assez de temps pour faire au moins un des sujets
func _hasEnoughTimeForOneSubject(subjects: Array[Stream]) -> bool:
	for stream: Stream in subjects:
		if checkTime(stream.getTimeUsed()):
			return true
	return false


func _onStreamFinished() -> void:
	if m_currentStream != null:
		m_currentStream.applyResult(m_player, m_community)
		m_currentStream = null
	m_streamView.queue_free()
	m_streamView = null
	# on revient sur le bureau, le joueur choisit sa prochaine action
	if m_player.getTime() <= 0:
		endDay()


# ferme l'appli ouverte pour pouvoir en ouvrir une autre depuis la barre des tâches
# renvoie faux si on est en plein stream, là on ne peut rien ouvrir d'autre
func _closeOpenedApp() -> bool:
	if not m_desktop.hasOpenedApp():
		return true
	if m_streamView != null and m_streamView.isLive():
		return false
	_onHomeClicked()
	return true


# bouton du quiz réduit dans la barre des tâches
func _restoreMinimizedApp() -> void:
	var app = m_desktop.getMinimizedApp()
	if app == null:
		return
	# si formation est encore ouverte on ne la ferme pas, on réaffiche juste le quiz
	if not app.visible and not _closeOpenedApp():
		return
	m_desktop.restoreMinimizedApp()
	app.restoreQuiz()


# Icône ordi de la barre des tâches : on ferme l'appli ouverte et on revient au bureau
func _onHomeClicked() -> void:
	# pendant le direct on ne peut pas quitter, il faut finir le stream
	if m_streamView != null and m_streamView.isLive():
		return
	if m_streamView != null:
		_onStreamFinished()
	else:
		m_desktop.closeApp()
		if m_player.getTime() <= 0:
			endDay()


func openMessages() -> void:
	if not _closeOpenedApp():
		return
	if _endDayIfNothingToDo():
		return
	var view = SceneLoader.getMessagingView(
		"Messages privés (Viewers)",
		m_dailyViewerMessages,
		m_dailyViewerNames,
		m_player,
	)
	view.responseChosen.connect(_onActionChosen)
	view.closed.connect(_onMessagingClosed)
	m_desktop.openApp(view, "Messages")


func openMails() -> void:
	if not _closeOpenedApp():
		return
	if _endDayIfNothingToDo():
		return
	var view = SceneLoader.getMessagingView(
		"Boîte Mail (Partis & Associations)",
		m_dailyPartyMessages,
		m_dailyPartyNames,
		m_player,
	)
	view.responseChosen.connect(_onActionChosen)
	view.closed.connect(_onMessagingClosed)
	m_desktop.openApp(view, "Mail")


func _onMessagingClosed() -> void:
	m_desktop.closeApp()
	if m_player.getTime() <= 0:
		endDay()


# Appli Apparence : choix du fond d'écran du bureau
func openAppearance() -> void:
	if not _closeOpenedApp():
		return
	var appearanceView = SceneLoader.getAppearanceView()
	appearanceView.wallpaperChosen.connect(_onWallpaperChosen)
	m_desktop.openApp(appearanceView, "Apparence")


func _onWallpaperChosen(texture: Texture2D) -> void:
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


func _input(event: InputEvent) -> void:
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
	# la partie est supprimée, la prochaine repartira de zéro quand on recliquera sur play
	SceneLoader.goToStartingMenu()


func _onPauseQuit() -> void:
	get_tree().paused = false
	get_tree().quit()


func openTraining() -> void:
	if not _closeOpenedApp():
		return
	# si le quiz est réduit on le rouvre au lieu d'ouvrir une deuxième formation
	if m_desktop.hasMinimizedApp():
		_restoreMinimizedApp()
		return
	if _endDayIfNothingToDo():
		return
	var view = load("res://scenes/FormationScene.tscn").instantiate()
	m_desktop.openApp(view, "Formation")
	view.quizRunningChanged.connect(m_desktop.setTaskbarLocked)
	# si formation est fermée pendant le quiz la barre ne doit pas rester bloquée
	view.tree_exited.connect(m_desktop.setTaskbarLocked.bind(false))
	view.quizMinimized.connect(
		func() -> void:
			m_desktop.minimizeApp(preload("res://content/scene_assets/Desktop/quizIcon.svg"), "Quiz"),
	)
	view.minimizedQuizDropped.connect(m_desktop.dropMinimizedApp)

	var trainings: Array[Training] = []
	var owned: Array = []
	for title in m_loader.getAllTrainingsTitle():
		var training: Training = m_loader.getTrainingDetails(title)
		trainings.append(training)
		if _findSkill(training) != null:
			owned.append(training.getTitle())
	view.setOwned(owned)

	# on paye en lançant le quiz (moitié prix si on repasse la formation)
	view.quizStarted.connect(func(_training : Training, price : float) -> void:
		m_player.useMoney(price)
		view.updateResources(m_player.getMoney(), m_player.getTime()))
	# quiz fermé avant la fin : la formation est achetée mais avec un score de 0
	view.quizAbandoned.connect(_onQuizAbandoned.bind(view))
	# Fin du quiz : le temps est retiré maintenant, nouvelle compétence ou meilleur score gardé
	view.quizFinished.connect(
		func(training: Training, answers: Array[int]) -> void:
			m_player.useTime(training.getTimeUsed() + QUIZ_HOURS)
			view.updateResources(m_player.getMoney(), m_player.getTime())
			var score: float = training.getQuiz().getScore(answers)
			var skill: Skill = _giveSkill(training, score)
			view.showScore(score, skill)
			if m_player.getTime() <= 0:
				endDay()
				view.updateResources(m_player.getMoney(), m_player.getTime()),
	)

	view.showTrainings(trainings, m_player.getMoney(), m_player.getTime())


func _onQuizAbandoned(training: Training, view) -> void:
	m_player.useTime(training.getTimeUsed() + QUIZ_HOURS)
	_giveSkill(training, 0.0)
	# la partie est peut-être en train d'être supprimée (reset), dans ce cas on ne touche plus à rien
	if is_queued_for_deletion() or not is_inside_tree():
		return
	if is_instance_valid(view) and view.is_inside_tree() and not view.is_queued_for_deletion():
		view.updateResources(m_player.getMoney(), m_player.getTime())
	if m_player.getTime() <= 0:
		endDay()


func getCommunity():
	return m_community


# La compétence du joueur correspondant à cette formation (null s'il ne l'a pas)
func _findSkill(training: Training) -> Skill:
	for skill: Skill in m_player.getSkills():
		if skill.getName() == training.getSkill().getName():
			return skill
	return null


# Première fois : on ajoute la compétence. Ensuite : on garde le meilleur score.
func _giveSkill(training: Training, score: float) -> Skill:
	var skill: Skill = _findSkill(training)
	if skill == null:
		skill = training.createSkill(score)
		m_player.addSkill(skill)
	elif score > skill.getScore():
		skill.setScore(score)
	return skill

	# Données du journal : compétences du joueur et bilan de chaque jour terminé


func getJournalSkills() -> Array:
	return m_player.getSkills().map(
		func(skill: Skill) -> Dictionary:
			return { "name": skill.getName(), "value": skill.getScore() },
	)


func getJournalDays() -> Array:
	return m_log.getDays().map(
		func(data: LogData) -> Dictionary:
			return {
				"day": data.getDay(),
				"sensitized": data.getSensitized(),
				"radicalized": data.getRadicalized(),
				"lost": data.getLost(),
				"gained": data.getGained(),
				"money": data.getMoneEarned(),
			},
	)
