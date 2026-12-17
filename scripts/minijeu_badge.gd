extends Minijeu
## Parcours d'exploration entre la cellule et l'ancienne réserve.

const POSITION_DEPART := Vector2(155, 370)
const DUREE_TENTATIVE := 45.0

var _joueur: Joueur
var _badge: Interactif
var _porte: Interactif
var _collision_porte: CollisionShape2D
var _label: Label
var _temps_restant := DUREE_TENTATIVE
var _actif := true
var _porte_ouverte := false
var _badge_recupere := false
var _message := "Ouvre la porte avec ta clé, puis cherche le badge dans la réserve."


func _ready() -> void:
	proposer_reessayer_apres_echec = true
	texte_reussite = "Félicitations ! Tu as récupéré le badge spécial.\nTu peux maintenant continuer ton aventure."
	afficher_score = false
	_joueur = $Joueur
	_badge = $Badge
	_porte = $Porte
	_collision_porte = $PorteBloquee/Forme
	_badge.active.connect(_recuperer_badge)
	_porte.active.connect(_ouvrir_porte)
	_creer_murs()
	_creer_interface()
	if not GameState.a_drapeau(GameState.DRAPEAU_CLE_CELLULE):
		_actif = false
		_message = "La clé de ta cellule est nécessaire pour commencer cette épreuve."
		_ajouter_bouton_retour()
	_maj_interface()


func _process(delta: float) -> void:
	if not _actif:
		return
	_temps_restant -= delta
	if _badge_recupere and _joueur.position.x < 330.0:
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
		_message = "La porte est verrouillée. Il te faut la clé de ta cellule."
		_maj_interface()
		return
	_porte_ouverte = true
	_collision_porte.set_deferred("disabled", true)
	_porte.visible = false
	_message = "La porte est ouverte. Traverse le couloir jusqu'à la réserve."
	_maj_interface()
	queue_redraw()


func _recuperer_badge() -> void:
	if not _actif or not _porte_ouverte or _badge_recupere:
		return
	_badge_recupere = true
	_badge.visible = false
	_badge.set_deferred("monitoring", false)
	_message = "Badge récupéré ! Retourne dans ta cellule pour valider la mission."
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
	# Cloison entre la cellule et le couloir, avec l'ouverture gardée par la porte.
	_ajouter_rectangle(murs, Vector2(420, 140), Vector2(28, 280))
	_ajouter_rectangle(murs, Vector2(420, 580), Vector2(28, 280))
	# Cloison de la réserve : le passage central reste ouvert.
	_ajouter_rectangle(murs, Vector2(850, 140), Vector2(28, 280))
	_ajouter_rectangle(murs, Vector2(850, 580), Vector2(28, 280))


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
	_badge_recupere = false
	_joueur.position = POSITION_DEPART
	_collision_porte.set_deferred("disabled", false)
	_porte.visible = true
	_badge.visible = true
	_badge.set_deferred("monitoring", true)
	_message = "Ouvre la porte avec ta clé, puis cherche le badge dans la réserve."
	_maj_interface()
	queue_redraw()


func _draw() -> void:
	# Trois espaces lisibles : cellule, couloir et réserve.
	draw_rect(Rect2(0, 0, 1280, 720), Color("777F7B"))
	draw_rect(Rect2(0, 0, 410, 720), Color("858B88"))
	draw_rect(Rect2(430, 0, 410, 720), Color("686F6C"))
	draw_rect(Rect2(860, 0, 420, 720), Color("858B88"))
	draw_line(Vector2(0, 0), Vector2(1280, 0), Color("343C3A"), 24)
	draw_line(Vector2(0, 720), Vector2(1280, 720), Color("343C3A"), 24)
	draw_line(Vector2(0, 0), Vector2(0, 720), Color("343C3A"), 24)
	draw_line(Vector2(1280, 0), Vector2(1280, 720), Color("343C3A"), 24)
	# Dalles du couloir et libellés des salles.
	for x in range(460, 840, 80):
		draw_line(Vector2(x, 185), Vector2(x, 690), Color("818783"), 2)
	draw_string(ThemeDB.fallback_font, Vector2(45, 160), "CELLULE", HORIZONTAL_ALIGNMENT_CENTER, 320, 24, Color("F3EFE6"))
	draw_string(ThemeDB.fallback_font, Vector2(450, 160), "COULOIR", HORIZONTAL_ALIGNMENT_CENTER, 380, 24, Color("F3EFE6"))
	draw_string(ThemeDB.fallback_font, Vector2(880, 160), "ANCIENNE RÉSERVE", HORIZONTAL_ALIGNMENT_CENTER, 360, 24, Color("F3EFE6"))
	# Lit, couverture et petite tablette dans la cellule.
	draw_rect(Rect2(65, 300, 230, 160), Color("4D5754"))
	draw_rect(Rect2(80, 315, 200, 58), Color("D4D0C4"))
	draw_rect(Rect2(80, 380, 200, 65), Color("667D80"))
	draw_rect(Rect2(55, 460, 250, 18), Color("333B38"))
	draw_rect(Rect2(285, 535, 70, 34), Color("594A3C"))
	# Étagères et caisses dans la réserve.
	for y in [245, 500]:
		draw_rect(Rect2(930, y, 270, 22), Color("594A3C"))
		draw_rect(Rect2(945, y - 64, 242, 62), Color("5C6862"))
		for x in range(960, 1180, 55):
			draw_rect(Rect2(x, y - 50, 40, 38), Color("9B8D6D"))
	# Porte à barreaux : s'efface lorsque le joueur la déverrouille.
	if not _porte_ouverte:
		draw_rect(Rect2(407, 292, 26, 136), Color("3B4441"))
		for y in range(300, 425, 22):
			draw_line(Vector2(408, y), Vector2(432, y), Color("CBD0C8"), 5)
	else:
		draw_line(Vector2(420, 300), Vector2(365, 270), Color("CBD0C8"), 8)
	# Badge posé sur l'étagère du fond, hors du passage.
	draw_rect(Rect2(1060, 335, 84, 58), Color("E6B84A"), false, 2)

