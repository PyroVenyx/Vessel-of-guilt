extends Node2D

class BSPNode:
	var x: float
	var y: float
	var width: float
	var height: float
	var room: Rect2 
	
	# NUOVO: Aggiungiamo i "figli" per sapere come si è diviso il lotto
	var left_child: BSPNode
	var right_child: BSPNode
	
	func _init(_x: float, _y: float, _w: float, _h: float):
		x = _x
		y = _y
		width = _w
		height = _h
		room = Rect2()
		left_child = null
		right_child = null

var map_width: float = 2560.0
var map_height: float = 1440.0
var min_size: float = 350.0

var final_nodes: Array = []
var split_nodes: Array = [] # NUOVO: Lista dei lotti che sono stati tagliati
var corridors: Array = []   # NUOVO: Lista delle linee dei corridoi

func _ready():
	generate_bsp()
	create_rooms()
	create_corridors() # Avviamo la generazione dei corridoi!
	queue_redraw()

func generate_bsp():
	# Creiamo il primo nodo che copre tutta la mappa, parte dalle coordinate [0 , 0] ed è largo map_width e map_height
	var root_node = BSPNode.new(0, 0, map_width, map_height)
	
	# Usiamo una lista come "coda di lavoro". Questo è il segreto per NON usare la ricorsione!
	var nodes_to_process: Array = [root_node]
	
	# Continuiamo a lavorare finché ci sono pezzi da tagliare nella coda
	while nodes_to_process.size() > 0:
		# Prendiamo il primo pezzo dalla lista e lo rimuoviamo (pop_front)
		var current_node = nodes_to_process.pop_front()
		
		# Decidiamo se tagliare in orizzontale o verticale. Se facciopiù di 0.5 taglio orizzontale
		var split_horizontal = randf() > 0.5
		
		# Logica: Se è un rettangolo molto largo, forziamo il taglio in verticale.
		# Se è molto alto, forziamo in orizzontale. Per avere stanze equilibrate e no troppo lunghe o alte
		if current_node.width > current_node.height * 1.5:
			split_horizontal = false
		elif current_node.height > current_node.width * 1.5:
			split_horizontal = true
			
		# Calcoliamo lo spazio che mi rimane se taglio.
		# Ad esempio se ho split_horizontal il mio max_split_size = current_node.height - min_size
		# Altrimenti avrò max_split_size = current_node.width - min_size
		var max_split_size = (current_node.height if split_horizontal else current_node.width) - min_size
		
		if max_split_size <= min_size:
			# Il pezzo è troppo piccolo per essere tagliato in due! 
			# Lo salviamo nella lista dei lotti definitivi.
			final_nodes.append(current_node)
		else:
			# TAGLIAMO!
			# Scegliamo un punto di taglio casuale (tra il 40% e il 60% per stanze bilanciate) che verrà salvato in split_percent
			var split_percent = randf_range(0.4, 0.6) 
			
			if split_horizontal:
				var top_height = current_node.height * split_percent # Dividiamo il blocco, il pezzo sopra si prende il X% (tipo il 40%)
				var bottom_height = current_node.height - top_height # Mentre il pezzo sotto si prende il resto ddella percentuale che rimane
				
				# Rendo i due blocchi delle nuove stanze
				
				# Il blocco sopra avrà stessee coordinate del padre con largezza identica ma altezza del pezzo sopra
				var top_node = BSPNode.new(current_node.x, current_node.y, current_node.width, top_height)
				# Il blocco sotto avrà stessa x ma y sfasata in base all'altro blocco. Largezza identica al padre ma altezza del pezzo sotto
				var bottom_node = BSPNode.new(current_node.x, current_node.y + top_height, current_node.width, bottom_height)
				
				# NUOVO: Salviamo i collegamenti
				current_node.left_child = top_node
				current_node.right_child = bottom_node
				split_nodes.append(current_node)
				
				nodes_to_process.append(top_node)
				nodes_to_process.append(bottom_node)
			else:
				var left_width = current_node.width * split_percent
				var right_width = current_node.width - left_width
				
				var left_node = BSPNode.new(current_node.x, current_node.y, left_width, current_node.height)
				var right_node = BSPNode.new(current_node.x + left_width, current_node.y, right_width, current_node.height)
				
				# NUOVO: Salviamo i collegamenti
				current_node.left_child = left_node
				current_node.right_child = right_node
				split_nodes.append(current_node)
				
				nodes_to_process.append(left_node)
				nodes_to_process.append(right_node)

func create_rooms():
	for node in final_nodes:
		# Vogliamo che la stanza sia distante almeno 20 pixel dai bordi del suo lotto
		var margin: float = 20.0 
		
		# Scegliamo una grandezza casuale per la stanza (ma non più piccola di 150 pixel)
		var room_width = randf_range(150.0, node.width - (margin * 2))
		var room_height = randf_range(150.0, node.height - (margin * 2))
		
		# La posizioniamo a caso all'interno del lotto, rispettando il margine
		var room_x = node.x + margin + randf_range(0.0, node.width - room_width - (margin * 2))
		var room_y = node.y + margin + randf_range(0.0, node.height - room_height - (margin * 2))
		
		# Salviamo la stanza nel nostro nodo
		node.room = Rect2(room_x, room_y, room_width, room_height)

func create_corridors():
	# Guardiamo tutti i lotti che sono stati tagliati
	for node in split_nodes:
		# Troviamo il centro di una stanza nel pezzo sinistro e una nel destro
		var start_point = get_random_room_center(node.left_child)
		var end_point = get_random_room_center(node.right_child)
		
		# Generiamo il punto ad angolo per fare la forma a "L"
		var corner_point = Vector2()
		
		# 2 tipi di angolo, hanno il 50% di essere fatti
		if randf() > 0.5:
			# Prima orizzontale, poi verticale. Prendiamo la X dela stanza finale e la Y di quella inziale
			corner_point = Vector2(end_point.x, start_point.y)
		else:
			# Prima verticale, poi orizzontale. Prendiamo la X dela stanza iniziale e la Y di quella finale
			corner_point = Vector2(start_point.x, end_point.y)
			
		# Salviamo le due linee nel nostro array la prima va da Punto A -> Angolo, la seconda da Angolo -> Punto B
		corridors.append({"start": start_point, "end": corner_point})
		corridors.append({"start": corner_point, "end": end_point})

func get_random_room_center(node: BSPNode) -> Vector2:
	var current = node
	
	# Scendiamo nell'albero finché non troviamo un lotto finale con una stanza. Se è finel, vuol dire che il suo valore room NON è un Rect2() vuoto, infatti le parentesi sono vuote
	while current.room == Rect2():
		if current.left_child != null:
			# Se ha dei figli, scegliamo a caso in quale tuffarci
			if randf() > 0.5:
				current = current.left_child
			else:
				current = current.right_child
		else:
			break
			
	# Abbiamo trovato la stanza! Restituiamo le coordinate del suo centro
	return current.room.get_center() if current.room != Rect2() else Vector2.ZERO # Se per caso current.room è vuoto, non mi trova il centro ma restituisce zero cosi impedisce di crashare

# IL DEBUG VISIVO
func _draw():
	# --- PRIMO CICLO: Disegna lotti e stanze (Il tuo codice originale) ---
	for node in final_nodes:
		# 1. Disegniamo il LOTTO DI TERRENO (solo il bordo grigio scuro)
		var lot_rect = Rect2(node.x, node.y, node.width, node.height)
		draw_rect(lot_rect, Color.DARK_GRAY, false, 2.0)
		
		# 2. Disegniamo la STANZA vera e propria (Piena e con un bordo azzurro)
		if node.room != Rect2():
			# Colore di riempimento della stanza (grigio chiaro)
			draw_rect(node.room, Color.SLATE_GRAY, true) 
			# Bordo della stanza
			draw_rect(node.room, Color.CYAN, false, 3.0)

	# --- SECONDO CICLO: Disegna i corridoi (Nuova aggiunta) ---
	# Usiamo un ciclo separato perché la lista 'corridors' è indipendente
	for path in corridors:
		# draw_line(PuntoInizio, PuntoFine, Colore, Spessore)
		# Usiamo il giallo e uno spessore di 15 pixel per vederli bene
		draw_line(path.start, path.end, Color.YELLOW, 15.0)
