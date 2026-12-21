class_name Page
extends VBoxContainer
## One screenful: a header (Back, a title, Settings) over whatever the page adds.

signal back_pressed
signal settings_pressed
signal mute_pressed

const GAP := 14
const HEADER_H := 80.0
## Buttons are at least 48 dp tall.
const BUTTON_H := 96.0

const SOUND_ON := preload("res://src/screen/sound-on.svg")
const SOUND_OFF := preload("res://src/screen/sound-off.svg")

var _title: Label
var _mute: Button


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
		row.add_child(_new_icon_button(preload("res://src/screen/back.svg"), back_pressed.emit))
	_title = _new_label(title, 44)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.clip_text = true
	row.add_child(_title)
	_mute = _new_icon_button(SOUND_ON, mute_pressed.emit)
	row.add_child(_mute)
	var settings := _new_icon_button(
		preload("res://src/screen/settings.svg"), settings_pressed.emit
	)
	settings.tooltip_text = tr("SETTINGS_TITLE")
	row.add_child(settings)


func show_muted(muted: bool) -> void:
	_mute.icon = SOUND_OFF if muted else SOUND_ON
	_mute.tooltip_text = tr("SOUND_UNMUTE" if muted else "SOUND_MUTE")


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


static func _new_icon_button(icon: Texture2D, on_press: Callable) -> Button:
	var b := _new_button("", on_press)
	b.icon = icon
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(HEADER_H, HEADER_H)
	return b
