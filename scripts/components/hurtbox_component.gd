class_name HurtboxComponent
extends Area2D
## Componente de hurtbox — el área que RECIBE daño.
## Se adjunta a cualquier entidad que pueda ser dañada.
##
## Cuando un HitboxComponent entra en contacto, emite la señal
## damage_received con la cantidad de daño.

# --- Signals ---
signal damage_received(amount: int)

# --- Variables ---
var _is_invulnerable: bool = false

# --- Godot Callbacks ---
func _ready() -> void:
	area_entered.connect(_on_area_entered)

# --- Public Methods ---
func set_invulnerable(value: bool) -> void:
	_is_invulnerable = value

# --- Private Methods ---
func _on_area_entered(area: Area2D) -> void:
	if _is_invulnerable:
		return
	if area is HitboxComponent:
		damage_received.emit(area.damage)
	elif area.has_method("get_damage"):
		damage_received.emit(area.get_damage())
