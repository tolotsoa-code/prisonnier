extends Lieu
## Cour de l'aile B où le joueur rencontre le second prisonnier.

const DECOR_COUR := preload("res://assets/cours.jpeg")

func _draw() -> void:
	# L'image est au même format 16:9 que la scène; le joueur, le prisonnier,
	# la borne et la sortie sont dessinés au-dessus par leurs propres nœuds.
	draw_texture_rect(DECOR_COUR, Rect2(Vector2.ZERO, taille_ecran), false)
	draw_rect(Rect2(24, 22, 210, 42), Color(0.13, 0.18, 0.46, 0.78))
	draw_string(ThemeDB.fallback_font, Vector2(36, 51), "COUR DE L'AILE B", HORIZONTAL_ALIGNMENT_LEFT, 190, 20, Color.WHITE)

