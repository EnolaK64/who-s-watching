extends Control

@onready var resumeButton : TextureButton = $CenterContainer/MenuFrame/GridContainer/ResumeSlot/ResumeButton
@onready var restartSlot : Control = $CenterContainer/MenuFrame/GridContainer/RestartSlot
@onready var restartButton : TextureButton = $CenterContainer/MenuFrame/GridContainer/RestartSlot/RestartButton
@onready var muteButton : TextureButton = $CenterContainer/MenuFrame/GridContainer/MuteSlot/MuteButton
@onready var quitButton : TextureButton = $CenterContainer/MenuFrame/GridContainer/QuitSlot/QuitButton

signal resumeRequested
signal restartRequested
signal quitRequested

var m_showRestartButton : bool = true


func setup(showRestartButton : bool = true) -> void:
	m_showRestartButton = showRestartButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	restartSlot.visible = m_showRestartButton
	# l'image son coupé est la texture "pressed" du bouton, elle s'affiche toute seule
	muteButton.button_pressed = AudioServer.is_bus_mute(0)
	resumeButton.pressed.connect(_onResumePressed)
	restartButton.pressed.connect(_onRestartPressed)
	muteButton.toggled.connect(_onMuteToggled)
	quitButton.pressed.connect(_onQuitPressed)
	ButtonHover.applyToChildren(self)


func _input(event : InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		resumeRequested.emit()


func _onResumePressed() -> void:
	resumeRequested.emit()


func _onRestartPressed() -> void:
	restartRequested.emit()


func _onMuteToggled(toggledOn : bool) -> void:
	AudioServer.set_bus_mute(0, toggledOn)


func _onQuitPressed() -> void:
	quitRequested.emit()
