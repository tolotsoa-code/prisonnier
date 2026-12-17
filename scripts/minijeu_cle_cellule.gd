extends Minijeu
## Mini-jeu 1 : récupérer la clé sans être repéré.

const GARDE_GAUCHE := 170.0
const GARDE_DROITE := 1110.0
const VITESSE_GARDE := 250.0
const ERREURS_MAX := 3

const SPRITE_GARDIEN_1 := preload("res://images/personnages/npc/cap/1.png")
const SPRITE_GARDIEN_2 := preload("res://images/personnages/npc/cap/2.png")
const SPRITE_GARDIEN_DOS := preload("res://images/personnages/npc/cap/dos.png")
const SPRITE_PRISONNIER_1 := preload("res://images/personnages/npc/hood/poor-kid1.png")
const SPRITE_PRISONNIER_2 := preload("res://images/personnages/npc/hood/poor-kid2.png")

const TEXTE_CLE := preload("res://assets/minijeux/cle.svg")
const SON_PAS := preload("res://assets/minijeux/audio/pas.wav")
const SON_METAL := preload("res://assets/minijeux/audio/metal.wav")
const SON_CLE := preload("res://assets/minijeux/audio/cle.wav")
const SON_ALERTE := preload("res://assets/minijeux/audio/alerte.wav")
const SON_AMBIANCE := preload("res://assets/minijeux/audio/ambiance.wav")

var _garde_x := GARDE_GAUCHE
var _direction := 1.0
var _pause := 0.0
var _dos_tourne := false
var _inverser_apres_pause := false
var _temps_avant_retournement := 1.6
var _erreurs := 0
var _actif := false
var _a_demarre := false

var _pas_temps := 0.0
var _souffle_temps := 0.0
var _message_alerte := ""
var _message_alerte_temps := 0.0

var _intro: Control
var _couche_interface: CanvasLayer
var _message: Label
var _statut: Label
var _gardien: AnimatedSprite2D
var _prisonnier: AnimatedSprite2D
var _cle: Sprite2D

var _audio_ambiance: AudioStreamPlayer
var _audio_effet: AudioStreamPlayer
var _audio_pas: AudioStreamPlayer

var _tween_retour: Tween
var _tween_cle: Tween
var _tween_action: Tween


func _ready() -> void:
	proposer_reessayer_apres_echec = true
	texte_reussite = "Tu as récupéré la clé de ta cellule !"

	_creer_decor()
	_creer_interface()
	_creer_audio()
	_afficher_intro()
	_maj_interface()


# =========================================================
# BOUCLE DU JEU
# =========================================================

func _process(delta: float) -> void:
	_message_alerte_temps = maxf(
		0.0,
		_message_alerte_temps - delta
	)

	_souffle_temps += delta

	if not _actif:
		return

	if _pause > 0.0:
		_pause = maxf(0.0, _pause - delta)

		if _pause <= 0.0:
			if _inverser_apres_pause:
				_direction *= -1.0
			_inverser_apres_pause = false
			_dos_tourne = false

			# Le garde reprend sa ronde après un court regard.
			_maj_orientation_garde()
			_temps_avant_retournement = randf_range(1.1, 2.4)

	else:
		# Déplacement du garde.
		_garde_x += VITESSE_GARDE * _direction * delta

		_pas_temps += delta

		if _pas_temps >= 0.34:
			_pas_temps = 0.0
			_jouer_pas()

		if _garde_x >= GARDE_DROITE:
			_garde_x = GARDE_DROITE
			_inverser_apres_pause = true
			_commencer_pause()

		elif _garde_x <= GARDE_GAUCHE:
			_garde_x = GARDE_GAUCHE
			_inverser_apres_pause = true
			_commencer_pause()

		else:
			# Le gardien peut s'arrêter et regarder ailleurs en plein trajet.
			_temps_avant_retournement -= delta
			if _temps_avant_retournement <= 0.0:
				_inverser_apres_pause = false
				_commencer_pause()

	_gardien.position.x = _garde_x

	# Petite animation de respiration du prisonnier.
	_prisonnier.position.y = 495.0 + sin(_souffle_temps * 2.2) * 1.7

	# Le prisonnier regarde vers le poste de garde.
	_maj_interface()


func _commencer_pause() -> void:
	# Chaque arrêt est une courte occasion de voir son dos,
	# où qu'il se trouve sur sa trajectoire.
	_pause = randf_range(0.35, 0.7)
	_dos_tourne = true
	_animer_pose_garde("dos", randf() < 0.5)
	_jouer(SON_METAL)


func _maj_orientation_garde() -> void:
	if not is_instance_valid(_gardien):
		return

	_animer_pose_garde("marche", _direction < 0.0)


func _animer_pose_garde(pose: StringName, inverser: bool) -> void:
	if not is_instance_valid(_gardien):
		return

	if is_instance_valid(_tween_retour) and _tween_retour.is_running():
		_tween_retour.kill()

	_tween_retour = create_tween()
	_tween_retour.tween_property(_gardien, "scale:x", 0.45, 0.08)
	_tween_retour.tween_callback(func():
		_gardien.flip_h = inverser
		_gardien.play(pose)
	)
	_tween_retour.tween_property(_gardien, "scale:x", 5.0, 0.08)


# =========================================================
# COMMANDES
# =========================================================

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.echo:
			return

	if not _a_demarre:
		if event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			_demarrer()
		return

	if not _actif:
		return

	if not event.is_action_pressed("interagir"):
		return

	get_viewport().set_input_as_handled()

	# La clé n'est accessible que pendant une courte pose de dos.
	var garde_regarde_ailleurs := (
		_pause > 0.0
		and _dos_tourne
		and _gardien.animation == "dos"
	)

	if garde_regarde_ailleurs:
		_recuperer_cle()
	else:
		_signaler_erreur()


func _signaler_erreur() -> void:
	_erreurs += 1
	_jouer(SON_ALERTE)

	# Flash rouge sur le prisonnier.
	_prisonnier.modulate = Color("e89b83")

	var flash := create_tween()
	flash.tween_property(
		_prisonnier,
		"modulate",
		Color.WHITE,
		0.45
	)

	if _erreurs >= ERREURS_MAX:
		_actif = false
		_audio_ambiance.stop()
		_audio_pas.stop()
		terminer(false, 0)
		return

	_maj_interface("Un bruit ! Le garde devient méfiant.")


# =========================================================
# RÉCUPÉRATION DE LA CLÉ
# =========================================================

func _recuperer_cle() -> void:
	if not _actif:
		return

	_actif = false

	_audio_pas.stop()
	_jouer(SON_CLE)

	_message.text = "Clé récupérée !"

	# Enregistrer la progression dans le jeu principal.
	GameState.poser_drapeau(GameState.DRAPEAU_CLE_CELLULE)
	GameState.ajouter_objet("Clé de cellule")

	# Le prisonnier se penche et la clé se déplace vers lui.
	_tween_action = create_tween()

	_tween_action.tween_property(
		_prisonnier,
		"rotation",
		-0.08,
		0.15
	)

	_tween_action.tween_property(
		_cle,
		"position",
		Vector2(430, 405),
		0.45
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)

	_tween_action.parallel().tween_property(
		_cle,
		"scale",
		Vector2.ZERO,
		0.45
	)

	_tween_action.tween_property(
		_prisonnier,
		"rotation",
		0.0,
		0.15
	)

	_tween_action.tween_interval(0.35)

	_tween_action.tween_callback(_fin_reussite)


func _fin_reussite() -> void:
	if is_instance_valid(_audio_ambiance):
		_audio_ambiance.stop()

	terminer(true, 1)


# =========================================================
# DÉCOR ET PERSONNAGES
# =========================================================

func _creer_decor() -> void:
	var decor := Sprite2D.new()
	decor.texture = preload("res://assets/minijeux/cellule.svg")
	decor.position = Vector2(640, 360)
	decor.centered = true
	decor.z_index = -10
	add_child(decor)

	# Prisonnier
	_prisonnier = AnimatedSprite2D.new()

	_prisonnier.sprite_frames = _creer_animation(
		"veille",
		[SPRITE_PRISONNIER_1, SPRITE_PRISONNIER_2],
		2.2
	)

	_prisonnier.animation = "veille"
	_prisonnier.position = Vector2(390, 495)
	_prisonnier.scale = Vector2(5, 5)
	_prisonnier.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prisonnier.z_index = 2

	add_child(_prisonnier)
	_prisonnier.play()

	# Gardien
	_gardien = AnimatedSprite2D.new()

	_gardien.sprite_frames = _creer_animation(
		"marche",
		[SPRITE_GARDIEN_1, SPRITE_GARDIEN_2],
		4.0
	)

	_gardien.sprite_frames.add_animation("repos")
	_gardien.sprite_frames.set_animation_speed("repos", 1.0)
	_gardien.sprite_frames.set_animation_loop("repos", true)
	_gardien.sprite_frames.add_frame("repos", SPRITE_GARDIEN_1)
	_gardien.sprite_frames.add_animation("dos")
	_gardien.sprite_frames.set_animation_speed("dos", 1.0)
	_gardien.sprite_frames.set_animation_loop("dos", true)
	_gardien.sprite_frames.add_frame("dos", SPRITE_GARDIEN_DOS)

	_gardien.animation = "repos"
	_gardien.position = Vector2(_garde_x, 652)
	_gardien.scale = Vector2(5, 5)
	_gardien.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gardien.z_index = 3

	add_child(_gardien)

	# Clé
	_cle = Sprite2D.new()
	_cle.texture = TEXTE_CLE
	_cle.position = Vector2(1050, 365)
	_cle.scale = Vector2(0.78, 0.78)
	_cle.z_index = 1

	add_child(_cle)

	# Animation légère de la clé.
	_tween_cle = create_tween().set_loops()

	_tween_cle.tween_property(
		_cle,
		"position:y",
		358.0,
		0.8
	).set_trans(Tween.TRANS_SINE)

	_tween_cle.tween_property(
		_cle,
		"position:y",
		365.0,
		0.8
	).set_trans(Tween.TRANS_SINE)


func _creer_animation(
	nom: StringName,
	textures: Array[Texture2D],
	vitesse: float
) -> SpriteFrames:
	var images := SpriteFrames.new()

	images.add_animation(nom)
	images.set_animation_speed(nom, vitesse)
	images.set_animation_loop(nom, true)

	for texture in textures:
		images.add_frame(nom, texture)

	return images


# =========================================================
# AUDIO
# =========================================================

func _creer_audio() -> void:
	_audio_ambiance = AudioStreamPlayer.new()
	_audio_ambiance.stream = SON_AMBIANCE
	_audio_ambiance.volume_db = -20.0
	add_child(_audio_ambiance)

	_audio_ambiance.finished.connect(func():
		if _actif:
			_audio_ambiance.play()
	)

	_audio_effet = AudioStreamPlayer.new()
	_audio_effet.volume_db = -5.0
	add_child(_audio_effet)

	_audio_pas = AudioStreamPlayer.new()
	_audio_pas.stream = SON_PAS
	_audio_pas.volume_db = -11.0
	add_child(_audio_pas)


func _jouer(son: AudioStream) -> void:
	if not is_instance_valid(_audio_effet):
		return

	_audio_effet.stream = son
	_audio_effet.play()


func _jouer_pas() -> void:
	if is_instance_valid(_audio_pas):
		_audio_pas.play()


# =========================================================
# INTERFACE
# =========================================================

func _creer_interface() -> void:
	_couche_interface = CanvasLayer.new()
	_couche_interface.layer = 5
	add_child(_couche_interface)

	var titre := Label.new()
	titre.text = "VOLER LA CLÉ"
	titre.position = Vector2(34, 26)
	titre.size = Vector2(260, 34)
	titre.add_theme_font_size_override("font_size", 24)
	titre.add_theme_color_override("font_color", Color("E6C77A"))
	titre.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	titre.add_theme_constant_override("shadow_offset_x", 2)
	titre.add_theme_constant_override("shadow_offset_y", 2)

	_couche_interface.add_child(titre)

	_message = Label.new()
	_message.position = Vector2(260, 82)
	_message.size = Vector2(760, 38)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_theme_font_size_override("font_size", 18)
	_message.add_theme_color_override("font_color", Color("F1E9D5"))
	_message.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_message.add_theme_constant_override("shadow_offset_x", 2)
	_message.add_theme_constant_override("shadow_offset_y", 2)

	_couche_interface.add_child(_message)

	_statut = Label.new()
	_statut.position = Vector2(930, 28)
	_statut.size = Vector2(310, 34)
	_statut.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_statut.add_theme_font_size_override("font_size", 17)
	_statut.add_theme_color_override("font_color", Color("E6C77A"))

	_couche_interface.add_child(_statut)

	var touche := Label.new()
	touche.text = "E  •  SAISIR LA CLÉ"
	touche.position = Vector2(980, 665)
	touche.size = Vector2(260, 30)
	touche.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	touche.add_theme_font_size_override("font_size", 16)
	touche.add_theme_color_override("font_color", Color("D0CBBE"))

	_couche_interface.add_child(touche)


func _maj_interface(message_temporaire: String = "") -> void:
	if not is_instance_valid(_message):
		return

	if not message_temporaire.is_empty():
		_message_alerte = message_temporaire
		_message_alerte_temps = 1.4

	if not _a_demarre:
		_message.text = "Observe les mouvements du gardien."

	elif _message_alerte_temps > 0.0:
		_message.text = _message_alerte

	elif _actif:
		# Pas d'indication automatique du bon moment.
		_message.text = "Surveille le garde et choisis ton moment."

	if is_instance_valid(_statut):
		var restantes := maxi(0, ERREURS_MAX - _erreurs)

		_statut.text = (
			"VIGILANCE  "
			+ "●  ".repeat(restantes)
			+ "○  ".repeat(ERREURS_MAX - restantes)
		)


# =========================================================
# ÉCRAN D'INTRODUCTION
# =========================================================

func _afficher_intro() -> void:
	_intro = Control.new()
	_intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro.mouse_filter = Control.MOUSE_FILTER_STOP
	_intro.z_index = 10

	add_child(_intro)

	var voile := ColorRect.new()
	voile.color = Color(0.04, 0.045, 0.045, 0.45)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro.add_child(voile)

	var carte := PanelContainer.new()
	carte.position = Vector2(250, 160)
	carte.size = Vector2(780, 400)

	carte.add_theme_stylebox_override(
		"panel",
		_style(Color("282927"), Color("A8874E"), 2)
	)

	_intro.add_child(carte)

	carte.modulate.a = 0.0

	var apparition := create_tween()
	apparition.tween_property(carte, "modulate:a", 1.0, 0.4)

	var contenu := VBoxContainer.new()
	contenu.alignment = BoxContainer.ALIGNMENT_CENTER
	contenu.add_theme_constant_override("separation", 14)
	carte.add_child(contenu)

	var entete := Label.new()
	entete.text = "DOSSIER 01     •     INFILTRATION"
	entete.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	entete.add_theme_font_size_override("font_size", 16)
	entete.add_theme_color_override("font_color", Color("B7A47C"))
	contenu.add_child(entete)

	var titre := Label.new()
	titre.text = "VOLER LA CLÉ"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 34)
	titre.add_theme_color_override("font_color", Color("E6C77A"))
	contenu.add_child(titre)

	var texte := Label.new()
	texte.text = "Une clé se trouve près du poste de garde.\nObserve la ronde et trouve le bon moment pour agir."
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size", 20)
	texte.add_theme_color_override("font_color", Color("E7E2D8"))
	contenu.add_child(texte)

	var consigne := Label.new()
	consigne.text = "Appuie sur E pour saisir la clé.\nÀ la troisième erreur, le garde te repère."
	consigne.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	consigne.add_theme_font_size_override("font_size", 18)
	consigne.add_theme_color_override("font_color", Color("C9C6BC"))
	contenu.add_child(consigne)

	var bouton := Button.new()
	bouton.text = "COMMENCER"
	bouton.custom_minimum_size = Vector2(290, 52)
	bouton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bouton.add_theme_font_size_override("font_size", 19)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("9B773D")
	normal.border_color = Color("D6B96E")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 22
	normal.content_margin_right = 22

	bouton.add_theme_stylebox_override("normal", normal)

	var survol := normal.duplicate() as StyleBoxFlat
	survol.bg_color = Color("C49B4C")

	bouton.add_theme_stylebox_override("hover", survol)
	bouton.add_theme_color_override("font_color", Color("FFF4D7"))
	bouton.add_theme_color_override("font_hover_color", Color.WHITE)

	bouton.pressed.connect(_demarrer)
	contenu.add_child(bouton)

	var aide := Label.new()
	aide.text = "E / ESPACE"
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.add_theme_font_size_override("font_size", 14)
	aide.add_theme_color_override("font_color", Color("A7A59D"))
	contenu.add_child(aide)

	var portrait_prisonnier := _creer_portrait(
		SPRITE_PRISONNIER_1,
		Vector2(174, 326)
	)

	var portrait_gardien := _creer_portrait(
		SPRITE_GARDIEN_1,
		Vector2(1032, 326)
	)

	_intro.add_child(portrait_prisonnier)
	_intro.add_child(portrait_gardien)

	var apparition_portraits := create_tween().set_parallel(true)

	apparition_portraits.tween_property(
		portrait_prisonnier,
		"modulate:a",
		1.0,
		0.35
	)

	apparition_portraits.tween_property(
		portrait_gardien,
		"modulate:a",
		1.0,
		0.35
	)


func _creer_portrait(
	image: Texture2D,
	emplacement: Vector2
) -> TextureRect:
	var portrait := TextureRect.new()

	portrait.texture = image
	portrait.position = emplacement
	portrait.size = Vector2(56, 56)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.modulate.a = 0.0
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE

	return portrait


func _style(
	fond: Color,
	bord: Color,
	largeur: int
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()

	style.bg_color = fond
	style.border_color = bord
	style.set_border_width_all(largeur)
	style.set_corner_radius_all(5)

	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 16
	style.content_margin_bottom = 16

	return style


# =========================================================
# DÉMARRAGE
# =========================================================

func _demarrer() -> void:
	if _a_demarre:
		return

	_a_demarre = true
	_actif = true
	_temps_avant_retournement = randf_range(0.8, 2.2)

	if is_instance_valid(_intro):
		var disparition := create_tween()

		disparition.tween_property(
			_intro,
			"modulate:a",
			0.0,
			0.25
		)

		disparition.tween_callback(_intro.queue_free)

	_gardien.play("marche")
	_gardien.flip_h = false

	_audio_ambiance.play()
	_maj_interface()


# =========================================================
# RÉINITIALISATION
# =========================================================

func _reinitialiser_minijeu() -> void:
	_actif = false
	_a_demarre = false

	_garde_x = GARDE_GAUCHE
	_direction = 1.0
	_pause = 0.0
	_dos_tourne = false
	_inverser_apres_pause = false
	_temps_avant_retournement = randf_range(0.8, 2.2)
	_erreurs = 0

	_message_alerte = ""
	_message_alerte_temps = 0.0
	_pas_temps = 0.0
	_souffle_temps = 0.0

	if is_instance_valid(_tween_action):
		_tween_action.kill()

	if is_instance_valid(_tween_retour):
		_tween_retour.kill()

	if is_instance_valid(_tween_cle):
		_tween_cle.kill()

	if is_instance_valid(_audio_ambiance):
		_audio_ambiance.stop()

	if is_instance_valid(_audio_pas):
		_audio_pas.stop()

	if is_instance_valid(_audio_effet):
		_audio_effet.stop()

	if is_instance_valid(_cle):
		_cle.position = Vector2(1050, 365)
		_cle.scale = Vector2(0.78, 0.78)
		_cle.visible = true

		_tween_cle = create_tween().set_loops()

		_tween_cle.tween_property(
			_cle,
			"position:y",
			358.0,
			0.8
		)

		_tween_cle.tween_property(
			_cle,
			"position:y",
			365.0,
			0.8
		)

	if is_instance_valid(_prisonnier):
		_prisonnier.position = Vector2(390, 495)
		_prisonnier.modulate = Color.WHITE
		_prisonnier.rotation = 0.0
		_prisonnier.scale = Vector2(5, 5)
		_prisonnier.play("veille")

	if is_instance_valid(_gardien):
		_gardien.position = Vector2(_garde_x, 652)
		_gardien.scale = Vector2(5, 5)
		_gardien.flip_h = false
		_gardien.play("repos")

	if is_instance_valid(_intro):
		_intro.queue_free()

	_afficher_intro()
	_maj_interface()
