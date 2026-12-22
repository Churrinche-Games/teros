class_name PlayState
extends RefCounted
## A board being played: the nests, the ruled-out cells, undo and hints.

var board: Board
var nests := PackedInt32Array()
## 1 for each ruled-out cell.
var ruled_out := PackedByteArray()
var hints_used := false

## [nests, ruled_out] before each move.
var _history: Array[Array] = []
## What the stroke under way does: 1 rules out, 0 clears, -1 nothing.
var _stroke := -1


static func start(b: Board) -> PlayState:
	var s := PlayState.new()
	s.board = b
	s.ruled_out.resize(b.n * b.n)
	return s


## Empty, then ruled out, then a nest, then empty again. A cell a nest already rules out goes
## straight to a nest.
func tap(cell: int) -> void:
	_remember()
	if nests.has(cell):
		nests.remove_at(nests.find(cell))
	elif ruled_out[cell] or seen()[cell]:
		ruled_out[cell] = 0
		nests.append(cell)
	else:
		ruled_out[cell] = 1


## A drag: from an empty cell it rules out empty cells, from a ruled-out one it clears them. The
## whole drag is one undo.
func stroke_begin(cell: int) -> void:
	_stroke = -1
	if nests.has(cell):
		return
	_remember()
	_stroke = 0 if ruled_out[cell] else 1
	stroke_to(cell)


func stroke_to(cell: int) -> void:
	if _stroke >= 0 and not nests.has(cell):
		ruled_out[cell] = _stroke


## 1 for each cell a nest rules out: its row, column, territory and the cells around it. Worked out
## from the nests each time, never saved.
func seen() -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(board.n * board.n)
	for nest in nests:
		for cell in out.size():
			if cell != nest and board.sees(nest, cell):
				out[cell] = 1
	for nest in nests:
		out[nest] = 0
	return out


func undo() -> bool:
	if _history.is_empty():
		return false
	var last: Array = _history.pop_back()
	nests = last[0]
	ruled_out = last[1]
	_stroke = -1
	return true


func can_undo() -> bool:
	return not _history.is_empty()


func restart() -> void:
	nests = PackedInt32Array()
	ruled_out.fill(0)
	hints_used = false
	_history.clear()
	_stroke = -1


func is_empty() -> bool:
	return nests.is_empty() and ruled_out.count(1) == 0


## The nests that break a rule with another nest, in board order.
func clashes() -> PackedInt32Array:
	var out := PackedInt32Array()
	for a in nests:
		for b in nests:
			if board.sees(a, b):
				out.append(a)
				break
	out.sort()
	return out


func is_solved() -> bool:
	return nests.size() == board.n and clashes().is_empty()


## The next thing a person could work out; a mistake comes first. Null once solved. A free hint
## (the next steps of the first boards) keeps the flower.
func hint(costs := true) -> Hint:
	if is_solved():
		return null
	if costs:
		hints_used = true
	for cell in nests:
		if not board.is_solution_cell(cell):
			return Hint.mistake(cell, true)
	for cell in ruled_out.size():
		if ruled_out[cell] and board.is_solution_cell(cell):
			return Hint.mistake(cell, false)
	var step := Logic.next_step(board, nests, ruled_out)
	return Hint.from_step(step) if step else null


func apply(h: Hint) -> void:
	_remember()
	for cell in h.cells:
		match h.kind:
			&"place":
				ruled_out[cell] = 0
				nests.append(cell)
			&"rule_out":
				ruled_out[cell] = 1
			&"mistake":
				ruled_out[cell] = 0
				if nests.has(cell):
					nests.remove_at(nests.find(cell))


func to_dict() -> Dictionary:
	var marks: Array[int] = []
	for cell in ruled_out.size():
		if ruled_out[cell]:
			marks.append(cell)
	return {"nests": Array(nests), "ruled_out": marks, "hints": hints_used}


## Undo history is not kept. Anything that makes no sense gives an empty board.
static func from_dict(b: Board, data: Dictionary) -> PlayState:
	var s := PlayState.start(b)
	var saved_nests: Variant = _cells(data.get("nests"), b)
	var marks: Variant = _cells(data.get("ruled_out"), b)
	if saved_nests == null or marks == null:
		return s
	s.nests = saved_nests
	for cell: int in marks:
		if not s.nests.has(cell):
			s.ruled_out[cell] = 1
	s.hints_used = data.get("hints") is bool and data.hints
	return s


## The cells of a saved list without repeats, or null if it isn't a list of cells of the board.
static func _cells(list: Variant, b: Board) -> Variant:
	if not list is Array:
		return null
	var out := PackedInt32Array()
	for item: Variant in list:
		if not (item is int or item is float) or item < 0 or item >= b.n * b.n:
			return null
		if not out.has(int(item)):
			out.append(int(item))
	return out


func _remember() -> void:
	_history.append([nests.duplicate(), ruled_out.duplicate()])
