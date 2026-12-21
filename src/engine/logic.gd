class_name Logic
extends RefCounted
## Solves boards the way a person does, one explained step at a time. It proves that a board needs
## no guessing, grades it by the hardest technique it needs, and gives the game's hints.

const KINDS: Array[StringName] = [&"row", &"column", &"territory"]
const TERRITORY := 2

var _b: Board
var _open: PackedByteArray
## The cells still open in each unit without a nest, rows then columns then territories; empty for
## units that have theirs.
var _units: Array[PackedInt32Array] = []


## The easiest step from here, or null when the board is done or logic can't go on. `ruled_out` has
## a 1 for each cell the player ruled out; what the nests rule out needs no marks.
static func next_step(b: Board, nests: PackedInt32Array, ruled_out: PackedByteArray) -> LogicStep:
	var logic := Logic.new()
	logic._read(b, nests, ruled_out)
	for find: Callable in [logic._one_left, logic._confined, logic._no_room, logic._groups]:
		var step: LogicStep = find.call()
		if step != null:
			return step
	return null


## The hardest technique the board needs, or 0 when logic is not enough.
static func hardest(b: Board) -> int:
	var nests := PackedInt32Array()
	var ruled_out := PackedByteArray()
	ruled_out.resize(b.n * b.n)
	var worst := 0
	while nests.size() < b.n:
		var step := next_step(b, nests, ruled_out)
		if step == null:
			return 0
		worst = maxi(worst, step.technique)
		for cell in step.cells:
			if step.place:
				nests.append(cell)
			else:
				ruled_out[cell] = 1
	return worst


static func grade(technique: int) -> StringName:
	return &"easy" if technique <= 2 else (&"medium" if technique == 3 else &"hard")


func _read(b: Board, nests: PackedInt32Array, ruled_out: PackedByteArray) -> void:
	_b = b
	_open.resize(b.n * b.n)
	for cell in b.n * b.n:
		_open[cell] = 0 if ruled_out[cell] or nests.has(cell) else 1
		for nest in nests:
			if b.sees(nest, cell):
				_open[cell] = 0
	for unit in b.units():
		var cells := PackedInt32Array()
		var has_nest := false
		for cell in unit:
			has_nest = has_nest or nests.has(cell)
			if _open[cell]:
				cells.append(cell)
		_units.append(PackedInt32Array() if has_nest else cells)


## Units in the order hints prefer: territories first, they are the easiest to see.
func _order() -> Array:
	var n := _b.n
	return range(n * 2, n * 3) + range(n * 2)


func _step(
	technique: int, cells: PackedInt32Array, because: PackedInt32Array, unit: int
) -> LogicStep:
	var s := LogicStep.new()
	s.technique = technique
	s.place = technique == 1
	s.cells = cells
	s.because = because
	s.unit = KINDS[unit / _b.n]
	return s


func _one_left() -> LogicStep:
	for u: int in _order():
		if _units[u].size() == 1:
			return _step(1, _units[u], _units[u], u)
	return null


## A territory that fits in one line, or a line inside one territory.
func _confined() -> LogicStep:
	var n := _b.n
	for u: int in _order():
		if _units[u].is_empty():
			continue
		var others := range(n * 2) if u >= n * TERRITORY else range(n * 2, n * 3)
		for other: int in others:
			var rest := _without(_units[other], _units[u])
			if rest.size() > 0 and _units[other].size() - rest.size() == _units[u].size():
				return _step(2, rest, _units[u], u)
	return null


## Cells where a nest would leave a whole unit without room.
func _no_room() -> LogicStep:
	for u: int in _order():
		if _units[u].is_empty():
			continue
		var cells := PackedInt32Array()
		for cell in _b.n * _b.n:
			if _open[cell] and _sees_all(cell, _units[u]):
				cells.append(cell)
		if cells.size() > 0:
			return _step(3, cells, _units[u], u)
	return null


## k territories that share k lines, or k lines that share k territories, smallest k first.
func _groups() -> LogicStep:
	var n := _b.n
	for k in range(2, n / 2 + 1):
		for line_kind in 2:
			var step := _group(k, n * TERRITORY, n * line_kind)
			if step == null:
				step = _group(k, n * line_kind, n * TERRITORY)
			if step != null:
				return step
	return null


## `from` and `to` are where each kind's units start.
func _group(k: int, from: int, to: int) -> LogicStep:
	var n := _b.n
	var reach := PackedInt32Array()
	for i in n:
		var mask := 0
		for cell in _units[from + i]:
			mask |= 1 << _index(cell, to)
		reach.append(mask)
	for subset in 1 << n:
		if _bits(subset) != k:
			continue
		var union := 0
		var complete := true
		for i in n:
			if subset & (1 << i):
				union |= reach[i]
				complete = complete and reach[i] != 0
		if not complete or _bits(union) != k:
			continue
		var because := PackedInt32Array()
		var rest := PackedInt32Array()
		for i in n:
			if subset & (1 << i):
				because.append_array(_units[from + i])
			if union & (1 << i):
				rest.append_array(_units[to + i])
		rest = _without(rest, because)
		if rest.size() > 0:
			return _step(4, rest, because, from)
	return null


func _index(cell: int, kind_start: int) -> int:
	match kind_start / _b.n:
		0:
			return cell / _b.n
		1:
			return cell % _b.n
	return _b.territories[cell]


func _sees_all(cell: int, cells: PackedInt32Array) -> bool:
	for other in cells:
		if not _b.sees(cell, other):
			return false
	return true


static func _without(cells: PackedInt32Array, removed: PackedInt32Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	for cell in cells:
		if not removed.has(cell):
			out.append(cell)
	return out


static func _bits(mask: int) -> int:
	var count := 0
	while mask:
		mask &= mask - 1
		count += 1
	return count
