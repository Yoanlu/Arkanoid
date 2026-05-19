extends CharacterBody2D

var velocidad = 600.0

func _physics_process(_delta):
	# Controles (Izquierda/Derecha)
	var direccion = Input.get_axis("ui_left", "ui_right")
	
	# Calculo de velocidad dependiendo la direccion
	velocity.x = direccion * velocidad
	#Con esto, forzamos que la barra no se caiga al infinito
	velocity.y = 0
	# move_and_slide usa la propiedad 'velocity' para mover la barra
	# y gestionar las colisiones con las paredes automáticamente.
	move_and_slide()
