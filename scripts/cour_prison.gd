extends Lieu
## Décor graphique de la cour, dessiné derrière les éléments interactifs.

func _draw() -> void:
	# Sol de béton et zones peintes.
	draw_rect(Rect2(0, 0, 1280, 720), Color("89918D"))
	draw_rect(Rect2(0, 0, 1280, 150), Color("596460"))
	draw_rect(Rect2(0, 150, 1280, 24), Color("454E4A"))
	# Façade de la prison, fenêtres et grilles.
	draw_rect(Rect2(75, 34, 1130, 112), Color("AEB5AE"))
	for x in [130, 330, 530, 730, 930, 1130]:
		draw_rect(Rect2(x, 60, 92, 58), Color("34413E"))
		for barre_x in range(x + 12, x + 92, 18):
			draw_line(Vector2(barre_x, 60), Vector2(barre_x, 118), Color("C4C9C3"), 4)
		draw_line(Vector2(x, 89), Vector2(x + 92, 89), Color("C4C9C3"), 4)
	draw_string(ThemeDB.fallback_font, Vector2(0, 33), "BÂTIMENT CELLULAIRE", HORIZONTAL_ALIGNMENT_CENTER, 1280, 22, Color("F3EFE6"))
	# Marquage au sol, bancs et jardinières.
	draw_rect(Rect2(130, 220, 1020, 3), Color("BCC1B8"))
	draw_rect(Rect2(130, 525, 1020, 3), Color("BCC1B8"))
	for x in [230, 1010]:
		draw_rect(Rect2(x, 450, 150, 24), Color("594A3C"))
		draw_rect(Rect2(x + 10, 474, 12, 30), Color("40382F"))
		draw_rect(Rect2(x + 128, 474, 12, 30), Color("40382F"))
		draw_rect(Rect2(x - 12, 575, 174, 44), Color("6D765D"))
		for i in range(5):
			draw_circle(Vector2(x + 12 + i * 34, 594), 10, Color("758565"))
	# Terrain de sport discret.
	draw_arc(Vector2(640, 370), 120, 0.0, TAU, 48, Color("AEB5AE"), 3)
	draw_line(Vector2(640, 250), Vector2(640, 490), Color("AEB5AE"), 3)

