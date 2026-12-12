extends BaseSala

## Sala 0-A: El Umbral del Santuario (tutorial seguro de movimiento y salto).
## El Torii está abierto desde el inicio y caer al abismo recoloca sin quitar Fe.

@export var quitar_fe_al_caer: bool = false

func _ready() -> void:
	nombre_zona = "PRÓLOGO · EL UMBRAL DEL SANTUARIO"
	if siguiente_escena.is_empty():
		siguiente_escena = "res://Maps/Prologo_0B.tscn"
	super._ready()
	if has_node("Altar/Sprite2D"):
		$Altar/Sprite2D.visible = false

func _al_caer(body: Node) -> void:
	if not body.is_in_group("jugador"):
		return
	var destino: Vector2 = $PuntoRespawn.global_position if has_node("PuntoRespawn") else body.global_position
	if GestorPartida.tiene_checkpoint and GestorPartida.escena_checkpoint == scene_file_path:
		destino = GestorPartida.posicion_checkpoint
	body.global_position = destino
	if "velocity" in body:
		body.velocity = Vector2.ZERO
	if quitar_fe_al_caer and body.has_method("recibir_dano"):
		body.recibir_dano(1)

func _al_salir(body: Node) -> void:
	if _cambiando_escena or not body.is_in_group("jugador"):
		return
	if siguiente_escena.is_empty():
		push_warning("Prologo_0A: falta asignar 'siguiente_escena' en el Inspector.")
		return
	# Limpia el checkpoint de 0-A para que Prologo_0B registre su propio PuntoRespawn al entrar
	GestorPartida.tiene_checkpoint = false
	super._al_salir(body)
