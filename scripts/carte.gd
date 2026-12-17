extends Lieu
## Fond cartographique de la prison. La navigation reste gérée par les sorties.

const FOND_CARTE := preload("res://assets/lieux/carte_prison.svg")


func _draw() -> void:
	draw_texture_rect(FOND_CARTE, Rect2(Vector2.ZERO, taille_ecran), false)
