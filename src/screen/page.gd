class_name Page
extends VBoxContainer
## One screenful: a header (Back, a title, Settings) over whatever the page adds.

signal back_pressed
signal settings_pressed

const GAP := 14
const HEADER_H := 80.0
## Buttons are at least 48 dp tall.
const BUTTON_H := 96.0

var _title: Label


func _init() -> void:
	add_theme_constant_override("separation", GAP)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Called with the room the page is about to get, before it gets it.
func fit(_room: Vector2) -> void:
	pass


## Takes a share of the height nothing else needs.
func _add_spacer() -> void:
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(spacer)


func _add_header(title: String, with_back: bool) -> void:
	var row := _add_row(HEADER_H)
	if with_back:
		var back := _new_button("", back_pressed.emit)
		back.icon = preload("res://src/screen/back.svg")
		back.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		back.custom_minimum_size = Vector2(88, HEADER_H)
		row.add_child(back)
	_title = _new_label(title, 44)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.clip_text = true
	row.add_child(_title)
	row.add_child(_new_button(tr("SETTINGS_TITLE"), settings_pressed.emit))


func _add_row(height: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, height)
	row.add_theme_constant_override("separation", GAP)
	add_child(row)
	return row


static func _new_label(text: String, font_size := 30) -> Label:
	var label := Label.new()
	label.text = text
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	return label


## Buttons never take keyboard focus: the keys belong to the board.
static func _new_button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(on_press)
	return b
