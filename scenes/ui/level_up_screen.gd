class_name LevelUpScreen
extends CanvasLayer
## Pantalla de selección de mejora al subir de nivel.
## Pausa el juego y muestra 3 opciones aleatorias:
## - Arma nueva (si no se tienen todas)
## - Mejora de arma existente (si no está al máximo)
##
## Estructura:
##   LevelUpScreen (CanvasLayer)
##   ├── Overlay (ColorRect semitransparente)
##   └── Panel (VBoxContainer)
##       ├── Title (Label)
##       └── OptionsContainer (VBoxContainer)
##           ├── OptionButton1
##           ├── OptionButton2
##           └── OptionButton3

# --- Constants ---
## Todas las armas del juego (se agregan aquí las escenas)
const ALL_WEAPONS: Array[String] = [
	"res://scenes/weapons/claw_attack.tscn",
	"res://scenes/weapons/hairball_attack.tscn",
	"res://scenes/weapons/sonic_purr.tscn",
	"res://scenes/weapons/yarn_orbit.tscn",
]

## Nombres y descripciones por nivel de cada arma
const WEAPON_INFO := {
	"Zarpazo": {
		"desc": "Zarpazo melee alrededor del gato",
		"levels": ["", "+30% daño", "+1 golpe extra", "+30% área"]
	},
	"Bola de Pelo": {
		"desc": "Dispara al enemigo más cercano",
		"levels": ["", "+30% daño", "+1 proyectil", "+1 proyectil, +30% velocidad"]
	},
	"Ronroneo Sónico": {
		"desc": "Onda expansiva circular",
		"levels": ["", "+40% radio", "+25% daño, empuje", "+40% radio, -20% cooldown"]
	},
	"Ovillo Destructor": {
		"desc": "Ovillos que orbitan al gato",
		"levels": ["", "+1 ovillo", "+30% daño, +20% radio", "+1 ovillo, +20% velocidad"]
	},
}

const NEW_WEAPON_WEIGHT := 0.3   ## Probabilidad relativa de ofrecer arma nueva
const UPGRADE_WEIGHT := 0.7      ## Probabilidad relativa de ofrecer mejora

# --- Variables ---
var _options: Array[Dictionary] = []  ## Opciones generadas para esta pantalla

# --- Onready ---
@onready var overlay: ColorRect = %Overlay
@onready var panel: PanelContainer = %Panel
@onready var title_label: Label = %TitleLabel
@onready var options_container: VBoxContainer = %OptionsContainer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	EventBus.player_leveled_up.connect(_on_player_leveled_up)

func _on_player_leveled_up(_new_level: int) -> void:
	_show_level_up()

func _show_level_up() -> void:
	## Genera las opciones y muestra la pantalla.
	GameManager.set_level_up_state(true)
	_generate_options()
	if _options.is_empty():
		# No hay opciones disponibles (todo al máximo) — saltar
		GameManager.set_level_up_state(false)
		return
	_build_option_buttons()
	visible = true
	# Animación de entrada
	panel.scale = Vector2(0.8, 0.8)
	panel.modulate.a = 0.0
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.2).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(panel, "modulate:a", 1.0, 0.2)

func _generate_options() -> void:
	## Genera hasta 3 opciones únicas (arma nueva o mejora).
	_options.clear()
	var player_node: Player = get_tree().get_first_node_in_group("player")
	if not player_node:
		return

	# Obtener armas actuales del jugador
	var current_weapons: Array[WeaponBase] = []
	for child in player_node.weapons_container.get_children():
		if child is WeaponBase:
			current_weapons.append(child)

	var current_weapon_names: Array[String] = []
	for w in current_weapons:
		current_weapon_names.append(w.weapon_name)

	# Pool de posibles opciones
	var pool: Array[Dictionary] = []

	# Opción: arma nueva (si no se tienen todas)
	for weapon_path in ALL_WEAPONS:
		var temp: Node = load(weapon_path).instantiate()
		var wname: String = temp.weapon_name
		temp.queue_free()
		if wname not in current_weapon_names:
			pool.append({
				"type": "new",
				"weapon_name": wname,
				"scene_path": weapon_path,
				"weight": NEW_WEAPON_WEIGHT,
			})

	# Opción: mejora de arma existente (si no está al máximo)
	for w in current_weapons:
		if w.level < w.max_level:
			pool.append({
				"type": "upgrade",
				"weapon_name": w.weapon_name,
				"weapon_ref": w,
				"next_level": w.level + 1,
				"weight": UPGRADE_WEIGHT,
			})

	# Seleccionar 3 opciones aleatorias sin repetir
	pool.shuffle()
	# Ponderar: más probabilidad de mejoras
	pool.sort_custom(func(a, b): return a.weight > b.weight)
	for i in range(mini(3, pool.size())):
		_options.append(pool[i])

func _build_option_buttons() -> void:
	## Crea los botones de opción en la UI.
	# Limpiar opciones anteriores
	for child in options_container.get_children():
		child.queue_free()

	for i in range(_options.size()):
		var opt: Dictionary = _options[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(400, 60)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.process_mode = Node.PROCESS_MODE_ALWAYS

		if opt.type == "new":
			btn.text = "  NUEVO: %s\n  %s" % [
				opt.weapon_name,
				_get_weapon_desc(opt.weapon_name)
			]
		else:
			var lvl: int = opt.next_level
			btn.text = "  %s  Nv.%d → Nv.%d\n  %s" % [
				opt.weapon_name,
				lvl - 1,
				lvl,
				_get_level_desc(opt.weapon_name, lvl)
			]

		var idx := i  # Captura para el closure
		btn.pressed.connect(func(): _select_option(idx))
		options_container.add_child(btn)

func _select_option(index: int) -> void:
	## Aplica la opción seleccionada.
	if index < 0 or index >= _options.size():
		return

	var opt: Dictionary = _options[index]
	var player_node: Player = get_tree().get_first_node_in_group("player")
	if not player_node:
		return

	if opt.type == "new":
		# Agregar arma nueva
		var weapon_scene := load(opt.scene_path) as PackedScene
		var weapon := weapon_scene.instantiate()
		player_node.weapons_container.add_child(weapon)
		EventBus.weapon_added.emit(opt.weapon_name)
	else:
		# Mejorar arma existente
		var w: WeaponBase = opt.weapon_ref
		if is_instance_valid(w):
			w.level_up()
			EventBus.weapon_upgraded.emit(w.weapon_name, w.level)

	# Cerrar pantalla y reanudar juego
	visible = false
	GameManager.set_level_up_state(false)

# --- Helpers ---
func _get_weapon_desc(wname: String) -> String:
	if wname in WEAPON_INFO:
		return WEAPON_INFO[wname].desc
	return ""

func _get_level_desc(wname: String, lvl: int) -> String:
	if wname in WEAPON_INFO:
		var levels_arr: Array = WEAPON_INFO[wname].levels
		if lvl > 0 and lvl < levels_arr.size():
			return levels_arr[lvl]
	return ""
