extends Control
@onready var btn = $background/Control/btnPlay
var m_pauseMenu = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _input(event : InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and is_inside_tree() and m_pauseMenu == null:
		get_viewport().set_input_as_handled()
		pauseClicked()


func pauseClicked() -> void:
	if m_pauseMenu != null:
		return
	m_pauseMenu = SceneLoader.getPauseMenu(false)
	m_pauseMenu.resumeRequested.connect(_onPauseResume)
	m_pauseMenu.quitRequested.connect(_onPauseQuit)
	get_tree().root.add_child(m_pauseMenu)


func _onPauseResume() -> void:
	if m_pauseMenu != null:
		m_pauseMenu.queue_free()
		m_pauseMenu = null


func _onPauseQuit() -> void:
	get_tree().quit()


func diaryClick() -> void:
	#TODO :ouvrir journal ici
	#FactoryScene.getDiaryScene
	pass # Replace with function body.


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
