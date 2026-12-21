class_name Board
extends RefCounted
## A field: n x n cells split into n territories, and where the nests go (one per row, column and
## territory, none touching). Cells are numbered row by row.

const LETTERS := "ABCDEFGHIJ"

var n: int
## The territory of each cell, 0 to n - 1.
var territories: PackedInt32Array
## The nest's column in each row.
var solution: PackedInt32Array


static func create(size: int, cells: PackedInt32Array, nests: PackedInt32Array) -> Board:
	var b := Board.new()
	b.n = size
	b.territories = cells
	b.solution = nests
	return b


## Reads rows of letters joined by "/", one letter per territory ("AAB/ABB/CCC").
static func parse(rows: String, nests: PackedInt32Array) -> Board:
	var cells := PackedInt32Array()
	var lines := rows.split("/")
	for line in lines:
		for letter in line:
			cells.append(LETTERS.find(letter))
	return Board.create(lines.size(), cells, nests)


func text() -> String:
	var lines := PackedStringArray()
	for r in n:
		var line := ""
		for c in n:
			line += LETTERS[territories[r * n + c]]
		lines.append(line)
	return "/".join(lines)


## A nest in one of these cells rules out the other.
func sees(a: int, b: int) -> bool:
	if a == b:
		return false
	var rows := absi(a / n - b / n)
	var columns := absi(a % n - b % n)
	return rows == 0 or columns == 0 or (rows == 1 and columns == 1) or same_territory(a, b)


func same_territory(a: int, b: int) -> bool:
	return territories[a] == territories[b]


func is_solution_cell(cell: int) -> bool:
	return solution[cell / n] == cell % n


## The rows, then the columns, then the territories: n of each.
func units() -> Array[PackedInt32Array]:
	var out: Array[PackedInt32Array] = []
	for i in n * 3:
		out.append(PackedInt32Array())
	for cell in n * n:
		out[cell / n].append(cell)
		out[n + cell % n].append(cell)
		out[n * 2 + territories[cell]].append(cell)
	return out


## The cells above, below, left and right.
func neighbours(cell: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	if cell >= n:
		out.append(cell - n)
	if cell < n * (n - 1):
		out.append(cell + n)
	if cell % n > 0:
		out.append(cell - 1)
	if cell % n < n - 1:
		out.append(cell + 1)
	return out


func territory_connected(territory: int) -> bool:
	var start := territories.find(territory)
	if start < 0:
		return false
	var seen := {start: true}
	var queue: Array[int] = [start]
	while queue:
		for next in neighbours(queue.pop_back()):
			if territories[next] == territory and not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen.size() == territories.count(territory)


func territories_connected() -> bool:
	for t in n:
		if not territory_connected(t):
			return false
	return true


## The same text for every rotation, mirror image and relabelling of a board.
func canonical() -> String:
	var best := ""
	for turn in 8:
		var labels := {}
		var out := ""
		for r in n:
			for c in n:
				var y := n - 1 - r if turn & 1 else r
				var x := n - 1 - c if turn & 2 else c
				var t := territories[x * n + y] if turn & 4 else territories[y * n + x]
				if not labels.has(t):
					labels[t] = LETTERS[labels.size()]
				out += labels[t]
		if best == "" or out < best:
			best = out
	return best
