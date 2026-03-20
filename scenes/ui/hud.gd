class_name HUD
extends CanvasLayer
## HUD del juego — muestra HP, XP, timer, nivel y armas equipadas.
## Se actualiza vía signals de PlayerStats y GameManager.
##
## Estructura de nodos:
##   HUD (CanvasLayer)
##   ├── TopBar (HBoxContainer)           — barra superior
##   │   ├── HPBar (TextureProgressBar)   — vida arriba-izquierda
##   │   ├── Spacer (Control)
##   │   ├── TimerLabel (Label)           — timer arriba-centro
##   │   └── LevelLabel (Label)           — nivel junto al timer
##   ├── XPBar (TextureProgressBar)       — barra XP completa, delgada
##   └── WeaponsBar (HBoxContainer)       — iconos de armas abajo-izquierda

# --- Onready ---
@onready var hp_bar: ProgressBar = %HPBar
@onready var hp_label: Label = %HPLabel
@onready var xp_bar: ProgressBar = %XPBar
@onready var timer_label: Label = %TimerLabel
@onready var level_label: Label = %LevelLabel
@onready var kill_label: Label = %KillLabel

# --- Godot Callbacks ---
func _ready() -> void:
	# Conectar signals
	PlayerStats.hp_changed.connect(_on_hp_changed)
	PlayerStats.xp_changed.connect(_on_xp_changed)
	GameManager.time_updated.connect(_on_time_updated)
	EventBus.player_leveled_up.connect(_on_player_leveled_up)
	EventBus.enemy_died.connect(_on_enemy_died)
	# Inicializar valores
	_on_hp_changed(PlayerStats.current_hp, PlayerStats.max_hp)
	_on_xp_changed(PlayerStats.current_xp, PlayerStats.xp_to_next_level)
	_on_time_updated(0.0)
	_update_level(PlayerStats.current_level)
	_update_kills()

# --- Signal Callbacks ---
func _on_hp_changed(current: int, maximum: int) -> void:
	hp_bar.max_value = maximum
	hp_bar.value = current
	hp_label.text = "%d/%d" % [current, maximum]
	# Cambiar color según HP restante
	var ratio := float(current) / float(maximum)
	if ratio <= 0.25:
		hp_bar.modulate = Color(1, 0.3, 0.3)  # Rojo
	elif ratio <= 0.5:
		hp_bar.modulate = Color(1, 0.8, 0.3)  # Naranja
	else:
		hp_bar.modulate = Color(0.3, 1, 0.4)  # Verde

func _on_xp_changed(current: int, xp_to_next: int) -> void:
	xp_bar.max_value = xp_to_next
	xp_bar.value = current

func _on_time_updated(elapsed: float) -> void:
	timer_label.text = GameManager.get_time_string()

func _on_player_leveled_up(new_level: int) -> void:
	_update_level(new_level)

func _on_enemy_died(_pos: Vector2) -> void:
	_update_kills()

# --- Helpers ---
func _update_level(lv: int) -> void:
	level_label.text = "Nv. %d" % lv

func _update_kills() -> void:
	kill_label.text = "%d" % GameManager.enemies_killed
