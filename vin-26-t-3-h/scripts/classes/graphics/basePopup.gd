extends Control

@onready var centerContainer : CenterContainer = $CenterContainer


func _ready() -> void:
	# Le popup vide ne doit pas bloquer les clics sur le jeu
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	centerContainer.mouse_filter = Control.MOUSE_FILTER_IGNORE


func addNode(node : Node) -> void:
	centerContainer.add_child(node)


func removeChildren() -> void:
	for child in centerContainer.get_children():
		centerContainer.remove_child(child)
		child.queue_free()
