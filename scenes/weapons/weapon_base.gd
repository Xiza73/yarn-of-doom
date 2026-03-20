class_name WeaponBase
extends Node2D
## Clase base para todas las armas. Las armas se adjuntan como hijos del
## nodo Weapons del Player y atacan automáticamente.

# --- Exports ---
@export var base_damage: int = 10
@export var base_cooldown: float = 1.5
@export var weapon_name: String = "Weapon"
@export var max_level: int = 4

# --- Variables ---
var level: int = 1
var _attack_timer: Timer
var _player: Node2D

# --- Godot Callbacks ---
func _ready() -> void:
	_player = get_parent().get_parent()  # Weapons → Player
	_attack_timer = Timer.new()
	_attack_timer.wait_time = base_cooldown
	_attack_timer.timeout.connect(_on_attack_timer_timeout)
	add_child(_attack_timer)
	_attack_timer.start()

# --- Public Methods ---
func get_current_damage() -> int:
	return int(base_damage * PlayerStats.damage_mult)

func level_up() -> void:
	level = mini(level + 1, max_level)
	_apply_level_stats()

# --- Virtual Methods (override en cada arma) ---
func attack() -> void:
	pass  ## Override en subclases

func _apply_level_stats() -> void:
	pass  ## Override para aplicar stats de nivel

# --- Private Methods ---
func _on_attack_timer_timeout() -> void:
	if GameManager.state == GameManager.GameState.PLAYING:
		attack()
