extends Control

# tuto affiché quand on clique sur démarrer, construit comme la page des crédits
# pour changer le texte : ouvrir scenes/TutorialMenu.tscn, les labels sont dans Panel/Margin/Layout/Scroll/Sections
# le menu de départ attend le signal pour lancer la partie

signal closed

@onready var btnOk : Button = $Panel/Margin/Layout/btnOk


func _ready() -> void:
	btnOk.pressed.connect(_onOkPressed)
	ButtonHover.apply(btnOk)


func _onOkPressed() -> void:
	closed.emit()
	queue_free()
