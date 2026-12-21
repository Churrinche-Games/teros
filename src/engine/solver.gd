class_name Solver
extends RefCounted
## Searches for solutions row by row, to prove that a board has only one.

var _b: Board
var _nests := PackedInt32Array()


## A solution different from the board's own, as a column per row; empty when there is none.
static func other_solution(b: Board) -> PackedInt32Array:
	var s := Solver.new()
	s._b = b
	return s._nests if s._search(0, 0, 0) else PackedInt32Array()


func _search(row: int, columns: int, used: int) -> bool:
	var n := _b.n
	if row == n:
		return _nests != _b.solution
	for c in n:
		var territory := 1 << _b.territories[row * n + c]
		if columns & (1 << c) or used & territory:
			continue
		if row > 0 and absi(c - _nests[row - 1]) < 2:
			continue
		_nests.append(c)
		if _search(row + 1, columns | (1 << c), used | territory):
			return true
		_nests.remove_at(row)
	return false
