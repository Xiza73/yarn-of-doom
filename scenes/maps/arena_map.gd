class_name ArenaMap
extends Node2D
## Mapa placeholder del callejón. Genera un suelo de color y paredes límite
## usando código, sin necesitar assets de arte todavía.
##
## El mapa es un rectángulo de MAP_SIZE x MAP_SIZE píxeles.
## Las paredes son StaticBody2D en los bordes para que el jugador no se salga.

# --- Constants ---
const MAP_SIZE := 4096  ## Tamaño del mapa en píxeles (128 tiles de 32px)
const TILE_SIZE := 32
const WALL_THICKNESS := 32.0

# --- Godot Callbacks ---
func _ready() -> void:
	_create_walls()

func _draw() -> void:
	# Fondo del mapa — gris oscuro como asfalto
	draw_rect(Rect2(0, 0, MAP_SIZE, MAP_SIZE), Color(0.18, 0.18, 0.22))

	# Dibujar grid sutil para dar sensación de tiles
	var grid_color := Color(0.22, 0.22, 0.26, 0.5)
	for x in range(0, MAP_SIZE + 1, TILE_SIZE):
		draw_line(Vector2(x, 0), Vector2(x, MAP_SIZE), grid_color, 1.0)
	for y in range(0, MAP_SIZE + 1, TILE_SIZE):
		draw_line(Vector2(0, y), Vector2(MAP_SIZE, y), grid_color, 1.0)

	# Borde del mapa — línea más visible
	draw_rect(Rect2(0, 0, MAP_SIZE, MAP_SIZE), Color(0.5, 0.3, 0.2), false, 4.0)

# --- Private Methods ---
func _create_walls() -> void:
	## Crea 4 paredes invisibles en los bordes del mapa.
	_add_wall(Vector2(MAP_SIZE / 2.0, -WALL_THICKNESS / 2.0), Vector2(MAP_SIZE, WALL_THICKNESS))      # Arriba
	_add_wall(Vector2(MAP_SIZE / 2.0, MAP_SIZE + WALL_THICKNESS / 2.0), Vector2(MAP_SIZE, WALL_THICKNESS))  # Abajo
	_add_wall(Vector2(-WALL_THICKNESS / 2.0, MAP_SIZE / 2.0), Vector2(WALL_THICKNESS, MAP_SIZE))       # Izquierda
	_add_wall(Vector2(MAP_SIZE + WALL_THICKNESS / 2.0, MAP_SIZE / 2.0), Vector2(WALL_THICKNESS, MAP_SIZE))  # Derecha

func _add_wall(pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	add_child(body)
