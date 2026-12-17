extends Minijeu
## Attraper la clé quand le garde passe devant la cellule.

const DEPART_GARDE := -100.0
const FIN_GARDE := 1380.0
const VITESSE_GARDE := 220.0
const FENETRE_DEBUT := 510.0
const FENETRE_FIN := 770.0

var _actif := true
var _garde_x := DEPART_GARDE
var _label: Label


func _ready() -> void:
	proposer_reessayer_apres_echec = true
	texte_reussite = "Tu as obtenu la clé de ta cellule !"
	_creer_interface()
	_maj_message()


func _process(delta: float) -> void:
	if not _actif:
		return
	_garde_x += VITESSE_GARDE * delta
	if _garde_x >= FIN_GARDE:
		_actif = false
		terminer(false, 0)
		return
	_maj_message()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _actif or not event.is_action_pressed("interagir"):
		return
	get_viewport().set_input_as_handled()
	if _garde_x >= FENETRE_DEBUT and _garde_x <= FENETRE_FIN:
		_actif = false
		GameState.poser_drapeau(GameState.DRAPEAU_CLE_CELLULE)
		GameState.ajouter_objet("Clé de cellule")
		terminer(true, 1)
	else:
		_actif = false
		terminer(false, 0)


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 5
	add_child(couche)
	_label = Label.new()
	_label.position = Vector2(40, 24)
	_label.size = Vector2(1200, 100)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 28)
	_label.add_theme_color_override("font_color", Color("222E76"))
	couche.add_child(_label)


func _maj_message() -> void:
	if not is_instance_valid(_label):
		return
	if _garde_x >= FENETRE_DEBUT and _garde_x <= FENETRE_FIN:
		_label.text = "Le garde regarde ailleurs ! Appuie sur E ou ESPACE maintenant."
	else:
		_label.text = "Observe le garde. Appuie sur E ou ESPACE quand il regarde ailleurs."


func _reinitialiser_minijeu() -> void:
	_actif = true
	_garde_x = DEPART_GARDE
	_maj_message()
	queue_redraw()


func _draw() -> void:
	# Intérieur de la cellule.
	draw_rect(Rect2(0, 0, 1280, 720), Color("858B88"))
	draw_rect(Rect2(0, 0, 1280, 720), Color("343C3A"), false, 24)
	# Mur du fond et porte à barreaux.
	draw_rect(Rect2(420, 112, 440, 18), Color("515A56"))
	draw_rect(Rect2(510, 130, 260, 22), Color("3B4441"))
	for x in range(530, 760, 28):
		draw_line(Vector2(x, 130), Vector2(x, 420), Color("CBD0C8"), 7)
	draw_line(Vector2(510, 220), Vector2(770, 220), Color("CBD0C8"), 7)
	draw_line(Vector2(510, 320), Vector2(770, 320), Color("CBD0C8"), 7)
	# Lit et couverture.
	draw_rect(Rect2(105, 365, 280, 170), Color("4D5754"))
	draw_rect(Rect2(125, 385, 240, 65), Color("D4D0C4"))
	draw_rect(Rect2(125, 455, 240, 65), Color("667D80"))
	draw_rect(Rect2(95, 535, 300, 22), Color("333B38"))
	# Personnage principal, en attente près de la porte.
	draw_circle(Vector2(455, 402), 20, Color("C88452"))
	draw_rect(Rect2(437, 422, 36, 62), Color("667D80"))
	draw_line(Vector2(444, 482), Vector2(438, 510), Color("303936"), 8)
	draw_line(Vector2(466, 482), Vector2(472, 510), Color("303936"), 8)
	# Clé bien visible, à droite de la porte.
	draw_circle(Vector2(970, 330), 26, Color("E6B84A"))
	draw_circle(Vector2(970, 330), 12, Color("858B88"))
	draw_line(Vector2(994, 330), Vector2(1050, 330), Color("E6B84A"), 12)
	draw_line(Vector2(1032, 330), Vector2(1032, 350), Color("E6B84A"), 8)
	draw_line(Vector2(1050, 330), Vector2(1050, 347), Color("E6B84A"), 8)
	# Couloir devant la cellule et trajet du garde.
	draw_rect(Rect2(0, 590, 1280, 130), Color("626A66"))
	draw_line(Vector2(0, 590), Vector2(1280, 590), Color("343C3A"), 8)
	draw_rect(Rect2(FENETRE_DEBUT, 596, FENETRE_FIN - FENETRE_DEBUT, 9), Color("76B729"))
	# Garde : silhouette simple, positionnée sur son passage unique.
	draw_circle(Vector2(_garde_x, 635), 25, Color("C88452"))
	draw_rect(Rect2(_garde_x - 22, 658, 44, 52), Color("394D6A"))
	draw_rect(Rect2(_garde_x - 31, 675, 62, 9), Color("202A3E"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 580), "CELLULE 12", HORIZONTAL_ALIGNMENT_CENTER, 1280, 18, Color("F3EFE6"))

