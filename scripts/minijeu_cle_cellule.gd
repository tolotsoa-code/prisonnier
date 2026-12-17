extends Minijeu
## Saisir la clé pendant que le garde tourne le dos au détenu.

const GARDE_GAUCHE := 170.0
const GARDE_DROITE := 1110.0
const VITESSE_GARDE := 250.0
const DUREE_PAUSE := 1.15
const ERREURS_MAX := 3

var _garde_x := GARDE_GAUCHE
var _direction := 1.0
var _pause := 0.0
var _dos_tourne := false
var _erreurs := 0
var _actif := false
var _a_demarre := false
var _intro: Control
var _message: Label
var _statut: Label
var _gardien: AnimatedSprite2D
var _prisonnier: AnimatedSprite2D
var _cle: Sprite2D
var _pas_temps := 0.0
var _souffle_temps := 0.0
var _message_alerte := ""
var _message_alerte_temps := 0.0
var _audio_ambiance: AudioStreamPlayer
var _audio_effet: AudioStreamPlayer
var _audio_pas: AudioStreamPlayer

const SPRITE_GARDIEN_1 := preload("res://images/personnages/npc/cap/1.png")
const SPRITE_GARDIEN_2 := preload("res://images/personnages/npc/cap/2.png")
const SPRITE_PRISONNIER_1 := preload("res://images/personnages/npc/hood/poor-kid1.png")
const SPRITE_PRISONNIER_2 := preload("res://images/personnages/npc/hood/poor-kid2.png")
const TEXTE_CLE := preload("res://assets/minijeux/cle.svg")
const SON_PAS := preload("res://assets/minijeux/audio/pas.wav")
const SON_METAL := preload("res://assets/minijeux/audio/metal.wav")
const SON_CLE := preload("res://assets/minijeux/audio/cle.wav")
const SON_ALERTE := preload("res://assets/minijeux/audio/alerte.wav")
const SON_AMBIANCE := preload("res://assets/minijeux/audio/ambiance.wav")


func _ready() -> void:
	proposer_reessayer_apres_echec = true
	texte_reussite = "Tu as récupéré la clé de ta cellule !"
	_creer_decor()
	_creer_interface()
	_creer_audio()
	_afficher_intro()
	_maj_interface()


func _process(delta: float) -> void:
	_message_alerte_temps = maxf(0.0, _message_alerte_temps - delta)
	if not _actif:
		return
	if _pause > 0.0:
		_pause = maxf(0.0, _pause - delta)
		if _pause == 0.0:
			_dos_tourne = false
			_direction *= -1.0
			_animer_retournement()
	else:
		_pas_temps += delta
		_garde_x += VITESSE_GARDE * _direction * delta
		if _pas_temps >= 0.34:
			_pas_temps = 0.0
			_jouer_pas()
		if _garde_x >= GARDE_DROITE:
			_garde_x = GARDE_DROITE
			_pause = DUREE_PAUSE
			_dos_tourne = true
			_animer_retournement()
			_jouer(SON_METAL)
		elif _garde_x <= GARDE_GAUCHE:
			_garde_x = GARDE_GAUCHE
			_pause = DUREE_PAUSE
			_dos_tourne = true
			_animer_retournement()
			_jouer(SON_METAL)
		_maj_interface()
	if is_instance_valid(_gardien):
		_gardien.position.x = _garde_x
		_souffle_temps += delta
		if is_instance_valid(_prisonnier):
			_prisonnier.position.y = 445.0 + sin(_souffle_temps * 2.2) * 1.7


func _unhandled_input(event: InputEvent) -> void:
	if not _a_demarre and (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")):
		get_viewport().set_input_as_handled()
		_demarrer()
		return
	if not _actif or not event.is_action_pressed("interagir"):
		return
	get_viewport().set_input_as_handled()
	if _dos_tourne and _pause > 0.0:
		_recuperer_cle()
	else:
		_erreurs += 1
		_jouer(SON_ALERTE)
		if is_instance_valid(_prisonnier):
			_prisonnier.modulate = Color("e89b83")
			var rouge := create_tween()
			rouge.tween_property(_prisonnier, "modulate", Color.WHITE, 0.45)
		if _erreurs >= ERREURS_MAX:
			_actif = false
			terminer(false, 0)
		else:
			_maj_interface("Le garde t’a entendu ! Attends qu’il se retourne.")


func _creer_interface() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 5
	add_child(couche)
	var titre := Label.new()
	titre.text = "VOLER LA CLÉ"
	titre.position = Vector2(34, 26)
	titre.size = Vector2(260, 34)
	titre.add_theme_font_size_override("font_size", 24)
	titre.add_theme_color_override("font_color", Color("E6C77A"))
	titre.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .85))
	titre.add_theme_constant_override("shadow_offset_x", 2)
	titre.add_theme_constant_override("shadow_offset_y", 2)
	couche.add_child(titre)
	_message = Label.new()
	_message.position = Vector2(310, 82)
	_message.size = Vector2(660, 38)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_theme_font_size_override("font_size", 18)
	_message.add_theme_color_override("font_color", Color("F1E9D5"))
	_message.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .9))
	_message.add_theme_constant_override("shadow_offset_x", 2)
	_message.add_theme_constant_override("shadow_offset_y", 2)
	couche.add_child(_message)
	_statut = Label.new()
	_statut.position = Vector2(930, 28)
	_statut.size = Vector2(310, 34)
	_statut.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_statut.add_theme_font_size_override("font_size", 17)
	_statut.add_theme_color_override("font_color", Color("E6C77A"))
	couche.add_child(_statut)
	var touche := Label.new()
	touche.text = "E  •  SAISIR LA CLÉ"
	touche.position = Vector2(980, 665)
	touche.size = Vector2(260, 30)
	touche.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	touche.add_theme_font_size_override("font_size", 16)
	touche.add_theme_color_override("font_color", Color("D0CBBE"))
	couche.add_child(touche)


func _creer_decor() -> void:
	var decor := Sprite2D.new()
	decor.texture = preload("res://assets/minijeux/cellule.svg")
	decor.position = Vector2(640, 360)
	decor.centered = true
	decor.z_index = -10
	add_child(decor)
	_prisonnier = AnimatedSprite2D.new()
	_prisonnier.sprite_frames = _creer_animation("veille", [SPRITE_PRISONNIER_1, SPRITE_PRISONNIER_2], 2.2)
	_prisonnier.animation = "veille"
	_prisonnier.play()
	_prisonnier.position = Vector2(390, 495)
	_prisonnier.scale = Vector2(5.0, 5.0)
	_prisonnier.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prisonnier.z_index = 2
	add_child(_prisonnier)
	_gardien = AnimatedSprite2D.new()
	_gardien.sprite_frames = _creer_animation("marche", [SPRITE_GARDIEN_1, SPRITE_GARDIEN_2], 4.0)
	_gardien.sprite_frames.add_animation("repos")
	_gardien.sprite_frames.set_animation_speed("repos", 1.0)
	_gardien.sprite_frames.set_animation_loop("repos", true)
	_gardien.sprite_frames.add_frame("repos", SPRITE_GARDIEN_1)
	_gardien.animation = "repos"
	_gardien.play()
	_gardien.position = Vector2(_garde_x, 652)
	_gardien.scale = Vector2(5.0, 5.0)
	_gardien.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gardien.z_index = 3
	add_child(_gardien)
	_cle = Sprite2D.new()
	_cle.texture = TEXTE_CLE
	_cle.position = Vector2(1050, 365)
	_cle.scale = Vector2(0.78, 0.78)
	_cle.z_index = 1
	add_child(_cle)
	var pulse := create_tween().set_loops()
	pulse.tween_property(_cle, "scale", Vector2(0.84, 0.84), 0.7)
	pulse.tween_property(_cle, "scale", Vector2(0.78, 0.78), 0.7)


func _creer_animation(nom: StringName, textures: Array[Texture2D], vitesse: float) -> SpriteFrames:
	var images := SpriteFrames.new()
	images.add_animation(nom)
	images.set_animation_speed(nom, vitesse)
	images.set_animation_loop(nom, true)
	for image in textures:
		images.add_frame(nom, image)
	return images


func _creer_audio() -> void:
	_audio_ambiance = AudioStreamPlayer.new()
	_audio_ambiance.stream = SON_AMBIANCE
	_audio_ambiance.volume_db = -20.0
	_audio_ambiance.finished.connect(func():
		if _a_demarre:
			_audio_ambiance.play()
	)
	add_child(_audio_ambiance)
	_audio_effet = AudioStreamPlayer.new()
	_audio_effet.volume_db = -5.0
	add_child(_audio_effet)
	_audio_pas = AudioStreamPlayer.new()
	_audio_pas.stream = SON_PAS
	_audio_pas.volume_db = -11.0
	add_child(_audio_pas)


func _jouer(son: AudioStream) -> void:
	if is_instance_valid(_audio_effet):
		_audio_effet.stream = son
		_audio_effet.play()


func _jouer_pas() -> void:
	if is_instance_valid(_audio_pas):
		_audio_pas.play()


func _animer_retournement() -> void:
	if not is_instance_valid(_gardien):
		return
	var tween := create_tween()
	tween.tween_property(_gardien, "scale:x", 0.45, 0.1)
	tween.tween_callback(func():
		_gardien.flip_h = _direction < 0.0
		if _dos_tourne:
			_gardien.play("repos")
		else:
			_gardien.play("marche")
	)
	tween.tween_property(_gardien, "scale:x", 5.0, 0.1)


func _recuperer_cle() -> void:
	_actif = false
	GameState.poser_drapeau(GameState.DRAPEAU_CLE_CELLULE)
	GameState.ajouter_objet("Clé de cellule")
	_jouer(SON_CLE)
	if is_instance_valid(_prisonnier) and is_instance_valid(_cle):
		var action := create_tween()
		action.set_parallel(true)
		action.tween_property(_prisonnier, "position", Vector2(410, 495), 0.3)
		action.tween_property(_prisonnier, "rotation", -0.08, 0.15)
		action.tween_property(_prisonnier, "scale", Vector2(5.4, 4.6), 0.18)
		action.tween_property(_cle, "position", Vector2(430, 405), 0.34)
		action.tween_property(_cle, "scale", Vector2.ZERO, 0.34)
		action.set_parallel(false)
		action.tween_property(_prisonnier, "scale", Vector2(5.0, 5.0), 0.12)
		action.tween_callback(func(): terminer(true, 1))
	else:
		terminer(true, 1)


func _afficher_intro() -> void:
	_intro = Control.new()
	_intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro.mouse_filter = Control.MOUSE_FILTER_STOP
	_intro.z_index = 10
	add_child(_intro)
	var voile := ColorRect.new()
	voile.color = Color(0.04, 0.045, 0.045, 0.32)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro.add_child(voile)
	var carte := PanelContainer.new()
	carte.position = Vector2(250, 160)
	carte.size = Vector2(780, 400)
	carte.add_theme_stylebox_override("panel", _style(Color("282927"), Color("A8874E"), 2))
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
	texte.text = "Objectif : prendre la clé posée au poste de garde.\nObserve la ronde et agis quand le gardien te tourne le dos."
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size", 20)
	texte.add_theme_color_override("font_color", Color("E7E2D8"))
	contenu.add_child(texte)
	var consigne := Label.new()
	consigne.text = "Appuie sur E pour saisir la clé.\nDeux fausses alertes sont tolérées ; la troisième te fait repérer."
	consigne.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	consigne.add_theme_font_size_override("font_size", 18)
	consigne.add_theme_color_override("font_color", Color("C9C6BC"))
	contenu.add_child(consigne)
	var bouton := Button.new()
	bouton.text = "ENTRER DANS LA CELLULE"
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
	var portrait_prisonnier := _creer_portrait(SPRITE_PRISONNIER_1, Vector2(174, 326))
	_intro.add_child(portrait_prisonnier)
	var portrait_gardien := _creer_portrait(SPRITE_GARDIEN_1, Vector2(1032, 326))
	_intro.add_child(portrait_gardien)
	var apparition_portraits := create_tween().set_parallel(true)
	apparition_portraits.tween_property(portrait_prisonnier, "modulate:a", 1.0, 0.35)
	apparition_portraits.tween_property(portrait_gardien, "modulate:a", 1.0, 0.35)


func _creer_portrait(image: Texture2D, emplacement: Vector2) -> TextureRect:
	var portrait := TextureRect.new()
	portrait.texture = image
	portrait.position = emplacement
	portrait.size = Vector2(56, 56)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.modulate.a = 0.0
	return portrait


func _style(fond: Color, bord: Color, largeur: int) -> StyleBoxFlat:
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


func _demarrer() -> void:
	if _a_demarre:
		return
	_a_demarre = true
	_actif = true
	if is_instance_valid(_intro):
		var disparition := create_tween()
		disparition.tween_property(_intro, "modulate:a", 0.0, 0.25)
		disparition.tween_callback(_intro.queue_free)
	if is_instance_valid(_gardien):
		_gardien.play("marche")
	_audio_ambiance.play()
	_maj_interface()


func _maj_interface(message_temporaire: String = "") -> void:
	if not is_instance_valid(_message):
		return
	if not message_temporaire.is_empty():
		_message_alerte = message_temporaire
		_message_alerte_temps = 1.0
	if not _a_demarre:
		_message.text = "Lis les consignes avant de commencer."
	elif _message_alerte_temps > 0.0:
		_message.text = _message_alerte
	elif _dos_tourne:
		_message.text = "IL TE TOURNE LE DOS !  •  VITE, E !"
	else:
		_message.text = "Observe le garde. Appuie sur E quand il te tourne le dos."
	if is_instance_valid(_statut):
		var alertes := ERREURS_MAX - 1 - _erreurs
		_statut.text = "ALERTES  " + "●  ".repeat(alertes) + "○  ".repeat(2 - alertes)


func _reinitialiser_minijeu() -> void:
	_actif = false
	_a_demarre = false
	_garde_x = GARDE_GAUCHE
	_direction = 1.0
	_pause = 0.0
	_dos_tourne = false
	_erreurs = 0
	_message_alerte = ""
	_message_alerte_temps = 0.0
	_pas_temps = 0.0
	if is_instance_valid(_cle):
		_cle.position = Vector2(1050, 365)
		_cle.scale = Vector2(0.78, 0.78)
	if is_instance_valid(_prisonnier):
		_prisonnier.position = Vector2(390, 495)
		_prisonnier.modulate = Color.WHITE
		_prisonnier.rotation = 0.0
	if is_instance_valid(_gardien):
		_gardien.position = Vector2(_garde_x, 652)
		_gardien.animation = "repos"
		_gardien.play()
		_gardien.scale = Vector2(5.0, 5.0)
		_gardien.flip_h = false
	_afficher_intro()
	_maj_interface()
