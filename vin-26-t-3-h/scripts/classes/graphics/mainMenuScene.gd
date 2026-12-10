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
