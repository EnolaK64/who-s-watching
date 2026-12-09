extends Node

# Les menus
var mainMenuScene = preload("res://scenes/MainMenuScene.tscn").instantiate()
# Le setup des menus
# Ajoutez ici les scenes qui doivent être instancier qu'une seule fois
func getMainMenuScene() :
	return mainMenuScene


# La créations des autres scenes
# Ajoutez ici les scenes qui n'ont pas besoin de garde un état / qui peuvent être instancier plusieurs fois
