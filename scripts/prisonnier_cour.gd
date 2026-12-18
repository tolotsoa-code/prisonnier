extends Pnj
## Prisonnier qui donne le conseil dans la cour.

const IMAGE_CONSEIL_1 := preload("res://images/personnages/npc/kid/1.png")
const IMAGE_CONSEIL_2 := preload("res://images/personnages/npc/kid/2.png")
const LIMITES_COUR := Rect2(95, 180, 1090, 455)

@export var se_deplace := false
@export var vitesse_marche := 72.0
@export var drapeau_conseil := ""

var _destination_mobile := Vector2.ZERO
var _pause_mobile := 0.0
var _conseil_donne := false


func _ready() -> void:
	_conseil_donne = se_deplace and drapeau_conseil != "" and GameState.a_drapeau(drapeau_conseil)
	if se_deplace:
		_choisir_destination()
	var images := SpriteFrames.new()
	images.add_animation("attente")
	images.set_animation_speed("attente", 2.0)
	images.set_animation_loop("attente", true)
	images.add_frame("attente", IMAGE_CONSEIL_1)
	images.add_frame("attente", IMAGE_CONSEIL_2)
	var personnage := AnimatedSprite2D.new()
	personnage.sprite_frames = images
	personnage.animation = "attente"
	personnage.scale = Vector2(4.5, 4.5)
	personnage.position = Vector2(0, 2)
	personnage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	personnage.play()
	add_child(personnage)


func _process(delta: float) -> void:
	if not se_deplace or _conseil_donne or Dialogue.actif:
		return
	var joueur := get_tree().get_first_node_in_group("joueur") as Node2D
	if joueur == null:
		return
	if global_position.distance_to(joueur.global_position) <= 74.0:
		_conseil_donne = true
		_destination_mobile = position
		await Dialogue.jouer(dialogue_id)
		return
	if _pause_mobile > 0.0:
		_pause_mobile -= delta
		return
	var direction := _destination_mobile - position
	if direction.length() < 10.0:
		_pause_mobile = randf_range(0.35, 0.9)
		_choisir_destination()
		return
	position += direction.normalized() * vitesse_marche * delta
	queue_redraw()


func interagir() -> void:
	if se_deplace:
		if _conseil_donne:
			return
		_conseil_donne = true
	await super.interagir()


func _choisir_destination() -> void:
	_destination_mobile = Vector2(
		randf_range(LIMITES_COUR.position.x, LIMITES_COUR.end.x),
		randf_range(LIMITES_COUR.position.y, LIMITES_COUR.end.y)
	)


func _draw() -> void:
	_dessiner_texte(nom_affiche, Vector2(0, -48))
	if proche:
		draw_rect(Rect2(-54, -78, 108, 24), Color("232a27"))
		draw_rect(Rect2(-54, -78, 108, 24), Color("c8b377"), false, 2)
		draw_string(ThemeDB.fallback_font, Vector2(-52, -61), "E  /  PARLER", HORIZONTAL_ALIGNMENT_CENTER, 104, 15, Color("f3ecda"))
