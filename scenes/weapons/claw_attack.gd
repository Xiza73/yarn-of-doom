class_name ClawAttack
extends WeaponBase
## Zarpazo — Ataque melee circular alrededor del gato.
## Crea un Area2D temporal que daña a todos los enemigos en rango.
## Muestra un sprite animado de 3 frames girando alrededor del gato.

# --- Constants ---
const BASE_RADIUS := 40.0
const SLASH_TEXTURE := preload("res://art/weapons/claw_slash.png")
const SLASH_FRAMES := 3  ## Frames en el spritesheet horizontal

# --- Variables ---
var _hit_count: int = 1  ## Cuántas veces golpea por ataque
var _radius: float = BASE_RADIUS
var _slash_index: int = 0  ## Rota la dirección del zarpazo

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
	var effective_radius: float = _radius * PlayerStats.area_mult
	var slash_area := Area2D.new()
	slash_area.collision_layer = 16  # Capa de armas
	slash_area.collision_mask = 8    # Detecta enemigos
	slash_area.global_position = _player.global_position

	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = effective_radius
	shape.shape = circle
	slash_area.add_child(shape)

	# --- Visual del zarpazo usando el spritesheet ---
	var visual := Sprite2D.new()
	visual.texture = SLASH_TEXTURE
	visual.hframes = SLASH_FRAMES
	visual.frame = 0  # Empieza en el primer frame
	# Escalar el sprite para que cubra el área del zarpazo.
	# Cada frame mide SLASH_TEXTURE.width / SLASH_FRAMES x SLASH_TEXTURE.height
	var frame_w: float = SLASH_TEXTURE.get_width() / float(SLASH_FRAMES)
	var frame_h: float = SLASH_TEXTURE.get_height()
	var desired_size: float = effective_radius * 2.0
	var scale_factor: float = desired_size / maxf(frame_w, frame_h)
	visual.scale = Vector2(scale_factor, scale_factor)
	visual.modulate = Color(1, 1, 1, 0.85)
	# Rotar el visual en una dirección distinta cada vez
	visual.rotation = _slash_index * TAU / 4.0
	_slash_index = (_slash_index + 1) % 4
	slash_area.add_child(visual)

	get_tree().current_scene.add_child(slash_area)

	# Animar los frames del spritesheet rápidamente
	var frame_tween := get_tree().create_tween()
	frame_tween.tween_property(visual, "frame", 1, 0.05)
	frame_tween.tween_property(visual, "frame", 2, 0.05)

	# Esperar 2 physics frames para que detecte colisiones
	await get_tree().physics_frame
	await get_tree().physics_frame

	# Dañar a todos los enemigos en el área
	var damage := get_current_damage()
	for body in slash_area.get_overlapping_bodies():
		if body.is_in_group("enemies") and body.has_method("take_damage"):
			body.take_damage(damage, _player.global_position)

	# Animación de desvanecimiento — se expande y desaparece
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
