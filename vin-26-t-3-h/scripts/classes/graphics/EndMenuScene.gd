extends Node

@onready var game : Node = get_tree().get_first_node_in_group("game")
@onready var lblTotalInfluenced: Label = %lblTotalInfluenced
@onready var lblTotalRadi: Label = %lblTotalRadi
@onready var lblTotalSensi: Label = %lblTotalSensi
@onready var lblTotalFollowers: Label = %lblTotalFollowers
@onready var gaugeCursor : Panel = %Cursor
@onready var background : Panel = $mouseFilter/imgBackground

const WINDOW_BAR_HEIGHT : float = 30.0
const CORNER_RADIUS : int = 12

# Position du curseur : 0.5 = milieu, on garde une marge pour qu'il reste visible
const CURSOR_MIN : float = 0.03
const CURSOR_MAX : float = 0.97

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var community : Community = game.getCommunity()
	var totalFollowers :int = community.getFollowers()
	var radicalizedCount : int = community.getRadicalizedCount()
	var sensitizedCount : int = community.getSensitizedCount()
	
	lblTotalInfluenced.text = str(radicalizedCount + sensitizedCount)
	lblTotalRadi.text = str(radicalizedCount)
	lblTotalSensi.text = str(sensitizedCount)
	lblTotalFollowers.text = str(totalFollowers)
	_placeCursor(radicalizedCount, sensitizedCount, community.getFollowers())
	_addWindowBar()
	pass # Replace with function body.

# barre de fenêtre collée au-dessus du panneau, réduire et fermer font comme le bouton du menu
func _addWindowBar() -> void:
	var bar := WindowBar.new()
	bar.setTitle("Récapitulatif")
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_top = -WINDOW_BAR_HEIGHT
	bar.offset_bottom = 0
	# coins du haut arrondis comme le panneau, le bas se colle au panneau
	var style : StyleBoxFlat = bar.get_theme_stylebox("panel")
	style.corner_radius_top_left = CORNER_RADIUS
	style.corner_radius_top_right = CORNER_RADIUS
	style.content_margin_left = CORNER_RADIUS
	style.content_margin_right = CORNER_RADIUS / 2
	bar.minimizeClicked.connect(btnQuit)
	bar.closeClicked.connect(btnQuit)
	background.add_child(bar)


# Sensibilisé -> le curseur va à gauche, radicalisé -> il va à droite
func _placeCursor(radicalizedCount : int, sensitizedCount : int, followers : int) -> void:
	var balance : float = 0.0
	if followers > 0:
		balance = clampf(float(radicalizedCount - sensitizedCount) / float(followers), -1.0, 1.0)
	var ratio : float = clampf(0.5 + balance * 0.5, CURSOR_MIN, CURSOR_MAX)
	gaugeCursor.anchor_left = ratio
	gaugeCursor.anchor_right = ratio

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func btnQuit() -> void:
	SceneLoader.goToStartingMenu()
