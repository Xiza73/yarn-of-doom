class_name XPGem
extends Area2D
## Gema de experiencia que sueltan los enemigos al morir.
## Se queda en el suelo hasta que el jugador se acerca lo suficiente,
## entonces es atraída magnéticamente y se recoge.
##
## Estructura de nodos:
##   XPGem (Area2D)
##   ├── Sprite2D
##   └── CollisionShape2D

# --- Exports ---
@export var xp_value: int = 1
@export var magnet_speed: float = 400.0  ## Velocidad de atracción
@export var is_medium: bool = false       ## True = gema mediana (verde)

# --- Onready ---
@onready var sprite: Sprite2D = $Sprite2D

# --- Variables ---
var _player: Node2D
var _being_attracted: bool = false
var _float_offset: float = 0.0

# --- Godot Callbacks ---
func _ready() -> void:
	add_to_group("pickups")
	_player = get_tree().get_first_node_in_group("player")
	# Pequeña animación de "pop" al aparecer
	scale = Vector2.ZERO
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	# Offset aleatorio para que no todas flotan sincronizadas
	_float_offset = randf() * TAU
	# Conectar detección de colisión con el jugador
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if not _player or not is_instance_valid(_player):
		return

	var distance := global_position.distance_to(_player.global_position)

	# Activar atracción magnética si está en rango
	if distance < PlayerStats.magnet_range:
		_being_attracted = true

	if _being_attracted:
		var direction := global_position.direction_to(_player.global_position)
		# Acelerar mientras se acerca
		var speed := magnet_speed * (1.0 + (1.0 - distance / PlayerStats.magnet_range))
		global_position += direction * speed * delta
		# Recoger si está muy cerca
		if distance < 8.0:
			_collect()
	else:
		# Sutil flotación vertical
		_float_offset += delta * 3.0
		sprite.position.y = sin(_float_offset) * 1.5

# --- Private Methods ---
func _collect() -> void:
	PlayerStats.add_xp(xp_value)
	EventBus.xp_gem_collected.emit(xp_value)
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_collect()
