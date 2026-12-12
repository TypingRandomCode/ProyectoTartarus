class_name BaseSala
extends Node2D

@export var nombre_zona: String = "PRÓLOGO · EL UMBRAL DEL SANTUARIO"
@export_file("*.tscn") var siguiente_escena: String = ""
@export var ajustar_zoom_al_fondo: bool = true
@export var tiene_altar: bool = true
@export var ocultar_sprite_altar: bool = false

var _cambiando_escena: bool = false

func _ready() -> void:
	_configurar_altar()
	var jugador := _obtener_jugador()
	_configurar_menu_pausa()

	if jugador:
		_conectar_hud(jugador)
		_configurar_respawn(jugador)
		_configurar_camara(jugador)

	_conectar_zona_caida()
	_conectar_salida_torii()

func _configurar_altar() -> void:
	var altar := get_node_or_null("Altar")
	if not altar:
		return
	if not tiene_altar:
		altar.queue_free()
		return
	if ocultar_sprite_altar and altar.has_node("Sprite2D"):
		(altar.get_node("Sprite2D") as CanvasItem).visible = false

func _obtener_jugador() -> Node2D:
	var j := get_node_or_null("Jugador") as Node2D
	if j:
		return j
	return get_tree().get_first_node_in_group("jugador") as Node2D

func _configurar_menu_pausa() -> void:
	var pausa := get_node_or_null("MenuPausa")
	if pausa:
		pausa.nombre_zona = nombre_zona
		if pausa.has_node("PanelLateral/Subtitulo"):
			pausa.get_node("PanelLateral/Subtitulo").text = nombre_zona

func _conectar_hud(jugador: Node2D) -> void:
	var hud := get_node_or_null("HUD")
	if hud and hud.has_method("conectar_jugador"):
		hud.conectar_jugador(jugador)

func _configurar_respawn(jugador: Node2D) -> void:
	var punto := get_node_or_null("PuntoRespawn") as Node2D
	if punto:
		GestorPartida.asegurar_checkpoint_inicial(scene_file_path, punto.global_position)
	if GestorPartida.trasladar_al_cargar:
		jugador.global_position = GestorPartida.posicion_checkpoint
		GestorPartida.trasladar_al_cargar = false

func _buscar_fondo() -> Sprite2D:
	var f := get_node_or_null("FondoSprite") as Sprite2D
	if f:
		return f
	f = get_node_or_null("Background/FondoSprite") as Sprite2D
	if f:
		return f
	return find_child("FondoSprite", true, false) as Sprite2D

func _configurar_camara(jugador: Node2D) -> void:
	var cam := jugador.get_node_or_null("Camera2D") as Camera2D
	var fondo := _buscar_fondo()
	if not cam or not fondo or not fondo.texture:
		return

	var rect := fondo.get_rect()
	var min_pos := fondo.to_global(rect.position)
	var max_pos := fondo.to_global(rect.end)
	var tam := max_pos - min_pos
	var vp := get_viewport_rect().size

	if ajustar_zoom_al_fondo and tam.x > 0.0 and tam.y > 0.0:
		var z := maxf(1.0, maxf(vp.x / tam.x, vp.y / tam.y))
		cam.zoom = Vector2(z, z)

	cam.limit_left = int(round(min_pos.x))
	cam.limit_top = int(round(min_pos.y))
	cam.limit_right = int(round(max_pos.x))
	cam.limit_bottom = int(round(max_pos.y))
	cam.reset_smoothing()

func _conectar_zona_caida() -> void:
	var zona := get_node_or_null("ZonaCaida") as Area2D
	if not zona:
		zona = get_node_or_null("Floor/ZonaCaida") as Area2D
	if not zona:
		zona = get_node_or_null("Floor/ZonaCalda") as Area2D
	if zona and not zona.body_entered.is_connected(_al_caer):
		zona.body_entered.connect(_al_caer)

func _conectar_salida_torii() -> void:
	var torii := get_node_or_null("SalidaTorii") as Area2D
	if torii and not torii.body_entered.is_connected(_al_salir):
		torii.body_entered.connect(_al_salir)

func _al_caer(body: Node) -> void:
	if not body.is_in_group("jugador"):
		return
	if body.has_method("morir"):
		body.morir()
	else:
		GestorPartida.reaparecer.call_deferred(body)

func _al_salir(body: Node) -> void:
	if _cambiando_escena or not body.is_in_group("jugador"):
		return
	if siguiente_escena.is_empty():
		return
	_cambiando_escena = true
	GestorPartida.trasladar_al_cargar = false
	get_tree().change_scene_to_file.call_deferred(siguiente_escena)
