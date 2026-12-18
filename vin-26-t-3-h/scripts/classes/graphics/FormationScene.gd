extends Control

signal quizFinished(training : Training, answers : Array[int])
# le joueur a cliqué sur réduire dans la barre du quiz
signal quizMinimized
# le quiz réduit est abandonné parce qu'on a lancé une autre formation
signal minimizedQuizDropped
# le joueur a payé et le quiz commence, price = prix payé (moitié prix si la formation est déjà acquise)
signal quizStarted(training : Training, price : float)
# le joueur ferme le quiz avant la fin : formation achetée mais score de 0
signal quizAbandoned(training : Training)
# vrai quand les questions sont à l'écran, faux quand le quiz est fini, fermé ou réduit
signal quizRunningChanged(running : bool)

const FILES : Array[String] = [
	"res://content/formations_sensibilisation.json",
	"res://content/formations_radicalisation.json",
]

var m_trainings : Array[Training] = []
var m_selected : Training = null
var m_questionIndex : int = 0
var m_answers : Array[int] = []
var m_money : float = INF
var m_time : float = INF
var m_list : VBoxContainer = null
const QUIZ_HOURS : float = 0.5

var m_owned : Array = []
var m_quizBar : WindowBar = null
var m_explainBar : WindowBar = null
# popup caché quand on réduit (explication ou quiz) et la formation qui va avec, null si rien n'est réduit
var m_minimizedPopup : Control = null
var m_minimizedTraining : Training = null
# vrai entre la première question et la fin du quiz
var m_quizRunning : bool = false


# Titres des formations déjà acquises (appelée par le contrôleur avant showTrainings)
func setOwned(titles : Array) -> void:
	m_owned = titles


func _isOwned(training : Training) -> bool:
	return training.getTitle() in m_owned


# repasser une formation déjà acquise coûte moitié prix
func _priceOf(training : Training) -> float:
	return training.getCost() / 2.0 if _isOwned(training) else training.getCost()


# le temps (formation + quiz) est le même la première fois et quand on repasse
func _hoursOf(training : Training) -> float:
	return training.getTimeUsed() + QUIZ_HOURS


func _canUse(training : Training) -> bool:
	return _priceOf(training) <= m_money and _hoursOf(training) <= m_time
	
@onready var screen : Control = get_node_or_null("FormationScreen")
@onready var listBack : Control = $FormationScreen/MainView/FormationListBack
@onready var template : BaseButton = $FormationScreen/MainView/FormationListBack/FormationBtn
@onready var startButton : BaseButton = $FormationScreen/MainView/FormationDetailsPanel/Formationbtn
@onready var explainPopup : Control = $FormationScreen/ExplicationsPopup
@onready var explainBox : Control = $FormationScreen/ExplicationsPopup/TextureRect
@onready var quizPopup : Control = $FormationScreen/QuizPopup

@onready var details : Control = $FormationScreen/MainView/FormationDetailsPanel/Description
@onready var quizBox : Control = $FormationScreen/QuizPopup/TextureRec
@onready var backButton : Button = $FormationScreen/QuizPopup/TextureRec/BackBtn
@onready var answerButtons : Array[BaseButton] = [
	$FormationScreen/QuizPopup/TextureRec/Formationbtn,
	$FormationScreen/QuizPopup/TextureRec/Formationbtn2,
	$FormationScreen/QuizPopup/TextureRec/Formationbtn3,
]
@onready var answerLabels : Array[Label] = [
	$FormationScreen/QuizPopup/TextureRec/Formationbtn/Label,
	$FormationScreen/QuizPopup/TextureRec/Formationbtn2/Option2,
	$FormationScreen/QuizPopup/TextureRec/Formationbtn3/Option3,
]
func setup(trainings : Array[Training], money : float, time : float) -> void:
	m_trainings = trainings
	m_money = money
	m_time = time
	
func _ready() -> void:
	if screen == null:
		push_error("Attache ce script au noeud racine FormationScene")
		return
	# Dans le jeu : le vrai bureau est déjà là
	if get_parent() != get_tree().root:
		var preview := get_node_or_null("BaseDesktop2")
		if preview != null:
			preview.queue_free()
		set_anchors_preset(Control.PRESET_TOP_LEFT)
		size = get_viewport_rect().size
		global_position = Vector2.ZERO
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ignoreMouse(screen)
		explainPopup.mouse_filter = Control.MOUSE_FILTER_STOP
		quizPopup.mouse_filter = Control.MOUSE_FILTER_STOP
		# on descend un peu le contenu pour laisser la place à la barre de fenêtre
		$FormationScreen/MainView.position.y += 12
	
	_setupNodes()
	startButton.pressed.connect(_onStartPressed)
	explainBox.get_node("QuizBtn").pressed.connect(_onQuizStartPressed)
	backButton.hide()
	backButton.pressed.connect(_onBackPressed)
	for i in answerButtons.size():
		answerButtons[i].pressed.connect(_onChoicePressed.bind(i))
	# Scène lancée seule : démo
	if get_parent() == get_tree().root:
		_runDemo()
	elif not m_trainings.is_empty():
		showTrainings(m_trainings, m_money, m_time)


func showTrainings(trainings : Array[Training], money : float = INF, time : float = INF) -> void:
	m_trainings = trainings
	m_money = money
	m_time = time
	for child in m_list.get_children():
		m_list.remove_child(child)
		child.queue_free()
	# Les formations acquises d'abord, les autres ensuite
	var ordered : Array[Training] = []
	for training in trainings:
		if _isOwned(training):
			ordered.append(training)
	for training in trainings:
		if not _isOwned(training):
			ordered.append(training)
	for training in ordered:
		var button : Button = template.duplicate()
		button.show()
		for child in button.get_children():
			child.hide()
		if _isOwned(training):
			button.text = "%s\nAcquise · repasser : %s € · %s h" % [training.getTitle(), _formatNumber(_priceOf(training)), _formatNumber(_hoursOf(training))]
		else:
			button.text = "%s\nCoût : %s € · %s h" % [training.getTitle(), _formatNumber(_priceOf(training)), _formatNumber(_hoursOf(training))]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size = Vector2(template.size.x, 80)
		button.add_theme_font_size_override("font_size", 13)
		
		m_list.add_child(button)
		button.pressed.connect(_select.bind(training))
		button.set_meta("training", training)
	explainPopup.hide()
	quizPopup.hide()
	if ordered.is_empty():
		_write(details.get_node("TitleLabel"), "Aucune formation disponible", 18)
		startButton.disabled = true
	else:
		_select(ordered[0])
	_updateList()
	

func updateResources(money : float, time : float) -> void:
	m_money = money
	m_time = time
	if m_selected != null:
		_select(m_selected)
	_updateList()
	
func showQuestion(question : Question) -> void:
	var total : int = m_selected.getQuiz().getQuestionCount()
	_write(quizBox.get_node("Question"), "%d/%d - %s" % [m_questionIndex + 1, total, question.getText()], 16)
	var choices : Array[String] = question.getChoices()
	for i in answerButtons.size():
		answerButtons[i].visible = i < choices.size()
		if i < choices.size():
			answerLabels[i].text = choices[i]


func showScore(score : float, skill : Skill) -> void:
	_markOwned(m_selected)
	var total : int = m_selected.getQuiz().getQuestionCount()
	var text : String = "Score : %d / %d (%d %%)" % [int(round(score * total)), total, int(round(score * 100.0))]
	if skill != null:
		text += "\n\nCompétence : %s\n%s" % [skill.getName(), skill.getDescription()]
	_write(quizBox.get_node("Question"), text, 16)
	for button in answerButtons:
		button.hide()
	backButton.show()
	quizPopup.show()


func _setupNodes() -> void:
	var scroll := ScrollContainer.new()
	scroll.position = template.position
	scroll.size = Vector2(template.size.x + 12, listBack.size.y - template.position.y * 2)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	listBack.add_child(scroll)
	m_list = VBoxContainer.new()
	m_list.add_theme_constant_override("separation", 10)
	scroll.add_child(m_list)
	template.hide()
	explainPopup.hide()
	quizPopup.hide()
	for label in answerLabels:
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 15)
	details.get_node("SourcesLabel").position.y -= 60
	_fitPopup(explainBox)
	_fitPopup(quizBox)
	# boutons réduire / agrandir / fermer dans le bandeau du haut, dès l'explication et pendant le quiz
	m_explainBar = _addPopupBar(explainBox)
	m_quizBar = _addPopupBar(quizBox)


func _addPopupBar(box : Control) -> WindowBar:
	var bar := WindowBar.new(false)
	bar.position = Vector2(box.size.x - 150, 16)
	bar.size = Vector2(140, 40)
	box.add_child(bar)
	bar.minimizeClicked.connect(_onQuizMinimized)
	bar.closeClicked.connect(_onQuizClosed)
	return bar


func _write(label : Label, text : String, fontSize : int, width : float = 0.0) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", fontSize)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if width > 0.0:
		label.custom_minimum_size.x = width
		label.size.x = width
	else:
		label.size.x = (label.get_parent() as Control).size.x - label.position.x * 2


# Description et explication, lues dans les JSON
func _readEntry(title : String) -> Dictionary:
	for path in FILES:
		var data = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data == null:
			continue
		for entry : Dictionary in data:
			if entry["title"] == title:
				return entry
	return {}


func _select(training : Training) -> void:
	m_selected = training
	var entry : Dictionary = _readEntry(training.getTitle())
	_write(details.get_node("TitleLabel"), training.getTitle(), 18)
	_write(details.get_node("DurationLabel"), "Durée : %d h" % int(training.getDuration()), 15)
	_write(details.get_node("DescriptionLabel"), "Description : " + str(entry.get("description", "")), 15, 630)
	_write(details.get_node("SourcesLabel"), "Sources : " + training.getSource(), 11, 630)
	var usable : bool = _canUse(training)
	startButton.disabled = not usable
	startButton.modulate = Color.WHITE if usable else Color(1, 1, 1, 0.5)
	var buttonLabel : Label = startButton.get_node("Label")
	var price : String = _formatNumber(_priceOf(training))
	var hours : String = _formatNumber(_hoursOf(training))
	if usable:
		var action : String = "Repasser la formation" if _isOwned(training) else "Passer la formation"
		buttonLabel.text = "%s : %s € · %s h" % [action, price, hours]
	elif _priceOf(training) > m_money:
		buttonLabel.text = "Pas assez d'argent (%s € nécessaires)" % price
	else:
		buttonLabel.text = "Pas assez de temps (%s h nécessaires)" % hours


# 2 -> "2", 2.5 -> "2.5"
func _formatNumber(value : float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	return "%.1f" % value

# ouvre l'explication de la formation, on ne paye qu'en cliquant sur le bouton du quiz
func _onStartPressed() -> void:
	# on lance une autre formation, le quiz qui était réduit est perdu
	if m_minimizedPopup != null:
		# déjà payé : il compte comme abandonné
		if m_quizRunning:
			_setQuizRunning(false)
			_markOwned(m_minimizedTraining)
			quizAbandoned.emit(m_minimizedTraining)
		m_minimizedPopup = null
		m_minimizedTraining = null
		minimizedQuizDropped.emit()
	quizPopup.hide()
	backButton.hide()
	var quizButton : Button = explainBox.get_node("QuizBtn")
	quizButton.text = "Payer %s € et passer le quiz" % _formatNumber(_priceOf(m_selected))
	var title : Label = explainBox.get_node("FormName")
	# on laisse de la place à droite pour les boutons de la barre
	title.position.x = 150
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_write(title, m_selected.getTitle(), 18)
	var lines := PackedStringArray(_readEntry(m_selected.getTitle()).get("explanation", []))
	_write(explainBox.get_node("FormExplanation"), "• " + "\n• ".join(lines), 15)
	explainPopup.show()


func _onQuizStartPressed() -> void:
	m_answers.clear()
	m_questionIndex = 0
	# on paye ici, le temps est retiré à la fin du quiz
	quizStarted.emit(m_selected, _priceOf(m_selected))
	explainPopup.hide()
	var questions : Array[Question] = m_selected.getQuiz().getQuestions()
	if questions.is_empty():
		quizFinished.emit(m_selected, m_answers)
		return
	quizPopup.show()
	showQuestion(questions[0])
	_setQuizRunning(true)


func _onChoicePressed(index : int) -> void:
	m_answers.append(index)
	m_questionIndex += 1
	var questions : Array[Question] = m_selected.getQuiz().getQuestions()
	if m_questionIndex < questions.size():
		showQuestion(questions[m_questionIndex])
	else:
		_setQuizRunning(false)
		quizFinished.emit(m_selected, m_answers)

func _onBackPressed() -> void:
	backButton.hide()
	showTrainings(m_trainings, m_money, m_time)


# réduire : on cache juste le popup, on reste dans formation et le quiz va dans la barre des tâches
func _onQuizMinimized() -> void:
	m_minimizedPopup = quizPopup if quizPopup.visible else explainPopup
	m_minimizedTraining = m_selected
	m_minimizedPopup.hide()
	# réduit, on doit pouvoir cliquer sur son bouton dans la barre des tâches
	quizRunningChanged.emit(false)
	quizMinimized.emit()


# clic sur le quiz dans la barre des tâches : on réaffiche le popup là où on en était
func restoreQuiz() -> void:
	if m_minimizedPopup == null:
		return
	# on a pu cliquer sur une autre formation dans la liste entre temps
	m_selected = m_minimizedTraining
	m_minimizedPopup.show()
	if m_minimizedPopup == quizPopup and m_quizRunning:
		quizRunningChanged.emit(true)
	m_minimizedPopup = null
	m_minimizedTraining = null


# fermer le quiz : on revient à la liste des formations
# si le quiz était commencé, la formation est achetée mais avec un score de 0
func _onQuizClosed() -> void:
	explainPopup.hide()
	quizPopup.hide()
	if m_quizRunning:
		_setQuizRunning(false)
		_markOwned(m_selected)
		quizAbandoned.emit(m_selected)
	_onBackPressed()


func _markOwned(training : Training) -> void:
	if not training.getTitle() in m_owned:
		m_owned.append(training.getTitle())


# formation fermée pendant le quiz (bouton fermer de la fenêtre) : pareil que la croix du quiz
func _exit_tree() -> void:
	if m_quizRunning:
		m_quizRunning = false
		quizAbandoned.emit(m_minimizedTraining if m_minimizedTraining != null else m_selected)


func _setQuizRunning(running : bool) -> void:
	m_quizRunning = running
	quizRunningChanged.emit(running)

func _runDemo() -> void:
	var loader := FileLoader.new()
	var trainings : Array[Training] = []
	for title in loader.getAllTrainingsTitle():
		trainings.append(loader.getTrainingDetails(title))
	quizStarted.connect(_demoPay)
	quizFinished.connect(_demoQuizDone)
	showTrainings(trainings, 500.0, 12.0)


func _demoPay(_training : Training, price : float) -> void:
	updateResources(m_money - price, m_time)


func _demoQuizDone(training : Training, answers : Array[int]) -> void:
	updateResources(m_money, m_time - _hoursOf(training))
	var score : float = training.getQuiz().getScore(answers)
	showScore(score, training.createSkill(score))

func _ignoreMouse(node : Node) -> void:
	if node is Control and not node is BaseButton:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignoreMouse(child)
		
# Réduit et centre une fenêtre dans la zone violette du bureau, sous la barre de fenêtre
func _fitPopup(box : Control) -> void:
	var factor : float = minf(1.0, 400.0 / box.size.y)
	box.scale = Vector2(factor, factor)
	box.global_position = Vector2(631, 357) - box.size * factor / 2.0

func _updateList() -> void:
	for button : Button in m_list.get_children():
		var training : Training = button.get_meta("training")
		button.modulate = Color.WHITE if _canUse(training) else Color(0.55, 0.55, 0.55)
