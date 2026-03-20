class_name EnemyBase
extends CharacterBody2D
## Clase base para todos los enemigos. Persiguen al jugador y causan
## daño por contacto. Al morir, sueltan gemas de XP.
##
## Estructura de nodos esperada:
##   EnemyBase (CharacterBody2D)
##   ├── Sprite2D
##   ├── CollisionShape2D
##   ├── HitboxArea (Area2D) → daña al jugador al tocarlo
##   │   └── CollisionShape2D
##   └── HurtboxArea (Area2D) → recibe daño de armas
##       └── CollisionShape2D

# --- Signals ---
signal died(pos: Vector2)

# --- Exports ---
@export var max_health: int = 20
@export var move_speed: float = 80.0
@export var damage: int = 5
@export var xp_value: int = 1        ## Cantidad de XP que suelta al morir
@export var knockback_resist: float = 0.0  ## 0 = sin resistencia, 1 = inmune

# --- Onready ---
@onready var sprite: Sprite2D = $Sprite2D
@onready var hitbox_area: Area2D = $HitboxArea
@onready var hurtbox_area: Area2D = $HurtboxArea

# --- Variables ---
var health: int
var _target: Node2D  ## Referencia al jugador
var _knockback_velocity: Vector2 = Vector2.ZERO
var _is_dying: bool = false
var _anim_timer: float = 0.0
const ANIM_FPS := 6.0

# --- Godot Callbacks ---
func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	# Buscar al jugador en el árbol
	_target = get_tree().get_first_node_in_group("player")
	if not _target:
		# Fallback: buscar nodo Player directamente
		await get_tree().process_frame
		_target = get_tree().get_first_node_in_group("player")
	# Conectar hurtbox para recibir daño de armas
	hurtbox_area.area_entered.connect(_on_hurtbox_area_entered)

func _physics_process(delta: float) -> void:
	if _is_dying:
		return
	_move_toward_target(delta)
	_update_animation(delta)

# --- Public Methods ---
func take_damage(amount: int, source_position: Vector2 = Vector2.ZERO) -> void:
	## Aplica daño al enemigo. source_position se usa para calcular knockback.
	if _is_dying:
		return
	health -= amount
	_flash_white()
	# Knockback
	if source_position != Vector2.ZERO and knockback_resist < 1.0:
		var kb_dir := global_position.direction_to(source_position).rotated(PI)  # Dirección opuesta
		_knockback_velocity = kb_dir * 150.0 * (1.0 - knockback_resist)
	if health <= 0:
		_die()

func get_damage() -> int:
	return damage

# --- Private Methods ---
func _move_toward_target(delta: float) -> void:
	if not _target or not is_instance_valid(_target):
		return
	var direction := global_position.direction_to(_target.global_position)
	velocity = direction * move_speed

	# Aplicar knockback residual
	if _knockback_velocity.length() > 5.0:
		velocity += _knockback_velocity
		_knockback_velocity = _knockback_velocity.lerp(Vector2.ZERO, 10.0 * delta)
	else:
		_knockback_velocity = Vector2.ZERO

	move_and_slide()

	# Voltear sprite según dirección
	if direction.x != 0:
		sprite.flip_h = direction.x < 0

func _update_animation(delta: float) -> void:
	_anim_timer += delta
	var frame_duration := 1.0 / ANIM_FPS
	if _anim_timer >= frame_duration:
		_anim_timer -= frame_duration
		sprite.frame = (sprite.frame + 1) % sprite.hframes

func _flash_white() -> void:
	## Efecto de flash blanco al recibir daño.
	sprite.modulate = Color.WHITE * 3.0  # Brillo intenso
	var tween := create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)

func _die() -> void:
	_is_dying = true
	died.emit(global_position)
	GameManager.register_kill()
	EventBus.enemy_died.emit(global_position)
	# Animación de muerte rápida
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2.ZERO, 0.15)
	tween.parallel().tween_property(sprite, "modulate:a", 0.0, 0.15)
	tween.tween_callback(queue_free)

func _on_hurtbox_area_entered(area: Area2D) -> void:
	## Recibe daño de un hitbox de arma del jugador.
	if _is_dying:
		return
	var dmg := 0
	if area is HitboxComponent:
		dmg = area.damage
	elif area.has_method("get_damage"):
		dmg = area.get_damage()
	elif "damage" in area:
		dmg = area.damage
	if dmg > 0:
		take_damage(dmg, area.global_position)
