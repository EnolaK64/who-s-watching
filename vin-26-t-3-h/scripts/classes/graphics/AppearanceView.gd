extends Control

@onready var grid : GridContainer = $Content/Scroll/Grid

signal wallpaperChosen(texture : Texture2D)

# Les fonds d'écran sont lus dans ce dossier : il suffit d'y déposer une image
const WALLPAPER_DIR : String = "res://content/wallpapers/"
const IMAGE_EXTENSIONS : Array[String] = ["png", "jpg", "jpeg", "webp", "svg"]
const PREVIEW_SIZE : Vector2 = Vector2(200, 112)
const DEFAULT_COLOR : Color = Color(0.36, 0.17, 0.76, 1)
const FONT_SIZE : int = 20


func _ready() -> void:
	_addChoice(null, "Par défaut")
	for path : String in getWallpaperPaths():
		_addChoice(load(path), path.get_file().get_basename())


static func getWallpaperPaths() -> Array[String]:
	var paths : Array[String] = []
	# list_directory marche aussi une fois le jeu exporté (contrairement à DirAccess)
	for file : String in ResourceLoader.list_directory(WALLPAPER_DIR):
		if file.get_extension().to_lower() in IMAGE_EXTENSIONS:
			paths.append(WALLPAPER_DIR + file)
	return paths


func _addChoice(texture : Texture2D, title : String) -> void:
	var choice : VBoxContainer = VBoxContainer.new()

	var button : Button = Button.new()
	button.custom_minimum_size = PREVIEW_SIZE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = title
	# bind() donne la texture à la fonction quand on clique
	button.pressed.connect(_onChoicePressed.bind(texture))
	choice.add_child(button)

	# L'aperçu est dessiné par-dessus le bouton, sans bloquer le clic
	var preview : Control
	if texture == null:
		var color : ColorRect = ColorRect.new()
		color.color = DEFAULT_COLOR
		preview = color
	else:
		var image : TextureRect = TextureRect.new()
		image.texture = texture
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		preview = image
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
	button.add_child(preview)

	var label : Label = Label.new()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	choice.add_child(label)

	grid.add_child(choice)


func _onChoicePressed(texture : Texture2D) -> void:
	wallpaperChosen.emit(texture)
