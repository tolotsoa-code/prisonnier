extends Lieu
## Décor peint de l'aile B, où le joueur rencontre le second prisonnier.

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color("777F7B"))
	draw_rect(Rect2(0, 0, 1280, 170), Color("4B5551"))
	# Mur du fond et fenêtres à barreaux.
	draw_rect(Rect2(70, 46, 1140, 112), Color("AEB5AE"))
	for x in [145, 375, 605, 835, 1065]:
		draw_rect(Rect2(x, 65, 104, 62), Color("35413D"))
		for barre_x in range(x + 14, x + 104, 20):
			draw_line(Vector2(barre_x, 65), Vector2(barre_x, 127), Color("C7CCC5"), 4)
		draw_line(Vector2(x, 96), Vector2(x + 104, 96), Color("C7CCC5"), 4)
	draw_string(ThemeDB.fallback_font, Vector2(0, 37), "AILE B", HORIZONTAL_ALIGNMENT_CENTER, 1280, 22, Color("F3EFE6"))
	# Dalles, bancs et portes de cellule stylisées.
	for x in range(80, 1280, 160):
		draw_line(Vector2(x, 190), Vector2(x, 690), Color("89918D"), 2)
	for y in [275, 475, 640]:
		draw_line(Vector2(42, y), Vector2(1238, y), Color("89918D"), 2)
	for x in [120, 1050]:
		draw_rect(Rect2(x, 300, 150, 22), Color("594A3C"))
		draw_rect(Rect2(x + 12, 322, 12, 28), Color("40382F"))
		draw_rect(Rect2(x + 126, 322, 12, 28), Color("40382F"))
	# Panneau de repérage à proximité du défi.
	draw_rect(Rect2(860, 210, 250, 48), Color("D5D0C2"))
	draw_rect(Rect2(860, 210, 250, 48), Color("343C3A"), false, 3)
	draw_string(ThemeDB.fallback_font, Vector2(860, 242), "ANCIENNE RÉSERVE", HORIZONTAL_ALIGNMENT_CENTER, 250, 20, Color("222E76"))

