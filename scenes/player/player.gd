class_name Player
extends CharacterBody2D
## Personaje jugable — el gato protagonista.
## Se mueve con WASD/flechas, las armas se adjuntan como nodos hijo.
##
## Estructura de nodos esperada:
##   Player (CharacterBody2D)
##   ├── Sprite2D
##   ├── CollisionShape2D (cápsula o círculo, ~12px radio)
##   ├── HurtboxArea (Area2D) → detecta daño de enemigos
##   │   └── CollisionShape2D
##   ├── Camera2D
##   ├── AnimationPlayer
##   ├── BlinkTimer (Timer) → controla parpadeo de i-frames
##   └── Weapons (Node2D) → contenedor de armas

# --- Signals ---
signal took_damage(amount: int)

# --- Constants ---
const IFRAMES_DURATION := 0.8  ## Segundos de invulnerabilidad tras recibir daño
const ANIM_FPS := 8.0          ## Frames por segundo de la animación de walk
const CONTACT_DAMAGE_INTERVAL := 0.5  ## Cada cuánto re-aplica daño por contacto

# --- Exports ---
@export var idle_texture: Texture2D  ## Spritesheet idle (4 frames)
@export var walk_texture: Texture2D  ## Spritesheet walk (4 frames)

# --- Onready ---
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D
@onready var hurtbox_area: Area2D = $HurtboxArea
@onready var blink_timer: Timer = $BlinkTimer
@onready var weapons_container: Node2D = $Weapons

# --- Variables ---
var _is_invulnerable: bool = false
var _blink_count: int = 0
var _anim_timer: float = 0.0
var _is_moving: bool = false
var _contact_damage_timer: float = 0.0  ## Timer para daño continuo por contacto

# --- Godot Callbacks ---
func _ready() -> void:
	add_to_group("player")
	# Iniciar con stats reseteados
	PlayerStats.reset()
	# Conectar el timer de parpadeo
	blink_timer.wait_time = 0.08
	blink_timer.timeout.connect(_on_blink_timer_timeout)
	# Conectar la hurtbox para detectar contacto con enemigos
	hurtbox_area.area_entered.connect(_on_hurtbox_area_entered)
	# Escuchar muerte del jugador
	EventBus.player_died.connect(_on_player_died)

func _physics_process(delta: float) -> void:
	_handle_movement()
	_update_animation(delta)
	_check_contact_damage(delta)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		# No pausar si estamos en level-up o game over
		if GameManager.state == GameManager.GameState.PLAYING or GameManager.state == GameManager.GameState.PAUSED:
			GameManager.toggle_pause()

# --- Private Methods ---
func _handle_movement() -> void:
	## Lee el input y mueve al personaje. Usa move_and_slide() para
	## colisiones automáticas con el mapa y otros cuerpos.
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var speed := PlayerStats.move_speed

	# Ralentizar si hay enemigos encima (simula resistencia al caminar entre la masa)
	var nearby_enemies := _count_nearby_enemies()
	if nearby_enemies > 0:
		# Cada enemigo encima reduce velocidad un 8%, hasta un mínimo del 40%
		var slowdown := maxf(0.4, 1.0 - nearby_enemies * 0.08)
		speed *= slowdown

	velocity = input_dir * speed

	move_and_slide()

	# Voltear sprite según dirección horizontal
	if input_dir.x != 0:
		sprite.flip_h = input_dir.x < 0

func _count_nearby_enemies() -> int:
	## Cuenta cuántos enemigos están muy cerca del jugador (dentro de la hurtbox).
	var count := 0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(enemy) and global_position.distance_to(enemy.global_position) < 28.0:
			count += 1
	return count

func _update_animation(delta: float) -> void:
	## Alterna entre spritesheet idle y walk, y avanza frames.
	var moving := velocity.length() > 10.0
	if moving != _is_moving:
		_is_moving = moving
		if walk_texture and idle_texture:
			sprite.texture = walk_texture if moving else idle_texture
		sprite.frame = 0
		_anim_timer = 0.0

	_anim_timer += delta
	var frame_duration := 1.0 / ANIM_FPS
	if _anim_timer >= frame_duration:
		_anim_timer -= frame_duration
		sprite.frame = (sprite.frame + 1) % sprite.hframes

func _start_iframes() -> void:
	## Activa invulnerabilidad temporal con efecto de parpadeo.
	_is_invulnerable = true
	_blink_count = 0
	blink_timer.start()
	# Desactivar después del tiempo de i-frames
	get_tree().create_timer(IFRAMES_DURATION).timeout.connect(_end_iframes)

func _end_iframes() -> void:
	_is_invulnerable = false
	blink_timer.stop()
	sprite.modulate.a = 1.0  # Asegurar que sea completamente visible

func _on_blink_timer_timeout() -> void:
	## Alterna la visibilidad del sprite para efecto de parpadeo.
	_blink_count += 1
	sprite.modulate.a = 0.3 if _blink_count % 2 == 0 else 1.0

func _check_contact_damage(delta: float) -> void:
	## Revisa continuamente si hay enemigos solapando la hurtbox.
	## Aplica daño periódicamente mientras haya contacto.
	if _is_invulnerable:
		return
	_contact_damage_timer -= delta
	if _contact_damage_timer > 0.0:
		return
	# Revisar todas las áreas que están solapando ahora mismo
	var overlapping := hurtbox_area.get_overlapping_areas()
	for area in overlapping:
		var enemy := area.get_parent()
		if not enemy:
			continue
		var dmg := 0
		if enemy.has_method("get_damage"):
			dmg = enemy.get_damage()
		elif "damage" in enemy:
			dmg = enemy.damage
		if dmg > 0:
			PlayerStats.take_damage(dmg)
			took_damage.emit(dmg)
			DamageNumber.spawn(get_tree().current_scene, global_position + Vector2(0, -16), dmg, Color(1, 0.3, 0.3))
			_start_iframes()
			_contact_damage_timer = CONTACT_DAMAGE_INTERVAL
			return  # Solo un golpe a la vez, luego i-frames

func _on_hurtbox_area_entered(area: Area2D) -> void:
	## Primer contacto con un hitbox enemigo — aplica daño inmediato.
	if _is_invulnerable:
		return
	var enemy := area.get_parent()
	if not enemy:
		return
	var dmg := 0
	if enemy.has_method("get_damage"):
		dmg = enemy.get_damage()
	elif "damage" in enemy:
		dmg = enemy.damage
	if dmg > 0:
		PlayerStats.take_damage(dmg)
		took_damage.emit(dmg)
		DamageNumber.spawn(get_tree().current_scene, global_position + Vector2(0, -16), dmg, Color(1, 0.3, 0.3))
		_start_iframes()
		_contact_damage_timer = CONTACT_DAMAGE_INTERVAL

func _on_player_died() -> void:
	# Desactivar movimiento y colisiones
	set_physics_process(false)
	collision.set_deferred("disabled", true)
	# Efecto visual de muerte (simple por ahora)
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.5)
	tween.tween_callback(func(): GameManager.end_game())
