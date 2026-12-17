extends Control
@onready var btn = $background/Control/btnPlay

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func pauseClicked() -> void:
	#TODO :ouvrir menu pause ici
	#FactoryScene.getPauseScene
	pass # Replace with function body.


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
