extends Interactif
## Petit badge d'accès ramassable dans la réserve.

func _draw() -> void:
	draw_rect(Rect2(-25, -18, 50, 36), Color("E6B84A"))
	draw_rect(Rect2(-25, -18, 50, 36), Color("6A5423"), false, 3)
	draw_circle(Vector2(-12, 0), 6, Color("6A5423"))
	draw_rect(Rect2(0, -9, 17, 5), Color("FFF0B0"))
	draw_rect(Rect2(0, 1, 17, 5), Color("FFF0B0"))
	_dessiner_texte(libelle, Vector2(0, -34))
	_dessiner_invite()

