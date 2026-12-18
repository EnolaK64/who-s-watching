extends AudioStreamPlayer
# Musique d'ambiance, chargée au lancement du jeu (autoload).
# Les morceaux sont lus dans MUSIC_DIR : il suffit d'y déposer un fichier .mp3, .ogg ou .wav.

const MUSIC_DIR : String = "res://content/music/"
const MUSIC_EXTENSIONS : Array[String] = ["mp3", "ogg", "wav"]
# Volume en décibels : 0 = volume du fichier, plus c'est négatif, plus c'est doux
const VOLUME_DB : float = -12.0

var m_paths : Array[String] = []
var m_index : int = -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	volume_db = VOLUME_DB
	m_paths = getMusicPaths()
	finished.connect(playNext)
	playNext()


static func getMusicPaths() -> Array[String]:
	var paths : Array[String] = []
	# list_directory marche aussi une fois le jeu exporté (contrairement à DirAccess)
	for file : String in ResourceLoader.list_directory(MUSIC_DIR):
		if file.get_extension().to_lower() in MUSIC_EXTENSIONS:
			paths.append(MUSIC_DIR + file)
	paths.sort()
	return paths


# Passe au morceau suivant, et revient au premier à la fin de la liste
func playNext() -> void:
	if m_paths.is_empty():
		return
	m_index = (m_index + 1) % m_paths.size()
	stream = load(m_paths[m_index])
	play()
