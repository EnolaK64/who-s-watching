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
	var endMenuScene = preload("res://scenes/EndMenuScene.tscn").instantiate()
	rootNode.addNode(endMenuScene)

func closePopup() -> void:
	rootNode.removeChildren()
	
	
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
