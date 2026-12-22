class_name TutorialPage
extends Page
## The tutorial: the lesson's board, what to do now, Continue and Skip. Only the cells of the step
## under way take taps.

signal skipped
## The chicks are out: time for the finish sheet.
signal finished
signal sounded(effect: StringName)

const TEXT_H := 230.0
## Everything but the board, gaps included.
const CHROME := HEADER_H + TEXT_H + BUTTON_H + GAP * 5

## Tests and screenshots skip the hatching.
var instant := false

var _lesson: Lesson
var _board: BoardView
var _text: Label
var _continue: Button
## The "not here" nudge, until the next good tap.
var _nudge := false
var _steps := 0


func setup(lesson: Lesson) -> void:
	_lesson = lesson
	_add_header(tr("HOW_TO_PLAY"), true)
	_add_spacer()
	_board = BoardView.new()
	_board.board = lesson.board
	_board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_board.tapped.connect(tap)
	_board.stroke_began.connect(_stroke.bind(true))
	_board.stroke_moved.connect(_stroke.bind(false))
	_board.chirped.connect(func(i: int) -> void: sounded.emit(StringName("chirp_%d" % (i + 1))))
	_board.hatched.connect(finished.emit)
	add_child(_board)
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
	var skip := _new_button(tr("SKIP"), skipped.emit)
	_continue = _new_button(tr("CONTINUE"), press_continue)
	_make_main(_continue)
	for b: Button in [skip, _continue]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tools.add_child(b)
	_refresh()


## Fills the button with the accent colour. Disabled, it keeps the plain look.
static func _make_main(b: Button) -> void:
	var fill := StyleBoxFlat.new()
	fill.bg_color = App.PALETTE.accent
	fill.set_corner_radius_all(16)
	for style: String in ["normal", "hover"]:
		b.add_theme_stylebox_override(style, fill)
	for color: String in ["font_color", "font_hover_color"]:
		b.add_theme_color_override(color, App.PALETTE.paper)


func fit(room: Vector2) -> void:
	var side := maxf(0.0, minf(room.x, room.y - CHROME))
	_board.custom_minimum_size = Vector2(side, side)


func lesson() -> Lesson:
	return _lesson


func board_view() -> BoardView:
	return _board


func text_label() -> Label:
	return _text


func press_continue() -> void:
	_lesson.next()
	_refresh()


func tap(cell: int) -> void:
	if _board.locked:
		return
	var had_nest := _lesson.state.nests.has(cell)
	match _lesson.tap(cell):
		&"ignored":
			# While reading there is no right cell to point at.
			_nudge = _lesson.step().kind != &"show"
		&"clash":
			_nudge = false
			var upset := PackedInt32Array([cell])
			for nest in _lesson.state.nests:
				if _lesson.board.sees(nest, cell):
					upset.append(nest)
			_board.scream(upset)
			sounded.emit(StringName("scream_%d" % (cell % 3 + 1)))
		_:
			_nudge = false
			if _lesson.state.nests.has(cell) and not had_nest:
				sounded.emit(&"nest")
			else:
				_step_sound()
	_refresh()


func _stroke(cell: int, begins: bool) -> void:
	var before := _lesson.state.ruled_out[cell]
	if begins:
		if not _lesson.stroke_begin(cell):
			return
	else:
		_lesson.stroke_to(cell)
	if _lesson.state.ruled_out[cell] != before:
		_nudge = false
		_step_sound()
	_refresh()


func _step_sound() -> void:
	sounded.emit(StringName("mark_%d" % (_steps % PlayPage.STEP_TAKES + 1)))
	_steps += 1


func _refresh() -> void:
	var s := _lesson.state
	var step := _lesson.step()
	_board.nests = s.nests.duplicate()
	_board.ruled_out = s.ruled_out.duplicate()
	_board.auto_ruled = s.seen()
	var lit := not (step.cells.is_empty() and step.because.is_empty())
	_board.hint = step if lit else null
	_continue.disabled = step.kind != &"show"
	_text.text = tr(step.text_key)
	if _nudge:
		_text.text += "\n" + tr("NOT_HERE")
	if step.kind == &"done" and not _board.locked:
		_board.locked = true
		_board.hatch()
		if instant:
			_board.finish_hatching()
