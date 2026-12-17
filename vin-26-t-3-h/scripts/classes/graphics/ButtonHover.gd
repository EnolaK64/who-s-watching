class_name ButtonHover

# Effet partagé par les boutons du jeu pour qu'on comprenne qu'ils sont cliquables :
# le bouton grossit et s'éclaircit au survol, rétrécit quand on clique.
# Utilisation : ButtonHover.apply(monBouton)

const HOVER_SCALE : Vector2 = Vector2(1.12, 1.12)
const PRESS_SCALE : Vector2 = Vector2(0.92, 0.92)
const HOVER_COLOR : Color = Color(1.25, 1.25, 1.25, 1)
const ANIM_TIME : float = 0.12


static func apply(button : BaseButton) -> void:
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# On agrandit depuis le centre du bouton, pas depuis le coin
	button.pivot_offset = button.size / 2
	button.resized.connect(func(): button.pivot_offset = button.size / 2)

	button.mouse_entered.connect(_animate.bind(button, HOVER_SCALE, HOVER_COLOR))
	button.mouse_exited.connect(_animate.bind(button, Vector2.ONE, Color.WHITE))
	button.button_down.connect(_animate.bind(button, PRESS_SCALE, HOVER_COLOR))
	button.button_up.connect(_onReleased.bind(button))


# Applique l'effet à tous les TextureButton sous un noeud
static func applyToChildren(root : Node) -> void:
	for button in root.find_children("*", "TextureButton", true, false):
		apply(button)


static func _onReleased(button : BaseButton) -> void:
	if button.is_hovered():
		_animate(button, HOVER_SCALE, HOVER_COLOR)
	else:
		_animate(button, Vector2.ONE, Color.WHITE)


# self_modulate et pas modulate : certains boutons (le son dans le menu pause)
# utilisent déjà modulate pour afficher leur état
static func _animate(button : BaseButton, targetScale : Vector2, targetColor : Color) -> void:
	# un bouton grisé ne réagit pas au survol
	if button.disabled and targetScale != Vector2.ONE:
		return
	var tween := button.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", targetScale, ANIM_TIME)
	tween.tween_property(button, "self_modulate", targetColor, ANIM_TIME)
