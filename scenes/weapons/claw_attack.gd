class_name ClawAttack
extends WeaponBase
## Zarpazo — Ataque melee circular alrededor del gato.
## Crea un Area2D temporal que daña a todos los enemigos en rango.

# --- Constants ---
const BASE_RADIUS := 40.0

# --- Variables ---
var _hit_count: int = 1  ## Cuántas veces golpea por ataque
var _radius: float = BASE_RADIUS

func _ready() -> void:
	weapon_name = "Zarpazo"
	base_damage = 10
	base_cooldown = 1.5
	max_level = 4
	super._ready()

func attack() -> void:
	for i in range(_hit_count):
		if i > 0:
			# Pequeño delay entre golpes múltiples
			await get_tree().create_timer(0.15).timeout
		_perform_slash()

func _perform_slash() -> void:
	## Crea un área circular temporal que daña enemigos.
	var slash_area := Area2D.new()
	slash_area.collision_layer = 16  # Capa de armas
	slash_area.collision_mask = 8    # Detecta enemigos
	slash_area.global_position = _player.global_position

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = _radius * PlayerStats.area_mult
	shape.shape = circle
	slash_area.add_child(shape)

	# Visual del zarpazo
	var visual := Sprite2D.new()
	visual.modulate = Color(1, 1, 0.8, 0.6)
	visual.scale = Vector2.ONE * (_radius * PlayerStats.area_mult / 16.0)
	slash_area.add_child(visual)

	get_tree().current_scene.add_child(slash_area)

	# Esperar un frame para que detecte colisiones
	await get_tree().physics_frame
	await get_tree().physics_frame

	# Dañar a todos los enemigos en el área
	var damage := get_current_damage()
	for body in slash_area.get_overlapping_bodies():
		if body.is_in_group("enemies") and body.has_method("take_damage"):
			body.take_damage(damage, _player.global_position)

	# Animación de desvanecimiento
	var tween := get_tree().create_tween()
	tween.tween_property(slash_area, "scale", Vector2.ONE * 1.3, 0.15)
	tween.parallel().tween_property(slash_area, "modulate:a", 0.0, 0.15)
	tween.tween_callback(slash_area.queue_free)

func _apply_level_stats() -> void:
	match level:
		2:
			base_damage = 13  # +30% daño
		3:
			_hit_count = 2    # +1 golpe
			base_damage = 13
		4:
			_hit_count = 2
			base_damage = 13
			_radius = BASE_RADIUS * 1.3  # +30% área
