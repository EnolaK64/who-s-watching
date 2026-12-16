extends Control

@onready var game : Node = get_tree().get_first_node_in_group("game")
@onready var lblNbFill: Label = %lblTotalInfluenced
@onready var lblTotalRadi: Label = %lblTotalRadi
@onready var lblTotalSensi: Label = %lblTotalSensi

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var community : Community = game.getCommunity()
	
	print(community.getFollowers())
	print(community.getRadicalizedCount())
	print(community.getSensitizedCount())
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
