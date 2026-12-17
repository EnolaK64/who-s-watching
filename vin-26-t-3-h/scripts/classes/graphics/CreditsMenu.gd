extends Control

# page des crédits, ouverte depuis l'écran de départ
# pour la compléter : ouvrir scenes/CreditsMenu.tscn et changer le texte des labels dans Panel/Margin/Layout/Scroll/Sections
# chaque catégorie c'est un label titre (lblXxxTitle) suivi d'un label avec les noms (lblXxxNames), un nom par ligne
# pour une nouvelle catégorie on duplique un titre et sa liste, si c'est trop long la liste défile toute seule

@onready var btnBack : Button = $Panel/Margin/Layout/btnBack


func _ready() -> void:
	btnBack.pressed.connect(queue_free)
	ButtonHover.apply(btnBack)
