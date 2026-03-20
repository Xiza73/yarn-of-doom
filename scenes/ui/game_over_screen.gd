class_name GameOverScreen
extends CanvasLayer
## Pantalla de fin de partida — muestra stats y opciones de reintentar.
## Se activa con la señal GameManager.game_over.

@onready var overlay: ColorRect = %Overlay
@onready var panel: VBoxContainer = %Panel
@onready var title_label: Label = %TitleLabel
@onready var time_label: Label = %TimeLabel
@onready var kills_label: Label = %KillsLabel
@onready var level_label: Label = %FinalLevelLabel
@onready var retry_btn: Button = %RetryButton
@onready var menu_btn: Button = %MenuButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	GameManager.game_over.connect(_on_game_over)
	retry_btn.pressed.connect(_on_retry)
	menu_btn.pressed.connect(_on_menu)

func _on_game_over() -> void:
	# Determinar si fue victoria o derrota
	if GameManager.state == GameManager.GameState.VICTORY:
		title_label.text = "¡Sobreviviste!"
		title_label.modulate = Color(1, 0.9, 0.3)
	else:
		title_label.text = "¡Has caído!"
		title_label.modulate = Color(1, 0.4, 0.4)

	time_label.text = "Tiempo: %s" % GameManager.get_time_string()
	kills_label.text = "Enemigos: %d" % GameManager.enemies_killed
	level_label.text = "Nivel: %d" % PlayerStats.current_level

	visible = true
	# Animación de entrada
	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(panel, "modulate:a", 1.0, 0.4)

func _on_retry() -> void:
	visible = false
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu() -> void:
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
