extends Control

var escena_juego: String = "res://Maps/Scene_1.tscn"

var btn_jugar: BaseButton
var btn_salir: BaseButton
var telon_fade: ColorRect
var _transicionando: bool = false


func _ready() -> void:
	# 1. Evitar que el nodo raíz, el fondo o los contenedores bloqueen el ratón
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for nodo in find_children("*", "Container", true, false):
		(nodo as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for tex in find_children("*", "TextureRect", true, false):
		(tex as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 2. Buscar automáticamente los botones JUGAR y SALIR
	var botones := find_children("*", "BaseButton", true, false)
	for b in botones:
		var btn := b as BaseButton
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		if btn.custom_minimum_size == Vector2.ZERO:
			btn.custom_minimum_size = Vector2(400, 58)

		var texto := ""
		for h in btn.find_children("*", "Label", true, false):
			var lbl := h as Label
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			texto += lbl.text.to_lower()

		var nombre := btn.name.to_lower()
		if "jugar" in nombre or "jugar" in texto:
			btn_jugar = btn
		elif "salir" in nombre or "salir" in texto:
			btn_salir = btn

	if btn_jugar == null and botones.size() >= 1:
		btn_jugar = botones[0] as BaseButton
	if btn_salir == null and botones.size() >= 2:
		btn_salir = botones[1] as BaseButton

	# 3. Conectar señales de clic y hover/foco
	if btn_jugar:
		btn_jugar.grab_focus()
		btn_jugar.pressed.connect(_on_jugar_pressed)
		btn_jugar.mouse_entered.connect(func():
			btn_jugar.grab_focus()
			_animar_foco(btn_jugar, true)
		)
		btn_jugar.mouse_exited.connect(func(): _animar_foco(btn_jugar, false))
		btn_jugar.focus_entered.connect(func(): _animar_foco(btn_jugar, true))
		btn_jugar.focus_exited.connect(func(): _animar_foco(btn_jugar, false))

	if btn_salir:
		btn_salir.pressed.connect(_on_salir_pressed)
		btn_salir.mouse_entered.connect(func():
			btn_salir.grab_focus()
			_animar_foco(btn_salir, true)
		)
		btn_salir.mouse_exited.connect(func(): _animar_foco(btn_salir, false))
		btn_salir.focus_entered.connect(func(): _animar_foco(btn_salir, true))
		btn_salir.focus_exited.connect(func(): _animar_foco(btn_salir, false))

	# 4. Configurar el telón de fundido sin bloquear clics
	for c in find_children("*", "ColorRect", true, false):
		(c as ColorRect).mouse_filter = Control.MOUSE_FILTER_IGNORE
		if "fade" in c.name.to_lower() or "telon" in c.name.to_lower():
			telon_fade = c as ColorRect

	if telon_fade:
		telon_fade.color = Color(0, 0, 0, 1)
		var tween := create_tween()
		tween.tween_property(telon_fade, "color:a", 0.0, 0.8).set_trans(Tween.TRANS_SINE)


func _animar_foco(btn: BaseButton, activo: bool) -> void:
	for h in btn.find_children("*", "Label", true, false):
		(h as Label).modulate = Color(1.0, 0.96, 0.84) if activo else Color(0.85, 0.83, 0.78)


func _on_jugar_pressed() -> void:
	if _transicionando:
		return

	var ruta := escena_juego
	if not ResourceLoader.exists(ruta) and ResourceLoader.exists("res://Scene_1.tscn"):
		ruta = "res://Scene_1.tscn"
	if not ResourceLoader.exists(ruta):
		push_error("No se encuentra la escena: " + ruta)
		return

	_transicionando = true
	GestorPartida.reiniciar_progreso()
	if telon_fade:
		telon_fade.mouse_filter = Control.MOUSE_FILTER_STOP
		var tween := create_tween()
		tween.tween_property(telon_fade, "color:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)
		await tween.finished

	get_tree().change_scene_to_file(ruta)


func _on_salir_pressed() -> void:
	if _transicionando:
		return
	_transicionando = true
	if telon_fade:
		var tween := create_tween()
		tween.tween_property(telon_fade, "color:a", 1.0, 0.35)
		await tween.finished
	get_tree().quit()
