class_name DeathEffect
extends Node2D
## Efecto de partículas al morir un enemigo.
## Dibuja varios cuadraditos de pixel art que explotan hacia afuera.

const PARTICLE_COUNT := 6
const PARTICLE_SIZE := 3.0
const SPREAD_SPEED := 80.0
const LIFETIME := 0.4

var _particles: Array[Dictionary] = []
var _timer: float = 0.0
var base_color: Color = Color(0.8, 0.3, 0.3)  ## Color base de las partículas

func _ready() -> void:
	# Generar partículas con direcciones aleatorias
	for i in range(PARTICLE_COUNT):
		var angle := randf() * TAU
		var speed := randf_range(SPREAD_SPEED * 0.5, SPREAD_SPEED)
		_particles.append({
			"pos": Vector2.ZERO,
			"vel": Vector2.from_angle(angle) * speed,
			"size": randf_range(PARTICLE_SIZE * 0.5, PARTICLE_SIZE),
			"color": base_color.lerp(Color.WHITE, randf() * 0.3),
		})

func _process(delta: float) -> void:
	_timer += delta
	if _timer >= LIFETIME:
		queue_free()
		return
	var progress := _timer / LIFETIME
	for p in _particles:
		p.pos += p.vel * delta
		p.vel *= 0.92  # Fricción
	modulate.a = 1.0 - progress
	queue_redraw()

func _draw() -> void:
	for p in _particles:
		var size: float = p.size * (1.0 - _timer / LIFETIME)
		draw_rect(Rect2(p.pos - Vector2(size, size) * 0.5, Vector2(size, size)), p.color)

## Crea un efecto de muerte en la posición indicada.
static func spawn(parent: Node, pos: Vector2, color: Color = Color(0.8, 0.3, 0.3)) -> void:
	var effect := DeathEffect.new()
	effect.base_color = color
	effect.global_position = pos
	parent.add_child(effect)
