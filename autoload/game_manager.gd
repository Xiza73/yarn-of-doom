class_name GameManagerClass
extends Node
## Singleton que controla el estado global del juego.
## Maneja el tiempo de partida, pausa, y estado general (jugando, game over, etc.)

# --- Signals ---
signal game_started
signal game_over
signal game_paused(is_paused: bool)
signal time_updated(elapsed: float)

# --- Enums ---
enum GameState { MENU, PLAYING, PAUSED, LEVEL_UP, GAME_OVER, VICTORY }

# --- Constants ---
const MATCH_DURATION := 600.0  ## 10 minutos en segundos para el MVP

# --- Variables ---
var state: GameState = GameState.MENU
var elapsed_time: float = 0.0
var enemies_killed: int = 0
var player_level: int = 1

# --- Godot Callbacks ---
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # Sigue procesando aunque el juego esté en pausa

func _process(delta: float) -> void:
	if state == GameState.PLAYING:
		elapsed_time += delta
		time_updated.emit(elapsed_time)
		if elapsed_time >= MATCH_DURATION:
			_victory()

# --- Public Methods ---
func start_game() -> void:
	## Inicia una nueva partida reseteando todos los valores.
	elapsed_time = 0.0
	enemies_killed = 0
	player_level = 1
	state = GameState.PLAYING
	get_tree().paused = false
	game_started.emit()

func toggle_pause() -> void:
	## Alterna entre pausa y juego. No funciona si no estamos jugando.
	if state == GameState.PLAYING:
		state = GameState.PAUSED
		get_tree().paused = true
		game_paused.emit(true)
	elif state == GameState.PAUSED:
		state = GameState.PLAYING
		get_tree().paused = false
		game_paused.emit(false)

func set_level_up_state(active: bool) -> void:
	## Activa/desactiva el estado de level-up (pausa el juego para elegir mejora).
	if active:
		state = GameState.LEVEL_UP
		get_tree().paused = true
	else:
		state = GameState.PLAYING
		get_tree().paused = false

func end_game() -> void:
	## Termina la partida por muerte del jugador.
	state = GameState.GAME_OVER
	get_tree().paused = true
	game_over.emit()

func register_kill() -> void:
	enemies_killed += 1

# --- Private Methods ---
func _victory() -> void:
	state = GameState.VICTORY
	get_tree().paused = true
	game_over.emit()

func get_time_string() -> String:
	## Devuelve el tiempo transcurrido formateado como MM:SS
	var minutes := int(elapsed_time) / 60
	var seconds := int(elapsed_time) % 60
	return "%02d:%02d" % [minutes, seconds]
