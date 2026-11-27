extends Control
# Écran du stream : choisir un sujet, regarder le chat, lire le bilan.
# Ne calcule rien : affiche, et prévient le GameController par des signaux.
#
# Arbre de nœuds attendu dans scenes/StreamView.tscn :
# StreamView (Control)
# ├── Background (TextureRect)
# ├── SubjectPanel (VBoxContainer)
# │   ├── Title (Label)
# │   └── SubjectList (VBoxContainer)
# ├── LivePanel (VBoxContainer)          visible = false
# │   ├── SubjectLabel (Label)
# │   └── ChatScroll (ScrollContainer)
# │       └── ChatList (VBoxContainer)
# ├── ResultPanel (PanelContainer)       visible = false
# │   └── VBoxContainer
# │       ├── DonationsLabel (Label)
# │       ├── ViewersLabel (Label)
# │       └── EndButton (Button)
# └── ChatTimer (Timer)                  wait_time = 0.6

# ----- nœuds -----
@onready var subjectPanel : VBoxContainer = $SubjectPanel
@onready var subjectList : VBoxContainer = $SubjectPanel/SubjectList
@onready var livePanel : VBoxContainer = $LivePanel
@onready var subjectLabel : Label = $LivePanel/SubjectLabel
@onready var chatScroll : ScrollContainer = $LivePanel/ChatScroll
@onready var chatList : VBoxContainer = $LivePanel/ChatScroll/ChatList
@onready var resultPanel : PanelContainer = $ResultPanel
@onready var donationsLabel : Label = $ResultPanel/VBoxContainer/DonationsLabel
@onready var viewersLabel : Label = $ResultPanel/VBoxContainer/ViewersLabel
@onready var endButton : Button = $ResultPanel/VBoxContainer/EndButton
@onready var chatTimer : Timer = $ChatTimer

# ----- signaux -----
signal subjectChosen(stream)
signal streamFinished

const CHAT_LINES_PER_STREAM : int = 15
const DONATION_LINES : int = 3

# ----- attributs -----
var m_subjects : Array = []
var m_chatData : Dictionary = {}
var m_stream = null
var m_result = null
var m_lineCount : int = 0
var m_donationsLeft : float = 0.0
var m_donationLinesLeft : int = 0


# constructeur custom (appelé par la factory AVANT add_child)
func setup(subjects : Array, chatData : Dictionary) -> void:
	m_subjects = subjects
	m_chatData = chatData


func _ready() -> void:
	chatTimer.timeout.connect(_onChatTick)
	endButton.pressed.connect(_onEndPressed)
	livePanel.visible = false
	resultPanel.visible = false
	showSubjects()


# 1. choisir un sujet
func showSubjects() -> void:
	for stream in m_subjects:
		var button := Button.new()
		button.text = stream.getSubject()
		button.tooltip_text = stream.getDescription()
		button.pressed.connect(_onSubjectPressed.bind(stream))
		subjectList.add_child(button)


func _onSubjectPressed(stream) -> void:
	subjectChosen.emit(stream)   # le GameController fait le calcul puis appelle startLive


# 2. le live
func startLive(stream, result) -> void:
	m_stream = stream
	m_result = result
	m_lineCount = 0
	m_donationsLeft = result.getDonations()
	m_donationLinesLeft = DONATION_LINES
	subjectPanel.visible = false
	livePanel.visible = true
	subjectLabel.text = "EN DIRECT : " + stream.getSubject()
	chatTimer.start()


func _onChatTick() -> void:
	var pseudo : String = m_chatData.get("pseudos", ["viewer"]).pick_random()

	# environ 1 ligne sur 5 est un don, tant qu'il en reste
	if m_donationLinesLeft > 0 and randi() % 5 == 0:
		showChatLine("", _makeDonationLine(pseudo))
	else:
		showChatLine(pseudo, _pickChatMessage())

	m_lineCount += 1
	if m_lineCount >= CHAT_LINES_PER_STREAM:
		chatTimer.stop()
		showResult(m_result)


func showChatLine(pseudo : String, text : String) -> void:
	var line := Label.new()
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.text = text if pseudo == "" else pseudo + " : " + text
	chatList.add_child(line)
	# défiler tout en bas (attendre une frame que la ligne soit placée)
	await get_tree().process_frame
	chatScroll.scroll_vertical = int(chatScroll.get_v_scroll_bar().max_value)


# 3. le bilan
func showResult(result) -> void:
	donationsLabel.text = "Dons reçus : %.2f €" % result.getDonations()
	var moved : int = result.getMovedViewers()
	if moved > 0:
		viewersLabel.text = "%d viewers se sont radicalisés" % moved
	elif moved < 0:
		viewersLabel.text = "%d viewers ont été sensibilisés" % -moved
	else:
		viewersLabel.text = "Ta communauté n'a pas bougé"
	var followers : int = result.getFollowersChange()
	if followers > 0:
		viewersLabel.text += "\n+%d abonnés" % followers
	elif followers < 0:
		viewersLabel.text += "\n%d abonnés" % followers
	resultPanel.visible = true


func _onEndPressed() -> void:
	streamFinished.emit()


# ----- outils pour le chat -----

# nom de la catégorie du stream : "RADICALIZE", "SENSITIZE" ou "NEUTRAL"
func _category() -> String:
	return Enums.Orientation.keys()[m_stream.getOrientation()]


func _pickChatMessage() -> String:
	var chat : Dictionary = m_chatData.get("chat", {})
	var category : String = "GENERAL" if randi() % 3 == 0 else _category()
	return chat.get(category, ["..."]).pick_random()


func _makeDonationLine(pseudo : String) -> String:
	var amount : float
	if m_donationLinesLeft == 1:
		amount = m_donationsLeft   # le dernier don prend le reste
	else:
		amount = snappedf(m_donationsLeft / m_donationLinesLeft, 0.01)
	m_donationsLeft -= amount
	m_donationLinesLeft -= 1
	var template : String = m_chatData.get("donations", {}).get(_category(), ["{pseudo} a donné {amount} €"]).pick_random()
	return template.replace("{pseudo}", pseudo).replace("{amount}", "%.2f" % amount)
