extends Control

@onready var subjectPanel : VBoxContainer = $SubjectPanel
@onready var subjectList : GridContainer = $SubjectPanel/SubjectList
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
@onready var recapTitle : Label = $ResultOverlay/ResultPanel/VBoxContainer/RecapTitle
@onready var endButton : Button = $ResultOverlay/ResultPanel/VBoxContainer/EndButton
@onready var resultPanel : PanelContainer = $ResultOverlay/ResultPanel
@onready var chatTimer : Timer = $ChatTimer
@onready var cameraRect : TextureRect = $LivePanel/Screens/Camera/CameraRect
@onready var cameraLabel : Label = $LivePanel/Screens/Camera/CameraLabel
@onready var fakeStreamer : Control = $LivePanel/Screens/Camera/FakeStreamer

signal subjectChosen(stream)
signal liveEnded        # le live est fini, le récap s'affiche
signal streamFinished   # le joueur a fermé le récap

const LIVE_DURATION : float = 5.0   # durée du live en secondes
const CHAT_LINES_PER_STREAM : int = 15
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
const CARD_MARGIN : float = 6.0
const CARD_FONT_SIZE : int = 14
const CARD_INFO_FONT_SIZE : int = 12
const HEADER_FONT_SIZE : int = 15
const CARD_BORDER : int = 3
const MUTED_COLOR : Color = Color(1, 1, 1, 0.75)

# Grille de choix : une ligne par direction, une colonne par type de sujet
const ROW_ORIENTATIONS : Array[Enums.Orientation] = [Enums.Orientation.RADICALIZE, Enums.Orientation.NEUTRAL, Enums.Orientation.SENSITIZE]
const COLUMN_TYPES : Array[String] = ["IMPACT", "FOLLOWERS", "MONEY"]
const TYPE_NAMES : Dictionary = {"IMPACT": "Impact fort", "FOLLOWERS": "Abonnés", "MONEY": "Argent"}
const ORIENTATION_NAMES : Dictionary = {
	Enums.Orientation.RADICALIZE: "Radicalise",
	Enums.Orientation.NEUTRAL: "Neutre",
	Enums.Orientation.SENSITIZE: "Sensibilise",
}
const ORIENTATION_COLORS : Dictionary = {
	Enums.Orientation.RADICALIZE: Color(1, 0.66, 0, 1),
	Enums.Orientation.NEUTRAL: Color(0.75, 0.75, 0.8, 1),
	Enums.Orientation.SENSITIZE: Color(0.86, 0, 1, 1),
}
const CHAT_FONT_SIZE : int = 16

var m_subjects : Array = []
var m_loader : FileLoader = null
var m_player : Player = null
var m_community : Community = null
var m_stream = null
var m_result = null
var m_isLive : bool = false
var m_lineCount : int = 0
var m_donationsLeft : float = 0.0
var m_donationLinesLeft : int = 0
var m_cameraFeed : CameraFeed = null
var m_cameraDatatype : int = -1
var m_cameraHasFrame : bool = false   # vrai dès que la caméra a envoyé une vraie image


func setup(subjects : Array, loader : FileLoader, player : Player, community : Community) -> void:
	m_subjects = subjects
	m_loader = loader
	m_player = player
	m_community = community


func _ready() -> void:
	chatTimer.timeout.connect(_onChatTick)
	chatScroll.get_v_scroll_bar().changed.connect(_scrollChatToBottom)
	endButton.pressed.connect(_onEndPressed)
	_addResultBar()
	subjectPanel.visible = true
	livePanel.visible = false
	resultOverlay.visible = false
	showSubjects()


func showSubjects() -> void:
	for child in subjectList.get_children():
		child.queue_free()
	# Ligne d'en-tête : une case vide puis le nom de chaque type
	subjectList.add_child(Control.new())
	for type : String in COLUMN_TYPES:
		subjectList.add_child(_makeHeader(TYPE_NAMES[type], TEXT_COLOR, HORIZONTAL_ALIGNMENT_CENTER))
	for orientation : Enums.Orientation in ROW_ORIENTATIONS:
		subjectList.add_child(_makeHeader(ORIENTATION_NAMES[orientation], ORIENTATION_COLORS[orientation], HORIZONTAL_ALIGNMENT_LEFT))
		for type : String in COLUMN_TYPES:
			var stream = _findSubject(orientation, type)
			if stream == null:
				subjectList.add_child(Control.new())
			else:
				subjectList.add_child(_makeSubjectCard(stream))


func _findSubject(orientation : Enums.Orientation, type : String):
	for stream in m_subjects:
		if stream.getOrientation() == orientation and stream.getType() == type:
			return stream
	return null


func _makeHeader(text : String, color : Color, alignment : HorizontalAlignment) -> Label:
	var header := Label.new()
	header.text = text
	header.horizontal_alignment = alignment
	header.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", HEADER_FONT_SIZE)
	header.add_theme_color_override("font_color", color)
	return header


func _makeSubjectCard(stream) -> Button:
	var color : Color = ORIENTATION_COLORS[stream.getOrientation()]
	var card := Button.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.focus_mode = Control.FOCUS_NONE
	card.tooltip_text = stream.getDescription()
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.clip_contents = true
	card.add_theme_stylebox_override("normal", _makeCardStyle(CARD_COLOR, color))
	card.add_theme_stylebox_override("hover", _makeCardStyle(CARD_HOVER_COLOR, color))
	card.add_theme_stylebox_override("pressed", _makeCardStyle(CARD_HOVER_COLOR, color))
	card.disabled = m_player != null and m_player.getTime() < stream.getTimeUsed()
	card.pressed.connect(_onSubjectPressed.bind(stream))

	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, CARD_MARGIN)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 0)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(content)

	var title := _makeCardLabel(stream.getSubject(), CARD_FONT_SIZE, TEXT_COLOR)
	content.add_child(title)
	content.add_child(_makeCardLabel(getGainsText(stream, _previewOf(stream), true), CARD_INFO_FONT_SIZE, MUTED_COLOR))
	return card


func _makeCardLabel(text : String, fontSize : int, color : Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", fontSize)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _previewOf(stream):
	if m_player == null or m_community == null:
		return null
	return stream.preview(m_player, m_community)


# Texte des gains : prévus (avant le stream, avec ≈) ou obtenus (après)
static func getGainsText(stream, result, isPreview : bool) -> String:
	var effects : Array[String] = []
	var money : String = ""
	if result != null:
		var moved : int = result.getMovedViewers()
		if moved > 0:
			effects.append("+%d radicalisés" % moved)
		elif moved < 0:
			effects.append("+%d sensibilisés" % -moved)
		effects.append("%+d abonnés" % result.getFollowersChange())
		money = "%.2f € · " % result.getDonations()
	var prefix : String = "≈ " if isPreview else ""
	return "%s%s\n%s%s h" % [prefix, " · ".join(effects), money, String.num(stream.getTimeUsed())]


func _makeCardStyle(color : Color, borderColor : Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = borderColor
	style.set_border_width_all(CARD_BORDER)
	style.set_corner_radius_all(12)
	return style


# vrai dès qu'un sujet est choisi et que le direct a commencé
func isLive() -> bool:
	return m_stream != null


func _onSubjectPressed(stream) -> void:
	subjectChosen.emit(stream)


func startLive(stream, result, viewers : int = 0) -> void:
	m_stream = stream
	m_result = result
	m_isLive = true
	m_lineCount = 0
	m_donationsLeft = result.getDonations()
	m_donationLinesLeft = DONATION_LINES
	subjectPanel.visible = false
	livePanel.visible = true
	subjectLabel.text = "EN DIRECT : %s (%s)" % [stream.getSubject(), ORIENTATION_NAMES[stream.getOrientation()]]
	viewersLabel.text = "spectateurs : %d" % viewers
	# Le faux streamer est affiché tant que la vraie caméra n'envoie pas d'image
	_showFakeStreamer()
	_startCamera()
	chatTimer.start(LIVE_DURATION / CHAT_LINES_PER_STREAM)


func _onChatTick() -> void:
	# Sur les dernières lignes, on force les dons restants pour que le total du chat soit celui du récap
	var linesLeft : int = CHAT_LINES_PER_STREAM - m_lineCount
	if m_donationLinesLeft > 0 and (randi() % 5 == 0 or linesLeft <= m_donationLinesLeft):
		showChatLine("", _makeDonationLine(), DONATION_COLOR)
	else:
		var message : ChatMessage = _pickChatMessage()
		showChatLine(message.getPseudo(), message.getContent(), TEXT_COLOR)

	m_lineCount += 1
	if m_lineCount >= CHAT_LINES_PER_STREAM:
		chatTimer.stop()
		m_isLive = false
		_stopCamera()
		showResult(m_result)
		liveEnded.emit()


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
			# Le live a pu se terminer pendant l'attente : on n'allume plus la caméra
			if is_inside_tree() and m_isLive:
				_startCamera(retriesLeft - 1)
		return

	m_cameraFeed = CameraServer.get_feed(0)
	# Sous Linux, il faut choisir un format avant d'allumer la caméra, sinon elle ne démarre pas
	_chooseCameraFormat(m_cameraFeed)
	m_cameraFeed.feed_is_active = true
	if not m_cameraFeed.feed_is_active:
		# La caméra n'a pas pu s'allumer : on garde le faux streamer
		m_cameraFeed = null
		return
	# On n'affiche la caméra qu'une fois qu'une vraie image est arrivée
	m_cameraHasFrame = false
	m_cameraFeed.frame_changed.connect(_onCameraFrame, CONNECT_DEFERRED | CONNECT_ONE_SHOT)

	var mainTexture := CameraTexture.new()
	mainTexture.camera_feed_id = m_cameraFeed.get_id()
	mainTexture.which_feed = CameraServer.FEED_RGBA_IMAGE
	cameraRect.texture = mainTexture
	cameraRect.material = null
	m_cameraDatatype = -1


# Choisit le format de la caméra : de préférence YUYV (converti en RGB par Godot),
# sinon MJPEG, en évitant les images trop grandes. Sans format, on ne fait rien (macOS).
func _chooseCameraFormat(feed : CameraFeed) -> void:
	var formats : Array = feed.formats
	if formats.is_empty():
		return
	var bestIndex : int = 0
	var bestScore : int = -1
	for i in formats.size():
		var format : Dictionary = formats[i]
		var formatName : String = str(format.get("format", "")).to_upper()
		var width : int = int(format.get("width", 0))
		var score : int = 0
		if formatName.contains("YUYV") or formatName.contains("YUV"):
			score = 2
		elif formatName.contains("JPEG") or formatName.contains("MJPG"):
			score = 1
		else:
			continue
		if width > 1280:
			continue
		score = score * 10000 + width
		if score > bestScore:
			bestScore = score
			bestIndex = i
	feed.set_format(bestIndex, {})


func _onCameraFrame() -> void:
	m_cameraHasFrame = true


func _process(_delta : float) -> void:
	if m_cameraFeed == null or not m_cameraHasFrame:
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
		_showFakeStreamer()
		return
	cameraRect.visible = true
	cameraLabel.visible = false
	fakeStreamer.visible = false


func _showFakeStreamer() -> void:
	cameraRect.visible = false
	cameraLabel.visible = false
	fakeStreamer.visible = true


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
	# sans ça la texture de la caméra éteinte reste affichée, on laisse juste l'écran noir
	m_cameraHasFrame = false
	cameraRect.texture = null
	cameraRect.material = null
	cameraRect.visible = false
	cameraLabel.visible = false
	fakeStreamer.visible = false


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
	recapTitle.text = "%s\n%s" % [m_stream.getSubject(), ORIENTATION_NAMES[m_stream.getOrientation()]]
	recapTitle.add_theme_color_override("font_color", ORIENTATION_COLORS[m_stream.getOrientation()])
	recapTitle.add_theme_font_size_override("font_size", 22)
	recapTitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resultOverlay.visible = true


# barre de fenêtre en haut du récap, réduire et fermer font comme continuer
func _addResultBar() -> void:
	const BAR_HEIGHT : float = 32.0
	var bar := WindowBar.new()
	bar.setTitle("Récapitulatif")
	# coins du haut arrondis comme le récap
	var barStyle : StyleBoxFlat = bar.get_theme_stylebox("panel").duplicate()
	barStyle.corner_radius_top_left = 12
	barStyle.corner_radius_top_right = 12
	bar.add_theme_stylebox_override("panel", barStyle)
	bar.minimizeClicked.connect(_onEndPressed)
	bar.closeClicked.connect(_onEndPressed)
	resultOverlay.add_child(bar)
	# on laisse la place à la barre en haut du récap
	var panelStyle : StyleBoxFlat = resultPanel.get_theme_stylebox("panel").duplicate()
	panelStyle.content_margin_top += BAR_HEIGHT
	resultPanel.add_theme_stylebox_override("panel", panelStyle)
	# la barre suit le récap, qui peut grandir avec son texte
	var place := func() -> void:
		bar.position = resultPanel.position
		bar.size = Vector2(resultPanel.size.x, BAR_HEIGHT)
	resultPanel.resized.connect(place)
	resultPanel.item_rect_changed.connect(place)
	place.call()


func _onEndPressed() -> void:
	_stopCamera()
	streamFinished.emit()


func _pickChatMessage() -> ChatMessage:
	if randi() % 3 == 0:
		return m_loader.getRandomGeneralChat()
	return m_loader.getRandomChat(m_stream.getOrientation())


func _makeDonationLine() -> String:
	var amount : float
	if m_donationLinesLeft == 1:
		amount = m_donationsLeft
	else:
		amount = snappedf(m_donationsLeft / m_donationLinesLeft, 0.01)
	m_donationsLeft -= amount
	m_donationLinesLeft -= 1
	return m_loader.getRandomDonation(m_stream.getOrientation(), amount).getContent()
