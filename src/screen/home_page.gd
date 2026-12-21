class_name HomePage
extends Page
## Today's board on top, the trail, and one big button for the next board.

signal today_pressed
signal calendar_pressed
signal board_picked(index: int)

var _trail: TrailView
var _scroll: ScrollContainer
var _next: int


func setup(store: GameStore, today: int, today_size: int, count: int) -> void:
	_add_header(tr("TITLE"), false)
	_add_today(store, today, today_size)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_trail = TrailView.new()
	_trail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trail.setup(store, count)
	_trail.picked.connect(board_picked.emit)
	_scroll.add_child(_trail)
	_next = mini(store.next_board(), count - 1)
	if store.next_board() < count:
		var play := _new_button(tr("NEXT_NEST") % (_next + 1), board_picked.emit.bind(_next))
		play.custom_minimum_size = Vector2(0, BUTTON_H)
		add_child(play)
	else:
		var done := _new_label(tr("TRAIL_DONE"))
		done.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		done.custom_minimum_size = Vector2(0, BUTTON_H)
		add_child(done)
	_show_next.call_deferred()


func _add_today(store: GameStore, today: int, today_size: int) -> void:
	var card := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#e3d2ba")
	box.set_corner_radius_all(20)
	box.set_content_margin_all(20)
	card.add_theme_stylebox_override("panel", box)
	add_child(card)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 8)
	card.add_child(lines)
	var top := HBoxContainer.new()
	lines.add_child(top)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	top.add_child(words)
	var tero := TextureRect.new()
	tero.texture = Birds.texture(&"tero-calm", false)
	tero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tero.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tero.custom_minimum_size = Vector2(160, 156)
	tero.flip_h = true
	top.add_child(tero)
	words.add_child(_new_label(tr("TODAY_TITLE"), 36))
	var size_text := "%d×%d" % [today_size, today_size]
	words.add_child(_new_label("%s  ·  %s" % [Dates.long(self, today), size_text], 26))
	var streak := _new_label(Dates.streak(self, store.streak(today)), 26)
	words.add_child(streak)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	lines.add_child(row)
	var key := "PLAY"
	if not store.progress(App.day_id(today)).is_empty():
		key = "KEEP_PLAYING"
	elif store.day_solved(today):
		key = "PLAY_AGAIN"
	for button: Button in [
		_new_button(tr(key), today_pressed.emit),
		_new_button(tr("CALENDAR"), calendar_pressed.emit),
	]:
		button.custom_minimum_size = Vector2(0, BUTTON_H)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(button)


func _show_next() -> void:
	if is_inside_tree():
		await get_tree().process_frame
		_scroll.scroll_vertical = int(_trail.spot(_next).y - _scroll.size.y / 2.0)
