extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var loader = FileLoader.new()
	#print(loader.getRandomMessage())
	var message = loader.getRandomTraining()
	add_child(FactoryScene.getMessageInlineScene(message))
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
