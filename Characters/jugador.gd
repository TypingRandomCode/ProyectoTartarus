extends CharacterBody2D

signal fe_cambiada(actual: int, maximo: int)
signal experiencia_cambiada(xp_actual: int, xp_requerida: int, nivel_actual: int)
signal nivel_subido(nuevo_nivel: int)
signal dash_estado_cambiado(disponible: bool, desbloqueado: bool, progreso_cooldown: float)

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const TIEMPO_INVULNERABLE = 0.8   # segundos sin recibir daño tras un golpe
const NIVEL_DASH = 5
const DASH_SPEED = 900.0
const DASH_DURATION = 0.22
const DASH_COOLDOWN = 0.8

var fe_maxima: int = 3
var fe: int = fe_maxima           # muere con 3 golpes
var atacando: bool = false
var invulnerable: bool = false
var muerto: bool = false
var enemigos_golpeados: Array = []
var anim_actual: String = ""

var haciendo_dash: bool = false
var dash_en_cooldown: bool = false
var dash_tiempo_restante: float = 0.0
var dash_cooldown_restante: float = 0.0
var direccion_dash: float = 1.0

var nivel: int:
	get:
		return GestorPartida.nivel

var xp: int:
	get:
		return GestorPartida.xp

var xp_siguiente_nivel: int:
	get:
		return GestorPartida.obtener_xp_siguiente_nivel()

var dash_desbloqueado: bool:
	get:
		return GestorPartida.dash_desbloqueado or GestorPartida.nivel >= NIVEL_DASH

@onready var anim_player: AnimationPlayer = $AnimationPlayer
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready() -> void:
	add_to_group("jugador")
	$HitboxAtaque.body_entered.connect(_on_hitbox_ataque_body_entered)
	if not GestorPartida.experiencia_cambiada.is_connected(_on_gestor_experiencia_cambiada):
		GestorPartida.experiencia_cambiada.connect(_on_gestor_experiencia_cambiada)
	if not GestorPartida.nivel_subido.is_connected(_on_gestor_nivel_subido):
		GestorPartida.nivel_subido.connect(_on_gestor_nivel_subido)
	if not GestorPartida.dash_desbloqueado_cambiado.is_connected(_on_gestor_dash_desbloqueado):
		GestorPartida.dash_desbloqueado_cambiado.connect(_on_gestor_dash_desbloqueado)

	fe_cambiada.emit(fe, fe_maxima)
	experiencia_cambiada.emit(xp, xp_siguiente_nivel, nivel)
	_emitir_estado_dash()

func _physics_process(delta):
	if muerto:
		return

	if dash_en_cooldown:
		dash_cooldown_restante = maxf(0.0, dash_cooldown_restante - delta)
		if dash_cooldown_restante <= 0.0:
			dash_en_cooldown = false
		_emitir_estado_dash()

	var direction = Input.get_axis("mover_izq", "mover_der")

	if InputMap.has_action("dash") and Input.is_action_just_pressed("dash"):
		if esta_dash_disponible():
			iniciar_dash(direction)

	if haciendo_dash:
		dash_tiempo_restante -= delta
		velocity.x = direccion_dash * DASH_SPEED
		velocity.y = 0.0
		if dash_tiempo_restante <= 0.0:
			finalizar_dash()
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("salto") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if Input.is_action_just_pressed("ataque"):
		realizar_ataque()

	if direction:
		velocity.x = direction * SPEED
		if direction > 0:
			$Sprite2D.flip_h = false
			$HitboxAtaque.scale.x = 1
		elif direction < 0:
			$Sprite2D.flip_h = true
			$HitboxAtaque.scale.x = -1
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	actualizar_animacion(direction)

# ---------- Experiencia, Nivel e Impulso Etéreo (Dash) ----------
func ganar_xp(cantidad: int) -> void:
	GestorPartida.ganar_xp(cantidad)

func esta_dash_disponible() -> bool:
	return dash_desbloqueado and not haciendo_dash and not dash_en_cooldown

func iniciar_dash(direction: float) -> void:
	haciendo_dash = true
	dash_en_cooldown = true
	dash_tiempo_restante = DASH_DURATION
	dash_cooldown_restante = DASH_COOLDOWN

	if direction != 0.0:
		direccion_dash = signf(direction)
		$Sprite2D.flip_h = direccion_dash < 0.0
		$HitboxAtaque.scale.x = 1 if direccion_dash > 0.0 else -1
	else:
		direccion_dash = -1.0 if $Sprite2D.flip_h else 1.0

	velocity = Vector2(direccion_dash * DASH_SPEED, 0.0)
	if not invulnerable:
		$Sprite2D.modulate = Color(0.55, 0.9, 1.0, 0.85)
	_emitir_estado_dash()

func finalizar_dash() -> void:
	haciendo_dash = false
	dash_tiempo_restante = 0.0
	if not invulnerable:
		$Sprite2D.modulate = Color.WHITE
	_emitir_estado_dash()

func _emitir_estado_dash() -> void:
	var progreso := 1.0
	if not dash_desbloqueado:
		progreso = 0.0
	elif dash_en_cooldown and DASH_COOLDOWN > 0.0:
		progreso = clampf(1.0 - (dash_cooldown_restante / DASH_COOLDOWN), 0.0, 1.0)
	dash_estado_cambiado.emit(esta_dash_disponible(), dash_desbloqueado, progreso)

func _on_gestor_experiencia_cambiada(xp_actual: int, xp_requerida: int, nivel_actual: int) -> void:
	experiencia_cambiada.emit(xp_actual, xp_requerida, nivel_actual)

func _on_gestor_nivel_subido(nuevo_nivel: int) -> void:
	nivel_subido.emit(nuevo_nivel)
	_emitir_estado_dash()

func _on_gestor_dash_desbloqueado(_desbloqueado: bool) -> void:
	_emitir_estado_dash()

# ---------- Animación de movimiento ----------
func actualizar_animacion(direction: float) -> void:
	if atacando:
		return
	var nueva := "walk" if (direction != 0.0 and is_on_floor()) else "RESET"
	if nueva != anim_actual:
		anim_actual = nueva
		anim_player.play(nueva)

# ---------- Recibir daño / Fe ----------
func recibir_dano(cantidad: int = 1):
	if invulnerable or muerto:
		return
	fe = max(0, fe - cantidad)
	fe_cambiada.emit(fe, fe_maxima)
	print("Fe restante: ", fe)
	if fe <= 0:
		morir()
	else:
		parpadear()

func restaurar_fe(cantidad: int = fe_maxima) -> void:
	muerto = false
	invulnerable = false
	atacando = false
	haciendo_dash = false
	dash_tiempo_restante = 0.0
	dash_en_cooldown = false
	dash_cooldown_restante = 0.0
	$Sprite2D.modulate = Color.WHITE
	fe = min(fe_maxima, fe + cantidad)
	fe_cambiada.emit(fe, fe_maxima)
	_emitir_estado_dash()

func parpadear() -> void:
	invulnerable = true
	var tw := create_tween()
	for i in 6:
		tw.tween_property($Sprite2D, "modulate", Color(1, 0.3, 0.3, 0.4), 0.06)
		tw.tween_property($Sprite2D, "modulate", Color.WHITE, 0.06)
	tw.tween_interval(max(TIEMPO_INVULNERABLE - 0.72, 0.0))
	tw.tween_callback(func(): invulnerable = false)

func morir() -> void:
	if muerto:
		return
	muerto = true
	print("El alma se ha perdido. Reapareciendo...")
	GestorPartida.reaparecer.call_deferred(self)

# ---------- Atacar ----------
func realizar_ataque() -> void:
	if atacando:
		return
	atacando = true
	enemigos_golpeados.clear()
	anim_actual = "attack"
	anim_player.play("attack")
	await anim_player.animation_finished
	anim_actual = ""   # fuerza a elegir walk/idle en el siguiente frame
	atacando = false

func _on_hitbox_ataque_body_entered(body: Node2D) -> void:
	# Solo golpea enemigos, y solo una vez por ataque
	if body.is_in_group("enemigos") and not enemigos_golpeados.has(body):
		enemigos_golpeados.append(body)
		body.recibir_dano(1)
