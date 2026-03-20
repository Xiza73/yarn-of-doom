class_name PauseScreen
extends CanvasLayer
## Pantalla de pausa — se muestra al presionar ESC/P.

@onready var overlay: ColorRect = %PauseOverlay
@onready var resume_btn: Button = %ResumeButton
@onready var menu_btn: Button = %PauseMenuButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	GameManager.game_paused.connect(_on_game_paused)
	resume_btn.pressed.connect(_on_resume)
	menu_btn.pressed.connect(_on_menu)

func _on_game_paused(is_paused: bool) -> void:
	visible = is_paused
	if is_paused:
		resume_btn.grab_focus()

func _on_resume() -> void:
	GameManager.toggle_pause()

func _on_menu() -> void:
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
