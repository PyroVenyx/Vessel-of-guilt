extends CanvasLayer

func _ready():
	# All'avvio della scena, il menu deve essere invisibile
	hide()

func _input(event):
	# Controlliamo prima se il tasto premuto è ESC
	if event.is_action_pressed("ui_cancel"):
		
		# Controlliamo se per caso Godot pensa che non ci sia una scena attiva
		if get_tree().current_scene == null:
			return
		
		# Se siamo nel menu iniziale, blocchiamo tutto
		if get_tree().current_scene.name == "MenuIniziale":
			return
			
		toggle_pause()

func toggle_pause():
	# Leggiamo lo stato attuale del gioco e lo invertiamo (Pausa <-> Play)
	var is_paused = not get_tree().paused
	get_tree().paused = is_paused
	
	# Mostriamo o nascondiamo l'intero CanvasLayer in base allo stato
	visible = is_paused

func _on_resume_button_pressed():
	# Se il giocatore clicca "Continua", richiamiamo la funzione per togliere la pausa
	toggle_pause()

func _on_quit_button_pressed():
	# FONDAMENTALE: Togliere la pausa prima di chiudere, 
	# altrimenti il processo potrebbe rimanere "congelato" in background!
	get_tree().paused = false
	get_tree().quit()
