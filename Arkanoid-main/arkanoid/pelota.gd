extends CharacterBody2D

# Configuración básica de la pelota
var velocidad = 400.0
# Empieza yendo en diagonal hacia arriba para facilitar el minijuego
# y que la bola no se quqede solo en horizontal
var direccion = Vector2(1, -1).normalized()
#Utilizaremos esta variable para detectar si empezo el mimijuego 
var activa = false

func _physics_process(delta):
	if(activa == false):
		return
		
	# La pelota se mueve sola todo el rato, sin usar Input
	var colision = move_and_collide(direccion * velocidad * delta)
	
	if colision:
		var objeto_tocado = colision.get_collider()
		
		# 1. Si tocamos el suelo, avisamos al nivel y CORTAMOS la función
		if objeto_tocado.is_in_group("suelo"):
			get_tree().current_scene._on_timer_timeout()
			return # ¡Súper importante! El return hace que la pelota no lea lo de abajo y no rebote.
			
		# 2. Si no era el suelo, entonces SÍ rebotamos físicamente
		var normal_del_choque = colision.get_normal()
		direccion = direccion.bounce(normal_del_choque)
		
		# 3. Y si además era una caja, la rompemos y sumamos punto
		if objeto_tocado.is_in_group("cajas"):
			objeto_tocado.queue_free()
			get_tree().current_scene.sumar_punto()
