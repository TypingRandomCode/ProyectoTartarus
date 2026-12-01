extends Node2D

@export_file("*.tscn") var siguiente_escena: String
## true = caer al abismo cuesta 1 de Fe; false = solo reaparece
@export var caer_cuesta_fe: bool = true

@onready var punto_respawn: Marker2D = $PuntoRespawn
@onready var zona_caida: Area2D = $Floor/ZonaCaida
@onready var salida_torii: Area2D = $SalidaTorii
@onready var hud: CanvasLayer = $HUD
@onready var jugador: CharacterBody2D = $Jugador


func _ready() -> void:
	zona_caida.body_entered.connect(_al_caer)
	salida_torii.body_entered.connect(_al_salir)
	hud.conectar_jugador(jugador)

	GestorPartida.asegurar_checkpoint_inicial(scene_file_path, punto_respawn.global_position)
	if GestorPartida.trasladar_al_cargar:
		GestorPartida.trasladar_al_cargar = false
		jugador.global_position = GestorPartida.posicion_checkpoint

	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	if cam and has_node("FondoSprite"):
		var fondo := $FondoSprite as Sprite2D
		var rect := fondo.get_rect()
		var min_pos := fondo.to_global(rect.position)
		var max_pos := fondo.to_global(rect.end)
		var tam := max_pos - min_pos
		var vp := get_viewport().get_visible_rect().size

		cam.enabled = true
		cam.anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
		cam.offset = Vector2.ZERO
		cam.make_current()

		var z := maxf(1.0, maxf(vp.x / tam.x, vp.y / tam.y))
		cam.zoom = Vector2(z, z)
		cam.limit_left = int(min_pos.x)
		cam.limit_top = int(min_pos.y)
		cam.limit_right = int(max_pos.x)
		cam.limit_bottom = int(max_pos.y)
		cam.reset_smoothing()
		print("CAM OK -> min:", min_pos, " max:", max_pos, " vp:", vp, " zoom:", cam.zoom)


func _al_caer(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	body.global_position = punto_respawn.global_position
	body.velocity = Vector2.ZERO
	if caer_cuesta_fe:
		body.recibir_dano()  # si llega a 0, morir() reaparece en el último altar


func _al_salir(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	if siguiente_escena != "":
		get_tree().call_deferred("change_scene_to_file", siguiente_escena)
	else:
		get_tree().call_deferred("reload_current_scene")
