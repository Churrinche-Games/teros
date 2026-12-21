class_name Picker
extends Control
## A drawn page of round spots that can be tapped, inside a scroll container or not: a press that
## moves is a scroll, not a tap.

signal picked(value: int)

const SLOP := 16.0

var _pressed_at := Vector2.INF


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS


## The value under a point, or null.
func value_at(_point: Vector2) -> Variant:
	return null


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	# Global positions: the content moves under the finger while it scrolls.
	if event.pressed:
		_pressed_at = event.global_position
		return
	var tapped: bool = _pressed_at.distance_to(event.global_position) < SLOP
	_pressed_at = Vector2.INF
	var value: Variant = value_at(event.position)
	if tapped and value != null:
		picked.emit(value)


func _draw_centred(text: String, centre: Vector2, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var at := centre + Vector2(-width / 2.0, font_size * 0.36)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
