class_name PlayPage
extends Page
## A board being played: the board, a line of text (the hint) and the tools.

## After every move.
signal changed
signal solved
## The chicks are out: time for the win sheet.
signal celebrated
signal sounded(effect: StringName)
signal restart_pressed

## The step in the grass has this many recordings, mark_1 to mark_6, so it never sounds like a machine.
const STEP_TAKES := 6
const COUNT_H := 42.0
const TEXT_H := 156.0
## Everything but the board, gaps included.
const CHROME := HEADER_H + COUNT_H + TEXT_H + BUTTON_H + GAP * 6

var _state: PlayState
## The first boards' hints are free next steps.
var _free_hints := false
var _board: BoardView
var _count: Label
var _text: Label
var _undo: Button
var _hint: Button
var _steps := 0


func setup(state: PlayState, title: String, free_hints: bool) -> void:
	_state = state
	_free_hints = free_hints
	_add_header(title, true)
	_add_spacer()
	_count = _new_label("")
	_count.custom_minimum_size = Vector2(0, COUNT_H)
	add_child(_count)
	_board = BoardView.new()
	_board.board = state.board
	_board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_board.tapped.connect(tap)
	_board.stroke_began.connect(_stroke.bind(true))
	_board.stroke_moved.connect(_stroke.bind(false))
	_board.chirped.connect(func(i: int) -> void: sounded.emit(StringName("chirp_%d" % (i + 1))))
	_board.hatched.connect(celebrated.emit)
	add_child(_board)
	# A plain Control keeps the text's height from pushing the page: before its first layout, a
	# wrapping label asks for a line per word.
	var text_box := Control.new()
	text_box.custom_minimum_size = Vector2(0, TEXT_H)
	add_child(text_box)
	_text = _new_label("", 28)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	text_box.add_child(_text)
	_add_spacer()
	var tools := _add_row(BUTTON_H)
	_undo = _new_button(tr("UNDO"), undo)
	_hint = _new_button(tr("HINT"), press_hint)
	for b: Button in [_undo, _hint, _new_button(tr("RESTART"), restart_pressed.emit)]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tools.add_child(b)
	_board.locked = state.is_solved()
	_refresh()


## The board is square and as large as fits.
func fit(room: Vector2) -> void:
	var side := maxf(0.0, minf(room.x, room.y - CHROME))
	_board.custom_minimum_size = Vector2(side, side)


func state() -> PlayState:
	return _state


func board_view() -> BoardView:
	return _board


func tap(cell: int) -> void:
	if _board.locked:
		return
	_state.tap(cell)
	if _state.nests.has(cell):
		_placed(cell)
	else:
		_sound_step()
	_moved()


func undo() -> void:
	if not _board.locked and _state.undo():
		sounded.emit(&"undo")
		_moved()


## Hatches the eggs of a solved board; `at_once` skips the show.
func celebrate(at_once: bool) -> void:
	_board.hatch()
	if at_once:
		_board.finish_hatching()


## In turns rather than at random: never the same twice in a row, and the store clip stays the same.
func _sound_step() -> void:
	sounded.emit(StringName("mark_%d" % (_steps % STEP_TAKES + 1)))
	_steps += 1


## A nest that breaks a rule with others makes all their teros scream. A wrong nest that breaks no
## rule sounds like any other: nothing here looks at the solution.
func _placed(cell: int) -> void:
	var upset := PackedInt32Array()
	for nest in _state.nests:
		if _state.board.sees(nest, cell):
			upset.append(nest)
	if upset.is_empty():
		sounded.emit(&"nest")
		return
	upset.append(cell)
	_board.scream(upset)
	sounded.emit(StringName("scream_%d" % (cell % 3 + 1)))


func restart() -> void:
	_state.restart()
	_board.locked = false
	_moved()


## The first press explains the next step, the second takes it.
func press_hint() -> void:
	if _board.locked:
		return
	if _board.hint:
		var placed := _board.hint.kind == &"place"
		_state.apply(_board.hint)
		if placed:
			sounded.emit(&"nest")
		else:
			_sound_step()
		_moved()
		return
	_board.hint = _state.hint(not _free_hints)
	sounded.emit(&"hint")
	_refresh()
	changed.emit()


## True if there was a hint to put away.
func close_hint() -> bool:
	if _board.hint == null:
		return false
	_board.hint = null
	_refresh()
	return true


func key(code: Key) -> void:
	var n := _state.board.n
	var arrows := {
		KEY_LEFT: Vector2i.LEFT,
		KEY_RIGHT: Vector2i.RIGHT,
		KEY_UP: Vector2i.UP,
		KEY_DOWN: Vector2i.DOWN
	}
	if arrows.has(code):
		# The first arrow only shows where the cursor is.
		if _board.cursor < 0:
			_board.cursor = 0
			return
		var at: Vector2i = Vector2i(_board.cursor % n, _board.cursor / n) + arrows[code]
		at = at.clamp(Vector2i.ZERO, Vector2i(n - 1, n - 1))
		_board.cursor = at.y * n + at.x
		return
	match code:
		KEY_SPACE, KEY_ENTER:
			if _board.cursor >= 0:
				tap(_board.cursor)
		KEY_U:
			undo()
		KEY_H:
			press_hint()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return
	if event.keycode == KEY_Z and event.is_command_or_control_pressed():
		undo()
	else:
		key(event.keycode)


func _stroke(cell: int, begins: bool) -> void:
	var before := _state.ruled_out[cell]
	if begins:
		_state.stroke_begin(cell)
	else:
		_state.stroke_to(cell)
	if _state.ruled_out[cell] != before:
		_sound_step()
	_moved()


func _moved() -> void:
	_board.hint = null
	_refresh()
	var done := _state.is_solved()
	_board.locked = done
	changed.emit()
	if done:
		solved.emit()


func _refresh() -> void:
	_board.nests = _state.nests.duplicate()
	_board.ruled_out = _state.ruled_out.duplicate()
	_board.auto_ruled = _state.seen()
	_board.clashes = _state.clashes()
	_count.text = tr("NESTS_COUNT") % [_state.nests.size(), _state.board.n]
	_undo.disabled = not _state.can_undo()
	if _board.hint:
		_hint.text = tr("HINT_APPLY")
	else:
		_hint.text = tr("NEXT_STEP" if _free_hints else "HINT")
	_text.text = tr(_board.hint.text_key) if _board.hint else ""
