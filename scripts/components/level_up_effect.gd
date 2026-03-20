class_name LevelUpEffect
extends Node2D
## Efecto visual al subir de nivel: anillo dorado que se expande desde el jugador.

const DURATION := 0.6
const MAX_RADIUS := 60.0
const RING_WIDTH := 3.0
const COLOR := Color(1, 0.9, 0.3, 0.9)

var _timer: float = 0.0
var _radius: float = 0.0

func _ready() -> void:
	z_index = 10  # Por encima de los sprites

func _process(delta: float) -> void:
	_timer += delta
	if _timer >= DURATION:
		queue_free()
		return
	var progress := _timer / DURATION
	_radius = MAX_RADIUS * progress
	modulate.a = 1.0 - progress
	queue_redraw()

func _draw() -> void:
	# Anillo dorado expandiéndose
	draw_arc(Vector2.ZERO, _radius, 0, TAU, 32, COLOR, RING_WIDTH)
	# Segundo anillo más tenue y más pequeño
	if _radius > 10.0:
		draw_arc(Vector2.ZERO, _radius * 0.6, 0, TAU, 24, COLOR * 0.5, RING_WIDTH * 0.7)

## Crea el efecto de level-up en la posición del jugador.
static func spawn(parent: Node, pos: Vector2) -> void:
	var effect := LevelUpEffect.new()
	effect.global_position = pos
	parent.add_child(effect)
