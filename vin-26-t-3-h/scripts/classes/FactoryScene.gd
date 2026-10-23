class_name FactoryScene

static func getMessageInlineScene(messageData : Message) :
	var messageInlineScene = preload("res://scenes/MessageInlineScene.tscn").instantiate()
	messageInlineScene.setup(messageData)
	return messageInlineScene
	
