extends Control
## Page Journal : compétences du joueur et bilan de chaque jour.
##
## Le décor (cahier, titres) est réglé dans l'éditeur. Ce script remplit les pages avec des
## données simples : il ne connaît ni Player ni FullLog, c'est le contrôleur qui les prépare.
##
## STRUCTURES DE DONNÉES
##  - Array de Dictionary : une ligne par compétence ({"name", "value"})
##    et une par jour ({"day", "sensitized", "radicalized", "lost", "money"}).
##
## ALGORITHMES
##  - Totaux : un parcours de la liste des jours qui additionne chaque valeur.
##  - Courbe : on cherche la plus grande valeur, puis chaque jour devient un point
##    dont la hauteur est proportionnelle à valeur / maximum.

## Le joueur ferme le journal.
signal closeRequested()
## le joueur clique sur le bouton pause en haut à gauche
signal pauseRequested()

const INK : Color = Color("2a1670")
const TEAL : Color = Color("3bc1c8")
const PINK : Color = Color("e0338a")
const BAR_BACK : Color = Color("c9bbea")
const FONT_NORMAL : int = 14
const FONT_SUBTITLE : int = 16
const FONT_TITLE : int = 18
const CHART_HEIGHT : float = 160.0
const CHART_LEFT : float = 40.0

var m_skills : Array = []
var m_entries : Array = []
var m_day : int = 0
var m_maxDays : int = 0

@onready var dayLabel : Label = find_child("DayLabel")
@onready var gainedLabel : Label = find_child("GainedLabel")

@onready var leftPage : VBoxContainer = find_child("LeftPage")
@onready var rightPage : VBoxContainer = find_child("RightPage")
@onready var statsTitle : Label = find_child("StatsTitle")
@onready var sensitizedLabel : Label = find_child("SensitizedLabel")
@onready var radicalizedLabel : Label = find_child("RadicalizedLabel")
@onready var lostLabel : Label = find_child("LostLabel")
@onready var earnedLabel : Label = find_child("EarnedLabel")
@onready var skillsTitle : Label = find_child("SkillsTitle")
@onready var skillsBox : VBoxContainer = find_child("SkillsBox")
@onready var logTitle : Label = find_child("LogTitle")
@onready var logBox : VBoxContainer = find_child("LogBox")
@onready var chart : Control = find_child("Chart")
@onready var closeButton : Button = find_child("CloseButton")
@onready var pauseButton : TextureButton = $Background/TextureButton


## Garde les données à afficher. À appeler AVANT add_child (les noeuds n'existent pas encore).
func setup(skills : Array, entries : Array, day : int, maxDays : int) -> void:
	m_skills = skills
	m_entries = entries
	m_day = day
	m_maxDays = maxDays

func _ready() -> void:
	_styleTexts()
	chart.custom_minimum_size = Vector2(0, CHART_HEIGHT)
	chart.draw.connect(_drawChart)
	closeButton.pressed.connect(closeRequested.emit)
	pauseButton.pressed.connect(pauseRequested.emit)
	ButtonHover.apply(pauseButton)
	showJournal(m_skills, m_entries)


## Affiche le journal.
## skills : [{"name": texte, "value": 0.0 à 1.0}, ...]
## entries : un dictionnaire par jour {"day", "sensitized", "radicalized", "lost", "money"}
func showJournal(skills : Array, entries : Array) -> void:
	m_skills = skills
	m_entries = entries
	_fillTotals()
	_fillSkills()
	_fillLog()
	chart.queue_redraw()


# --- Remplissage des pages ---

func _fillTotals() -> void:
	var sensitized : int = 0
	var radicalized : int = 0
	var lost : int = 0
	var earned : float = 0.0
	var gained : int = 0
	for entry in m_entries:
		sensitized += int(entry["sensitized"])
		radicalized += int(entry["radicalized"])
		lost += int(entry["lost"])
		earned += float(entry["money"])
		gained += int(entry.get("gained", 0))
	gainedLabel.text = "Abonnés gagnés : %d" % gained
	dayLabel.text = "Jour : %d sur %d" % [m_day, m_maxDays]
	dayLabel.visible = m_maxDays > 0
	
	sensitizedLabel.text = "Sensibilisés : %d" % sensitized
	radicalizedLabel.text = "Radicalisés : %d" % radicalized
	lostLabel.text = "Abonnés perdus : %d" % lost
	earnedLabel.text = "Argent gagné : %d €" % int(round(earned))
	
func _fillSkills() -> void:
	_clearChildren(skillsBox)
	if m_skills.is_empty():
		skillsBox.add_child(_makeLabel("Aucune compétence pour le moment."))
	for skill in m_skills:
		var value : float = skill["value"]
		skillsBox.add_child(_makeLabel("%s · %d %%" % [skill["name"], int(round(value * 100.0))]))
		skillsBox.add_child(_makeBar(value))


func _fillLog() -> void:
	_clearChildren(logBox)
	if m_entries.is_empty():
		logBox.add_child(_makeLabel("Aucun jour terminé pour le moment."))
	for entry in m_entries:
		logBox.add_child(_makeLabel("Jour %d : +%d sensibilisés, +%d radicalisés" % [
			int(entry["day"]), int(entry["sensitized"]), int(entry["radicalized"])]))


func _makeLabel(text : String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", INK)
	label.add_theme_font_size_override("font_size", FONT_NORMAL)
	return label


func _makeBar(value : float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = 100.0
	bar.value = clampf(value, 0.0, 1.0) * 100.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 16)
	bar.add_theme_stylebox_override("background", _barStyle(BAR_BACK))
	bar.add_theme_stylebox_override("fill", _barStyle(TEAL))
	return bar


func _barStyle(color : Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(8)
	return style


func _clearChildren(container : Control) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()


# --- Courbe : sensibilisés (turquoise) et radicalisés (rose), jour après jour ---

func _drawChart() -> void:
	var left : float = CHART_LEFT
	var right : float = chart.size.x - 10.0
	var top : float = 10.0
	var bottom : float = chart.size.y - 30.0
	chart.draw_line(Vector2(left, bottom), Vector2(right, bottom), INK, 2.0)
	chart.draw_line(Vector2(left, top), Vector2(left, bottom), INK, 2.0)
	if m_entries.is_empty():
		return
	var maxValue : float = 1.0
	for entry in m_entries:
		maxValue = maxf(maxValue, maxf(entry["sensitized"], entry["radicalized"]))
	var font : Font = ThemeDB.fallback_font
	chart.draw_string(font, Vector2(2, top + 12), str(int(maxValue)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
	var sensitized := PackedVector2Array()
	var radicalized := PackedVector2Array()
	var count : int = m_entries.size()
	for i in count:
		var x : float = left + (right - left) * (i + 0.5) / count
		sensitized.append(Vector2(x, bottom - (bottom - top) * m_entries[i]["sensitized"] / maxValue))
		radicalized.append(Vector2(x, bottom - (bottom - top) * m_entries[i]["radicalized"] / maxValue))
		chart.draw_string(font, Vector2(x - 5, bottom + 20), str(int(m_entries[i]["day"])), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)
	_drawCurve(sensitized, TEAL)
	_drawCurve(radicalized, PINK)


func _drawCurve(points : PackedVector2Array, color : Color) -> void:
	if points.size() >= 2:
		chart.draw_polyline(points, color, 4.0)
	for point in points:
		chart.draw_circle(point, 6.0, color)


# --- Style du texte (le texte des pages est blanc par défaut dans Godot) ---

func _styleTexts() -> void:
	leftPage.add_theme_constant_override("separation", 8)
	rightPage.add_theme_constant_override("separation", 8)
	for label in leftPage.find_children("*", "Label", true, false) + rightPage.find_children("*", "Label", true, false):
		label.add_theme_color_override("font_color", INK)
		label.add_theme_font_size_override("font_size", FONT_NORMAL)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for label in [statsTitle, logTitle]:
		label.add_theme_font_size_override("font_size", FONT_TITLE)
	skillsTitle.add_theme_font_size_override("font_size", FONT_SUBTITLE)
