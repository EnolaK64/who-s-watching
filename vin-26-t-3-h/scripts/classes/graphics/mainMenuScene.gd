extends Control
@onready var btn = $background/Control/btnPlay
@onready var btnDiary : TextureButton = $background/btnDiary
@onready var lblJour : Label = $MarginJour/lblStaticJour
@onready var lblArgent : Label = $MarginArgent/lblStaticArgent
@onready var lblTemps : Label = $MarginTemps/lblStaticTemps
var m_diaryTween : Tween = null
var m_playTween : Tween = null
var m_pauseMenu = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://content/shaders/glow.gdshader")
	glow.set_shader_parameter("hover", 0.0)
	# lueur plus forte au repos pour qu'on remarque le journal
	glow.set_shader_parameter("idle", 0.8)
	btnDiary.material = glow
	btnDiary.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btnDiary.tooltip_text = "Ouvrir le journal"
	btnDiary.pivot_offset = btnDiary.size / 2.0
	btnDiary.mouse_entered.connect(_animateDiary.bind(1.0, 1.05))
	btnDiary.mouse_exited.connect(_animateDiary.bind(0.0, 1.0))
	ButtonHover.apply(btn)
	# même lueur que le journal sur le bouton on/off, le grossissement vient déjà de ButtonHover
	var playGlow := ShaderMaterial.new()
	playGlow.shader = preload("res://content/shaders/glow.gdshader")
	playGlow.set_shader_parameter("hover", 0.0)
	playGlow.set_shader_parameter("idle", 0.8)
	btn.material = playGlow
	btn.mouse_entered.connect(_animatePlayGlow.bind(1.0))
	btn.mouse_exited.connect(_animatePlayGlow.bind(0.0))
	ButtonHover.apply($background/btnPause)
	# le menu est retiré puis remis à chaque fois qu'on éteint l'ordi, on remet les chiffres à jour à ce moment
	tree_entered.connect(_refreshStats)
	_refreshStats()


# jour, argent et temps de la partie en cours
# sans partie lancée on remet les textes de base, sinon on garderait ceux de la partie d'avant après un reset
func _refreshStats() -> void:
	var game : Node = get_tree().get_first_node_in_group("game")
	if game == null:
		lblJour.text = "Jour:"
		lblArgent.text = "Argent: "
		lblTemps.text = "Temps:"
		return
	lblJour.text = "Jour: %d / %d" % [game.m_day, game.MAX_DAYS]
	lblArgent.text = "Argent: %.2f €" % game.m_player.getMoney()
	var time : float = game.m_player.getTime()
	if is_equal_approx(time, roundf(time)):
		lblTemps.text = "Temps: %d h" % int(roundf(time))
	else:
		lblTemps.text = "Temps: %.1f h" % time


# hover : force de la lueur (0 à 1), zoom : taille du journal
func _animateDiary(hover : float, zoom : float) -> void:
	if m_diaryTween != null:
		m_diaryTween.kill()
	m_diaryTween = create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	m_diaryTween.tween_property(btnDiary.material, "shader_parameter/hover", hover, 0.2)
	m_diaryTween.tween_property(btnDiary, "scale", Vector2(zoom, zoom), 0.2)


# hover : force de la lueur du bouton on/off (0 à 1)
func _animatePlayGlow(hover : float) -> void:
	if m_playTween != null:
		m_playTween.kill()
	m_playTween = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	m_playTween.tween_property(btn.material, "shader_parameter/hover", hover, 0.2)


func _input(event : InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and is_inside_tree() and m_pauseMenu == null:
		get_viewport().set_input_as_handled()
		pauseClicked()



func pauseClicked() -> void:
	if m_pauseMenu != null:
		return
	# reset aussi ici : on revient à l'écran de départ, comme dans le menu pause du bureau
	m_pauseMenu = SceneLoader.getPauseMenu(true)
	m_pauseMenu.resumeRequested.connect(_onPauseResume)
	m_pauseMenu.restartRequested.connect(_onPauseRestart)
	m_pauseMenu.quitRequested.connect(_onPauseQuit)
	get_tree().root.add_child(m_pauseMenu)


func _onPauseResume() -> void:
	if m_pauseMenu != null:
		m_pauseMenu.queue_free()
		m_pauseMenu = null


# la partie est supprimée, start en recréera une nouvelle
func _onPauseRestart() -> void:
	_onPauseResume()
	# le menu est gardé pour la prochaine partie, on ferme le journal s'il était ouvert
	for child in get_children():
		if child.scene_file_path == "res://scenes/JournalScene.tscn":
			child.queue_free()
	SceneLoader.goToStartingMenu()


func _onPauseQuit() -> void:
	get_tree().quit()


func diaryClick() -> void:
	# Si aucune partie n'est lancée, le journal est vide
	
	var skills : Array = []
	var days : Array = []
	var day : int = 0
	var maxDays : int = 0
	var game : Node = get_tree().get_first_node_in_group("game")
	if game != null:
		skills = game.getJournalSkills()
		days = game.getJournalDays()
		day = game.m_day
		maxDays = game.MAX_DAYS
	var journal : Control = load("res://scenes/JournalScene.tscn").instantiate()
	journal.setup(skills, days, day, maxDays)
	journal.closeRequested.connect(journal.queue_free)
	journal.pauseRequested.connect(pauseClicked)
	add_child(journal)
	journal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


# Reliée au signal "pressed" de btnPlay dans MainMenuScene.tscn
func playClick() -> void:
	# Si première game alors
		#ouvrir selection pseudo
	#sinon
	# Si une partie est déjà en cours (on a éteint l'ordi) on la reprend, sinon on en lance une nouvelle
	var game : Node = get_tree().get_first_node_in_group("game")
	if game != null:
		game.resume()
	else:
		# Le GameController crée le bureau
		game = Node.new()
		game.name = "Game"
		game.set_script(load("res://scripts/GameController.gd"))
		get_tree().root.add_child(game)
	# Le menu reste gardé par SceneLoader, on le retire juste de l'écran
	get_parent().remove_child(self)
