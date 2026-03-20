class_name HitboxComponent
extends Area2D
## Componente de hitbox — el área que CAUSA daño.
## Se adjunta a enemigos y proyectiles de armas.
##
## collision_layer: la capa donde está este hitbox
## collision_mask: las capas que puede golpear
##
## Capas del proyecto:
##   1 = Player body
##   2 = Player hurtbox
##   3 = Enemy body
##   4 = Enemy hitbox (daña al player)
##   5 = Weapon hitbox (daña a enemigos)
##   6 = Pickups

# --- Exports ---
@export var damage: int = 10

# --- Public Methods ---
func get_damage() -> int:
	return damage
