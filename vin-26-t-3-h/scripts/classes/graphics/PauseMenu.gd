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
	muteButton.button_pressed = AudioServer.is_bus_mute(0)
	_updateMuteVisual(muteButton.button_pressed)
	resumeButton.pressed.connect(_onResumePressed)
	restartButton.pressed.connect(_onRestartPressed)
	muteButton.toggled.connect(_onMuteToggled)
	quitButton.pressed.connect(_onQuitPressed)
	ButtonHover.applyToChildren(self)
	# l'image de chaque bouton est bien plus grande que sa case, son milieu n'est pas celui de la case
	# on fait donc grossir le bouton depuis le milieu de la case pour qu'il reste en place
	for button in [resumeButton, restartButton, muteButton, quitButton]:
		# le bouton est ancré au milieu de sa case, donc ce milieu est à -offset dans le bouton
		button.pivot_offset = -Vector2(button.offset_left, button.offset_top)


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
	_updateMuteVisual(toggledOn)


func _updateMuteVisual(isMuted : bool) -> void:
	muteButton.modulate = Color(0.45, 0.45, 0.45, 0.75) if isMuted else Color.WHITE


func _onQuitPressed() -> void:
	quitRequested.emit()
