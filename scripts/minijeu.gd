class_name Minijeu
extends Node2D
## Classe de base de tous les minijeux.
##
## Contrat : un minijeu est une scène autonome qui hérite de cette classe et
## appelle terminer(reussi, score) quand la partie est finie.
## Le reste (enregistrement du résultat, écran de fin, retour au lieu) est géré ici.
##
## Pour tester un minijeu seul : ouvrez sa scène et lancez-la avec F6.

signal fini(reussi: bool, score: int)

## Nom utilisé si aucun lieu n'a fixé GameState.minijeu_en_cours (test seul).
@export var nom_minijeu := "minijeu"
## Active des boutons pour rejouer ou revenir au lieu après un échec.
@export var proposer_reessayer_apres_echec := false
@export var texte_reussite := "Défi réussi !"
@export var texte_echec := "Défi raté…"
@export var texte_bouton_reessayer := "Recommencer"
@export var afficher_score := true
@export var attendre_confirmation_reussite := false
@export var texte_bouton_reussite := "Continuer"
@export var montrer_bouton_retour_apres_echec := true

var _termine := false
var _couche_resultat: CanvasLayer


func terminer(reussi: bool, score: int) -> void:
	if _termine:
		return
	_termine = true
	var nom := GameState.minijeu_en_cours
	if nom == "":
		nom = nom_minijeu
	GameState.enregistrer_minijeu(nom, reussi, score)
	fini.emit(reussi, score)
	_afficher_resultat(reussi, score)
	if (not reussi and proposer_reessayer_apres_echec) or (reussi and attendre_confirmation_reussite):
		return
	await get_tree().create_timer(1.6).timeout
	retour()


func retour() -> void:
	GameState.minijeu_en_cours = ""
	if GameState.lieu_retour != "":
		Transition.aller_vers(GameState.lieu_retour)
	else:
		get_tree().reload_current_scene()


func _afficher_resultat(reussi: bool, score: int) -> void:
	_couche_resultat = CanvasLayer.new()
	_couche_resultat.layer = 20
	add_child(_couche_resultat)
	var fond := ColorRect.new()
	if reussi:
		fond.color = Color(0.13, 0.18, 0.46, 0.88)
	else:
		fond.color = Color(0.45, 0.12, 0.12, 0.88)
	_couche_resultat.add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var texte := Label.new()
	if reussi:
		texte.text = texte_reussite
	else:
		texte.text = texte_echec
	if afficher_score:
		texte.text += "\nScore : " + str(score)
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size", 56)
	texte.add_theme_color_override("font_color", Color.WHITE)
	_couche_resultat.add_child(texte)
	texte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if reussi and attendre_confirmation_reussite:
		var confirmer := Button.new()
		confirmer.text = texte_bouton_reussite
		confirmer.custom_minimum_size = Vector2(300, 56)
		confirmer.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		confirmer.offset_top = -100
		confirmer.offset_bottom = -40
		confirmer.pressed.connect(retour)
		_couche_resultat.add_child(confirmer)
	if not reussi and proposer_reessayer_apres_echec:
		var boutons := HBoxContainer.new()
		boutons.alignment = BoxContainer.ALIGNMENT_CENTER
		boutons.add_theme_constant_override("separation", 24)
		boutons.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		boutons.offset_top = -100
		boutons.offset_bottom = -40
		_couche_resultat.add_child(boutons)
		var recommencer := Button.new()
		recommencer.text = texte_bouton_reessayer
		recommencer.custom_minimum_size = Vector2(220, 56)
		recommencer.pressed.connect(_recommencer)
		boutons.add_child(recommencer)
		if montrer_bouton_retour_apres_echec:
			var revenir := Button.new()
			revenir.text = "Retour au lieu"
			revenir.custom_minimum_size = Vector2(220, 56)
			revenir.pressed.connect(retour)
			boutons.add_child(revenir)


func _recommencer() -> void:
	if _couche_resultat:
		_couche_resultat.queue_free()
	_termine = false
	_reinitialiser_minijeu()


## À remplacer dans un minijeu qui propose une reprise sans recharger la scène.
func _reinitialiser_minijeu() -> void:
	pass
