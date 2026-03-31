extends CharacterBody2D

@export var speed: float = 300.0

# Usiamo @onready per collegare subito l'AnimatedSprite2D
@onready var anim = $AnimatedSprite2D

func _physics_process(_delta):
	# Prende la direzione in base alle frecce/WASD
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if direction != Vector2.ZERO:
		velocity = direction * speed
		
		# Facciamo partire l'animazione della corsa
		anim.play("run")
		
		# Specchiamo lo sprite se andiamo a sinistra
		if direction.x < 0:
			anim.flip_h = true
		elif direction.x > 0:
			anim.flip_h = false
			
	else:
		# Se siamo fermi, azzeriamo la velocità e facciamo partire l'idle
		velocity = Vector2.ZERO
		anim.play("idle")

	move_and_slide()
