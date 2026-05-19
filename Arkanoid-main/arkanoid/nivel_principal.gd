extends Node2D

# Array de los turnos y variables de puntuacion
var turnos = ["Jugador 1", "Jugador 2", "Jugador 3", "Jugador 4"]
var indice_turno = 0
var puntuacion = 0
var juego_activo = false
var resultados_finales = []

# Variables para clonar las cajas
var posiciones_iniciales = []
var escena_caja = preload("res://bloque.tscn") 

func _ready():
	# El juego, recordara la zona en la que deben de aparecer las cajas
	for caja in $CarpetaBloques.get_children():
		posiciones_iniciales.append(caja.global_position)
		
	preparar_turno()

func _process(_delta):
	if juego_activo == false:
		# ui_accept es la tecla ESPACIO 
		if Input.is_action_just_pressed("ui_accept"): 
			if indice_turno < turnos.size():
				iniciar_jugada()
	else:
		# Actualizamos el cronómetro solo si el juego está activo
		$Cronometro.text = "Tiempo: " + str(int($Timer.time_left))

func preparar_turno():
	juego_activo = false
	puntuacion = 0
	$Puntos.text = "Puntos: 0"
	
	# Reseteamos el reloj
	$Timer.stop()
	$Cronometro.text = "Tiempo: 10"
	
	# Restauramos las cajas
	limpiar_y_recrear_cajas()
	
	# Spawn de la pelota al azar para no sacar siempre el mismo resultado 
	var horizontal_aleatorio = randf_range(50.0, 500.0) 
	
	$Pelota.global_position = Vector2(horizontal_aleatorio, 150)
	
	$Pelota.direccion = Vector2(1, -1).normalized()
	$Pelota.activa = false
	
	# Mostramos el menu para saber a quien le toca
	$Panel.show()
	$MenuTurno.text = "Turno de: " + turnos[indice_turno] + "\nPulsa ESPACIO para empezar"
	$MenuTurno.show()

func iniciar_jugada():
	juego_activo = true
	$Panel.hide()
	$MenuTurno.hide()
	$Timer.start()
	$Pelota.activa = true

func limpiar_y_recrear_cajas():
	#Borramos las cajas que sobraron
	for caja_restante in $CarpetaBloques.get_children():
		caja_restante.queue_free()
	# Volvemos a poner todas las cajas
	for pos in posiciones_iniciales:
		var nueva_caja = escena_caja.instantiate()
		nueva_caja.global_position = pos
		$CarpetaBloques.add_child(nueva_caja)

# Función conectada a la señal de romper caja
func sumar_punto():
	puntuacion += 10
	$Puntos.text = "Puntos: " + str(puntuacion)

func _on_timer_timeout():
	# Guardamos los resultados del jugador actual antes de cambiar de turno
	resultados_finales.append({
		"jugador": turnos[indice_turno],
		"puntos": puntuacion
	})
	
	indice_turno += 1 
	
	if indice_turno >= turnos.size():
		# Ordenamos las puntuaciones de mayor a menor
		resultados_finales.sort_custom(ordenar_por_puntos)
		
		# Creamos el array con el orden de los ganadores
		var orden_ganadores = []
		for jugador in resultados_finales:
			orden_ganadores.append(jugador["jugador"])
			
		# Construimos el texto del podio
		var texto_final = "¡Partida finalizada!\n\n"
		var posicion = 1
		
		for jugador in resultados_finales:
			texto_final += "Puesto " + str(posicion) + ": " + jugador["jugador"] + " puntos " + str(jugador["puntos"]) + "\n"
			posicion += 1
		
		# Mostramos el podio definitivo en pantalla
		$MenuTurno.text = texto_final
		$Panel.show()
		$MenuTurno.show()
		juego_activo = false
		$Pelota.activa = false
		
		print("Array ordenado para el tablero: ", orden_ganadores)
		
		# Cierre automatico
		
		# Esperamos 4 segundos para que la gente lea el podio
		await get_tree().create_timer(4.0).timeout 
		
		# AQUÍ ES DONDE ENGANCHA EL JUEGO PRINCIPAL
		# (Cuando se integre, cambiar el quit() por la vuelta al parchís)
		get_tree().quit()
		
	else:
		preparar_turno()

# Funcion para ordenar el ranking

func ordenar_por_puntos(a, b):
	return a["puntos"] > b["puntos"]
