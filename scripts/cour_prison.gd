extends Lieu
## Décor graphique de la cour, dessiné derrière les éléments interactifs.

const DECOR_COUR := preload("res://assets/lieux/cour_prison.svg")


func _draw() -> void:
	draw_texture_rect(DECOR_COUR, Rect2(Vector2.ZERO, taille_ecran), false)
