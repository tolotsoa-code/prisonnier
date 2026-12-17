extends Minijeu
## Dernier défi : ouvrir la cellule, traverser le couloir et la cour,
## puis utiliser le badge sur la porte principale.

const DEPART_CELLULE := Vector2(115, 360)
const DEPART_COUR := Vector2(85, 620)
const ALERTE_MAX := 100.0

const COUVERTURES_COULOIR := [
	Rect2(500, 185, 145, 120),
	Rect2(900, 475, 160, 145),
]
const COUVERTURES_COUR := [
	Rect2(220, 425, 165, 150),
	Rect2(610, 205, 175, 155),
	Rect2(900, 465, 170, 155),
]

var _joueur: Joueur
var _porte_cellule: Interactif
var _sortie_couloir: Interactif
var _porte_principale: Interactif
var _collision_cellule: CollisionShape2D
var _label: Label
var _barre_alerte: ProgressBar
var _lecteur_son: AudioStreamPlayer
var _phase := "cellule"
var _actif := true
var _alerte := 0.0
var _temps := 0.0
var _message := "Appuie sur E près de la porte pour utiliser ta clé."
var _garde_couloir_x := 690.0
var _garde_couloir_sens := 1.0
var _garde_cour := Vector2(655, 340)
var _direction_cour := Vector2.RIGHT
var _sens_cour := 1.0
var _porte_finale_ouverte := false
var _ouverture_finale := 0.0


func _ready() -> void:
	proposer_reessayer_apres_echec = true
	texte_reussite = "Félicitations ! Tu as réussi à terminer ton évasion.\nTu es enfin sorti de la prison !"
	texte_echec = "Mission échouée ! Tu as été repéré. Essaie encore."
	texte_bouton_reessayer = "Réessayer"
	afficher_score = false
	attendre_confirmation_reussite = true
	texte_bouton_reussite = "Menu principal"
	montrer_bouton_retour_apres_echec = false
	GameState.point_arrivee = ""
	GameState.lieu_retour = ""
	GameState.minijeu_en_cours = "mission_3_sortie"
	_joueur = $Joueur
	_porte_cellule = $PorteCellule
	_sortie_couloir = $SortieCouloir
	_porte_principale = $PortePrincipale
	_collision_cellule = $PorteCelluleCollision/Forme
	_porte_cellule.active.connect(_ouvrir_cellule)
	_sortie_couloir.active.connect(_entrer_cour)
	_porte_principale.active.connect(_ouvrir_sortie)
	_creer_murs()
	_creer_interface()
	_lecteur_son = AudioStreamPlayer.new()
	_lecteur_son.volume_db = -10.0
	add_child(_lecteur_son)
	_maj_interface()


func _process(delta: float) -> void:
	if not _actif:
		return
	_temps += delta
	if _phase == "couloir":
		_avancer_garde_couloir(delta)
		_mettre_a_jour_alerte(_joueur.position, Vector2(_garde_couloir_x, 355), Vector2(_garde_couloir_sens, 0), 340.0, 38.0, delta, COUVERTURES_COULOIR)
	elif _phase == "cour":
		_avancer_garde_cour(delta)
		_mettre_a_jour_alerte(_joueur.position, _garde_cour, _direction_cour, 325.0, 42.0, delta, COUVERTURES_COUR)
	if _alerte >= ALERTE_MAX:
		_echouer()
		return
	_maj_interface()
	queue_redraw()


func _ouvrir_cellule() -> void:
	if not _actif or _phase != "cellule":
		return
	if not GameState.a_drapeau(GameState.DRAPEAU_CLE_CELLULE):
		_message = "Tu as besoin de la clé pour ouvrir ta cellule."
		_maj_interface()
		return
	_phase = "couloir"
	_jouer_son(520.0, 0.14)
	_porte_cellule.visible = false
	_porte_cellule.set_deferred("monitoring", false)
	_collision_cellule.set_deferred("disabled", true)
	_sortie_couloir.visible = true
	_sortie_couloir.set_deferred("monitoring", true)
	_message = "Traverse le couloir et rejoins la sortie sans remplir la jauge d'alerte."
	_maj_interface()
	queue_redraw()


func _entrer_cour() -> void:
	if not _actif or _phase != "couloir":
		return
	_phase = "cour"
	_joueur.position = DEPART_COUR
	_sortie_couloir.visible = false
	_sortie_couloir.set_deferred("monitoring", false)
	_porte_principale.visible = true
	_porte_principale.set_deferred("monitoring", true)
	_alerte = 0.0
	_message = "Traverse la cour en utilisant les zones de couverture, puis approche-toi de la porte."
	_maj_interface()
	queue_redraw()


func _ouvrir_sortie() -> void:
	if not _actif or _phase != "cour":
		return
	if not GameState.a_drapeau(GameState.DRAPEAU_BADGE):
		_message = "Badge spécial nécessaire pour ouvrir cette porte."
		_maj_interface()
		return
	_phase = "ouverture"
	_actif = false
	_jouer_son(660.0, 0.24)
	_porte_principale.visible = false
	_porte_principale.set_deferred("monitoring", false)
	_message = "Badge validé. La porte principale s'ouvre…"
	_maj_interface()
	var animation := create_tween()
	animation.tween_method(_animer_ouverture, 0.0, 1.0, 0.9)
	animation.finished.connect(_terminer_victoire)


func _animer_ouverture(valeur: float) -> void:
	_ouverture_finale = valeur
	queue_redraw()


func _terminer_victoire() -> void:
	_phase = "victoire"
	GameState.poser_drapeau(GameState.DRAPEAU_MISSION_3)
	GameState.poser_drapeau(GameState.DRAPEAU_JEU_TERMINE)
	terminer(true, 1)


func _avancer_garde_couloir(delta: float) -> void:
	_garde_couloir_x += _garde_couloir_sens * 118.0 * delta
	if _garde_couloir_x > 1030.0:
		_garde_couloir_x = 1030.0
		_garde_couloir_sens = -1.0
	elif _garde_couloir_x < 515.0:
		_garde_couloir_x = 515.0
		_garde_couloir_sens = 1.0


func _avancer_garde_cour(delta: float) -> void:
	var ancienne_position := _garde_cour
	_garde_cour.x += _sens_cour * 92.0 * delta
	if _garde_cour.x > 955.0:
		_garde_cour.x = 955.0
		_sens_cour = -1.0
	elif _garde_cour.x < 350.0:
		_garde_cour.x = 350.0
		_sens_cour = 1.0
	_garde_cour.y = 350.0 + sin(_temps * 0.8) * 65.0
	_direction_cour = (_garde_cour - ancienne_position).normalized()
	if _direction_cour == Vector2.ZERO:
		_direction_cour = Vector2(_sens_cour, 0)


func _mettre_a_jour_alerte(position_joueur: Vector2, position_garde: Vector2, direction: Vector2, portee: float, angle: float, delta: float, couvertures: Array) -> void:
	var alerte_avant := _alerte
	var a_couvert := false
	for zone in couvertures:
		if zone.has_point(position_joueur):
			a_couvert = true
			break
	if not a_couvert and _dans_le_champ(position_joueur, position_garde, direction, portee, angle):
		_alerte = minf(ALERTE_MAX, _alerte + 48.0 * delta)
	else:
		_alerte = maxf(0.0, _alerte - 24.0 * delta)
	if alerte_avant < 70.0 and _alerte >= 70.0:
		_jouer_son(210.0, 0.2)


func _dans_le_champ(position_joueur: Vector2, position_garde: Vector2, direction: Vector2, portee: float, angle_degres: float) -> bool:
	var vers_joueur := position_joueur - position_garde
	if vers_joueur.length() > portee or vers_joueur == Vector2.ZERO:
		return false
	var axe := direction.normalized()
	if axe == Vector2.ZERO:
		return false
	return absf(axe.angle_to(vers_joueur.normalized())) <= deg_to_rad(angle_degres)


func _echouer() -> void:
	_actif = false
	_phase = "echec"
	_jouer_son(150.0, 0.32)
	terminer(false, 0)


func _jouer_son(frequence: float, duree: float) -> void:
	if not is_instance_valid(_lecteur_son):
		return
	_lecteur_son.stream = _creer_ton(frequence, duree)
	_lecteur_son.play()


func _creer_ton(frequence: float, duree: float) -> AudioStreamWAV:
	var flux := AudioStreamWAV.new()
	flux.format = AudioStreamWAV.FORMAT_16_BITS
	flux.mix_rate = 22050
	flux.stereo = false
	var nombre_echantillons := int(flux.mix_rate * duree)
	var donnees := PackedByteArray()
	donnees.resize(nombre_echantillons * 2)
	for index in range(nombre_echantillons):
		var enveloppe := 1.0 - float(index) / float(nombre_echantillons)
		var echantillon := int(sin(TAU * frequence * float(index) / flux.mix_rate) * 0.12 * enveloppe * 32767.0)
		var non_signe := echantillon & 0xffff
		donnees[index * 2] = non_signe & 0xff
		donnees[index * 2 + 1] = (non_signe >> 8) & 0xff
	flux.data = donnees
	return flux


func _creer_murs() -> void:
	var murs := StaticBody2D.new()
	murs.name = "MursDefi"
	add_child(murs)
	_ajouter_rectangle(murs, Vector2(640, -15), Vector2(1280, 30))
	_ajouter_rectangle(murs, Vector2(640, 735), Vector2(1280, 30))
	_ajouter_rectangle(murs, Vector2(-15, 360), Vector2(30, 720))
	_ajouter_rectangle(murs, Vector2(1295, 360), Vector2(30, 720))
	# La séparation cellule/couloir ne laisse passer que par la porte.
	_ajouter_rectangle(murs, Vector2(330, 140), Vector2(28, 280))
	_ajouter_rectangle(murs, Vector2(330, 580), Vector2(28, 280))


func _ajouter_rectangle(parent: StaticBody2D, position_forme: Vector2, taille: Vector2) -> void:
	var forme := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = taille
	forme.shape = rectangle
	forme.position = position_forme
	parent.add_child(forme)


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 5
	add_child(couche)
	_label = Label.new()
	_label.position = Vector2(24, 14)
	_label.size = Vector2(1232, 68)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", 23)
	_label.add_theme_color_override("font_color", Color("222E76"))
	couche.add_child(_label)
	var nom_alerte := Label.new()
	nom_alerte.text = "ALERTE"
	nom_alerte.position = Vector2(360, 91)
	nom_alerte.size = Vector2(105, 30)
	nom_alerte.add_theme_font_size_override("font_size", 19)
	nom_alerte.add_theme_color_override("font_color", Color("222E76"))
	couche.add_child(nom_alerte)
	_barre_alerte = ProgressBar.new()
	_barre_alerte.position = Vector2(465, 92)
	_barre_alerte.size = Vector2(350, 25)
	_barre_alerte.max_value = ALERTE_MAX
	_barre_alerte.show_percentage = false
	var fond_alerte := StyleBoxFlat.new()
	fond_alerte.bg_color = Color("39413E")
	fond_alerte.set_corner_radius_all(5)
	_barre_alerte.add_theme_stylebox_override("background", fond_alerte)
	var remplissage_alerte := StyleBoxFlat.new()
	remplissage_alerte.bg_color = Color("C0392B")
	remplissage_alerte.set_corner_radius_all(5)
	_barre_alerte.add_theme_stylebox_override("fill", remplissage_alerte)
	couche.add_child(_barre_alerte)


func _maj_interface() -> void:
	if not is_instance_valid(_label):
		return
	var cle := "Clé obtenue" if GameState.a_drapeau(GameState.DRAPEAU_CLE_CELLULE) else "Clé manquante"
	var badge := "Badge obtenu" if GameState.a_drapeau(GameState.DRAPEAU_BADGE) else "Badge manquant"
	_label.text = "%s  •  %s\n%s" % [cle, badge, _message]
	if is_instance_valid(_barre_alerte):
		_barre_alerte.value = _alerte


func _reinitialiser_minijeu() -> void:
	GameState.point_arrivee = ""
	GameState.lieu_retour = ""
	GameState.minijeu_en_cours = "mission_3_sortie"
	_phase = "cellule"
	_actif = true
	_alerte = 0.0
	_temps = 0.0
	_garde_couloir_x = 690.0
	_garde_couloir_sens = 1.0
	_garde_cour = Vector2(655, 340)
	_direction_cour = Vector2.RIGHT
	_sens_cour = 1.0
	_porte_finale_ouverte = false
	_ouverture_finale = 0.0
	_joueur.position = DEPART_CELLULE
	_porte_cellule.visible = true
	_porte_cellule.set_deferred("monitoring", true)
	_collision_cellule.set_deferred("disabled", false)
	_sortie_couloir.visible = false
	_sortie_couloir.set_deferred("monitoring", false)
	_porte_principale.visible = false
	_porte_principale.set_deferred("monitoring", false)
	_message = "Appuie sur E près de la porte pour utiliser ta clé."
	_maj_interface()
	queue_redraw()


func retour() -> void:
	GameState.minijeu_en_cours = ""
	Transition.aller_vers("res://scenes/menu_principal.tscn")


func _draw() -> void:
	if _phase == "cour" or _phase == "ouverture" or _phase == "victoire":
		_dessiner_cour()
	else:
		_dessiner_couloir()


func _dessiner_couloir() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("777F7B"))
	draw_rect(Rect2(0, 0, 330, 720), Color("858B88"))
	draw_rect(Rect2(330, 0, 950, 720), Color("626A66"))
	draw_rect(Rect2(0, 0, 330, 145), Color("4B5551"))
	# Lit et portes stylisées de cellules.
	draw_rect(Rect2(48, 300, 205, 150), Color("4D5754"))
	draw_rect(Rect2(62, 315, 178, 54), Color("D4D0C4"))
	draw_rect(Rect2(62, 375, 178, 60), Color("667D80"))
	for x in [430, 640, 850, 1060]:
		draw_rect(Rect2(x, 72, 94, 90), Color("404A46"))
		for barre_x in range(x + 12, x + 94, 18):
			draw_line(Vector2(barre_x, 72), Vector2(barre_x, 162), Color("B7BDB5"), 4)
		draw_rect(Rect2(x, 72, 94, 90), Color("AEB5AE"), false, 3)
		draw_line(Vector2(x, 118), Vector2(x + 94, 118), Color("AEB5AE"), 3)
	# Lumières et faisceaux décoratifs.
	for x in [470, 760, 1050]:
		draw_circle(Vector2(x, 205), 13, Color("E6D9A5"))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 110, 220), Vector2(x + 110, 220), Vector2(x + 180, 610), Vector2(x - 180, 610)]), Color(0.95, 0.86, 0.58, 0.055))
	# Zones de couverture lisibles au sol.
	_dessiner_couvertures(COUVERTURES_COULOIR)
	for zone in COUVERTURES_COULOIR:
		draw_rect(zone.grow(-16), Color("65715F"))
		draw_rect(zone.grow(-16), Color("3D4942"), false, 4)
	# Cloison et porte de cellule.
	draw_rect(Rect2(316, 0, 28, 280), Color("3F4844"))
	draw_rect(Rect2(316, 440, 28, 280), Color("3F4844"))
	if _phase == "cellule":
		for y in range(294, 430, 22):
			draw_line(Vector2(318, y), Vector2(342, y), Color("CBD0C8"), 5)
	# Patrouille et champ de vision abstrait.
	_dessiner_garde(Vector2(_garde_couloir_x, 355), Vector2(_garde_couloir_sens, 0), 340.0, 38.0)
	if _sortie_couloir.visible:
		draw_rect(Rect2(1145, 290, 70, 140), Color("3E4A44"), false, 8)
		draw_string(ThemeDB.fallback_font, Vector2(1108, 466), "VERS LA COUR", HORIZONTAL_ALIGNMENT_CENTER, 145, 19, Color("F3EFE6"))
	draw_string(ThemeDB.fallback_font, Vector2(15, 695), "CELLULE", HORIZONTAL_ALIGNMENT_LEFT, 300, 18, Color("F3EFE6"))
	draw_string(ThemeDB.fallback_font, Vector2(360, 695), "COULOIR", HORIZONTAL_ALIGNMENT_LEFT, 300, 18, Color("F3EFE6"))


func _dessiner_cour() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("89918D"))
	draw_rect(Rect2(0, 0, 1280, 115), Color("596460"))
	draw_rect(Rect2(0, 115, 1280, 24), Color("454E4A"))
	draw_rect(Rect2(0, 585, 1280, 135), Color("626A66"))
	# Façade de la prison et fenêtres grillagées.
	draw_rect(Rect2(70, 30, 1140, 80), Color("AEB5AE"))
	for x in [140, 360, 580, 800, 1020]:
		draw_rect(Rect2(x, 48, 100, 45), Color("35413D"))
		for barre_x in range(x + 12, x + 100, 19):
			draw_line(Vector2(barre_x, 48), Vector2(barre_x, 93), Color("C7CCC5"), 4)
	# Zones de couverture et éléments de décor associés.
	_dessiner_couvertures(COUVERTURES_COUR)
	for zone in COUVERTURES_COUR:
		draw_rect(zone.grow(-18), Color("65715F"))
		draw_rect(zone.grow(-18), Color("3D4942"), false, 4)
		draw_circle(zone.position + Vector2(25, 25), 10, Color("8A9A70"))
	# Marques au sol et grille de drainage.
	draw_arc(Vector2(640, 375), 175, 0.0, TAU, 48, Color("B7BDB5"), 3)
	draw_line(Vector2(640, 200), Vector2(640, 550), Color("B7BDB5"), 3)
	for x in range(30, 1280, 40):
		draw_line(Vector2(x, 650), Vector2(x + 22, 650), Color("929994"), 2)
	# Gardien et cône de vision.
	_dessiner_garde(_garde_cour, _direction_cour, 325.0, 42.0)
	# Porte finale : les deux battants s'écartent pendant l'animation.
	var ecart := _ouverture_finale * 70.0
	draw_rect(Rect2(1120 - ecart, 280, 30, 160), Color("303A36"))
	draw_rect(Rect2(1160 + ecart, 280, 30, 160), Color("303A36"))
	draw_rect(Rect2(1120 - ecart, 280, 70 + ecart * 2.0, 160), Color("C4C9C2"), false, 5)
	draw_string(ThemeDB.fallback_font, Vector2(1080, 475), "SORTIE", HORIZONTAL_ALIGNMENT_CENTER, 160, 22, Color("F3EFE6"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 570), "COUR DE LA PRISON", HORIZONTAL_ALIGNMENT_CENTER, 1280, 20, Color("F3EFE6"))


func _dessiner_couvertures(zones: Array) -> void:
	for zone in zones:
		draw_rect(zone, Color(0.20, 0.34, 0.27, 0.38))
		draw_rect(zone, Color("AFC19A"), false, 3)


func _dessiner_garde(position_garde: Vector2, direction: Vector2, portee: float, angle_degres: float) -> void:
	var axe := direction.normalized()
	if axe == Vector2.ZERO:
		axe = Vector2.RIGHT
	var angle_centre := axe.angle()
	var demi_angle := deg_to_rad(angle_degres)
	var pointe_gauche := position_garde + Vector2.from_angle(angle_centre - demi_angle) * portee
	var pointe_droite := position_garde + Vector2.from_angle(angle_centre + demi_angle) * portee
	draw_colored_polygon(PackedVector2Array([position_garde, pointe_gauche, pointe_droite]), Color(0.88, 0.32, 0.18, 0.18))
	draw_circle(position_garde, 20, Color("C88452"))
	draw_rect(Rect2(position_garde.x - 18, position_garde.y + 18, 36, 42), Color("394D6A"))
	draw_rect(Rect2(position_garde.x - 25, position_garde.y + 36, 50, 8), Color("202A3E"))
	draw_circle(position_garde + axe * 8 + Vector2(0, -4), 3, Color("202A3E"))

