class_name SceneLoader

# Les menus
var mainMenuScene = preload("res://scenes/MainMenuScene.tscn").instantiate()

func getMainMenuScene() :
	mainMenuScene.setup()
	return mainMenuScene
