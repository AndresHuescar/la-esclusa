extends Node2D

var activaciones: int = 0
var baterias: int = 0
var terminado: bool = false

func _ready() -> void:
	for bateria: Area2D in [$BateriaA, $BateriaB]:
		bateria.body_entered.connect(_recoger_bateria.bind(bateria))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reiniciar"):
		get_tree().reload_current_scene()

func _on_sensor_body_entered(cuerpo: Node2D) -> void:
	# Si la puerta ya se abrió, volver a pisar el sensor no cuenta otra vez.
	if activaciones > 0:
		return
	activaciones += 1
	$Puerta/Forma.set_deferred("disabled", true)
	$Puerta.hide()
	$Estado.text = "%s ha activado el sensor." % cuerpo.name
	_actualizar_marcador()

func _recoger_bateria(_cuerpo: Node2D, bateria: Area2D) -> void:
	bateria.queue_free()
	baterias += 1
	$Estado.text = "Batería recogida."
	_actualizar_marcador()

func _on_salida_body_entered(_cuerpo: Node2D) -> void:
	if terminado:
		return
	if baterias < 2:
		$Estado.text = "Te faltan baterías. Recógelas y vuelve a entrar."
		return
	terminado = true
	$Estado.text = "Entrega completada. Pulsa R para repetir."

# Regla nueva: si el dron toca al jugador, se acaba la partida.
func _on_contacto_dron_body_entered(_cuerpo: Node2D) -> void:
	if terminado:
		return
	terminado = true
	$Estado.text = "Fin de partida: te ha tocado el dron. Pulsa R para reiniciar."
	$Jugador/Dibujo.color = Color(0.95, 0.3, 0.3)
	_parar_partida()

# Para al jugador, al dron y todos los disparadores. R sigue funcionando.
func _parar_partida() -> void:
	$Jugador.set_physics_process(false)
	$Dron.set_physics_process(false)
	$Dron/Contacto.set_deferred("monitoring", false)
	for nodo in get_children():
		if nodo is Area2D:
			nodo.set_deferred("monitoring", false)

func _actualizar_marcador() -> void:
	$Marcador.text = "Baterías %d/2     ·     Activaciones %d" % [baterias, activaciones]
