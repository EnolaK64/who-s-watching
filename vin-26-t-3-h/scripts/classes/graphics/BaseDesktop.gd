extends Control

@onready var dayLabel: Label = $TopBar/DayBox/DayLabel
@onready var timeLabel: Label = $TopBar/TimeBox/TimeLabel
@onready var moneyLabel: Label = $TopBar/MoneyBox/MoneyLabel
@onready var followersLabel: Label = $TopBar/FollowersBox/FollowersLabel
@onready var gaugeClip: Panel = $Gauge/GaugeClip
@onready var gaugeCursor: Panel = $Gauge/GaugeClip/Cursor
@onready var appArea: Control = $Screen/AppArea
@onready var wallpaper: TextureRect = $Screen/Wallpaper
@onready var home: HomeScreen = $Screen/AppArea/Home
@onready var btnPause: TextureButton = $btnPause
@onready var btnPower: TextureButton = $Screen/Taskbar/btnPower
@onready var btnHome: TextureButton = $Screen/Taskbar/btnHome

signal pauseClicked
signal powerClicked
signal homeClicked
signal messageClicked
signal streamClicked
signal trainingClicked
signal appearanceClicked
signal mailClicked
# boutons de la barre de fenêtre de l'appli ouverte
signal appMinimizeClicked
signal appCloseClicked
# bouton de l'appli réduite dans la barre des tâches (le quiz)
signal minimizedAppClicked

# Position du curseur : 0.5 = milieu, on garde une marge pour qu'il reste visible
const CURSOR_MIN: float = 0.03
const CURSOR_MAX: float = 0.97
const CURSOR_HALF_HEIGHT: float = 5.0
const CURSOR_ANIM_TIME: float = 0.4
const LOCKED_BUTTON_ALPHA: float = 0.4

var m_player: Player = null
var m_community: Community = null
var m_day: int = 1
var m_maxDays: int = 1
var m_cursorTween: Tween = null
var m_cursorRatio: float = 0.5
var m_openedApp: Control = null
var m_isLocked: bool = false
var m_appTitle: String = ""
var m_windowBar: WindowBar = null
var m_minimizedApp: Control = null
var m_minimizedTitle: String = ""
var m_minimizedButton: TextureButton = null

const WINDOW_BAR_HEIGHT: float = 26.0
const APP_AREA_TOP: float = 5.0


func setup(player: Player, community: Community, day: int, maxDays: int) -> void:
	m_player = player
	m_community = community
	m_day = day
	m_maxDays = maxDays
	m_player.statsChanged.connect(refresh)
	m_community.statsChanged.connect(refresh)


func _ready() -> void:
	# Quand on clique sur un bouton, le bureau renvoie son propre signal.
	# C'est GameController qui écoute ces signaux et décide quoi faire.
	btnPause.pressed.connect(pauseClicked.emit)
	btnPower.pressed.connect(powerClicked.emit)
	btnHome.pressed.connect(homeClicked.emit)

	# Icônes du bureau : elles sont dans la scène HomeScreen, qui a ses propres signaux
	home.messageClicked.connect(messageClicked.emit)
	home.streamClicked.connect(streamClicked.emit)
	home.trainingClicked.connect(trainingClicked.emit)
	home.appearanceClicked.connect(appearanceClicked.emit)
	home.mailClicked.connect(mailClicked.emit)

	# Icônes de la barre des tâches (elles font la même chose)
	$Screen/Taskbar/Apps/btnMessage.pressed.connect(messageClicked.emit)
	$Screen/Taskbar/Apps/btnStream.pressed.connect(streamClicked.emit)
	$Screen/Taskbar/Apps/btnTraining.pressed.connect(trainingClicked.emit)
	$Screen/Taskbar/Apps/btnAppearance.pressed.connect(appearanceClicked.emit)
	$Screen/Taskbar/Apps/btnMail.pressed.connect(mailClicked.emit)

	# Effet de survol sur tous les boutons du bureau (barre des tâches, icônes, pause...)
	# pour qu'on comprenne qu'ils sont cliquables
	ButtonHover.applyToChildren(self)

	# barre de fenêtre en haut de l'écran violet, visible seulement quand une appli a un titre
	# créée après applyToChildren car elle gère déjà l'effet de ses boutons
	m_windowBar = WindowBar.new()
	m_windowBar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	m_windowBar.offset_left = 5
	m_windowBar.offset_right = -5
	m_windowBar.offset_top = APP_AREA_TOP
	m_windowBar.offset_bottom = APP_AREA_TOP + WINDOW_BAR_HEIGHT
	m_windowBar.visible = false
	m_windowBar.minimizeClicked.connect(appMinimizeClicked.emit)
	m_windowBar.closeClicked.connect(appCloseClicked.emit)
	$Screen.add_child(m_windowBar)

	# La jauge : on replace le curseur si sa taille change
	gaugeClip.resized.connect(_placeCursor)
	_placeCursor()
	refresh()


func setDay(day: int) -> void:
	m_day = day
	refresh()


# Ouvre une "appli" (stream, messages...) dans la zone violette du bureau
# Les icônes du bureau sont cachées tant que l'appli est ouverte
# avec un titre, l'appli a une barre de fenêtre en haut
func openApp(view: Control, title: String = "") -> void:
	m_openedApp = view
	home.visible = false
	view.tree_exited.connect(_onAppClosed.bind(view))
	_showWindowBar(title)
	appArea.add_child(view)


func _showWindowBar(title: String) -> void:
	m_appTitle = title
	m_windowBar.visible = title != ""
	m_windowBar.setTitle(title)
	appArea.offset_top = APP_AREA_TOP + (WINDOW_BAR_HEIGHT if title != "" else 0.0)


# met un bouton dans la barre des tâches pour l'appli ouverte, elle reste à l'écran
# elle ne sera cachée (et pas fermée) que quand on la quittera
func minimizeApp(icon: Texture2D, tooltip: String) -> void:
	if m_openedApp == null:
		return
	m_minimizedApp = m_openedApp
	m_minimizedTitle = m_appTitle

	m_minimizedButton = TextureButton.new()
	m_minimizedButton.texture_normal = icon
	m_minimizedButton.ignore_texture_size = true
	m_minimizedButton.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	m_minimizedButton.custom_minimum_size = Vector2(48, 0)
	m_minimizedButton.tooltip_text = tooltip
	m_minimizedButton.pressed.connect(minimizedAppClicked.emit)
	ButtonHover.apply(m_minimizedButton)
	$Screen/Taskbar/Apps.add_child(m_minimizedButton)


# remet l'appli réduite à l'écran (il ne faut pas qu'une autre appli soit ouverte)
func restoreMinimizedApp() -> void:
	if m_minimizedApp == null:
		return
	m_openedApp = m_minimizedApp
	m_openedApp.visible = true
	home.visible = false
	_showWindowBar(m_minimizedTitle)
	_clearMinimized()


func hasMinimizedApp() -> bool:
	return m_minimizedApp != null


func getMinimizedApp() -> Control:
	return m_minimizedApp


# l'appli réduite n'a plus rien à rouvrir, on enlève juste son bouton
func dropMinimizedApp() -> void:
	_clearMinimized()


func _clearMinimized() -> void:
	m_minimizedApp = null
	m_minimizedTitle = ""
	if m_minimizedButton != null:
		m_minimizedButton.queue_free()
		m_minimizedButton = null


func closeApp() -> void:
	if m_openedApp == null:
		return
	# l'appli a quelque chose dans la barre des tâches : on la cache au lieu de la fermer
	if m_openedApp == m_minimizedApp:
		m_openedApp.visible = false
		m_openedApp = null
		home.visible = true
		_showWindowBar("")
		return
	m_openedApp.queue_free()


# null = fond violet par défaut
func setWallpaper(texture: Texture2D) -> void:
	wallpaper.texture = texture
	wallpaper.visible = texture != null


# Pendant un live : on ne peut plus quitter, et les labels et la jauge ne bougent pas.
# En déverrouillant, on affiche d'un coup les nouvelles valeurs.
func setLocked(locked: bool) -> void:
	m_isLocked = locked
	for button: TextureButton in [btnHome, btnPower]:
		button.disabled = locked
		button.modulate.a = LOCKED_BUTTON_ALPHA if locked else 1.0
	m_windowBar.setLocked(locked)
	refresh()


# pendant un quiz : tous les boutons de la barre du bas sont grisés et pas cliquables
func setTaskbarLocked(locked: bool) -> void:
	var buttons: Array = [btnHome, btnPower]
	buttons.append_array($Screen/Taskbar/Apps.get_children())
	for button in buttons:
		if button is TextureButton:
			button.disabled = locked
			button.modulate.a = LOCKED_BUTTON_ALPHA if locked else 1.0


func hasOpenedApp() -> bool:
	return m_openedApp != null


func _onAppClosed(view: Control) -> void:
	if view == m_minimizedApp:
		_clearMinimized()
		return
	if view != m_openedApp:
		return
	m_openedApp = null
	home.visible = true
	_showWindowBar("")


func refresh() -> void:
	if m_isLocked or not is_node_ready() or m_player == null or m_community == null:
		return
	dayLabel.text = "Jours : %d / %d" % [m_day, m_maxDays]
	timeLabel.text = "Temps : %s h" % _formatNumber(m_player.getTime())
	moneyLabel.text = "Argent : %.2f €" % m_player.getMoney()
	followersLabel.text = "Abonnés : %d" % m_community.getFollowers()
	_updateGauge()


# -1 = tout le monde sensibilisé, 0 = équilibre, 1 = tout le monde radicalisé
func getBalance() -> float:
	var followers: int = m_community.getFollowers()
	if followers <= 0:
		return 0.0
	var diff: int = m_community.getRadicalizedCount() - m_community.getSensitizedCount()
	return clampf(float(diff) / float(followers), -1.0, 1.0)


func _updateGauge() -> void:
	# radicalisé -> le curseur monte, sensibilisé -> il descend
	m_cursorRatio = clampf(0.5 - getBalance() * 0.5, CURSOR_MIN, CURSOR_MAX)
	if m_cursorTween != null:
		m_cursorTween.kill()
	m_cursorTween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	m_cursorTween.tween_property(gaugeCursor, "position:y", _cursorY(), CURSOR_ANIM_TIME)


func _placeCursor() -> void:
	if m_cursorTween != null:
		m_cursorTween.kill()
	gaugeCursor.position.y = _cursorY()


func _cursorY() -> float:
	return gaugeClip.size.y * m_cursorRatio - CURSOR_HALF_HEIGHT


func _formatNumber(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	return "%.1f" % value
