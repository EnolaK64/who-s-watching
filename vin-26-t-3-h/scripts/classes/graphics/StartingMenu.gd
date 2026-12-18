extends Control

# premier écran du jeu, on y revient quand on recommence une partie

# image de ville en fond
@onready var background : TextureRect = $Background
@onready var btnStart : Button = $btnStart
@onready var btnCredits : Button = $btnCredits
@onready var btnQuit : Button = $btnQuit


func _ready() -> void:
	btnStart.pressed.connect(_onStartPressed)
	btnCredits.pressed.connect(_onCreditsPressed)
	btnQuit.pressed.connect(get_tree().quit)
	ButtonHover.apply(btnStart)
	ButtonHover.apply(btnCredits)
	ButtonHover.apply(btnQuit)


# le tuto ne s'affiche qu'au tout premier démarrer, pas quand on recommence une partie
static var tutorialShown : bool = false


# start : on montre le tuto la première fois, la partie se lance quand il est fermé
func _onStartPressed() -> void:
	if tutorialShown:
		_startGame()
		return
	tutorialShown = true
	var tutorial : Node = preload("res://scenes/TutorialMenu.tscn").instantiate()
	tutorial.closed.connect(_startGame)
	add_child(tutorial)


# on crée la partie puis on passe au menu principal (le bureau avec le bouton play)
func _startGame() -> void:
	# la partie est créée avant le menu pour qu'il puisse lire le jour, l'argent et le temps
	var game : Node = get_tree().get_first_node_in_group("game")
	if game == null:
		# le GameController crée le bureau
		game = Node.new()
		game.name = "Game"
		game.set_script(load("res://scripts/GameController.gd"))
		get_tree().root.add_child(game)
	# la partie attend derrière le menu, comme quand on éteint l'ordi, play la relance
	game.m_desktop.visible = false
	game.process_mode = Node.PROCESS_MODE_DISABLED

	var mainMenu : Node = SceneLoader.getMainMenuScene()
	if mainMenu.get_parent() != null:
		mainMenu.get_parent().remove_child(mainMenu)
	get_parent().add_child(mainMenu)
	queue_free()


# credits : la page se met par-dessus l'écran de départ, le bouton retour la ferme
func _onCreditsPressed() -> void:
	add_child(preload("res://scenes/CreditsMenu.tscn").instantiate())
