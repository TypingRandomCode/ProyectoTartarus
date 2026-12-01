extends CanvasLayer
## HUD de Fe, Experiencia/Nivel e Impulso Etéreo. Se conecta a las señales del jugador.

@onready var esferas: Array[Control] = [
	$Margen/Fondo/Contenedor/Fila/Fe/Esfera1,
	$Margen/Fondo/Contenedor/Fila/Fe/Esfera2,
	$Margen/Fondo/Contenedor/Fila/Fe/Esfera3,
]
@onready var slot_impulso: Control = $Margen/Fondo/Contenedor/Fila/SlotImpulso
@onready var nivel_label: Label = $Margen/Fondo/Contenedor/EstadoProgreso/FilaTexto/NivelLabel
@onready var xp_label: Label = $Margen/Fondo/Contenedor/EstadoProgreso/FilaTexto/XPLabel
@onready var barra_xp: ProgressBar = $Margen/Fondo/Contenedor/EstadoProgreso/BarraXP

func conectar_jugador(jugador: Node) -> void:
	if jugador.has_signal("fe_cambiada") and not jugador.fe_cambiada.is_connected(actualizar_fe):
		jugador.fe_cambiada.connect(actualizar_fe)
	if jugador.has_signal("experiencia_cambiada") and not jugador.experiencia_cambiada.is_connected(actualizar_experiencia):
		jugador.experiencia_cambiada.connect(actualizar_experiencia)
	if jugador.has_signal("dash_estado_cambiado") and not jugador.dash_estado_cambiado.is_connected(actualizar_dash):
		jugador.dash_estado_cambiado.connect(actualizar_dash)

	actualizar_fe(jugador.fe, jugador.fe_maxima)
	actualizar_experiencia(jugador.xp, jugador.xp_siguiente_nivel, jugador.nivel)
	var disponible := bool(jugador.esta_dash_disponible()) if jugador.has_method("esta_dash_disponible") else false
	var desbloqueado := bool(jugador.dash_desbloqueado) if "dash_desbloqueado" in jugador else false
	actualizar_dash(disponible, desbloqueado, 1.0 if disponible else 0.0)

func actualizar_fe(actual: int, _maximo: int) -> void:
	for i in esferas.size():
		esferas[i].llena = i < actual

func actualizar_experiencia(xp_actual: int, xp_requerida: int, nivel_actual: int) -> void:
	if nivel_label:
		nivel_label.text = "Nv. %d" % nivel_actual
	if xp_label:
		xp_label.text = "%d / %d XP" % [xp_actual, xp_requerida]
	if barra_xp:
		barra_xp.max_value = maxf(1.0, float(xp_requerida))
		barra_xp.value = clampf(float(xp_actual), 0.0, barra_xp.max_value)

func actualizar_dash(disponible: bool, desbloqueado: bool, progreso_cooldown: float) -> void:
	if slot_impulso and slot_impulso.has_method("establecer_estado"):
		slot_impulso.establecer_estado(disponible, desbloqueado, progreso_cooldown)
