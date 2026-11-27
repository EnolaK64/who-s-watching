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
@onready var cameraRect : TextureRect = $LivePanel/Screens/Camera/CameraRect
@onready var cameraLabel : Label = $LivePanel/Screens/Camera/CameraLabel

signal subjectChosen(stream)
signal streamFinished

const CHAT_LINES_PER_STREAM : int = 45
const MAX_CHAT_LINES : int = 60
const DONATION_LINES : int = 4
const CAMERA_RETRIES : int = 20
const CAMERA_RETRY_DELAY : float = 0.25
const YCBCR_SHADER : String = """
shader_type canvas_item;
uniform sampler2D cbcr_tex;
void fragment() {
	float y = texture(TEXTURE, UV).r;
	vec2 cbcr = texture(cbcr_tex, UV).rg - vec2(0.5);
	vec3 rgb = vec3(y + 1.402 * cbcr.y, y - 0.344 * cbcr.x - 0.714 * cbcr.y, y + 1.772 * cbcr.x);
	COLOR = vec4(rgb, 1.0);
}
"""
const CARD_COLOR : Color = Color(0.29, 0.2, 0.55, 1)
const CARD_HOVER_COLOR : Color = Color(0.4, 0.28, 0.7, 1)
const TEXT_COLOR : Color = Color(1, 1, 1, 1)
const DONATION_COLOR : Color = Color(0.23, 0.77, 0.78, 1)
const CARD_MARGIN : float = 20.0
const CARD_FONT_SIZE : int = 34
const CHAT_FONT_SIZE : int = 22

var m_subjects : Array = []
var m_chatData : Dictionary = {}
var m_stream = null
var m_result = null
var m_lineCount : int = 0
var m_donationsLeft : float = 0.0
var m_donationLinesLeft : int = 0
var m_cameraFeed : CameraFeed = null
var m_cameraDatatype : int = -1


func setup(subjects : Array, chatData : Dictionary) -> void:
	m_subjects = subjects
	m_chatData = chatData


func _ready() -> void:
	chatTimer.timeout.connect(_onChatTick)
	chatScroll.get_v_scroll_bar().changed.connect(_scrollChatToBottom)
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
	card.custom_minimum_size = Vector2(220, 0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.focus_mode = Control.FOCUS_NONE
	card.add_theme_stylebox_override("normal", _makeCardStyle(CARD_COLOR))
	card.add_theme_stylebox_override("hover", _makeCardStyle(CARD_HOVER_COLOR))
	card.add_theme_stylebox_override("pressed", _makeCardStyle(CARD_HOVER_COLOR))
	card.pressed.connect(_onSubjectPressed.bind(stream))

	var title := Label.new()
	title.text = stream.getSubject()
	title.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.offset_left = CARD_MARGIN
	title.offset_top = CARD_MARGIN
	title.offset_right = -CARD_MARGIN
	title.offset_bottom = -CARD_MARGIN
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", CARD_FONT_SIZE)
	title.add_theme_color_override("font_color", TEXT_COLOR)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(title)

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
	_startCamera()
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
		_stopCamera()
		showResult(m_result)


func showChatLine(pseudo : String, text : String, color : Color = TEXT_COLOR) -> void:
	var line := Label.new()
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.text = text if pseudo == "" else pseudo + " : " + text
	line.add_theme_color_override("font_color", color)
	line.add_theme_font_size_override("font_size", CHAT_FONT_SIZE)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chatList.add_child(line)
	while chatList.get_child_count() > MAX_CHAT_LINES:
		var oldest := chatList.get_child(0)
		chatList.remove_child(oldest)
		oldest.queue_free()


func _scrollChatToBottom() -> void:
	chatScroll.scroll_vertical = int(chatScroll.get_v_scroll_bar().max_value)


func _startCamera(retriesLeft : int = CAMERA_RETRIES) -> void:
	CameraServer.set("monitoring_feeds", true)
	if CameraServer.get_feed_count() == 0:
		if retriesLeft > 0 and is_inside_tree():
			await get_tree().create_timer(CAMERA_RETRY_DELAY).timeout
			if is_inside_tree():
				_startCamera(retriesLeft - 1)
		return

	m_cameraFeed = CameraServer.get_feed(0)
	m_cameraFeed.feed_is_active = true

	var mainTexture := CameraTexture.new()
	mainTexture.camera_feed_id = m_cameraFeed.get_id()
	mainTexture.which_feed = CameraServer.FEED_RGBA_IMAGE
	cameraRect.texture = mainTexture
	cameraRect.material = null
	cameraRect.visible = false
	cameraLabel.text = "Connexion à la caméra..."
	cameraLabel.visible = true
	m_cameraDatatype = -1


func _process(_delta : float) -> void:
	if m_cameraFeed == null:
		return
	var datatype : int = m_cameraFeed.get_datatype()
	if datatype == m_cameraDatatype:
		return
	m_cameraDatatype = datatype
	if datatype == CameraFeed.FEED_YCBCR_SEP:
		cameraRect.material = _makeYCbCrMaterial()
	elif datatype == CameraFeed.FEED_RGB:
		cameraRect.material = null
	else:
		cameraRect.visible = false
		cameraLabel.visible = true
		return
	cameraRect.visible = true
	cameraLabel.visible = false


func _makeYCbCrMaterial() -> ShaderMaterial:
	var cbcrTexture := CameraTexture.new()
	cbcrTexture.camera_feed_id = m_cameraFeed.get_id()
	cbcrTexture.which_feed = CameraServer.FEED_CBCR_IMAGE
	var shader := Shader.new()
	shader.code = YCBCR_SHADER
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("cbcr_tex", cbcrTexture)
	return material


func _stopCamera() -> void:
	if m_cameraFeed != null:
		m_cameraFeed.feed_is_active = false
		m_cameraFeed = null


func _exit_tree() -> void:
	_stopCamera()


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
	_stopCamera()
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
