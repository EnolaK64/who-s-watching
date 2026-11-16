extends Control


var m_message : Message
@onready var text : Label = $Text

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	text.text = m_message.getText() 
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func setup(message : Message) -> void :
	m_message = message
	pass
