extends Control

signal trainingChosen(training : Training)
signal quizFinished(training : Training, answers : Array[int])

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
var m_showingResult : bool = false
var m_list : VBoxContainer = null
var m_answerRect : Rect2

@onready var screen : Control = get_node_or_null("FormationScreen")
@onready var listBack : Control = $FormationScreen/MainView/FormationListBack
@onready var template : BaseButton = $FormationScreen/MainView/FormationListBack/FormationBtn
@onready var details : Control = $FormationScreen/MainView/FormationDetailsPanel/TextureRect
@onready var startButton : BaseButton = $FormationScreen/MainView/FormationDetailsPanel/Formationbtn
@onready var explainPopup : Control = $FormationScreen/ExplicationsPopup
@onready var explainBox : Control = $FormationScreen/ExplicationsPopup/TextureRect
@onready var quizPopup : Control = $FormationScreen/QuizPopup
@onready var quizBox : Control = $FormationScreen/QuizPopup/TextureRect
@onready var answerButtons : Array[BaseButton] = [
	$FormationScreen/QuizPopup/TextureRect/Formationbtn,
	$FormationScreen/QuizPopup/TextureRect/Formationbtn2,
	$FormationScreen/QuizPopup/TextureRect/Formationbtn3,
]
@onready var answerLabels : Array[Label] = [
	$FormationScreen/QuizPopup/TextureRect/Formationbtn/Label,
	$FormationScreen/QuizPopup/TextureRect/Formationbtn2/Option2,
	$FormationScreen/QuizPopup/TextureRect/Formationbtn3/Option3,
]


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
	
	_setupNodes()
	startButton.pressed.connect(_onStartPressed)
	explainBox.get_node("QuizBtn").pressed.connect(_onQuizStartPressed)
	for i in answerButtons.size():
		answerButtons[i].pressed.connect(_onChoicePressed.bind(i))
	# Scène lancée seule : démo
	if get_parent() == get_tree().root:
		_runDemo()


func showTrainings(trainings : Array[Training], money : float = INF, time : float = INF) -> void:
	m_trainings = trainings
	m_money = money
	m_time = time
	for child in m_list.get_children():
		m_list.remove_child(child)
		child.queue_free()
	for training in trainings:
		var button : Button = template.duplicate()
		button.show()
		for child in button.get_children():
			child.hide()
		button.text = "%s\nCoût : %d € · %d h" % [training.getTitle(), int(training.getCost()), int(training.getDuration())]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size = Vector2(template.size.x, 80)
		button.add_theme_font_size_override("font_size", 15)
		for colorName in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(colorName, Color.BLACK)
		m_list.add_child(button)
		button.pressed.connect(_select.bind(training))
		button.set_meta("training", training)
	explainPopup.hide()
	quizPopup.hide()
	if trainings.is_empty():
		_write(details.get_node("TitleLabel"), "Aucune formation disponible", 22)
		startButton.disabled = true
	else:
		_select(trainings[0])


func updateResources(money : float, time : float) -> void:
	m_money = money
	m_time = time
	if m_selected != null:
		_select(m_selected)


func showQuestion(question : Question) -> void:
	var total : int = m_selected.getQuiz().getQuestionCount()
	_write(quizBox.get_node("Question"), "%d/%d - %s" % [m_questionIndex + 1, total, question.getText()], 20)
	var choices : Array[String] = question.getChoices()
	for i in answerButtons.size():
		answerButtons[i].visible = i < choices.size()
		if i < choices.size():
			answerLabels[i].text = choices[i]


func showScore(score : float, skill : Skill) -> void:
	var total : int = m_selected.getQuiz().getQuestionCount()
	var text : String = "Score : %d / %d (%d %%)" % [int(round(score * total)), total, int(round(score * 100.0))]
	if skill != null:
		text += "\n\nCompétence : %s\n%s" % [skill.getName(), skill.getDescription()]
	_write(quizBox.get_node("Question"), text, 20)
	m_showingResult = true
	answerButtons[0].hide()
	answerButtons[1].hide()
	answerButtons[2].show()
	answerLabels[2].text = "Retour à la liste"
	quizPopup.show()
	# Même place et même taille que "Passer le quiz"
	var quizButton : Control = explainBox.get_node("QuizBtn")
	m_answerRect = answerButtons[2].get_rect()
	answerButtons[2].position = quizButton.position
	answerButtons[2].size = quizButton.size
	answerLabels[2].add_theme_font_size_override("font_size", quizButton.get_theme_font_size("font_size"))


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
		label.add_theme_font_size_override("font_size", 18)
	details.get_node("SourcesLabel").position.y -= 60
	_fitPopup(explainBox)
	_fitPopup(quizBox)


func _write(label : Label, text : String, fontSize : int) -> void:
	label.text = text
	label.add_theme_font_size_override("font_size", fontSize)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	_write(details.get_node("TitleLabel"), training.getTitle(), 22)
	_write(details.get_node("DurationLabel"), "Durée : %d h" % int(training.getDuration()), 18)
	_write(details.get_node("DescriptionLabel"), "Description : " + str(entry.get("description", "")), 18)
	_write(details.get_node("SourcesLabel"), "Sources : " + training.getSource(), 13)
	var affordable : bool = training.getCost() <= m_money and training.getTimeUsed() <= m_time
	startButton.disabled = not affordable
	startButton.modulate = Color.WHITE if affordable else Color(1, 1, 1, 0.5)
	startButton.get_node("Label").text = "Passer la formation : %d €" % int(training.getCost())


func _onStartPressed() -> void:
	trainingChosen.emit(m_selected)
	var title : Label = explainBox.get_node("FormName")
	title.position.x = 20
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_write(title, m_selected.getTitle(), 22)
	var lines := PackedStringArray(_readEntry(m_selected.getTitle()).get("explanation", []))
	_write(explainBox.get_node("FormExplanation"), "• " + "\n• ".join(lines), 18)
	explainPopup.show()


func _onQuizStartPressed() -> void:
	m_answers.clear()
	m_questionIndex = 0
	m_showingResult = false
	explainPopup.hide()
	var questions : Array[Question] = m_selected.getQuiz().getQuestions()
	if questions.is_empty():
		quizFinished.emit(m_selected, m_answers)
		return
	quizPopup.show()
	showQuestion(questions[0])


func _onChoicePressed(index : int) -> void:
	if m_showingResult:
		# On remet le bouton à sa place pour le prochain quiz
		answerButtons[2].position = m_answerRect.position
		answerButtons[2].size = m_answerRect.size
		answerLabels[2].add_theme_font_size_override("font_size", 18)
		showTrainings(m_trainings, m_money, m_time)
		return
	m_answers.append(index)
	m_questionIndex += 1
	var questions : Array[Question] = m_selected.getQuiz().getQuestions()
	if m_questionIndex < questions.size():
		showQuestion(questions[m_questionIndex])
	else:
		quizFinished.emit(m_selected, m_answers)


func _runDemo() -> void:
	var loader := FileLoader.new()
	var trainings : Array[Training] = []
	for title in loader.getAllTrainingsTitle():
		trainings.append(loader.getTrainingDetails(title))
	trainingChosen.connect(_demoPay)
	quizFinished.connect(_demoQuizDone)
	showTrainings(trainings, 500.0, 12.0)


func _demoPay(training : Training) -> void:
	updateResources(m_money - training.getMoneyUsed(), m_time - training.getTimeUsed())


func _demoQuizDone(training : Training, answers : Array[int]) -> void:
	var score : float = training.getQuiz().getScore(answers)
	showScore(score, training.createSkill(score))

func _ignoreMouse(node : Node) -> void:
	if node is Control and not node is BaseButton:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignoreMouse(child)
		
# Réduit et centre une fenêtre dans la zone violette du bureau
func _fitPopup(box : Control) -> void:
	var factor : float = minf(1.0, 430.0 / box.size.y)
	box.scale = Vector2(factor, factor)
	box.global_position = Vector2(631, 340) - box.size * factor / 2.0

func _updateList() -> void:
	for button : Button in m_list.get_children():
		var training : Training = button.get_meta("training")
		var affordable : bool = training.getCost() <= m_money and training.getTimeUsed() <= m_time
		button.disabled = not affordable
		button.modulate = Color.WHITE if affordable else Color(0.55, 0.55, 0.55)
		button.add_theme_stylebox_override("disabled", button.get_theme_stylebox("normal"))
		button.add_theme_color_override("font_disabled_color", Color.BLACK)
