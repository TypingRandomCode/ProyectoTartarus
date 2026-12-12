extends BaseSala

@export var bloquear_torii_hasta_limpiar: bool = true

var _torii_desbloqueado: bool = false

func _ready() -> void:
	nombre_zona = "PRÓLOGO · PRUEBA DE ACERO"
	super._ready()
	if has_node("Altar/Sprite2D"):
		$Altar/Sprite2D.visible = false
	_conectar_enemigos()

func _conectar_enemigos() -> void:
	var enemigos := get_tree().get_nodes_in_group("enemigos")
	if not bloquear_torii_hasta_limpiar or enemigos.is_empty():
		_desbloquear_torii()
		return
	for e in enemigos:
		if not e.tree_exited.is_connected(_comprobar_desbloqueo):
			e.tree_exited.connect(_comprobar_desbloqueo)

func _comprobar_desbloqueo() -> void:
	if not is_inside_tree():
		return
	if get_tree().get_nodes_in_group("enemigos").is_empty():
		_desbloquear_torii()

func _desbloquear_torii() -> void:
	if _torii_desbloqueado:
		return
	_torii_desbloqueado = true
	var sello := get_node_or_null("SalidaTorii/SelloTorii") as CanvasItem
	if sello:
		var tw := create_tween()
		tw.tween_property(sello, "modulate:a", 0.0, 0.5)
		tw.tween_callback(sello.hide)
	print("SalidaTorii desbloqueada: puedes avanzar a la siguiente sala.")

func _al_caer(body: Node) -> void:
	if not body.is_in_group("jugador"):
		return
	# Caer al abismo de zarzas recoloca al jugador en el punto seguro y cuesta 1 de Fe
	body.global_position = GestorPartida.posicion_checkpoint if GestorPartida.tiene_checkpoint else $PuntoRespawn.global_position
	body.velocity = Vector2.ZERO
	if body.has_method("recibir_dano"):
		body.recibir_dano(1)

func _al_salir(body: Node) -> void:
	if not body.is_in_group("jugador"):
		return
	if bloquear_torii_hasta_limpiar and not _torii_desbloqueado:
		return
	if siguiente_escena.is_empty():
		# Mientras no haya una siguiente escena asignada, recarga el Prólogo limpiamente
		_cambiando_escena = true
		GestorPartida.tiene_checkpoint = false
		GestorPartida.trasladar_al_cargar = false
		get_tree().reload_current_scene.call_deferred()
		return
	super._al_salir(body)
