extends Control
## Menu d'arrivée après la fin du jeu, avec possibilité de recommencer.

func _ready() -> void:
	var fond := ColorRect.new()
	fond.color = Color("343F3B")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)

	var boite := VBoxContainer.new()
	boite.alignment = BoxContainer.ALIGNMENT_CENTER
	boite.add_theme_constant_override("separation", 20)
	boite.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	boite.offset_left = -300
	boite.offset_right = 300
	boite.offset_top = -190
	boite.offset_bottom = 190
	add_child(boite)

	var titre := Label.new()
	titre.text = "Évasion réussie" if GameState.a_drapeau(GameState.DRAPEAU_JEU_TERMINE) else "Aventure carcérale"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 48)
	titre.add_theme_color_override("font_color", Color("E6B84A"))
	boite.add_child(titre)

	var sous_titre := Label.new()
	sous_titre.text = "Tu as terminé l'aventure." if GameState.a_drapeau(GameState.DRAPEAU_JEU_TERMINE) else ""
	sous_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sous_titre.add_theme_font_size_override("font_size", 24)
	sous_titre.add_theme_color_override("font_color", Color("F3EFE6"))
	boite.add_child(sous_titre)

	var rejouer := Button.new()
	rejouer.text = "Nouvelle partie"
	rejouer.custom_minimum_size = Vector2(280, 58)
	rejouer.pressed.connect(_nouvelle_partie)
	boite.add_child(rejouer)

	var quitter := Button.new()
	quitter.text = "Quitter"
	quitter.custom_minimum_size = Vector2(280, 58)
	quitter.pressed.connect(get_tree().quit)
	boite.add_child(quitter)


func _nouvelle_partie() -> void:
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/carte.tscn")

