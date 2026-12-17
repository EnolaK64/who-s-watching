extends Node


var rootNode := preload("res://scenes/BasePopup.tscn").instantiate()

func _ready() -> void:
	rootNode.z_index = 100
	get_tree().current_scene.add_child(rootNode)

# Les menus
var mainMenuScene = preload("res://scenes/MainMenuScene.tscn").instantiate()
# Le setup des menus
# Ajoutez ici les scenes qui doivent être instancier qu'une seule fois
func getMainMenuScene() :
	return mainMenuScene

func openEndMenu() -> void:
	rootNode.removeChildren()
	# le menu de fin s'affiche par-dessus l'écran de départ, pas par-dessus le bureau
	# la partie reste en mémoire le temps que le menu de fin lise ses chiffres
	for game in get_tree().get_nodes_in_group("game"):
		game.m_desktop.visible = false
	_showStartingMenu()
	var endMenuScene = preload("res://scenes/EndMenuScene.tscn").instantiate()
	rootNode.addNode(endMenuScene)

func closePopup() -> void:
	rootNode.removeChildren()


func getStartingMenu() :
	return preload("res://scenes/StartingMenu.tscn").instantiate()


# supprime la partie en cours et revient à l'écran de départ (reset du menu pause et menu de fin)
func goToStartingMenu() -> void:
	get_tree().paused = false
	closePopup()
	for game in get_tree().get_nodes_in_group("game"):
		game.remove_from_group("game")
		game.queue_free()
	# le menu principal est gardé pour la prochaine partie, on le retire juste de l'écran
	if mainMenuScene.get_parent() != null:
		mainMenuScene.get_parent().remove_child(mainMenuScene)
	_showStartingMenu()


# ajoute l'écran de départ seulement s'il n'est pas déjà affiché (après le menu de fin il l'est déjà)
func _showStartingMenu() -> void:
	for child in get_tree().current_scene.get_children():
		if child.scene_file_path == "res://scenes/StartingMenu.tscn":
			return
	get_tree().current_scene.add_child(getStartingMenu())
	
	
# La créations des autres scenes
# Ajoutez ici les scenes qui n'ont pas besoin de garde un état / qui peuvent être instancier plusieurs fois
static func getStreamView(subjects : Array, loader : FileLoader, player : Player, community : Community) :
	var streamView = preload("res://scenes/StreamView.tscn").instantiate()
	streamView.setup(subjects, loader, player, community)
	return streamView


static func getBaseDesktop(player : Player, community : Community, day : int, maxDays : int) :
	var baseDesktop = preload("res://scenes/BaseDesktop.tscn").instantiate()
	baseDesktop.setup(player, community, day, maxDays)
	return baseDesktop


static func getAppearanceView() :
	return preload("res://scenes/AppearanceView.tscn").instantiate()


static func getMessagingView(title : String, messages : Array[Message], contactNames : Array[String], player : Player) :
	var messagingView = preload("res://scenes/MessagingView.tscn").instantiate()
	messagingView.setup(title, messages, contactNames, player)
	return messagingView
static func getPauseMenu(showRestartButton : bool = true) :
	var pauseMenu = preload("res://scenes/PauseMenu.tscn").instantiate()
	pauseMenu.setup(showRestartButton)
	return pauseMenu
