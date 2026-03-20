class_name Game
extends Node2D
## Escena principal del juego. Contiene el mapa, el jugador,
## el spawner de enemigos, drops y toda la UI.
##
## Estructura de nodos:
##   Game (Node2D)
##   ├── ArenaMap
##   ├── Player
##   ├── EnemySpawner
##   ├── DropManager
##   ├── HUD (CanvasLayer)
##   ├── LevelUpScreen (CanvasLayer)
##   ├── GameOverScreen (CanvasLayer)
##   └── PauseScreen (CanvasLayer)

@export var starting_weapon: PackedScene  ## Arma inicial del gato

@onready var player: Player = $Player

func _ready() -> void:
	# Posicionar al jugador en el centro del mapa
	player.global_position = Vector2(ArenaMap.MAP_SIZE / 2.0, ArenaMap.MAP_SIZE / 2.0)
	# Dar el arma inicial al jugador
	if starting_weapon:
		var weapon := starting_weapon.instantiate()
		player.weapons_container.add_child(weapon)
	# Agregar sistemas de efectos
	var screen_shake := ScreenShake.new()
	screen_shake.name = "ScreenShake"
	add_child(screen_shake)
	var effects := EffectsManager.new()
	effects.name = "EffectsManager"
	add_child(effects)
	# Iniciar la partida
	GameManager.start_game()
