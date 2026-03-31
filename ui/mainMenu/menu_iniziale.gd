extends Control

@onready var musica = $MusicaMenu
@onready var tasto_gioca: Button = $ButtonMargin/ButtonContainer/TastoGioca
@onready var tasto_esci: Button = $ButtonMargin/ButtonContainer/TastoEsci

func _on_tasto_gioca_pressed() -> void:
	# 1. Disabilitiamo i bottoni
	tasto_gioca.disabled = true
	tasto_esci.disabled = true
	
	# 2. Creiamo un Tween
	var tween = create_tween()
	
	# 3. Diciamo al Tween di prendere la "musica", e abbassare il suo "pitch_scale" 
	# (velocità/tono) fino a 0.1 (quasi fermo) nell'arco di 3 secondi (3.0)
	tween.tween_property(musica, "pitch_scale", 0.1, 3.0)
	
	# 4. In contemporanea (parallel), gli diciamo di abbassare anche il volume 
	# (volume_db) fino a -40 decibel (praticamente muto) sempre in 3 secondi
	tween.parallel().tween_property(musica, "volume_db", -40.0, 3.0)
	
	# 5. Aspettiamo che il Tween abbia finito
	await tween.finished
	
	# 6. Cambiamo scena
	get_tree().change_scene_to_file("res://ui/introDialog/scena_dialogo.tscn")

func _on_tasto_esci_pressed() -> void:
	get_tree().quit()
