class_name YarnOrbit
extends WeaponBase
## Ovillo Destructor — Ovillos de lana que orbitan alrededor del gato.
## Dañan a cualquier enemigo que toquen durante su rotación.
## Al subir de nivel se agregan más ovillos.

# --- Constants ---
const BASE_ORBIT_RADIUS := 40.0
const BASE_ORBIT_SPEED := PI  ## Radianes por segundo (1 vuelta cada 2s)
const DAMAGE_COOLDOWN := 0.3  ## Tiempo mínimo entre daños al mismo enemigo

# --- Variables ---
var _orb_count: int = 1
var _orbit_radius: float = BASE_ORBIT_RADIUS
var _orbit_speed: float = BASE_ORBIT_SPEED
var _orbs: Array[Node2D] = []
var _angle: float = 0.0

func _ready() -> void:
	weapon_name = "Ovillo Destructor"
	base_damage = 8
	base_cooldown = 0.0  # No usa cooldown, daño es continuo por contacto
	max_level = 4
	super._ready()
	# No necesitamos el timer de ataque para esta arma
	_attack_timer.stop()
	# Crear los ovillos iniciales
	_rebuild_orbs()

func _physics_process(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	# Rotar los ovillos alrededor del jugador
	_angle += _orbit_speed * delta
	var radius := _orbit_radius * PlayerStats.area_mult

	for i in range(_orbs.size()):
		var orb := _orbs[i]
		if not is_instance_valid(orb):
			continue
		var orb_angle := _angle + (TAU / _orbs.size()) * i
		orb.global_position = _player.global_position + Vector2(
			cos(orb_angle) * radius,
			sin(orb_angle) * radius
		)

func attack() -> void:
	pass  # Esta arma no usa el sistema de ataque por timer

func _rebuild_orbs() -> void:
	## Destruye los ovillos existentes y crea nuevos según el nivel.
	for orb in _orbs:
		if is_instance_valid(orb):
			orb.queue_free()
	_orbs.clear()

	for i in range(_orb_count):
		var orb := _create_orb()
		_orbs.append(orb)
		get_tree().current_scene.call_deferred("add_child", orb)

func _create_orb() -> Area2D:
	var orb := Area2D.new()
	orb.collision_layer = 16
	orb.collision_mask = 8

	# Collision shape
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8.0
	shape.shape = circle
	orb.add_child(shape)

	# Visual
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://art/weapons/yarn_ball.png")
	orb.add_child(sprite)

	# Tracking de cooldown por enemigo
	var damage_cooldowns: Dictionary = {}
	var damage := get_current_damage()

	orb.area_entered.connect(func(area: Area2D):
		_on_orb_hit_enemy(area, orb, damage)
	)

	# También revisar continuamente por overlap (el enemigo puede quedarse en la órbita)
	orb.set_meta("damage", damage)
	orb.set_meta("cooldowns", damage_cooldowns)

	return orb

func _on_orb_hit_enemy(area: Area2D, orb: Area2D, damage: int) -> void:
	var enemy := area.get_parent()
	if enemy and enemy.is_in_group("enemies") and enemy.has_method("take_damage"):
		enemy.take_damage(damage, orb.global_position)

func _apply_level_stats() -> void:
	var rebuild := false
	match level:
		2:
			if _orb_count != 2:
				rebuild = true
			_orb_count = 2
		3:
			if _orb_count != 2:
				rebuild = true
			_orb_count = 2
			base_damage = 10  # +30% daño
			_orbit_radius = BASE_ORBIT_RADIUS * 1.2
		4:
			if _orb_count != 3:
				rebuild = true
			_orb_count = 3
			base_damage = 10
			_orbit_radius = BASE_ORBIT_RADIUS * 1.2
			_orbit_speed = BASE_ORBIT_SPEED * 1.2

	if rebuild:
		_rebuild_orbs()

func _exit_tree() -> void:
	# Limpiar ovillos al destruir el arma
	for orb in _orbs:
		if is_instance_valid(orb):
			orb.queue_free()
