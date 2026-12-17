class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Remplacez le dessin (_draw) par un AnimatedSprite2D pour habiller le personnage.

@export var vitesse := 240.0
@export var couleur := Color("76B729")

const IMAGE_IDLE_1 := preload("res://images/personnages/npc/hood/poor-kid1.png")
const IMAGE_IDLE_2 := preload("res://images/personnages/npc/hood/poor-kid2.png")

var _sprite: AnimatedSprite2D


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_creer_sprite()
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	move_and_slide()
	if is_instance_valid(_sprite):
		if velocity.length_squared() > 1.0:
			_sprite.play("marche")
			if absf(velocity.x) > 1.0:
				_sprite.flip_h = velocity.x < 0.0
		else:
			_sprite.play("repos")


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				cible.interagir()
				return


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)


func _creer_sprite() -> void:
	var images := SpriteFrames.new()
	images.add_animation("repos")
	images.set_animation_speed("repos", 2.0)
	images.set_animation_loop("repos", true)
	images.add_frame("repos", IMAGE_IDLE_1)
	images.add_frame("repos", IMAGE_IDLE_2)
	images.add_animation("marche")
	images.set_animation_speed("marche", 6.0)
	images.set_animation_loop("marche", true)
	images.add_frame("marche", IMAGE_IDLE_1)
	images.add_frame("marche", IMAGE_IDLE_2)
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = images
	_sprite.animation = "repos"
	_sprite.play()
	_sprite.position = Vector2(0, -3)
	_sprite.scale = Vector2(3.0, 3.0)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
