extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# le jeu commence sur l'écran de départ
	add_child(SceneLoader.getStartingMenu())
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
