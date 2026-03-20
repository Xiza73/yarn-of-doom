class_name HealthComponent
extends Node
## Componente de salud reutilizable. Se adjunta como hijo de cualquier
## nodo que tenga HP (jugador, enemigos, destructibles).
##
## Uso: adjuntar como hijo, configurar max_health desde el inspector.
## Conectar las señales died/health_changed desde el script padre.

# --- Signals ---
signal died
signal health_changed(current: int, maximum: int)

# --- Exports ---
@export var max_health: int = 20

# --- Variables ---
var current_health: int

# --- Godot Callbacks ---
func _ready() -> void:
	current_health = max_health

# --- Public Methods ---
func take_damage(amount: int) -> void:
	current_health = maxi(current_health - amount, 0)
	health_changed.emit(current_health, max_health)
	if current_health <= 0:
		died.emit()

func heal(amount: int) -> void:
	current_health = mini(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)

func is_dead() -> bool:
	return current_health <= 0
