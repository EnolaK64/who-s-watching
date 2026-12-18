class_name WindowBar
extends PanelContainer

# barre de fenêtre avec le titre de l'appli et les boutons réduire, agrandir et fermer
# agrandir est toujours grisé, c'est juste pour faire comme une vraie fenêtre

signal minimizeClicked
signal closeClicked

const BAR_COLOR : Color = Color(0.21, 0.12, 0.45, 1)
const TITLE_FONT_SIZE : int = 14
const BUTTON_WIDTH : float = 30.0

var m_title : Label = null
var m_btnMinimize : TextureButton = null
var m_btnMaximize : TextureButton = null
var m_btnClose : TextureButton = null


# withBackground à faux pour poser juste les boutons sur un bandeau qui existe déjà (le quiz)
func _init(withBackground : bool = true) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = BAR_COLOR if withBackground else Color.TRANSPARENT
	style.content_margin_left = 10
	style.content_margin_right = 4
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	add_theme_stylebox_override("panel", style)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	add_child(row)

	m_title = Label.new()
	m_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	m_title.add_theme_font_size_override("font_size", TITLE_FONT_SIZE)
	m_title.add_theme_color_override("font_color", Color.WHITE)
	m_title.clip_text = true
	m_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(m_title)

	m_btnMinimize = _makeButton(preload("res://content/scene_assets/Desktop/minimizeIcon.svg"), "Réduire")
	m_btnMaximize = _makeButton(preload("res://content/scene_assets/Desktop/maximizeIcon.svg"), "")
	m_btnClose = _makeButton(preload("res://content/scene_assets/Desktop/closeIcon.svg"), "Fermer")
	row.add_child(m_btnMinimize)
	row.add_child(m_btnMaximize)
	row.add_child(m_btnClose)

	# agrandir : grisé et pas cliquable
	m_btnMaximize.disabled = true
	m_btnMaximize.modulate = Color(1, 1, 1, 0.3)
	m_btnMaximize.mouse_default_cursor_shape = Control.CURSOR_ARROW

	m_btnMinimize.pressed.connect(minimizeClicked.emit)
	m_btnClose.pressed.connect(closeClicked.emit)
	ButtonHover.apply(m_btnMinimize)
	ButtonHover.apply(m_btnClose)


func setTitle(text : String) -> void:
	m_title.text = text


# pendant un live on ne peut pas quitter : réduire et fermer sont grisés comme agrandir
func setLocked(locked : bool) -> void:
	for button in [m_btnMinimize, m_btnClose]:
		button.disabled = locked
		button.modulate = Color(1, 1, 1, 0.3) if locked else Color.WHITE
		button.mouse_default_cursor_shape = Control.CURSOR_ARROW if locked else Control.CURSOR_POINTING_HAND


func _makeButton(icon : Texture2D, tooltip : String) -> TextureButton:
	var button := TextureButton.new()
	button.texture_normal = icon
	button.ignore_texture_size = true
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.custom_minimum_size = Vector2(BUTTON_WIDTH, 0)
	button.tooltip_text = tooltip
	return button
