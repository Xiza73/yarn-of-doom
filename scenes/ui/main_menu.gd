class_name MainMenu
extends Control
## Menú principal del juego — Jugar / Salir.

@onready var play_btn: Button = %PlayButton
@onready var quit_btn: Button = %QuitButton

func _ready() -> void:
	GameManager.state = GameManager.GameState.MENU
	get_tree().paused = false
	play_btn.pressed.connect(_on_play)
	quit_btn.pressed.connect(_on_quit)
	play_btn.grab_focus()

func _on_play() -> void:
	get_tree().change_scene_to_file("res://scenes/maps/game.tscn")

func _on_quit() -> void:
	get_tree().quit()
