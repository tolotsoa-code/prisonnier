extends Minijeu
## Parcours d'exploration entre la cellule et l'ancienne réserve.

const POSITION_DEPART := Vector2(900, 205)
const DUREE_TENTATIVE := 45.0
const DECOR_CELLULE := preload("res://assets/cellule.png")
const IMAGE_GARDE_A := preload("res://assets/minijeux/gardien_marche_a.svg")
const IMAGE_GARDE_B := preload("res://assets/minijeux/gardien_marche_b.svg")
const RETOUR_CELLULE := Rect2(740, 75, 315, 230)
const ZONE_COULOIR := Rect2(0, 355, 1280, 215)
const PORTEE_GARDE := 235.0
const ANGLE_GARDE := 38.0

var _joueur: Joueur
var _badge: Interactif
var _porte: Interactif
var _porte_reserve: Interactif
var _collision_porte: CollisionShape2D
var _collision_porte_reserve: CollisionShape2D
var _label: Label
var _garde: AnimatedSprite2D
var _temps_restant := DUREE_TENTATIVE
var _actif := true
var _porte_ouverte := false
var _porte_reserve_ouverte := false
var _badge_recupere := false
var _message := "Tu es dans la troisième cellule. Utilise ta clé pour sortir, puis rejoins la cellule latérale du badge."
var _garde_x := 1080.0
var _garde_sens := -1.0


func _ready() -> void:
	proposer_reessayer_apres_echec = true
	texte_reussite = "Félicitations ! Tu as récupéré le badge spécial.\nTu peux maintenant continuer ton aventure."
	texte_echec = "Le garde t'a repéré ! Défi échoué. Essaie encore."
	afficher_score = false
	_joueur = $Joueur
	_badge = $Badge
	_porte = $Porte
	_porte_reserve = $PorteReserve
	_collision_porte = $PorteBloquee/Forme
	_collision_porte_reserve = $PorteReserveBloquee/Forme
	_badge.active.connect(_recuperer_badge)
	_porte.active.connect(_ouvrir_porte)
	_porte_reserve.active.connect(_ouvrir_porte_reserve)
	_creer_murs()
	_creer_interface()
	_creer_garde()
	if not GameState.a_drapeau(GameState.DRAPEAU_CLE_CELLULE):
		_actif = false
		_message = "La clé de ta cellule est nécessaire pour commencer cette épreuve."
		_ajouter_bouton_retour()
	_maj_interface()


func _process(delta: float) -> void:
	if not _actif:
		return
	_temps_restant -= delta
	_avancer_garde(delta)
	if _garde_voit_joueur():
		_actif = false
		_message = "Le garde t'a repéré dans le couloir."
		terminer(false, 0)
		return
	if _badge_recupere and RETOUR_CELLULE.has_point(_joueur.position):
		_actif = false
		GameState.ajouter_objet("Badge spécial")
		GameState.poser_drapeau(GameState.DRAPEAU_BADGE)
		GameState.poser_drapeau(GameState.DRAPEAU_MISSION_2)
		terminer(true, 1)
		return
	if _temps_restant <= 0.0:
		_actif = false
		terminer(false, 0)
		return
	_maj_interface()


func _ouvrir_porte() -> void:
	if not _actif or _porte_ouverte:
		return
	if not GameState.a_drapeau(GameState.DRAPEAU_CLE_CELLULE):
		_message = "Tu as besoin de la clé pour sortir de ta cellule."
		_maj_interface()
		return
	_porte_ouverte = true
	_collision_porte.set_deferred("disabled", true)
	_porte.visible = false
	_porte.set_deferred("monitoring", false)
	_message = "Traverse le couloir jusqu'à la cellule latérale. Évite le cône de vision du garde."
	_maj_interface()
	queue_redraw()


func _ouvrir_porte_reserve() -> void:
	if not _actif or _porte_reserve_ouverte:
		return
	if not _porte_ouverte:
		_message = "Ouvre d'abord la porte de ta troisième cellule."
		_maj_interface()
		return
	if not GameState.a_drapeau(GameState.DRAPEAU_CLE_CELLULE):
		_message = "La clé est nécessaire pour entrer dans la cellule du badge."
		_maj_interface()
		return
	_porte_reserve_ouverte = true
	_collision_porte_reserve.set_deferred("disabled", true)
	_porte_reserve.visible = false
	_porte_reserve.set_deferred("monitoring", false)
	_message = "La cellule latérale est ouverte. Entre et récupère le badge."
	_maj_interface()
	queue_redraw()


func _recuperer_badge() -> void:
	if not _actif or not _porte_reserve_ouverte or _badge_recupere:
		return
	_badge_recupere = true
	_badge.visible = false
	_badge.set_deferred("monitoring", false)
	_message = "Badge récupéré ! Retourne dans ta troisième cellule pour valider la mission."
	_maj_interface()
	queue_redraw()


func _creer_murs() -> void:
	var murs := StaticBody2D.new()
	murs.name = "MursParcours"
	add_child(murs)
	_ajouter_rectangle(murs, Vector2(640, -15), Vector2(1280, 30))
	_ajouter_rectangle(murs, Vector2(640, 735), Vector2(1280, 30))
	_ajouter_rectangle(murs, Vector2(-15, 360), Vector2(30, 720))
	_ajouter_rectangle(murs, Vector2(1295, 360), Vector2(30, 720))
	_ajouter_rectangle(murs, Vector2(640, 582), Vector2(1280, 24))
	# Murs verticaux entre les trois cellules.
	for x in [360.0, 720.0, 1070.0]:
		_ajouter_rectangle(murs, Vector2(x, 160), Vector2(24, 320))
	# Mur des portes : deux ouvertures, chacune bloquée par un battant verrouillé.
	_ajouter_rectangle(murs, Vector2(60, 330), Vector2(120, 24))
	_ajouter_rectangle(murs, Vector2(515, 330), Vector2(550, 24))
	_ajouter_rectangle(murs, Vector2(1095, 330), Vector2(370, 24))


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
	_label.position = Vector2(210, 18)
	_label.size = Vector2(860, 100)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", 25)
	_label.add_theme_color_override("font_color", Color("222E76"))
	couche.add_child(_label)


func _creer_garde() -> void:
	var images := SpriteFrames.new()
	images.add_animation("patrouille")
	images.set_animation_speed("patrouille", 5.0)
	images.set_animation_loop("patrouille", true)
	images.add_frame("patrouille", IMAGE_GARDE_A)
	images.add_frame("patrouille", IMAGE_GARDE_B)
	_garde = AnimatedSprite2D.new()
	_garde.sprite_frames = images
	_garde.animation = "patrouille"
	_garde.position = Vector2(_garde_x, 435)
	_garde.scale = Vector2(0.42, 0.42)
	_garde.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_garde.play()
	add_child(_garde)


func _avancer_garde(delta: float) -> void:
	_garde_x += _garde_sens * 125.0 * delta
	if _garde_x < 260.0:
		_garde_x = 260.0
		_garde_sens = 1.0
	elif _garde_x > 1120.0:
		_garde_x = 1120.0
		_garde_sens = -1.0
	_garde.position.x = _garde_x
	_garde.flip_h = _garde_sens > 0.0
	queue_redraw()


func _garde_voit_joueur() -> bool:
	if not ZONE_COULOIR.has_point(_joueur.position):
		return false
	var direction_vers_joueur := _joueur.position - Vector2(_garde_x, 435.0)
	if direction_vers_joueur.length() > PORTEE_GARDE or direction_vers_joueur == Vector2.ZERO:
		return false
	var direction_garde := Vector2(_garde_sens, 0.0)
	return direction_garde.dot(direction_vers_joueur.normalized()) >= cos(deg_to_rad(ANGLE_GARDE))


func _ajouter_bouton_retour() -> void:
	var bouton := Button.new()
	bouton.text = "Retour au bloc B"
	bouton.position = Vector2(500, 610)
	bouton.size = Vector2(280, 64)
	bouton.pressed.connect(_retour_lieu)
	_label.get_parent().add_child(bouton)


func _maj_interface() -> void:
	if not is_instance_valid(_label):
		return
	var cle := "Clé : obtenue" if GameState.a_drapeau(GameState.DRAPEAU_CLE_CELLULE) else "Clé : manquante"
	var temps := int(ceil(maxf(0.0, _temps_restant)))
	_label.text = "%s   |   Temps : %02d s\n%s" % [cle, temps, _message]


func _retour_lieu() -> void:
	GameState.minijeu_en_cours = ""
	if GameState.lieu_retour != "":
		Transition.aller_vers(GameState.lieu_retour)
	else:
		Transition.aller_vers("res://scenes/bloc_b.tscn")


func _reinitialiser_minijeu() -> void:
	_actif = true
	_temps_restant = DUREE_TENTATIVE
	_porte_ouverte = false
	_porte_reserve_ouverte = false
	_badge_recupere = false
	_joueur.position = POSITION_DEPART
	_collision_porte.set_deferred("disabled", false)
	_collision_porte_reserve.set_deferred("disabled", false)
	_porte.visible = true
	_porte.set_deferred("monitoring", true)
	_porte_reserve.visible = true
	_porte_reserve.set_deferred("monitoring", true)
	_badge.visible = true
	_badge.set_deferred("monitoring", true)
	_message = "Tu es dans la troisième cellule. Utilise ta clé pour sortir, puis rejoins la cellule latérale du badge."
	_garde_x = 1080.0
	_garde_sens = -1.0
	if is_instance_valid(_garde):
		_garde.position = Vector2(_garde_x, 435)
		_garde.flip_h = false
	_maj_interface()
	queue_redraw()


func _draw() -> void:
	draw_texture_rect(DECOR_CELLULE, Rect2(Vector2.ZERO, Vector2(1280, 720)), false)
	draw_string(ThemeDB.fallback_font, Vector2(735, 118), "CELLULE 3 — DÉPART", HORIZONTAL_ALIGNMENT_CENTER, 320, 19, Color("F3EFE6"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 118), "CELLULE LATÉRALE — BADGE", HORIZONTAL_ALIGNMENT_CENTER, 350, 19, Color("F3EFE6"))
	draw_string(ThemeDB.fallback_font, Vector2(0, 488), "COULOIR", HORIZONTAL_ALIGNMENT_CENTER, 1280, 20, Color("F3EFE6"))
	_dessiner_cone_garde()
	if _porte_ouverte:
		_dessiner_porte_ouverte(Vector2(850, 330))
	if _porte_reserve_ouverte:
		_dessiner_porte_ouverte(Vector2(180, 330))


func _dessiner_porte_ouverte(centre: Vector2) -> void:
	draw_rect(Rect2(centre - Vector2(53, 18), Vector2(106, 36)), Color("555B5D"))
	draw_rect(Rect2(centre - Vector2(53, 18), Vector2(106, 36)), Color("A6AAAB"), false, 3)
	draw_line(centre + Vector2(-43, -13), centre + Vector2(-43, 13), Color("343A3B"), 3)
	draw_line(centre + Vector2(43, -13), centre + Vector2(43, 13), Color("343A3B"), 3)


func _dessiner_cone_garde() -> void:
	var centre := Vector2(_garde_x, 435)
	var axe := Vector2(_garde_sens, 0.0)
	var angle := deg_to_rad(ANGLE_GARDE)
	var gauche := centre + Vector2.from_angle(axe.angle() - angle) * PORTEE_GARDE
	var droite := centre + Vector2.from_angle(axe.angle() + angle) * PORTEE_GARDE
	draw_colored_polygon(PackedVector2Array([centre, gauche, droite]), Color(0.9, 0.16, 0.12, 0.22))
	draw_line(centre, gauche, Color(0.9, 0.22, 0.14, 0.65), 2.0)
	draw_line(centre, droite, Color(0.9, 0.22, 0.14, 0.65), 2.0)

