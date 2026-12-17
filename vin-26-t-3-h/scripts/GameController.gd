extends Node

const HOURS_PER_DAY: int = 8
const START_MONEY: float = 100.0
const START_VIEWERS: int = 100
const MAX_DAYS: int = 7
const GAME_OVER_RATE: float = 0.5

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

var m_loader: FileLoader
var m_streamNumber: int = 0
var m_streamView = null
var m_desktop = null


func _ready() -> void:
	add_to_group("game")
	m_player = Player.new(HOURS_PER_DAY, START_MONEY)
	m_community = Community.new(START_VIEWERS)
	m_log = FullLog.new()
	m_loader = FileLoader.new()
	m_desktop = SceneLoader.getBaseDesktop(m_player, m_community, m_day, MAX_DAYS)
	m_desktop.streamClicked.connect(openStream)
	m_desktop.homeClicked.connect(_onHomeClicked)
	m_desktop.powerClicked.connect(_onPowerClicked)
	m_desktop.messageClicked.connect(
		func() -> void:
			print("TODO : ouvrir les messages"),
	)
	m_desktop.trainingClicked.connect(openTraining)
	m_desktop.appearanceClicked.connect(openAppearance)
	# TODO : messageClicked, trainingClicked et mailClicked (applis pas encore faites)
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
		maxf(0.0, m_player.getMoney() - m_dayStartMoney),
		max(0, m_community.getFollowers() - m_dayStartFollowers)
	))
	if checkGameOver():
		print("GAME OVER") # TODO : écran de fin
		return
	m_day += 1
	if m_day > MAX_DAYS:
		print("Fin de la partie") # TODO : écran de fin
		return
	startDay()


func checkTime(hours: float) -> bool:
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
	var roundCount: int = m_loader.getStreamRoundCount()
	if roundCount == 0:
		printerr("Aucun sujet de stream")
		return
	var subjects: Array[Stream] = m_loader.getStreamRound(min(m_streamNumber + 1, roundCount))
	if not _hasEnoughTimeForOneSubject(subjects):
		endDay()
		return
	m_streamNumber += 1

	m_streamView = SceneLoader.getStreamView(subjects, m_loader, m_player, m_community)
	m_streamView.subjectChosen.connect(_onActionChosen)
	m_streamView.streamFinished.connect(_onStreamFinished)
	m_desktop.openApp(m_streamView)


# Vrai s'il reste assez de temps pour faire au moins un des sujets
func _hasEnoughTimeForOneSubject(subjects: Array[Stream]) -> bool:
	for stream: Stream in subjects:
		if checkTime(stream.getTimeUsed()):
			return true
	return false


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


func openTraining() -> void:
	if m_desktop.hasOpenedApp():
		return
	var view = load("res://scenes/FormationScene.tscn").instantiate()
	m_desktop.openApp(view)

	var trainings : Array[Training] = []
	var owned : Array = []
	for title in m_loader.getAllTrainingsTitle():
		var training : Training = m_loader.getTrainingDetails(title)
		trainings.append(training)
		if _findSkill(training) != null:
			owned.append(training.getTitle())
	view.setOwned(owned)

	# Achat : seulement si la formation n'est pas déjà acquise
	view.trainingChosen.connect(func(training : Training) -> void:
		if _findSkill(training) == null:
			m_player.useMoney(training.getMoneyUsed())
			m_player.useTime(training.getTimeUsed())
		view.updateResources(m_player.getMoney(), m_player.getTime()))

	# Fin du quiz : nouvelle compétence, ou meilleur score gardé
	view.quizFinished.connect(func(training : Training, answers : Array[int]) -> void:
		var score : float = training.getQuiz().getScore(answers)
		var skill : Skill = _giveSkill(training, score)
		view.showScore(score, skill)
		if m_player.getTime() <= 0:
			endDay()
			view.updateResources(m_player.getMoney(), m_player.getTime()))

	view.showTrainings(trainings, m_player.getMoney(), m_player.getTime())


# La compétence du joueur correspondant à cette formation (null s'il ne l'a pas)
func _findSkill(training : Training) -> Skill:
	for skill : Skill in m_player.getSkills():
		if skill.getName() == training.getSkill().getName():
			return skill
	return null


# Première fois : on ajoute la compétence. Ensuite : on garde le meilleur score.
func _giveSkill(training : Training, score : float) -> Skill:
	var skill : Skill = _findSkill(training)
	if skill == null:
		skill = training.createSkill(score)
		m_player.addSkill(skill)
	elif score > skill.getScore():
		skill.setScore(score)
	return skill
	
	# Données du journal : compétences du joueur et bilan de chaque jour terminé
func getJournalSkills() -> Array:
	return m_player.getSkills().map(func(skill : Skill) -> Dictionary:
		return {"name": skill.getName(), "value": skill.getScore()})


func getJournalDays() -> Array:
	return m_log.getDays().map(func(data : LogData) -> Dictionary:
		return {"day": data.getDay(), "sensitized": data.getSensitized(),
			"radicalized": data.getRadicalized(), "lost": data.getLost(),
			"gained": data.getGained(),
			"money": data.getMoneEarned()})
