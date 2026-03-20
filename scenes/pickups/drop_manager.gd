class_name DropManager
extends Node
## Escucha las muertes de enemigos y genera las gemas de XP correspondientes.
## Se adjunta como hijo de la escena Game.

# --- Exports ---
@export var xp_gem_small_scene: PackedScene
@export var xp_gem_medium_scene: PackedScene

# --- Godot Callbacks ---
func _ready() -> void:
	EventBus.enemy_died.connect(_on_enemy_died)

# --- Private Methods ---
func _on_enemy_died(pos: Vector2) -> void:
	## Genera una gema de XP en la posición donde murió el enemigo.
	## Los enemigos con xp_value >= 5 sueltan gema mediana.
	# Por simplicidad, siempre soltamos gema pequeña.
	# El valor de XP se puede refinar más adelante.
	if not xp_gem_small_scene:
		return
	var gem := xp_gem_small_scene.instantiate()
	gem.global_position = pos
	# Pequeño offset aleatorio para que no se apilen
	gem.global_position += Vector2(randf_range(-4, 4), randf_range(-4, 4))
	get_parent().add_child(gem)
