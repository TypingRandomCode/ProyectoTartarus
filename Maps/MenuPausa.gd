extends CanvasLayer

@export var ruta_menu_inicio: String = "res://Maps/Inicio.tscn"
@export var nombre_zona: String = "PRÓLOGO · EL UMBRAL DEL SANTUARIO"

@onready var fondo_atenuado: ColorRect = $FondoAtenuado
@onready var panel_lateral: TextureRect = $PanelLateral
@onready var subtitulo: Label = $PanelLateral/Subtitulo
@onready var lista_botones: VBoxContainer = $PanelLateral/ListaBotones
@onready var panel_opciones: VBoxContainer = $PanelLateral/PanelOpciones
@onready var btn_reanudar: Button = $PanelLateral/ListaBotones/BtnReanudar
@onready var btn_reiniciar: Button = $PanelLateral/ListaBotones/BtnReiniciar
@onready var btn_opciones: Button = $PanelLateral/ListaBotones/BtnOpciones
@onready var btn_menu: Button = $PanelLateral/ListaBotones/BtnMenuPrincipal
@onready var btn_volver: Button = $PanelLateral/PanelOpciones/BtnVolver
@onready var slider_musica: HSlider = $PanelLateral/PanelOpciones/SliderMusica
@onready var slider_sfx: HSlider = $PanelLateral/PanelOpciones/SliderSFX

var _tween: Tween
var _pos_panel_x: float = 0.0
var _esta_abierto: bool = false

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_pos_panel_x = panel_lateral.position.x
	if subtitulo:
		subtitulo.text = nombre_zona
	panel_opciones.visible = false
	_conectar_senales()
	_cargar_sliders()

func _botones_menu() -> Array[Button]:
	return [btn_reanudar, btn_reiniciar, btn_opciones, btn_menu, btn_volver]

func _conectar_senales() -> void:
	if not btn_reanudar.pressed.is_connected(_on_btn_reanudar_pressed):
		btn_reanudar.pressed.connect(_on_btn_reanudar_pressed)
	if not btn_reiniciar.pressed.is_connected(_on_btn_reiniciar_pressed):
		btn_reiniciar.pressed.connect(_on_btn_reiniciar_pressed)
	if not btn_opciones.pressed.is_connected(_on_btn_opciones_pressed):
		btn_opciones.pressed.connect(_on_btn_opciones_pressed)
	if not btn_menu.pressed.is_connected(_on_btn_menu_principal_pressed):
		btn_menu.pressed.connect(_on_btn_menu_principal_pressed)
	if not btn_volver.pressed.is_connected(_on_btn_volver_pressed):
		btn_volver.pressed.connect(_on_btn_volver_pressed)
	if not slider_musica.value_changed.is_connected(_on_slider_musica_value_changed):
		slider_musica.value_changed.connect(_on_slider_musica_value_changed)
	if not slider_sfx.value_changed.is_connected(_on_slider_sfx_value_changed):
		slider_sfx.value_changed.connect(_on_slider_sfx_value_changed)

	for b in _botones_menu():
		if not b.mouse_entered.is_connected(b.grab_focus):
			b.mouse_entered.connect(b.grab_focus)

func _input(event: InputEvent) -> void:
	if not _esta_abierto:
		return
	if event is InputEventMouseMotion and event.relative.length() > 1.0:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_poner_mouse_botones(Control.MOUSE_FILTER_STOP)
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down") \
		or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		_poner_mouse_botones(Control.MOUSE_FILTER_IGNORE)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pausa"):
		if _esta_abierto and panel_opciones.visible:
			_on_btn_volver_pressed()
		elif _esta_abierto:
			_cerrar_pausa()
		else:
			_abrir_pausa()
		get_viewport().set_input_as_handled()

func _poner_mouse_botones(modo: Control.MouseFilter) -> void:
	for b in _botones_menu():
		b.mouse_filter = modo

func _mostrar_hud(mostrar: bool) -> void:
	var hud := get_parent().get_node_or_null("HUD")
	if hud:
		hud.visible = mostrar

func _matar_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()

func _abrir_pausa() -> void:
	_matar_tween()
	_esta_abierto = true
	get_tree().paused = true
	visible = true
	_mostrar_hud(false)
	lista_botones.visible = true
	panel_opciones.visible = false
	_poner_mouse_botones(Control.MOUSE_FILTER_STOP)

	panel_lateral.position.x = _pos_panel_x - 90.0
	panel_lateral.modulate.a = 0.0
	fondo_atenuado.modulate.a = 0.0

	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	_tween.tween_property(panel_lateral, "position:x", _pos_panel_x, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(panel_lateral, "modulate:a", 1.0, 0.20)
	_tween.tween_property(fondo_atenuado, "modulate:a", 1.0, 0.20)

	btn_reanudar.grab_focus()

func _cerrar_pausa() -> void:
	_matar_tween()
	_esta_abierto = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_poner_mouse_botones(Control.MOUSE_FILTER_IGNORE)

	_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	_tween.tween_property(panel_lateral, "position:x", _pos_panel_x - 70.0, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_property(panel_lateral, "modulate:a", 0.0, 0.14)
	_tween.tween_property(fondo_atenuado, "modulate:a", 0.0, 0.14)
	_tween.chain().tween_callback(func() -> void:
		visible = false
		panel_lateral.position.x = _pos_panel_x
		get_tree().paused = false
		_mostrar_hud(true)
		_poner_mouse_botones(Control.MOUSE_FILTER_STOP)
	)

func _on_btn_reanudar_pressed() -> void:
	_cerrar_pausa()

func _on_btn_reiniciar_pressed() -> void:
	_matar_tween()
	_esta_abierto = false
	get_tree().paused = false
	visible = false
	panel_lateral.position.x = _pos_panel_x
	_mostrar_hud(true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_poner_mouse_botones(Control.MOUSE_FILTER_STOP)
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador:
		GestorPartida.reaparecer(jugador)
	else:
		get_tree().reload_current_scene()

func _on_btn_opciones_pressed() -> void:
	lista_botones.visible = false
	panel_opciones.visible = true
	btn_volver.grab_focus()

func _on_btn_volver_pressed() -> void:
	panel_opciones.visible = false
	lista_botones.visible = true
	btn_reanudar.grab_focus()

func _on_btn_menu_principal_pressed() -> void:
	_matar_tween()
	_esta_abierto = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_poner_mouse_botones(Control.MOUSE_FILTER_STOP)
	get_tree().change_scene_to_file(ruta_menu_inicio)

func _cargar_sliders() -> void:
	var idx_mus := AudioServer.get_bus_index("Musica")
	var idx_sfx := AudioServer.get_bus_index("SFX")
	if idx_mus != -1:
		slider_musica.value = db_to_linear(AudioServer.get_bus_volume_db(idx_mus))
	if idx_sfx != -1:
		slider_sfx.value = db_to_linear(AudioServer.get_bus_volume_db(idx_sfx))

func _on_slider_musica_value_changed(valor: float) -> void:
	var idx := AudioServer.get_bus_index("Musica")
	if idx == -1:
		idx = 0
	AudioServer.set_bus_mute(idx, valor <= 0.01)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(valor, 0.001)))

func _on_slider_sfx_value_changed(valor: float) -> void:
	var idx := AudioServer.get_bus_index("SFX")
	if idx == -1:
		idx = 0
	AudioServer.set_bus_mute(idx, valor <= 0.01)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(valor, 0.001)))
