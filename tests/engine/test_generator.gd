extends GutTest


func test_boards_are_valid_and_unique_at_every_size() -> void:
	var rng := Mulberry32.new(7)
	for n in range(5, 11):
		for i in 5:
			var b := Generator.generate(n, rng)
			assert_eq(b.n, n)
			assert_true(b.territories_connected())
			assert_true(_solution_is_valid(b))
			assert_eq(Solver.other_solution(b), PackedInt32Array())
			assert_true(_one_cell_territories(b) <= 1)


func test_same_seed_same_board() -> void:
	var a := Generator.generate(8, Mulberry32.new(42))
	var b := Generator.generate(8, Mulberry32.new(42))
	var other := Generator.generate(8, Mulberry32.new(43))
	assert_eq(a.text(), b.text())
	assert_ne(a.text(), other.text())


func _solution_is_valid(b: Board) -> bool:
	for r in b.n:
		for s in r:
			if b.sees(r * b.n + b.solution[r], s * b.n + b.solution[s]):
				return false
	return b.solution.size() == b.n


func _one_cell_territories(b: Board) -> int:
	var count := 0
	for t in b.n:
		if b.territories.count(t) == 1:
			count += 1
	return count
