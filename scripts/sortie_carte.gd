extends Sortie
## Repère de destination sur la carte générale.

func _draw() -> void:
	var verrouillee := drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis)
	var cadre := Rect2(-130, -75, 260, 150)

	if proche:
		draw_style_box(_style(Color("d6b76f"), Color(0.82, 0.70, 0.43, 0.18), 0), cadre.grow(7))

	var fond := Color("e7e5dc") if verrouillee else Color("f5f2e9")
	var bord := Color("82877e") if verrouillee else Color("344d77")
	if proche:
		bord = Color("b29252")
	draw_style_box(_style(fond, bord, 3), cadre)

	var etape := "01" if drapeau_requis == "" else "02" if drapeau_requis == "cle_cellule_obtenue" else "03"
	var couleur_etape := Color("56685f") if verrouillee else Color("344d77")
	draw_circle(Vector2(-95, -24), 24, couleur_etape)
	draw_string(ThemeDB.fallback_font, Vector2(-117, -18), etape, HORIZONTAL_ALIGNMENT_CENTER, 44, 18, Color.WHITE)

	draw_string(ThemeDB.fallback_font, Vector2(-60, -47), "ÉTAPE " + etape, HORIZONTAL_ALIGNMENT_LEFT, 168, 14, Color("777d73"))
	draw_string(ThemeDB.fallback_font, Vector2(-60, -10), libelle, HORIZONTAL_ALIGNMENT_LEFT, 180, 21, Color("293c64") if not verrouillee else Color("5d625c"))

	if verrouillee:
		_draw_cadenas(Vector2(91, -27))
		draw_string(ThemeDB.fallback_font, Vector2(-108, 31), "ACCÈS VERROUILLÉ", HORIZONTAL_ALIGNMENT_LEFT, 216, 14, Color("777d73"))
	else:
		draw_circle(Vector2(-106, 37), 5, Color("89a46d"))
		draw_string(ThemeDB.fallback_font, Vector2(-94, 42), "DESTINATION DISPONIBLE", HORIZONTAL_ALIGNMENT_LEFT, 208, 14, Color("647761"))

	if proche:
		var invite := Rect2(-90, 51, 180, 27)
		draw_style_box(_style(Color("344d77"), Color("344d77"), 0), invite)
		draw_string(ThemeDB.fallback_font, Vector2(-88, 70), "E  •  OUVRIR LE LIEU", HORIZONTAL_ALIGNMENT_CENTER, 176, 15, Color.WHITE)


func _draw_cadenas(centre: Vector2) -> void:
	draw_rect(Rect2(centre.x - 9, centre.y - 1, 18, 16), Color("777d73"))
	draw_arc(centre + Vector2(0, -3), 7, PI, TAU, 16, Color("777d73"), 3)
	draw_circle(centre, 2, Color("f1eee4"))


func _style(fond: Color, bord: Color, largeur: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = bord
	style.set_border_width_all(largeur)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(0.14, 0.17, 0.16, 0.2)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 4)
	return style
