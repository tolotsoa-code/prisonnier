extends Pnj
## Prisonnier qui donne le conseil dans la cour.

const IMAGE_CONSEIL_1 := preload("res://images/personnages/npc/kid/1.png")
const IMAGE_CONSEIL_2 := preload("res://images/personnages/npc/kid/2.png")


func _ready() -> void:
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


func _draw() -> void:
	_dessiner_texte(nom_affiche, Vector2(0, -48))
	if proche:
		draw_rect(Rect2(-54, -78, 108, 24), Color("232a27"))
		draw_rect(Rect2(-54, -78, 108, 24), Color("c8b377"), false, 2)
		draw_string(ThemeDB.fallback_font, Vector2(-52, -61), "E  /  PARLER", HORIZONTAL_ALIGNMENT_CENTER, 104, 15, Color("f3ecda"))
