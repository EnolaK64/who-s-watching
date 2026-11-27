class_name FactoryScene

static func getMessageInlineScene(messageData : Message) :
	var messageInlineScene = preload("res://scenes/MessageInlineScene.tscn").instantiate()
	messageInlineScene.setup(messageData)
	return messageInlineScene
	
static func getMainMenuScene() :
	var mainMenuScene = preload("res://scenes/MainMenuScene.tscn").instantiate()
	return mainMenuScene

static func getStreamView(subjects : Array, chatData : Dictionary) :
	var streamView = preload("res://scenes/StreamView.tscn").instantiate()
	streamView.setup(subjects, chatData)
	return streamView
