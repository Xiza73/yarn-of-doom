class_name HairballAttack
extends WeaponBase
## Bola de Pelo — Dispara un proyectil hacia el enemigo más cercano.
## Al subir de nivel gana más proyectiles y daño.

# --- Constants ---
const PROJECTILE_SPEED := 250.0
const PROJECTILE_LIFETIME := 2.0  ## Segundos antes de desaparecer

# --- Variables ---
var _projectile_count: int = 1

func _ready() -> void:
	weapon_name = "Bola de Pelo"
	base_damage = 12
	base_cooldown = 1.2
	max_level = 4
	super._ready()

func attack() -> void:
	var enemies := get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty():
		return

	# Ordenar enemigos por distancia al jugador
	enemies.sort_custom(func(a, b):
		return _player.global_position.distance_squared_to(a.global_position) < _player.global_position.distance_squared_to(b.global_position)
	)

	for i in range(_projectile_count):
		# Cada proyectil apunta a un enemigo diferente si hay suficientes
		var target_index := mini(i, enemies.size() - 1)
		var target: Node2D = enemies[target_index]
		if not is_instance_valid(target):
			continue
		var direction := _player.global_position.direction_to(target.global_position)
		_spawn_projectile(direction)

func _spawn_projectile(direction: Vector2) -> void:
	var proj := Area2D.new()
	proj.collision_layer = 16  # Capa de armas
	proj.collision_mask = 8    # Detecta enemigos
	proj.global_position = _player.global_position

	# Collision shape
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	proj.add_child(shape)

	# Visual
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://art/weapons/hairball.png")
	proj.add_child(sprite)

	# Script de movimiento inline
	var damage := get_current_damage()
	var speed := PROJECTILE_SPEED
	var lifetime := PROJECTILE_LIFETIME
	var vel := direction * speed
	var time_alive := 0.0
	var enemies_hit: Array[Node2D] = []

	get_tree().current_scene.add_child(proj)

	# Usar un timer para autodestrucción
	var timer := get_tree().create_timer(lifetime)
	timer.timeout.connect(func():
		if is_instance_valid(proj):
			proj.queue_free()
	)

	# Conectar colisiones
	proj.area_entered.connect(func(area: Area2D):
		var enemy := area.get_parent()
		if enemy and enemy.is_in_group("enemies") and enemy.has_method("take_damage"):
			if enemy not in enemies_hit:
				enemies_hit.append(enemy)
				enemy.take_damage(damage, proj.global_position)
				# Destruir al impactar
				proj.queue_free()
	)

	# Mover el proyectil cada frame
	proj.set_meta("velocity", vel)
	proj.set_process(true)
	proj.set_script(_get_projectile_script())

func _get_projectile_script() -> GDScript:
	## Retorna un script simple para mover el proyectil.
	if not Engine.has_meta("hairball_proj_script"):
		var script := GDScript.new()
		script.source_code = """extends Area2D
func _physics_process(delta: float) -> void:
	if has_meta("velocity"):
		position += get_meta("velocity") * delta
"""
		script.reload()
		Engine.set_meta("hairball_proj_script", script)
	return Engine.get_meta("hairball_proj_script")

func _apply_level_stats() -> void:
	match level:
		2:
			base_damage = 16  # +30% daño
		3:
			_projectile_count = 2  # +1 proyectil
			base_damage = 16
		4:
			_projectile_count = 3  # +1 proyectil más
			base_damage = 16
