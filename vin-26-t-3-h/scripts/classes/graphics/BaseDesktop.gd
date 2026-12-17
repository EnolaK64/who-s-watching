extends Control

@onready var dayLabel : Label = $TopBar/DayBox/DayLabel
@onready var timeLabel : Label = $TopBar/TimeBox/TimeLabel
@onready var moneyLabel : Label = $TopBar/MoneyBox/MoneyLabel
@onready var followersLabel : Label = $TopBar/FollowersBox/FollowersLabel
@onready var gaugeClip : Panel = $Gauge/GaugeClip
@onready var gaugeCursor : Panel = $Gauge/GaugeClip/Cursor
@onready var appArea : Control = $Screen/AppArea
@onready var wallpaper : TextureRect = $Screen/Wallpaper
@onready var home : HomeScreen = $Screen/AppArea/Home
@onready var btnPause : TextureButton = $btnPause
@onready var btnPower : TextureButton = $Screen/Taskbar/btnPower
@onready var btnHome : TextureButton = $Screen/Taskbar/btnHome

signal pauseClicked
signal powerClicked
signal homeClicked
signal messageClicked
signal streamClicked
signal trainingClicked
signal appearanceClicked
signal mailClicked

# Position du curseur : 0.5 = milieu, on garde une marge pour qu'il reste visible
const CURSOR_MIN : float = 0.03
const CURSOR_MAX : float = 0.97
const CURSOR_HALF_HEIGHT : float = 5.0
const CURSOR_ANIM_TIME : float = 0.4
const LOCKED_BUTTON_ALPHA : float = 0.4

var m_player : Player = null
var m_community : Community = null
var m_day : int = 1
var m_maxDays : int = 1
var m_cursorTween : Tween = null
var m_cursorRatio : float = 0.5
var m_openedApp : Control = null
var m_isLocked : bool = false


func setup(player : Player, community : Community, day : int, maxDays : int) -> void:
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

	# La jauge : on replace le curseur si sa taille change
	gaugeClip.resized.connect(_placeCursor)
	_placeCursor()
	refresh()



func setDay(day : int) -> void:
	m_day = day
	refresh()


# Ouvre une "appli" (stream, messages...) dans la zone violette du bureau
# Les icônes du bureau sont cachées tant que l'appli est ouverte
func openApp(view : Control) -> void:
	m_openedApp = view
	home.visible = false
	view.tree_exited.connect(_onAppClosed.bind(view))
	appArea.add_child(view)


func closeApp() -> void:
	if m_openedApp != null:
		m_openedApp.queue_free()


# null = fond violet par défaut
func setWallpaper(texture : Texture2D) -> void:
	wallpaper.texture = texture
	wallpaper.visible = texture != null


# Pendant un live : on ne peut plus quitter, et les labels et la jauge ne bougent pas.
# En déverrouillant, on affiche d'un coup les nouvelles valeurs.
func setLocked(locked : bool) -> void:
	m_isLocked = locked
	for button : TextureButton in [btnHome, btnPower]:
		button.disabled = locked
		button.modulate.a = LOCKED_BUTTON_ALPHA if locked else 1.0
	refresh()


func hasOpenedApp() -> bool:
	return m_openedApp != null


func _onAppClosed(view : Control) -> void:
	if view != m_openedApp:
		return
	m_openedApp = null
	home.visible = true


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
	var followers : int = m_community.getFollowers()
	if followers <= 0:
		return 0.0
	var diff : int = m_community.getRadicalizedCount() - m_community.getSensitizedCount()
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


func _formatNumber(value : float) -> String:
	if is_equal_approx(value, roundf(value)):
		return str(int(roundf(value)))
	return "%.1f" % value
