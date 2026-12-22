class_name Lesson
extends RefCounted
## The tutorial: a small board taught step by step. A few steps are written out, then the logic
## solver leads the rest. Each step is a Hint whose kind says what it waits for:
## show (Continue), place (a nest on its cell), clash (a nest that breaks a rule, taken back),
## rule_out (footprints on its cells) and done.

const BOARD := "AAAAA/AAABA/CAADA/CAADD/EEEDD"
const SOLUTION: Array[int] = [1, 3, 0, 4, 2]

var board: Board
var state: PlayState

var _script: Array[Hint] = []
var _current: Hint


static func tutorial() -> Lesson:
	var lesson := Lesson.new()
	lesson.board = Board.parse(BOARD, PackedInt32Array(SOLUTION))
	lesson.state = PlayState.start(lesson.board)
	lesson._write()
	lesson._advance()
	return lesson


func step() -> Hint:
	return _current


## Continue, on a show step.
func next() -> void:
	if _current.kind == &"show":
		_script.pop_front()
		_advance()


## What a tap did: ignored (not this step's cell), ok, or clash (the teros screamed and the nest
## was taken back).
func tap(cell: int) -> StringName:
	if not _takes(cell):
		return &"ignored"
	state.tap(cell)
	if _current.kind == &"clash" and state.nests.has(cell):
		state.undo()
		_script.pop_front()
		_advance()
		return &"clash"
	_check()
	return &"ok"


## A drag only rules out, and only on the step's cells.
func stroke_begin(cell: int) -> bool:
	if _current.kind != &"rule_out" or not _takes(cell):
		return false
	state.stroke_begin(cell)
	_check()
	return true


func stroke_to(cell: int) -> void:
	if _current.kind == &"rule_out" and _takes(cell):
		state.stroke_to(cell)
		_check()


func _takes(cell: int) -> bool:
	match _current.kind:
		&"place", &"clash":
			return _current.cells[0] == cell
		&"rule_out":
			return _current.cells.has(cell) and not state.ruled_out[cell]
	return false


## Moves on once the step is done.
func _check() -> void:
	var done := true
	for cell in _current.cells:
		if _current.kind == &"place":
			done = done and state.nests.has(cell)
		else:
			done = done and state.ruled_out[cell] == 1
	if done:
		if not _script.is_empty():
			_script.pop_front()
		_advance()


func _advance() -> void:
	if not _script.is_empty():
		_current = _script[0]
	elif state.is_solved():
		_current = _make(&"done", [], "TUTORIAL_DONE")
	else:
		_current = Hint.from_step(Logic.next_step(board, state.nests, state.ruled_out))


func _write() -> void:
	var seen := PackedInt32Array()
	for cell in board.n * board.n:
		if board.sees(8, cell):
			seen.append(cell)
	_script = [
		_make(&"show", [], "TUTORIAL_FIELD"),
		_make(&"show", [], "TUTORIAL_RULES"),
		_make(&"place", [8], "TUTORIAL_FIRST"),
		_make(&"show", [], "TUTORIAL_SEEN", seen + PackedInt32Array([8])),
		_make(&"clash", [6], "TUTORIAL_TRY"),
		_make(&"show", [], "TUTORIAL_SCREAM"),
		_make(&"rule_out", [0, 20], "TUTORIAL_FITS", [10, 15]),
		_make(&"place", [1], "TUTORIAL_ONLY", [1, 2, 3, 4]),
	]


static func _make(kind: StringName, cells: Array, key: String, because: Array = []) -> Hint:
	var h := Hint.new()
	h.kind = kind
	h.cells = PackedInt32Array(cells)
	h.because = PackedInt32Array(because)
	h.text_key = key
	return h
