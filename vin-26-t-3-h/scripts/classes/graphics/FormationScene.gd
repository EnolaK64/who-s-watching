extends Control
## Page Formation : liste des formations, explications, quiz puis résultat.
##
## Cette page n'a aucune logique de jeu. Elle affiche et prévient le contrôleur avec des signaux :
## c'est le contrôleur qui fait payer la formation, calcule le score et donne la compétence.
## Les noeuds sont retrouvés par leur nom : il faut donc les nommer exactement comme dans le tutoriel.

## Le joueur lance une formation (le contrôleur doit la faire payer).
signal trainingChosen(training : Training)
## Le joueur a répondu à toutes les questions (une réponse par question).
signal quizFinished(training : Training, answers : Array[int])

## Ce que la page affiche : la liste seule, ou une fenêtre par-dessus.
enum Mode { LIST, INFO, QUIZ, RESULT }

# Couleurs et tailles : à modifier pour changer le style de la page.
const TEAL : Color = Color("3bc1c8")
const TEAL_HOVER : Color = Color("74dde2")
const TEAL_DARK : Color = Color("2a8a90")
const PANEL : Color = Color("362a82")
const PANEL_DARK : Color = Color("2b2266")
const POPUP : Color = Color("30257a")
const TEXT : Color = Color("ffffff")
const DARK_TEXT : Color = Color("000000")
const FONT_NORMAL : int = 30
const FONT_TITLE : int = 52

var m_trainings : Array[Training] = []
var m_buttons : Dictionary = {}
var m_group : ButtonGroup = ButtonGroup.new()
var m_selected : Training = null
var m_questionIndex : int = 0
var m_answers : Array[int] = []
var m_money : float = INF
var m_time : float = INF

@onready var margin : MarginContainer = find_child("Margin")
@onready var content : HBoxContainer = find_child("Content")
@onready var listPanel : PanelContainer = find_child("ListPanel")
@onready var listScroll : ScrollContainer = find_child("ListScroll")
@onready var trainingList : VBoxContainer = find_child("TrainingList")
@onready var rightColumn : VBoxContainer = find_child("RightColumn")
@onready var detailPanel : PanelContainer = find_child("DetailPanel")
@onready var detailTitle : Label = find_child("DetailTitle")
@onready var detailDuration : Label = find_child("DetailDuration")
@onready var detailSkill : Label = find_child("DetailSkill")
@onready var detailSource : Label = find_child("DetailSource")
@onready var startButton : Button = find_child("StartButton")
@onready var overlay : Control = find_child("Overlay")
@onready var dim : ColorRect = find_child("Dim")
@onready var center : CenterContainer = find_child("Center")
@onready var infoPopup : PanelContainer = find_child("InfoPopup")
@onready var infoTitle : Label = find_child("InfoTitle")
@onready var infoText : Label = find_child("InfoText")
@onready var quizStartButton : Button = find_child("QuizStartButton")
@onready var quizPopup : PanelContainer = find_child("QuizPopup")
@onready var quizTitle : Label = find_child("QuizTitle")
@onready var questionLabel : Label = find_child("QuestionLabel")
@onready var choicesBox : VBoxContainer = find_child("ChoicesBox")
@onready var resultPopup : PanelContainer = find_child("ResultPopup")
@onready var scoreLabel : Label = find_child("ScoreLabel")
@onready var skillLabel : Label = find_child("SkillLabel")
@onready var resultButton : Button = find_child("ResultButton")


func _ready() -> void:
	_setupLayout()
	_applyStyle()
	startButton.pressed.connect(_onStartPressed)
	quizStartButton.pressed.connect(_onQuizStartPressed)
	resultButton.pressed.connect(_onResultPressed)
	_showMode(Mode.LIST)
	# Lancée seule avec F6, la page se teste toute seule (démo).
	if get_parent() == get_tree().root:
		_runDemo()


## Affiche la liste des formations.
## money et time (facultatifs) servent à bloquer les formations que le joueur ne peut pas payer.
func showTrainings(trainings : Array[Training], money : float = INF, time : float = INF) -> void:
	m_trainings = trainings
	m_money = money
	m_time = time
	for child in trainingList.get_children():
		trainingList.remove_child(child)
		child.queue_free()
	m_buttons.clear()
	for training in trainings:
		var button := Button.new()
		button.text = "%s\nCoût : %d € · %d h" % [training.getTitle(), int(training.getCost()), int(training.getDuration())]
		button.toggle_mode = true
		button.button_group = m_group
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size = Vector2(0, 110)
		_styleButton(button, TEAL, TEAL_HOVER)
		button.pressed.connect(_select.bind(training))
		trainingList.add_child(button)
		m_buttons[training] = button
	if trainings.is_empty():
		detailTitle.text = "Aucune formation disponible"
		startButton.disabled = true
	else:
		_select(trainings[0])
	_showMode(Mode.LIST)


## Met à jour l'argent et le temps du joueur (à appeler après un paiement).
func updateResources(money : float, time : float) -> void:
	m_money = money
	m_time = time
	if m_selected != null:
		_select(m_selected)


## Affiche une question du quiz avec ses choix.
func showQuestion(question : Question) -> void:
	var total : int = m_selected.getQuiz().getQuestionCount()
	quizTitle.text = "Quiz : question %d sur %d" % [m_questionIndex + 1, total]
	questionLabel.text = question.getText()
	for child in choicesBox.get_children():
		choicesBox.remove_child(child)
		child.queue_free()
	var choices : Array[String] = question.getChoices()
	for i in range(choices.size()):
		var button := Button.new()
		button.text = choices[i]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size = Vector2(0, 80)
		_styleButton(button, TEAL, TEAL_HOVER)
		button.pressed.connect(_onChoicePressed.bind(i))
		choicesBox.add_child(button)


## Affiche le score du quiz (entre 0.0 et 1.0) et la compétence gagnée.
func showScore(score : float, skill : Skill) -> void:
	var total : int = m_selected.getQuiz().getQuestionCount()
	scoreLabel.text = "Score : %d / %d (%d %%)" % [int(round(score * total)), total, int(round(score * 100.0))]
	if skill == null:
		skillLabel.text = ""
	else:
		skillLabel.text = "Compétence : %s\n%s" % [skill.getName(), skill.getDescription()]
	_showMode(Mode.RESULT)


## Prépare la taille et la place des noeuds (rien à régler à la main dans l'éditeur).
func _setupLayout() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for node in [margin, overlay, dim, center]:
		node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	content.add_theme_constant_override("separation", 24)
	listPanel.custom_minimum_size = Vector2(620, 0)
	listScroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	listScroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	trainingList.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trainingList.add_theme_constant_override("separation", 14)
	rightColumn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rightColumn.add_theme_constant_override("separation", 20)
	detailPanel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detailPanel.get_child(0).add_theme_constant_override("separation", 18)
	startButton.custom_minimum_size = Vector2(0, 100)
	dim.color = Color(0, 0, 0, 0.6)
	infoPopup.custom_minimum_size = Vector2(1100, 560)
	quizPopup.custom_minimum_size = Vector2(1000, 620)
	resultPopup.custom_minimum_size = Vector2(900, 420)
	for popup in [infoPopup, quizPopup, resultPopup]:
		popup.get_child(0).add_theme_constant_override("separation", 22)
	choicesBox.add_theme_constant_override("separation", 14)
	for label in [detailTitle, detailSkill, detailSource, infoText, questionLabel, skillLabel]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for label in [infoTitle, quizTitle, scoreLabel]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


## Couleurs, bordures arrondies et tailles de texte.
func _applyStyle() -> void:
	listPanel.add_theme_stylebox_override("panel", _box(PANEL_DARK, 28))
	detailPanel.add_theme_stylebox_override("panel", _box(PANEL_DARK, 28))
	for popup in [infoPopup, quizPopup, resultPopup]:
		popup.add_theme_stylebox_override("panel", _box(POPUP, 24, 5, TEAL))
	for label in find_children("*", "Label", true, false):
		label.add_theme_color_override("font_color", TEXT)
		label.add_theme_font_size_override("font_size", FONT_NORMAL)
	for label in [detailTitle, infoTitle, quizTitle, scoreLabel]:
		label.add_theme_font_size_override("font_size", FONT_TITLE)
	_styleButton(startButton, TEAL, TEAL_HOVER)
	_styleButton(quizStartButton, TEAL, TEAL_HOVER)
	_styleButton(resultButton, TEAL, TEAL_HOVER)


## Fabrique un rectangle coloré aux coins arrondis.
func _box(color : Color, radius : int = 16, border : int = 0, borderColor : Color = TEAL) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border)
	style.border_color = borderColor
	style.set_content_margin_all(26)
	return style


## Donne au bouton les couleurs de la page (normal, survol, sélectionné, bloqué).
func _styleButton(button : Button, normal : Color, hover : Color) -> void:
	button.add_theme_stylebox_override("normal", _box(normal, 20))
	button.add_theme_stylebox_override("hover", _box(hover, 20))
	button.add_theme_stylebox_override("pressed", _box(TEAL_DARK, 20, 5, TEXT))
	button.add_theme_stylebox_override("disabled", _box(TEAL_DARK, 20))
	for colorName in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(colorName, DARK_TEXT)
	button.add_theme_color_override("font_pressed_color", TEXT)
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.55))
	button.add_theme_font_size_override("font_size", FONT_NORMAL)
	button.focus_mode = Control.FOCUS_NONE


## Affiche le détail de la formation choisie dans la liste.
func _select(training : Training) -> void:
	m_selected = training
	if m_buttons.has(training):
		(m_buttons[training] as Button).set_pressed_no_signal(true)
	detailTitle.text = training.getTitle()
	detailDuration.text = "Durée : %d h" % int(training.getDuration())
	detailSkill.text = "Compétence : %s\n%s" % [training.getSkill().getName(), training.getSkill().getDescription()]
	detailSource.text = "Source : " + training.getSource()
	var affordable : bool = training.getCost() <= m_money and training.getTimeUsed() <= m_time
	startButton.disabled = not affordable
	startButton.text = "Passer la formation : %d €" % int(training.getCost())
	if not affordable:
		startButton.text += "  (pas assez d'argent ou de temps)"


## Le joueur paie et lance la formation : le contrôleur est prévenu, puis on affiche les explications.
func _onStartPressed() -> void:
	trainingChosen.emit(m_selected)
	infoTitle.text = m_selected.getTitle()
	var text : String = "Compétence débloquée : %s\n%s\n\nSource : %s" % [m_selected.getSkill().getName(), m_selected.getSkill().getDescription(), m_selected.getSource()]
	if m_selected.getSourceUrl() != "":
		text += "\n" + m_selected.getSourceUrl()
	infoText.text = text
	_showMode(Mode.INFO)


## Le joueur passe au quiz.
func _onQuizStartPressed() -> void:
	m_answers.clear()
	m_questionIndex = 0
	var questions : Array[Question] = m_selected.getQuiz().getQuestions()
	if questions.is_empty():
		quizFinished.emit(m_selected, m_answers)
		return
	_showMode(Mode.QUIZ)
	showQuestion(questions[0])


## Le joueur choisit une réponse : question suivante, ou fin du quiz.
func _onChoicePressed(index : int) -> void:
	m_answers.append(index)
	m_questionIndex += 1
	var questions : Array[Question] = m_selected.getQuiz().getQuestions()
	if m_questionIndex < questions.size():
		showQuestion(questions[m_questionIndex])
	else:
		quizFinished.emit(m_selected, m_answers)


## Retour à la liste après le résultat.
func _onResultPressed() -> void:
	showTrainings(m_trainings, m_money, m_time)


## Montre la liste seule, ou la liste avec une fenêtre par-dessus.
func _showMode(mode : Mode) -> void:
	overlay.visible = mode != Mode.LIST
	infoPopup.visible = mode == Mode.INFO
	quizPopup.visible = mode == Mode.QUIZ
	resultPopup.visible = mode == Mode.RESULT


# ---------------------------------------------------------------
# DÉMO : permet de tester la page seule (F6). À supprimer quand la page
# sera branchée au jeu (le GameController fera ce travail).
# ---------------------------------------------------------------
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
