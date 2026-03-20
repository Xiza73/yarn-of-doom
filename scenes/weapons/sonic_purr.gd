class_name SonicPurr
extends WeaponBase
## Ronroneo Sónico — Onda expansiva circular que crece desde el gato.
## Daña a todos los enemigos que toca mientras se expande.

# --- Constants ---
const BASE_MAX_RADIUS := 60.0
const EXPAND_DURATION := 0.4
const BASE_KNOCKBACK := 120.0

# --- Variables ---
var _max_radius: float = BASE_MAX_RADIUS
var _does_knockback: bool = false

func _ready() -> void:
	weapon_name = "Ronroneo Sónico"
	base_damage = 8
	base_cooldown = 3.0
	max_level = 4
	super._ready()

func attack() -> void:
	var damage := get_current_damage()
	var max_r := _max_radius * PlayerStats.area_mult
	var origin := _player.global_position
	var knockback := _does_knockback

	# Crear onda visual + hitbox
	var wave := _WaveEffect.new()
	wave.max_radius = max_r
	wave.duration = EXPAND_DURATION
	wave.damage = damage
	wave.knockback_force = BASE_KNOCKBACK if knockback else 0.0
	wave.origin_pos = origin
	wave.global_position = origin
	get_tree().current_scene.add_child(wave)

func _apply_level_stats() -> void:
	match level:
		2:
			_max_radius = BASE_MAX_RADIUS * 1.4
		3:
			_max_radius = BASE_MAX_RADIUS * 1.4
			base_damage = 10
			_does_knockback = true
		4:
			_max_radius = BASE_MAX_RADIUS * 1.8
			base_damage = 10
			_does_knockback = true
			base_cooldown = 2.4


## Clase interna para el efecto de la onda
class _WaveEffect extends Node2D:
	var max_radius: float = 60.0
	var duration: float = 0.4
	var damage: int = 8
	var knockback_force: float = 0.0
	var origin_pos: Vector2

	var _elapsed: float = 0.0
	var _current_radius: float = 0.0
	var _hit_enemies: Array[Node2D] = []
	var _area: Area2D
	var _circle_shape: CircleShape2D

	func _ready() -> void:
		# Crear Area2D para detección
		_area = Area2D.new()
		_area.collision_layer = 16
		_area.collision_mask = 8
		var shape_node := CollisionShape2D.new()
		_circle_shape = CircleShape2D.new()
		_circle_shape.radius = 1.0
		shape_node.shape = _circle_shape
		_area.add_child(shape_node)
		add_child(_area)

	func _physics_process(delta: float) -> void:
		_elapsed += delta
		var t := _elapsed / duration

		if t >= 1.0:
			queue_free()
			return

		# Expandir radio
		_current_radius = max_radius * t
		_circle_shape.radius = _current_radius

		# Detectar y dañar enemigos
		for body in _area.get_overlapping_bodies():
			if body.is_in_group("enemies") and body.has_method("take_damage") and body not in _hit_enemies:
				_hit_enemies.append(body)
				body.take_damage(damage, origin_pos)
				if knockback_force > 0.0 and "_knockback_velocity" in body:
					var kb_dir := origin_pos.direction_to(body.global_position)
					body._knockback_velocity = kb_dir * knockback_force

		queue_redraw()

	func _draw() -> void:
		# Onda circular semi-transparente
		var t := _elapsed / duration
		var alpha := 0.5 * (1.0 - t)  # Se desvanece
		var color := Color(0.6, 0.8, 1.0, alpha)
		var width := maxf(2.0, 3.0 * (1.0 - t))
		draw_arc(Vector2.ZERO, _current_radius, 0, TAU, 32, color, width)
		# Segundo arco interior más sutil
		if _current_radius > 10.0:
			var inner_color := Color(0.6, 0.8, 1.0, alpha * 0.4)
			draw_arc(Vector2.ZERO, _current_radius * 0.7, 0, TAU, 24, inner_color, 1.5)
