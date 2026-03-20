class_name ScreenShake
extends Node
## Componente de screen shake que se adjunta a una Camera2D.
## Usa ruido para un temblor orgánico, no aleatorio puro.

# --- Variables ---
var _camera: Camera2D
var _shake_strength: float = 0.0
var _shake_decay: float = 5.0  ## Qué tan rápido se detiene el temblor

func _ready() -> void:
	# Buscar la cámara del jugador
	await get_tree().process_frame
	var player := get_tree().get_first_node_in_group("player")
	if player:
		for child in player.get_children():
			if child is Camera2D:
				_camera = child
				break
	# Escuchar eventos de daño
	EventBus.player_damaged.connect(_on_player_damaged)

func _process(delta: float) -> void:
	if not _camera or _shake_strength <= 0.01:
		if _camera:
			_camera.offset = Vector2.ZERO
		return
	# Temblor con valores aleatorios
	_camera.offset = Vector2(
		randf_range(-_shake_strength, _shake_strength),
		randf_range(-_shake_strength, _shake_strength)
	)
	_shake_strength = lerpf(_shake_strength, 0.0, _shake_decay * delta)

func shake(strength: float = 4.0, decay: float = 5.0) -> void:
	## Inicia un screen shake. strength = intensidad en píxeles.
	_shake_strength = strength
	_shake_decay = decay

func _on_player_damaged(amount: int) -> void:
	# Shake proporcional al daño (mínimo 3, máximo 8)
	var intensity := clampf(float(amount) / 10.0 * 4.0, 3.0, 8.0)
	shake(intensity)
