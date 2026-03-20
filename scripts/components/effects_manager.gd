class_name EffectsManager
extends Node
## Manager central de efectos visuales.
## Escucha señales del EventBus y crea los efectos correspondientes.
## Se agrega como hijo en la escena de juego (game.tscn).

func _ready() -> void:
	EventBus.enemy_died.connect(_on_enemy_died)
	EventBus.player_leveled_up.connect(_on_player_leveled_up)
	EventBus.xp_gem_collected.connect(_on_xp_gem_collected)

func _on_enemy_died(pos: Vector2) -> void:
	# Partículas de muerte en la posición del enemigo
	DeathEffect.spawn(get_tree().current_scene, pos, Color(0.6, 0.5, 0.4))

func _on_player_leveled_up(_new_level: int) -> void:
	# Efecto dorado en el jugador
	var player := get_tree().get_first_node_in_group("player")
	if player:
		LevelUpEffect.spawn(get_tree().current_scene, player.global_position)

func _on_xp_gem_collected(value: int) -> void:
	# Pequeño texto "+XP" en el jugador
	var player := get_tree().get_first_node_in_group("player")
	if player:
		DamageNumber.spawn(
			get_tree().current_scene,
			player.global_position + Vector2(0, -16),
			value,
			Color(0.3, 0.6, 1.0)  # Azul para XP
		)
