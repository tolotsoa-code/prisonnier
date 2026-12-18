extends Interactif
## Interface dédiée au lancement du premier défi depuis la cour.

@export var numero_defi := "01"
@export var titre_defi := "LA CLÉ"
@export var symbole_badge := false

func _draw() -> void:
	if proche:
		draw_circle(Vector2(0, 2), 54, Color(0.82, 0.65, 0.30, 0.18))
	draw_rect(Rect2(-35, 45, 70, 8), Color(0.12, 0.16, 0.14, 0.35))
	# Socle scellé au sol.
	draw_rect(Rect2(-25, 23, 50, 21), Color("333b38"))
	draw_rect(Rect2(-33, 42, 66, 9), Color("202724"))
	draw_rect(Rect2(-29, 22, 58, 5), Color("85887c"))
	# Boîtier mural renforcé.
	draw_rect(Rect2(-34, -42, 68, 68), Color("252d2b"))
	draw_rect(Rect2(-30, -38, 60, 60), Color("626b65"))
	draw_rect(Rect2(-26, -34, 52, 40), Color("293532"))
	draw_rect(Rect2(-26, -34, 52, 40), Color("9ea69a"), false, 2)
	# Écran du défi et pictogramme de clé.
	draw_rect(Rect2(-20, -29, 40, 29), Color("182522"))
	draw_string(ThemeDB.fallback_font, Vector2(-16, -11), numero_defi, HORIZONTAL_ALIGNMENT_LEFT, 24, 17, Color("d7c071"))
	if symbole_badge:
		draw_rect(Rect2(2, -27, 22, 19), Color("d7c071"))
		draw_rect(Rect2(2, -27, 22, 19), Color("293532"), false, 2)
		draw_circle(Vector2(8, -18), 3, Color("293532"))
		draw_line(Vector2(13, -21), Vector2(20, -21), Color("293532"), 2)
		draw_line(Vector2(13, -16), Vector2(20, -16), Color("293532"), 2)
	else:
		draw_circle(Vector2(10, -18), 7, Color("d7c071"))
		draw_circle(Vector2(10, -18), 3, Color("293532"))
		draw_line(Vector2(16, -18), Vector2(23, -18), Color("d7c071"), 3)
		draw_line(Vector2(20, -18), Vector2(20, -14), Color("d7c071"), 2)
	# Bouton d’activation.
	draw_circle(Vector2(0, 13), 6, Color("d9bd72") if proche else Color("879085"))
	draw_circle(Vector2(0, 13), 2, Color("303835"))
	# Titre lisible au-dessus du terminal.
	draw_string(ThemeDB.fallback_font, Vector2(-94, -57), "DÉFI %s  •  %s" % [numero_defi, titre_defi], HORIZONTAL_ALIGNMENT_CENTER, 188, 19, Color("f4eedc"))
	if proche:
		draw_rect(Rect2(-72, 57, 144, 27), Color("202825"))
		draw_rect(Rect2(-72, 57, 144, 27), Color("d3b76f"), false, 2)
		draw_string(ThemeDB.fallback_font, Vector2(-69, 76), "E  /  ENTRER", HORIZONTAL_ALIGNMENT_CENTER, 138, 16, Color("f7edce"))
