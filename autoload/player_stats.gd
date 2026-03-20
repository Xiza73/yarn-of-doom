class_name PlayerStatsClass
extends Node
## Stats actuales del jugador durante una partida.
## Se resetean al iniciar cada partida. Los multiplicadores se aplican
## sobre los valores base del personaje.

# --- Signals ---
signal hp_changed(current_hp: int, max_hp: int)
signal xp_changed(current_xp: int, xp_to_next: int)

# --- Base Stats (se cargan del personaje seleccionado) ---
var max_hp: int = 100
var move_speed: float = 200.0
var damage_mult: float = 1.0     ## Multiplicador de daño (1.0 = 100%)
var area_mult: float = 1.0       ## Multiplicador de área de efecto
var speed_mult: float = 1.0      ## Multiplicador de velocidad de ataque
var recovery: float = 0.0        ## HP regenerado por segundo
var luck: float = 0.0            ## Probabilidad extra de bonus
var magnet_range: float = 64.0   ## Radio de atracción de gemas XP (píxeles)

# --- Current State ---
var current_hp: int = 100
var current_xp: int = 0
var current_level: int = 1
var xp_to_next_level: int = 5

# --- XP Curve ---
## XP necesaria para cada nivel: 5, 10, 15, 25, 35, 50, 65, 85, 100, luego +20
const XP_CURVE: Array[int] = [5, 10, 15, 25, 35, 50, 65, 85, 100]

# --- Recovery Timer ---
var _recovery_timer: float = 0.0
const RECOVERY_INTERVAL := 1.0  ## Cada cuántos segundos se aplica la regeneración

func _process(delta: float) -> void:
	if recovery > 0.0 and current_hp < max_hp:
		_recovery_timer += delta
		if _recovery_timer >= RECOVERY_INTERVAL:
			_recovery_timer -= RECOVERY_INTERVAL
			heal(int(recovery))

# --- Public Methods ---
func reset() -> void:
	## Resetea todos los stats al inicio de una partida.
	current_hp = max_hp
	current_xp = 0
	current_level = 1
	xp_to_next_level = _get_xp_for_level(2)
	damage_mult = 1.0
	area_mult = 1.0
	speed_mult = 1.0
	recovery = 0.0
	luck = 0.0
	magnet_range = 64.0
	_recovery_timer = 0.0
	hp_changed.emit(current_hp, max_hp)
	xp_changed.emit(current_xp, xp_to_next_level)

func take_damage(amount: int) -> void:
	## Aplica daño al jugador y emite señales correspondientes.
	current_hp = maxi(current_hp - amount, 0)
	hp_changed.emit(current_hp, max_hp)
	EventBus.player_damaged.emit(amount)
	if current_hp <= 0:
		EventBus.player_died.emit()

func heal(amount: int) -> void:
	## Cura al jugador sin exceder el máximo de HP.
	current_hp = mini(current_hp + amount, max_hp)
	hp_changed.emit(current_hp, max_hp)

func add_xp(amount: int) -> void:
	## Agrega XP y sube de nivel si corresponde.
	current_xp += amount
	while current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		_level_up()
	xp_changed.emit(current_xp, xp_to_next_level)

# --- Private Methods ---
func _level_up() -> void:
	current_level += 1
	xp_to_next_level = _get_xp_for_level(current_level + 1)
	GameManager.player_level = current_level
	EventBus.player_leveled_up.emit(current_level)

func _get_xp_for_level(level: int) -> int:
	## Devuelve la XP necesaria para alcanzar el nivel indicado.
	var index := level - 2  # Nivel 2 es índice 0 en XP_CURVE
	if index >= 0 and index < XP_CURVE.size():
		return XP_CURVE[index]
	else:
		# Después de nivel 10: base 100 + 20 por cada nivel extra
		return 100 + (index - XP_CURVE.size()) * 20
