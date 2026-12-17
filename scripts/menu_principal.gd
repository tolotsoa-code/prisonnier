extends Control
## Écran d'accueil et écran de fin d'aventure.

const FOND_ACCUEIL := preload("res://images/fond/fond-accueil.jpeg")
const PORTRAIT_JOUEUR := preload("res://images/personnages/npc/hood/poor-kid1.png")


func _ready() -> void:
	var terminee := GameState.a_drapeau(GameState.DRAPEAU_JEU_TERMINE)
	_creer_fond()
	_creer_carte(terminee)


func _creer_fond() -> void:
	var image := TextureRect.new()
	image.texture = FOND_ACCUEIL
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(image)
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	var voile := ColorRect.new()
	voile.color = Color(0.025, 0.04, 0.06, 0.28)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(voile)

func _creer_carte(terminee: bool) -> void:
	var carte := PanelContainer.new()
	carte.position = Vector2(72, 174)
	carte.size = Vector2(555, 420)
	carte.add_theme_stylebox_override(
		"panel",
		_style(Color(0.055, 0.075, 0.085, 0.92), Color("c2a76c"), 2)
	)
	add_child(carte)

	var contenu := VBoxContainer.new()
	contenu.alignment = BoxContainer.ALIGNMENT_CENTER
	contenu.add_theme_constant_override("separation", 11)
	carte.add_child(contenu)

	var surtitre := Label.new()
	surtitre.text = "DOSSIER D'ÉVASION  •  01" if not terminee else "RAPPORT DE FIN  •  01"
	surtitre.add_theme_font_size_override("font_size", 15)
	surtitre.add_theme_color_override("font_color", Color("d5bd81"))
	contenu.add_child(surtitre)

	var ligne_titre := HBoxContainer.new()
	ligne_titre.add_theme_constant_override("separation", 20)
	contenu.add_child(ligne_titre)
	var titre := Label.new()
	titre.text = "ÉVASION\nRÉUSSIE" if terminee else "LA GRANDE\nÉVASION"
	titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 36 if terminee else 39)
	titre.add_theme_color_override("font_color", Color("f1ead9"))
	titre.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
	titre.add_theme_constant_override("shadow_offset_x", 2)
	titre.add_theme_constant_override("shadow_offset_y", 2)
	ligne_titre.add_child(titre)

	var portrait := TextureRect.new()
	portrait.texture = PORTRAIT_JOUEUR
	portrait.custom_minimum_size = Vector2(56, 56)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ligne_titre.add_child(portrait)

	var description := Label.new()
	if terminee:
		description.text = "Tu as franchi les portes. La liberté est enfin à toi."
	else:
		description.text = "La nuit tombe sur la prison.\nTrouve la clé, récupère le badge et ouvre-toi un chemin vers la liberté."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 19)
	description.add_theme_color_override("font_color", Color("d7d9d4"))
	contenu.add_child(description)

	var regle := ColorRect.new()
	regle.custom_minimum_size = Vector2(0, 2)
	regle.color = Color("8a7349")
	contenu.add_child(regle)

	var commencer := _creer_bouton(
		"RECOMMENCER L'AVENTURE" if terminee else "COMMENCER L'AVENTURE",
		true
	)
	commencer.pressed.connect(_nouvelle_partie)
	contenu.add_child(commencer)

	var quitter := _creer_bouton("QUITTER", false)
	quitter.pressed.connect(get_tree().quit)
	contenu.add_child(quitter)

	var commandes := Label.new()
	commandes.text = "FLÈCHES / ZQSD  •  E POUR INTERAGIR"
	commandes.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	commandes.add_theme_font_size_override("font_size", 13)
	commandes.add_theme_color_override("font_color", Color("aaa99c"))
	contenu.add_child(commandes)


func _creer_bouton(texte: String, principal: bool) -> Button:
	var bouton := Button.new()
	bouton.text = texte
	bouton.custom_minimum_size = Vector2(0, 52 if principal else 44)
	bouton.add_theme_font_size_override("font_size", 17 if principal else 14)
	bouton.add_theme_color_override("font_color", Color("fff5df"))
	bouton.add_theme_color_override("font_hover_color", Color.WHITE)
	bouton.add_theme_color_override("font_pressed_color", Color("f3e4bd"))
	var normal := _style(
		Color("8b6e3c") if principal else Color(0.18, 0.22, 0.23, 0.72),
		Color("d8ba71") if principal else Color("767c76"),
		2 if principal else 1
	)
	bouton.add_theme_stylebox_override("normal", normal)
	var survol := normal.duplicate() as StyleBoxFlat
	survol.bg_color = Color("b18e4d") if principal else Color(0.26, 0.30, 0.30, 0.9)
	bouton.add_theme_stylebox_override("hover", survol)
	var presse := survol.duplicate() as StyleBoxFlat
	presse.bg_color = Color("735b34") if principal else Color("313a39")
	bouton.add_theme_stylebox_override("pressed", presse)
	return bouton


func _style(fond: Color, bord: Color, largeur: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = bord
	style.set_border_width_all(largeur)
	style.set_corner_radius_all(7)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style


func _nouvelle_partie() -> void:
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/carte.tscn")
