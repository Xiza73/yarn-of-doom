class_name Game
extends Node2D
## Escena principal del juego. Contiene el mapa, el jugador,
## el spawner de enemigos y el manager de drops.
##
## Estructura de nodos:
##   Game (Node2D)
##   ├── ArenaMap
##   ├── Player
##   ├── EnemySpawner
##   └── DropManager

@export var starting_weapon: PackedScene  ## Arma inicial del gato
## Armas extra para testing — quitar cuando esté el sistema de level-up
@export var debug_extra_weapons: Array[PackedScene] = []

@onready var player: Player = $Player

func _ready() -> void:
	# Posicionar al jugador en el centro del mapa
	player.global_position = Vector2(ArenaMap.MAP_SIZE / 2.0, ArenaMap.MAP_SIZE / 2.0)
	# Dar el arma inicial al jugador
	if starting_weapon:
		var weapon := starting_weapon.instantiate()
		player.weapons_container.add_child(weapon)
	# Armas extra de debug
	for weapon_scene in debug_extra_weapons:
		if weapon_scene:
			var w := weapon_scene.instantiate()
			player.weapons_container.add_child(w)
	# Iniciar la partida
	GameManager.start_game()
