extends Control

@onready var subjectPanel : VBoxContainer = $SubjectPanel
@onready var subjectList : HBoxContainer = $SubjectPanel/SubjectList
@onready var livePanel : VBoxContainer = $LivePanel
@onready var subjectLabel : Label = $LivePanel/Header/SubjectLabel
@onready var viewersLabel : Label = $LivePanel/Header/ViewersLabel
@onready var chatScroll : ScrollContainer = $LivePanel/Screens/ChatPanel/ChatScroll
@onready var chatList : VBoxContainer = $LivePanel/Screens/ChatPanel/ChatScroll/ChatList
@onready var resultOverlay : Panel = $ResultOverlay
@onready var gainedLabel : Label = $ResultOverlay/ResultPanel/VBoxContainer/GainedLabel
@onready var lostLabel : Label = $ResultOverlay/ResultPanel/VBoxContainer/LostLabel
@onready var radicalizedLabel : Label = $ResultOverlay/ResultPanel/VBoxContainer/RadicalizedLabel
@onready var sensitizedLabel : Label = $ResultOverlay/ResultPanel/VBoxContainer/SensitizedLabel
@onready var donationsLabel : Label = $ResultOverlay/ResultPanel/VBoxContainer/DonationsLabel
@onready var endButton : Button = $ResultOverlay/ResultPanel/VBoxContainer/EndButton
@onready var chatTimer : Timer = $ChatTimer

signal subjectChosen(stream)
signal streamFinished

const CHAT_LINES_PER_STREAM : int = 15
const DONATION_LINES : int = 3
const CARD_COLOR : Color = Color(0.29, 0.2, 0.55, 1)
const CARD_HOVER_COLOR : Color = Color(0.4, 0.28, 0.7, 1)
const TEXT_COLOR : Color = Color(1, 1, 1, 1)
const DONATION_COLOR : Color = Color(0.23, 0.77, 0.78, 1)

var m_subjects : Array = []
var m_chatData : Dictionary = {}
var m_stream = null
var m_result = null
var m_lineCount : int = 0
var m_donationsLeft : float = 0.0
var m_donationLinesLeft : int = 0


func setup(subjects : Array, chatData : Dictionary) -> void:
	m_subjects = subjects
	m_chatData = chatData


func _ready() -> void:
	chatTimer.timeout.connect(_onChatTick)
	endButton.pressed.connect(_onEndPressed)
	subjectPanel.visible = true
	livePanel.visible = false
	resultOverlay.visible = false
	showSubjects()


func showSubjects() -> void:
	for child in subjectList.get_children():
		child.queue_free()
	for stream in m_subjects:
		subjectList.add_child(_makeSubjectCard(stream))


func _makeSubjectCard(stream) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(220, 300)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.focus_mode = Control.FOCUS_NONE
	card.add_theme_stylebox_override("normal", _makeCardStyle(CARD_COLOR))
	card.add_theme_stylebox_override("hover", _makeCardStyle(CARD_HOVER_COLOR))
	card.add_theme_stylebox_override("pressed", _makeCardStyle(CARD_HOVER_COLOR))
	card.pressed.connect(_onSubjectPressed.bind(stream))

	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 18)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 14)
	card.add_child(content)

	var title := Label.new()
	title.text = stream.getSubject()
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", TEXT_COLOR)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(title)

	var description := Label.new()
	description.text = stream.getDescription()
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.size_flags_vertical = Control.SIZE_EXPAND_FILL
	description.add_theme_font_size_override("font_size", 16)
	description.add_theme_color_override("font_color", TEXT_COLOR)
	description.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(description)

	var duration := Label.new()
	duration.text = "Durée : %d h" % stream.getTimeUsed()
	duration.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	duration.add_theme_font_size_override("font_size", 14)
	duration.add_theme_color_override("font_color", DONATION_COLOR)
	duration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(duration)

	return card


func _makeCardStyle(color : Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(16)
	return style


func _onSubjectPressed(stream) -> void:
	subjectChosen.emit(stream)


func startLive(stream, result, viewers : int = 0) -> void:
	m_stream = stream
	m_result = result
	m_lineCount = 0
	m_donationsLeft = result.getDonations()
	m_donationLinesLeft = DONATION_LINES
	subjectPanel.visible = false
	livePanel.visible = true
	subjectLabel.text = "EN DIRECT : " + stream.getSubject()
	viewersLabel.text = "spectateurs : %d" % viewers
	chatTimer.start()


func _onChatTick() -> void:
	var pseudo : String = m_chatData.get("pseudos", ["viewer"]).pick_random()

	if m_donationLinesLeft > 0 and randi() % 5 == 0:
		showChatLine("", _makeDonationLine(pseudo), DONATION_COLOR)
	else:
		showChatLine(pseudo, _pickChatMessage(), TEXT_COLOR)

	m_lineCount += 1
	if m_lineCount >= CHAT_LINES_PER_STREAM:
		chatTimer.stop()
		showResult(m_result)


func showChatLine(pseudo : String, text : String, color : Color = TEXT_COLOR) -> void:
	var line := Label.new()
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.text = text if pseudo == "" else pseudo + " : " + text
	line.add_theme_color_override("font_color", color)
	chatList.add_child(line)
	await get_tree().process_frame
	chatScroll.scroll_vertical = int(chatScroll.get_v_scroll_bar().max_value)


func showResult(result) -> void:
	var followers : int = result.getFollowersChange()
	var moved : int = result.getMovedViewers()
	gainedLabel.text = "Abonnés gagnés : %d" % max(0, followers)
	lostLabel.text = "Abonnés perdus : %d" % max(0, -followers)
	radicalizedLabel.text = "Abonnés radicalisés : %d" % max(0, moved)
	sensitizedLabel.text = "Abonnés sensibilisés : %d" % max(0, -moved)
	donationsLabel.text = "Dons reçus : %.2f €" % result.getDonations()
	resultOverlay.visible = true


func _onEndPressed() -> void:
	streamFinished.emit()


func _category() -> String:
	return Enums.Orientation.keys()[m_stream.getOrientation()]


func _pickChatMessage() -> String:
	var chat : Dictionary = m_chatData.get("chat", {})
	var category : String = "GENERAL" if randi() % 3 == 0 else _category()
	return chat.get(category, ["..."]).pick_random()


func _makeDonationLine(pseudo : String) -> String:
	var amount : float
	if m_donationLinesLeft == 1:
		amount = m_donationsLeft
	else:
		amount = snappedf(m_donationsLeft / m_donationLinesLeft, 0.01)
	m_donationsLeft -= amount
	m_donationLinesLeft -= 1
	var template : String = m_chatData.get("donations", {}).get(_category(), ["{pseudo} a donné {amount} €"]).pick_random()
	return template.replace("{pseudo}", pseudo).replace("{amount}", "%.2f" % amount)
