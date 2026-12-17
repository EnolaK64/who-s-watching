extends Control

# premier écran du jeu, on y revient quand on recommence une partie

# image de ville en fond
const BACKGROUND_PATH : String = "res://content/scene_assets/StartingMenu/background.png"

@onready var background : TextureRect = $Background
@onready var btnStart : Button = $btnStart
@onready var btnQuit : Button = $btnQuit


func _ready() -> void:
	if ResourceLoader.exists(BACKGROUND_PATH):
		background.texture = load(BACKGROUND_PATH)
	btnStart.pressed.connect(_onStartPressed)
	btnQuit.pressed.connect(get_tree().quit)
	ButtonHover.apply(btnStart)
	ButtonHover.apply(btnQuit)


# start : on passe au menu principal (le bureau avec le bouton play)
func _onStartPressed() -> void:
	var mainMenu : Node = SceneLoader.getMainMenuScene()
	if mainMenu.get_parent() != null:
		mainMenu.get_parent().remove_child(mainMenu)
	get_parent().add_child(mainMenu)
	queue_free()
