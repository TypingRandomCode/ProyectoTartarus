extends Control
## Icono del Impulso Etéreo (dash). Encendido cuando está desbloqueado y listo;
## apagado cuando está bloqueado (< nivel 5) o en cooldown.

var disponible: bool = false
var desbloqueado: bool = false
var progreso_cooldown: float = 0.0

@onready var marco: TextureRect = get_node_or_null("Marco")

func establecer_estado(esta_disponible: bool, esta_desbloqueado: bool, progreso: float) -> void:
	disponible = esta_disponible
	desbloqueado = esta_desbloqueado
	progreso_cooldown = clampf(progreso, 0.0, 1.0)
	if marco:
		marco.modulate = Color.WHITE if disponible else Color(0.45, 0.45, 0.52, 0.8)
	queue_redraw()

func _draw() -> void:
	var centro := size / 2.0
	var lado := minf(size.x, size.y)
	var radio := lado * 0.30

	if disponible:
		for i in 6:
			var t := float(i) / 5.0
			draw_circle(centro, lado * (0.46 - 0.12 * t), Color(0.45, 0.92, 1.0, 0.05 + 0.04 * t))
		draw_circle(centro, radio, Color(0.10, 0.25, 0.34, 0.9))
		draw_arc(centro, radio, 0.0, TAU, 40, Color("9ff7ff"), 2.0, true)
		_dibujar_emblema_dash(centro, lado, Color("e6ffff"))
	else:
		draw_circle(centro, radio, Color(0.07, 0.07, 0.09, 0.8))
		draw_arc(centro, radio, 0.0, TAU, 40, Color("4a4650"), 2.0, true)
		_dibujar_emblema_dash(centro, lado, Color(0.32, 0.34, 0.40, 0.65))
		if desbloqueado and progreso_cooldown > 0.0 and progreso_cooldown < 1.0:
			draw_arc(centro, radio + 2.0, -PI * 0.5, -PI * 0.5 + TAU * progreso_cooldown, 32, Color(0.45, 0.82, 0.95, 0.8), 2.5, true)
		elif not desbloqueado:
			# Pequeño sello diagonal indicando habilidad bloqueada
			var d := lado * 0.17
			draw_line(centro + Vector2(-d, d), centro + Vector2(d, -d), Color(0.55, 0.30, 0.32, 0.85), 2.0, true)

func _dibujar_emblema_dash(centro: Vector2, lado: float, color: Color) -> void:
	var u := lado * 0.08
	# Ala/estela principal apuntando a la derecha
	var ala_sup := PackedVector2Array([
		centro + Vector2(-1.8 * u, -1.2 * u),
		centro + Vector2(2.0 * u, -0.2 * u),
		centro + Vector2(-0.5 * u, -0.1 * u),
	])
	var ala_inf := PackedVector2Array([
		centro + Vector2(-1.5 * u, 1.2 * u),
		centro + Vector2(1.5 * u, 0.3 * u),
		centro + Vector2(-0.4 * u, 0.25 * u),
	])
	draw_colored_polygon(ala_sup, color)
	draw_colored_polygon(ala_inf, color)
	draw_circle(centro + Vector2(-1.4 * u, 0.0), u * 0.45, color)
