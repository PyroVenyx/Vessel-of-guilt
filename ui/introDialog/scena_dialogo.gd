extends Control

# Diciamo allo script dove trovare il nodo del testo per poterlo modificare
@onready var testo_fabbro = $BoxTesto/TestoFabbro

# Questo è il copione. È un "Array" (una lista) di stringhe di testo.
# Puoi aggiungere tutte le frasi che vuoi tra virgolette, separate da una virgola!
var battute: Array = [
	"Sei sveglio, finalmente.",
	"O forse dovrei parlare a te... tu che tiri i fili di questo povero burattino di carne e metallo.",
	"L'umanità è annegata nella sua stessa colpa. Noi abbiamo forgiato il Vaso, ma solo tu puoi guidarlo.",
	"Assorbi il loro marciume. O nutri la loro flebile luce. Per questa fucina non fa alcuna differenza.",
	"Il mio compito non è giudicare le tue scelte, ma rammendare ciò che resta dopo che le avrai compiute.",
	"Quando il castello ti farà a pezzi, portami le scorie delle tue battaglie. Il mio fuoco chiuderà i tuoi squarci.",
	"Ma ricorda: posso saldare le ferite, non far ricrescere ciò che deciderai volontariamente di sacrificare. Il limite del tuo corpo calerà per sempre.",
	"E se la carne dovrà cedere interamente al ferro... che così sia.",
	"Il peso della bilancia è ora nelle tue mani. Vai."
]

# Un contatore per ricordarci a quale riga del copione siamo arrivati
var riga_corrente: int = 0

func _ready():
	# Questa funzione parte in automatico appena la scena viene caricata.
	# Inseriamo subito la prima frase nel nostro nodo di testo.
	testo_fabbro.text = battute[riga_corrente]

func _input(event):
	# Godot ascolta continuamente i tasti. Noi cerchiamo solo il clic sinistro del mouse!
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		avanza_dialogo()

func avanza_dialogo():
	riga_corrente += 1 # Aggiungiamo 1 al contatore per passare alla riga successiva
	
	# Controlliamo se ci sono ancora battute da leggere
	if riga_corrente < battute.size():
		testo_fabbro.text = battute[riga_corrente]
	else:
		get_tree().change_scene_to_file("res://levels/hub_room.tscn")
