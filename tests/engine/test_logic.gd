extends GutTest

const NONE: Array[int] = []


func _easy() -> Board:
	return Board.parse("AABBC/BBBCC/DDDCC/DDDEC/DDEEE", PackedInt32Array([0, 2, 4, 1, 3]))


func _no_marks(b: Board) -> PackedByteArray:
	var marks := PackedByteArray()
	marks.resize(b.n * b.n)
	return marks


func test_first_step_of_the_easy_board() -> void:
	var b := _easy()
	var step := Logic.next_step(b, PackedInt32Array(), _no_marks(b))
	# Territory A fits in the first row, so the rest of that row is ruled out.
	assert_eq(step.technique, 2)
	assert_false(step.place)
	assert_eq(step.unit, &"territory")
	assert_eq(step.because, PackedInt32Array([0, 1]))
	assert_eq(step.cells, PackedInt32Array([2, 3, 4]))


func test_one_cell_left_places_a_nest() -> void:
	var b := _easy()
	var marks := _no_marks(b)
	marks[1] = 1
	var step := Logic.next_step(b, PackedInt32Array(), marks)
	assert_eq(step.technique, 1)
	assert_true(step.place)
	assert_eq(step.cells, PackedInt32Array([0]))


func test_nests_rule_out_what_they_see_without_marks() -> void:
	var b := _easy()
	var nests := PackedInt32Array([0])
	var step := Logic.next_step(b, nests, _no_marks(b))
	for cell in step.cells:
		assert_false(b.sees(0, cell))
		assert_ne(cell, 0)


func test_done_board_has_no_step() -> void:
	var b := _easy()
	assert_null(Logic.next_step(b, PackedInt32Array([0, 7, 14, 16, 23]), _no_marks(b)))


func test_steps_never_lie() -> void:
	var rng := Mulberry32.new(11)
	var lies := 0
	var solved := 0
	for i in 40:
		var b := Generator.generate(5 + i % 6, rng)
		var nests := PackedInt32Array()
		var marks := _no_marks(b)
		while true:
			var step := Logic.next_step(b, nests, marks)
			if step == null:
				break
			assert_gt(step.cells.size(), 0)
			for cell in step.cells:
				if step.place != b.is_solution_cell(cell):
					lies += 1
				if step.place:
					nests.append(cell)
				else:
					marks[cell] = 1
		if nests.size() == b.n:
			solved += 1
		assert_eq(Logic.hardest(b) > 0, nests.size() == b.n)
	assert_eq(lies, 0)
	assert_gt(solved, 30)


func test_grades() -> void:
	assert_eq(Logic.grade(1), &"easy")
	assert_eq(Logic.grade(2), &"easy")
	assert_eq(Logic.grade(3), &"medium")
	assert_eq(Logic.grade(4), &"hard")
