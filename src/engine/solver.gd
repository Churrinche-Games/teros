class_name Solver
extends RefCounted
## Searches for solutions row by row, to prove that a board has only one.

var _n: int
var _solution: PackedInt32Array
## The territory of each cell, as a bit.
var _bits := PackedInt32Array()
## The territories that end at or above each row: without a nest by then, there is no solution.
var _due := PackedInt32Array()
var _nests := PackedInt32Array()


## A solution different from the board's own, as a column per row; empty when there is none.
static func other_solution(b: Board) -> PackedInt32Array:
	var s := Solver.new()
	s._read(b)
	return s._nests if s._search(0, 0, 0, -2) else PackedInt32Array()


func _read(b: Board) -> void:
	_n = b.n
	_solution = b.solution
	_nests.resize(_n)
	for territory in b.territories:
		_bits.append(1 << territory)
	var below := 0
	_due.resize(_n)
	for row in range(_n - 1, -1, -1):
		_due[row] = ((1 << _n) - 1) & ~below
		for column in _n:
			below |= _bits[row * _n + column]


func _search(row: int, columns: int, used: int, last: int) -> bool:
	if row == _n:
		return _nests != _solution
	var start := row * _n
	var due := _due[row]
	for c in _n:
		var territory := _bits[start + c]
		if columns & (1 << c) or used & territory or (c - last < 2 and last - c < 2):
			continue
		if due & ~(used | territory):
			continue
		_nests[row] = c
		if _search(row + 1, columns | (1 << c), used | territory, c):
			return true
	return false
