extends Node

signal experiencia_cambiada(xp_actual: int, xp_requerida: int, nivel_actual: int)
signal nivel_subido(nuevo_nivel: int)
signal dash_desbloqueado_cambiado(desbloqueado: bool)

const NIVEL_DESBLOQUEO_DASH: int = 5
const XP_BASE_NIVEL: int = 50
const XP_INCREMENTO_NIVEL: int = 25

var escena_checkpoint: String = ""
var posicion_checkpoint: Vector2 = Vector2.ZERO
var tiene_checkpoint: bool = false
var trasladar_al_cargar: bool = false

var nivel: int = 1
var xp: int = 0
var dash_desbloqueado: bool = false

## Calcula la experiencia requerida para pasar del nivel indicado al siguiente
func xp_para_nivel(nivel_actual: int) -> int:
	return XP_BASE_NIVEL + maxi(0, nivel_actual - 1) * XP_INCREMENTO_NIVEL

## Devuelve la experiencia necesaria para el nivel actual del jugador
func obtener_xp_siguiente_nivel() -> int:
	return xp_para_nivel(nivel)

## Suma experiencia al jugador y gestiona las subidas de nivel progresivas
func ganar_xp(cantidad: int) -> bool:
	if cantidad <= 0:
		return false

	xp += cantidad
	var subio := false
	while xp >= obtener_xp_siguiente_nivel():
		xp -= obtener_xp_siguiente_nivel()
		nivel += 1
		subio = true
		nivel_subido.emit(nivel)
		if nivel >= NIVEL_DESBLOQUEO_DASH and not dash_desbloqueado:
			dash_desbloqueado = true
			dash_desbloqueado_cambiado.emit(true)

	experiencia_cambiada.emit(xp, obtener_xp_siguiente_nivel(), nivel)
	return subio

## Reinicia todo el progreso de partida (checkpoints, nivel, XP y habilidades)
func reiniciar_progreso() -> void:
	escena_checkpoint = ""
	posicion_checkpoint = Vector2.ZERO
	tiene_checkpoint = false
	trasladar_al_cargar = false
	nivel = 1
	xp = 0
	dash_desbloqueado = false
	dash_desbloqueado_cambiado.emit(false)
	experiencia_cambiada.emit(xp, obtener_xp_siguiente_nivel(), nivel)

## Registra un altar activado (o el inicio de la sala por defecto)
func registrar_altar(ruta_escena: String, posicion: Vector2) -> void:
	escena_checkpoint = ruta_escena
	posicion_checkpoint = posicion
	tiene_checkpoint = true
	print("Altar registrado en: ", ruta_escena, " pos: ", posicion)

## Define el inicio de la sala actual como checkpoint por defecto si aún no hay altar activo
func asegurar_checkpoint_inicial(ruta_escena: String, posicion_inicial: Vector2) -> void:
	if not tiene_checkpoint:
		escena_checkpoint = ruta_escena
		posicion_checkpoint = posicion_inicial
		tiene_checkpoint = true

## Reaparece al jugador de inmediato en el último altar y restaura sus 3 puntos de Fe
func reaparecer(jugador: CharacterBody2D) -> void:
	var escena_actual := jugador.get_tree().current_scene.scene_file_path

	# Si el altar está en esta misma sala: reaparición instantánea sin recargar
	if not tiene_checkpoint or escena_checkpoint == "" or escena_checkpoint == escena_actual:
		jugador.global_position = posicion_checkpoint
		jugador.velocity = Vector2.ZERO
		jugador.restaurar_fe()
	else:
		# Si murió en otra sala distinta a la del último altar: vuelve a la escena del altar
		trasladar_al_cargar = true
		jugador.get_tree().call_deferred("change_scene_to_file", escena_checkpoint)
