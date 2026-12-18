extends Control
# Faux streamer affiché à la place de la webcam quand il n'y en a pas.
# À chaque stream, on prend une image au hasard dans le dossier STREAMER_DIR
# (comme pour les fonds d'écran : il suffit d'y déposer une image),
# et on ajoute la pastille "LIVE" rouge par-dessus.

const STREAMER_DIR : String = "res://content/streamer_images/"
const IMAGE_EXTENSIONS : Array[String] = ["png", "jpg", "jpeg", "webp", "svg"]
const BACKGROUND_COLOR : Color = Color(0.13, 0.09, 0.27, 1)
const LIVE_COLOR : Color = Color(0.86, 0.16, 0.2, 1)

var m_image : Texture2D = null
var m_time : float = 0.0


func _ready() -> void:
	m_image = pickRandomImage()


static func getImagePaths() -> Array[String]:
	var paths : Array[String] = []
	# list_directory marche aussi une fois le jeu exporté (contrairement à DirAccess)
	for file : String in ResourceLoader.list_directory(STREAMER_DIR):
		if file.get_extension().to_lower() in IMAGE_EXTENSIONS:
			paths.append(STREAMER_DIR + file)
	return paths


# Renvoie une image au hasard du dossier, ou null s'il est vide
static func pickRandomImage() -> Texture2D:
	var paths : Array[String] = getImagePaths()
	if paths.is_empty():
		return null
	return load(paths.pick_random())


func _process(delta : float) -> void:
	if not visible:
		return
	m_time += delta
	queue_redraw()   # pour faire clignoter le point du LIVE


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND_COLOR)
	if m_image != null:
		draw_texture_rect(m_image, _coverRect(m_image.get_size()), false)
	_drawLiveBadge(minf(size.x, size.y))


# L'image remplit toute la zone sans être déformée (les bords qui dépassent sont coupés)
func _coverRect(imageSize : Vector2) -> Rect2:
	var scale : float = maxf(size.x / imageSize.x, size.y / imageSize.y)
	var drawSize : Vector2 = imageSize * scale
	return Rect2((size - drawSize) * 0.5, drawSize)


func _drawLiveBadge(s : float) -> void:
	var font : Font = get_theme_default_font()
	var fontSize : int = int(s * 0.06)
	var badge := Rect2(s * 0.04, s * 0.04, s * 0.2, s * 0.085)
	draw_rect(badge, LIVE_COLOR)
	if fmod(m_time, 1.2) < 0.8:
		draw_circle(badge.position + Vector2(s * 0.032, badge.size.y * 0.5), s * 0.014, Color.WHITE)
	draw_string(font, badge.position + Vector2(s * 0.058, badge.size.y * 0.5 + fontSize * 0.35), "LIVE", HORIZONTAL_ALIGNMENT_LEFT, -1, fontSize, Color.WHITE)
