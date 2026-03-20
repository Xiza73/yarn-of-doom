class_name DamageNumber
extends Node2D
## Número de daño flotante que aparece al golpear enemigos o al recibir daño.
## Se crea dinámicamente y se autodestruye.

var amount: int = 0
var color: Color = Color.WHITE
var _label: Label

func _ready() -> void:
	# Crear el Label
	_label = Label.new()
	_label.text = str(amount)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 10)
	_label.add_theme_color_override("font_color", color)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 2)
	_label.position = Vector2(-16, -8)
	add_child(_label)

	# Animación: sube y se desvanece
	var tween := create_tween()
	# Pequeño scatter horizontal aleatorio
	var offset_x := randf_range(-8.0, 8.0)
	tween.tween_property(self, "position", position + Vector2(offset_x, -24), 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tween.parallel().tween_property(self, "scale", Vector2.ONE * 0.6, 0.6).set_delay(0.3)
	tween.tween_callback(queue_free)

## Crea y agrega un DamageNumber a la escena.
static func spawn(parent: Node, pos: Vector2, dmg: int, dmg_color: Color = Color.WHITE) -> void:
	var dn := DamageNumber.new()
	dn.amount = dmg
	dn.color = dmg_color
	dn.global_position = pos
	parent.add_child(dn)
