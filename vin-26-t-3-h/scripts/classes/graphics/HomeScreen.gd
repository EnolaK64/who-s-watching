class_name HomeScreen
extends Control
## L'écran d'accueil du bureau : les 5 icônes d'applis.
## Il ne décide rien : il prévient juste qu'on a cliqué sur une appli.

signal messageClicked
signal streamClicked
signal trainingClicked
signal appearanceClicked
signal mailClicked


func _ready() -> void:
	$MessageApp/btnMessage.pressed.connect(messageClicked.emit)
	$StreamApp/btnStream.pressed.connect(streamClicked.emit)
	$TrainingApp/btnTraining.pressed.connect(trainingClicked.emit)
	$AppearanceApp/btnAppearance.pressed.connect(appearanceClicked.emit)
	$MailApp/btnMail.pressed.connect(mailClicked.emit)
