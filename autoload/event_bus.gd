class_name EventBusClass
extends Node
## Bus de eventos global para comunicación desacoplada entre sistemas.
## En vez de que los nodos se conozcan entre sí, emiten/escuchan señales aquí.
##
## Ejemplo de uso:
##   EventBus.xp_gem_collected.emit(5)      # Desde el pickup
##   EventBus.xp_gem_collected.connect(...)  # Desde el HUD

# --- Player Events ---
signal player_damaged(amount: int)
signal player_healed(amount: int)
signal player_died

# --- XP & Level ---
signal xp_gem_collected(value: int)
signal player_leveled_up(new_level: int)
signal level_up_choice_made(choice_data: Resource)

# --- Enemy Events ---
signal enemy_died(enemy_position: Vector2)
signal enemy_spawned

# --- Weapon Events ---
signal weapon_added(weapon_name: String)
signal weapon_upgraded(weapon_name: String, new_level: int)
