class_name Generator
extends RefCounted
## Makes boards with one solution: places the nests, grows a territory around each, then, while
## another solution exists, hands one of its cells to a neighbouring territory.

const REPAIRS := 60


static func generate(n: int, rng: Mulberry32) -> Board:
	while true:
		var b := _grow(n, _place(n, rng), rng)
		if _repair(b, rng) and _one_cell_territories(b) <= 1:
			return b
	return null


static func _place(n: int, rng: Mulberry32) -> PackedInt32Array:
	while true:
		var out := PackedInt32Array()
		for r in n:
			var free: Array[int] = []
			for c in n:
				if not out.has(c) and (r == 0 or absi(c - out[r - 1]) > 1):
					free.append(c)
			if free.is_empty():
				break
			out.append(free[_pick(free.size(), rng)])
		if out.size() == n:
			return out
	return PackedInt32Array()


static func _grow(n: int, nests: PackedInt32Array, rng: Mulberry32) -> Board:
	var cells := PackedInt32Array()
	cells.resize(n * n)
	cells.fill(-1)
	# Uneven appetites give territories of different sizes.
	var appetite := PackedFloat64Array()
	for r in n:
		cells[r * n + nests[r]] = r
		appetite.append(rng.next_float() ** 2 + 0.05)
	var b := Board.create(n, cells, nests)
	for i in n * n - n:
		var options: Array[Vector2i] = []
		var total := 0.0
		for cell in n * n:
			if b.territories[cell] >= 0:
				continue
			for next in b.neighbours(cell):
				if b.territories[next] >= 0:
					options.append(Vector2i(cell, b.territories[next]))
					total += appetite[b.territories[next]]
		var aim := rng.next_float() * total
		var chosen := options[-1]
		for option in options:
			aim -= appetite[option.y]
			if aim <= 0.0:
				chosen = option
				break
		b.territories[chosen.x] = chosen.y
	return b


static func _repair(b: Board, rng: Mulberry32) -> bool:
	for i in REPAIRS:
		var other := Solver.other_solution(b)
		if other.is_empty():
			return true
		if not _break_solution(b, other, rng):
			return false
	return false


static func _break_solution(b: Board, other: PackedInt32Array, rng: Mulberry32) -> bool:
	var options: Array[Vector2i] = []
	for r in b.n:
		if other[r] == b.solution[r]:
			continue
		var cell := r * b.n + other[r]
		for next in b.neighbours(cell):
			if not b.same_territory(cell, next):
				options.append(Vector2i(cell, b.territories[next]))
	for option: Vector2i in Mulberry32.shuffle(options, rng):
		var old := b.territories[option.x]
		b.territories[option.x] = option.y
		if b.territory_connected(old):
			return true
		b.territories[option.x] = old
	return false


static func _one_cell_territories(b: Board) -> int:
	var count := 0
	for t in b.n:
		if b.territories.count(t) == 1:
			count += 1
	return count


static func _pick(size: int, rng: Mulberry32) -> int:
	return int(rng.next_float() * size)
