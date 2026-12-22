extends GutTest

var _lesson: Lesson


func before_each() -> void:
	_lesson = Lesson.tutorial()


## Does what the current step asks, the way a player would.
func _obey() -> void:
	var step := _lesson.step()
	match step.kind:
		&"show":
			_lesson.next()
		&"place", &"clash":
			while _lesson.step() == step:
				assert_ne(_lesson.tap(step.cells[0]), &"ignored")
		&"rule_out":
			for cell in step.cells:
				_lesson.tap(cell)


func test_following_the_steps_solves_the_board() -> void:
	for i in 40:
		if _lesson.step().kind == &"done":
			break
		_obey()
	assert_eq(_lesson.step().kind, &"done")
	assert_true(_lesson.state.is_solved())


func test_the_scripted_steps_are_true() -> void:
	var b := _lesson.board
	for i in 40:
		var step := _lesson.step()
		if step.kind == &"done":
			break
		assert_true(tr(step.text_key) != step.text_key or step.text_key.begins_with("HINT_"))
		match step.kind:
			&"place":
				assert_true(b.is_solution_cell(step.cells[0]), step.text_key)
			&"rule_out":
				for cell in step.cells:
					assert_false(b.is_solution_cell(cell), step.text_key)
			&"clash":
				var sees := false
				for nest in _lesson.state.nests:
					sees = sees or b.sees(nest, step.cells[0])
				assert_true(sees, "the clash really clashes")
		_obey()


func test_it_starts_with_the_one_cell_territory() -> void:
	while _lesson.step().kind == &"show":
		_lesson.next()
	var cell: int = _lesson.step().cells[0]
	assert_eq(_lesson.board.territories.count(_lesson.board.territories[cell]), 1)


func test_cells_outside_the_step_take_no_taps() -> void:
	while _lesson.step().kind == &"show":
		_lesson.next()
	var target: int = _lesson.step().cells[0]
	var other := (target + 7) % 25
	assert_eq(_lesson.tap(other), &"ignored")
	assert_true(_lesson.state.is_empty())
	assert_false(_lesson.stroke_begin(other))


func test_the_clash_screams_and_is_taken_back() -> void:
	while _lesson.step().kind != &"clash":
		_obey()
	var cell: int = _lesson.step().cells[0]
	var result := _lesson.tap(cell)
	while result == &"ok" and not _lesson.state.nests.has(cell):
		result = _lesson.tap(cell)
	assert_eq(result, &"clash")
	assert_false(_lesson.state.nests.has(cell))
	assert_eq(_lesson.step().kind, &"show")


func test_a_show_step_needs_continue() -> void:
	assert_eq(_lesson.step().kind, &"show")
	assert_eq(_lesson.tap(0), &"ignored")
