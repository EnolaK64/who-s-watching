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


# start : on passe au menu principal (le bureau avec le bouton play)
func _onStartPressed() -> void:
	var mainMenu : Node = SceneLoader.getMainMenuScene()
	if mainMenu.get_parent() != null:
		mainMenu.get_parent().remove_child(mainMenu)
	get_parent().add_child(mainMenu)
	queue_free()


# credits : la page se met par-dessus l'écran de départ, le bouton retour la ferme
func _onCreditsPressed() -> void:
	add_child(preload("res://scenes/CreditsMenu.tscn").instantiate())
