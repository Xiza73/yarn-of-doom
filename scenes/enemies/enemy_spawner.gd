class_name EnemySpawner
extends Node
## Genera enemigos en los bordes de la pantalla a intervalos regulares.
## La dificultad escala con el tiempo: más enemigos, más fuertes, nuevos tipos.
##
## Se adjunta como hijo de la escena Game.

# --- Exports ---
@export var mouse_basic_scene: PackedScene
@export var mouse_fast_scene: PackedScene
@export var dog_scene: PackedScene

# --- Constants ---
const SPAWN_MARGIN := 50.0   ## Distancia fuera de la pantalla donde aparecen
const MAX_ENEMIES := 300      ## Límite para rendimiento

# --- Variables ---
var _player: Node2D
var _spawn_timer: Timer
var _difficulty_timer: float = 0.0
var _spawn_interval: float = 1.5  ## Segundos entre cada oleada de spawns
var _enemies_per_spawn: int = 3
var _hp_multiplier: float = 1.0

# --- Tabla de dificultad (minuto → config) ---
## [min_time, enemies_per_spawn, spawn_interval, hp_mult, tipos_disponibles]
## tipos: 0=ratón básico, 1=ratón rápido, 2=perro
var _difficulty_curve: Array = [
	[0.0,   3,  1.5, 1.0, [0]],          # Min 0: solo ratones básicos
	[60.0,  5,  1.3, 1.0, [0, 1]],       # Min 1: + ratones rápidos
	[120.0, 8,  1.1, 1.2, [0, 1]],       # Min 2: más cantidad, más HP
	[180.0, 10, 1.0, 1.3, [0, 1, 2]],    # Min 3: + perros
	[240.0, 15, 0.8, 1.5, [0, 1, 2]],    # Min 4: muchos más
	[360.0, 20, 0.6, 2.0, [0, 1, 2]],    # Min 6: oleada intensa
	[480.0, 30, 0.4, 3.0, [0, 1, 2]],    # Min 8: caos total
]
var _current_available_types: Array = [0]

# --- Godot Callbacks ---
func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	# Crear timer de spawn
	_spawn_timer = Timer.new()
	_spawn_timer.wait_time = _spawn_interval
	_spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(_spawn_timer)
	_spawn_timer.start()

func _process(delta: float) -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	_difficulty_timer = GameManager.elapsed_time
	_update_difficulty()

# --- Private Methods ---
func _update_difficulty() -> void:
	## Actualiza los parámetros de spawn según el tiempo transcurrido.
	for entry in _difficulty_curve:
		if _difficulty_timer >= entry[0]:
			_enemies_per_spawn = entry[1]
			_spawn_interval = entry[2]
			_hp_multiplier = entry[3]
			_current_available_types = entry[4]
	_spawn_timer.wait_time = _spawn_interval

func _on_spawn_timer_timeout() -> void:
	if GameManager.state != GameManager.GameState.PLAYING:
		return
	if not _player or not is_instance_valid(_player):
		return
	# No exceder el límite de enemigos
	var current_enemies := get_tree().get_nodes_in_group("enemies").size()
	var to_spawn := mini(_enemies_per_spawn, MAX_ENEMIES - current_enemies)
	for i in range(to_spawn):
		_spawn_single_enemy()

func _spawn_single_enemy() -> void:
	## Elige un tipo aleatorio y lo genera en un punto del borde de la pantalla.
	var type_index: int = _current_available_types.pick_random()
	var scene: PackedScene = _get_scene_for_type(type_index)
	if not scene:
		return

	var enemy: CharacterBody2D = scene.instantiate()
	enemy.global_position = _get_spawn_position()

	# Aplicar multiplicador de HP por dificultad
	if enemy.has_method("take_damage"):  # Confirmar que es un EnemyBase
		enemy.max_health = int(enemy.max_health * _hp_multiplier)
		enemy.health = enemy.max_health

	# Agregar al árbol como hermano del spawner (hijo de Game)
	get_parent().add_child(enemy)

func _get_scene_for_type(type_index: int) -> PackedScene:
	match type_index:
		0: return mouse_basic_scene
		1: return mouse_fast_scene
		2: return dog_scene
		_: return mouse_basic_scene

func _get_spawn_position() -> Vector2:
	## Calcula una posición aleatoria en el borde de la vista de la cámara.
	var viewport_rect := get_viewport().get_visible_rect()
	var camera_pos := _player.global_position
	var half_w := viewport_rect.size.x / 2.0 + SPAWN_MARGIN
	var half_h := viewport_rect.size.y / 2.0 + SPAWN_MARGIN

	# Elegir un lado aleatorio: 0=arriba, 1=abajo, 2=izquierda, 3=derecha
	var side := randi() % 4
	var pos := Vector2.ZERO

	match side:
		0:  # Arriba
			pos.x = camera_pos.x + randf_range(-half_w, half_w)
			pos.y = camera_pos.y - half_h
		1:  # Abajo
			pos.x = camera_pos.x + randf_range(-half_w, half_w)
			pos.y = camera_pos.y + half_h
		2:  # Izquierda
			pos.x = camera_pos.x - half_w
			pos.y = camera_pos.y + randf_range(-half_h, half_h)
		3:  # Derecha
			pos.x = camera_pos.x + half_w
			pos.y = camera_pos.y + randf_range(-half_h, half_h)

	# Clamp dentro de los límites del mapa
	pos.x = clampf(pos.x, 32.0, ArenaMap.MAP_SIZE - 32.0)
	pos.y = clampf(pos.y, 32.0, ArenaMap.MAP_SIZE - 32.0)
	return pos
