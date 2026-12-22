extends GutTest

var _s: PlayState


func before_each() -> void:
	_s = PlayState.start(
		Board.parse("AABBC/BBBCC/DDDCC/DDDEC/DDEEE", PackedInt32Array([0, 2, 4, 1, 3]))
	)


func test_tap_cycles() -> void:
	_s.tap(7)
	assert_eq(_s.ruled_out[7], 1)
	_s.tap(7)
	assert_eq(_s.ruled_out[7], 0)
	assert_true(_s.nests.has(7))
	_s.tap(7)
	assert_false(_s.nests.has(7))
	assert_eq(_s.ruled_out[7], 0)


func test_stroke_rules_out_empty_cells_only_and_is_one_undo() -> void:
	_nest(2)
	_s.stroke_begin(0)
	for cell in [1, 2, 3]:
		_s.stroke_to(cell)
	assert_eq(_marks(), [0, 1, 3])
	assert_true(_s.nests.has(2))
	_s.undo()
	assert_eq(_marks(), [])
	assert_true(_s.nests.has(2))


func test_stroke_from_a_ruled_out_cell_clears() -> void:
	_s.stroke_begin(0)
	_s.stroke_to(1)
	_s.stroke_begin(0)
	_s.stroke_to(1)
	_s.stroke_to(2)
	assert_eq(_marks(), [])


func test_stroke_from_a_nest_does_nothing() -> void:
	_nest(2)
	_s.stroke_begin(2)
	_s.stroke_to(3)
	assert_eq(_marks(), [])


func test_undo_to_the_start() -> void:
	assert_false(_s.undo())
	_nest(4)
	assert_true(_s.undo())
	assert_true(_s.undo())
	assert_false(_s.undo())
	assert_true(_s.is_empty())


func test_clashes() -> void:
	_nest(0)
	assert_eq(_s.clashes().size(), 0)
	_nest(6)
	assert_eq(Array(_s.clashes()), [0, 6], "touching")
	_nest(23)
	assert_eq(Array(_s.clashes()), [0, 6])


func test_solved_without_marks() -> void:
	for cell in [0, 7, 14, 16]:
		_nest(cell)
	assert_false(_s.is_solved())
	_nest(23)
	assert_true(_s.is_solved())


func test_all_nests_with_a_clash_is_not_solved() -> void:
	for cell in [0, 7, 14, 16, 22]:
		_nest(cell)
	assert_false(_s.is_solved())


func test_restart() -> void:
	_nest(0)
	_s.hints_used = true
	_s.restart()
	assert_true(_s.is_empty())
	assert_false(_s.hints_used)
	assert_false(_s.undo())


func test_hints_solve_the_board() -> void:
	for i in 100:
		if _s.is_solved():
			break
		var h := _s.hint()
		assert_ne(h.kind, &"mistake")
		_s.apply(h)
	assert_true(_s.is_solved())
	assert_true(_s.hints_used)


func test_looking_at_a_hint_uses_it() -> void:
	_s.hint()
	assert_true(_s.hints_used)


func test_hint_points_to_a_wrong_nest_first() -> void:
	_nest(1)
	var h := _s.hint()
	assert_eq(h.kind, &"mistake")
	assert_eq(Array(h.cells), [1])
	_s.apply(h)
	assert_false(_s.nests.has(1))


func test_hint_points_to_a_ruled_out_solution_cell() -> void:
	_s.tap(0)
	var h := _s.hint()
	assert_eq(h.kind, &"mistake")
	_s.apply(h)
	assert_eq(_s.ruled_out[0], 0)


func test_solved_board_has_no_hint() -> void:
	for cell in [0, 7, 14, 16, 23]:
		_nest(cell)
	assert_null(_s.hint())


func test_save_and_load() -> void:
	_nest(0)
	_s.tap(9)
	_s.hints_used = true
	var json: Dictionary = JSON.parse_string(JSON.stringify(_s.to_dict()))
	var back := PlayState.from_dict(_s.board, json)
	assert_eq(Array(back.nests), [0])
	assert_eq(Array(back.ruled_out), Array(_s.ruled_out))
	assert_true(back.hints_used)


func test_nonsense_opens_an_empty_board() -> void:
	for bad: Dictionary in [
		{},
		{"nests": [99], "ruled_out": [], "hints": false},
		{"nests": [-1], "ruled_out": [], "hints": false},
		{"nests": "x", "ruled_out": 3, "hints": 1},
		{"nests": [[]], "ruled_out": [{}], "hints": null},
	]:
		assert_true(PlayState.from_dict(_s.board, bad).is_empty())


func _nest(cell: int) -> void:
	while not _s.nests.has(cell):
		_s.tap(cell)


func _marks() -> Array:
	return range(25).filter(func(c: int) -> bool: return _s.ruled_out[c] == 1)


func test_a_nest_rules_out_what_it_sees() -> void:
	_nest(0)
	var seen := _s.seen()
	for cell in [1, 2, 3, 4, 5, 10, 15, 20, 6]:
		assert_eq(seen[cell], 1, "cell %d" % cell)
	for cell in [0, 7, 12, 24]:
		assert_eq(seen[cell], 0, "cell %d" % cell)
	assert_eq(_s.ruled_out.count(1), 0, "nothing is stored")


func test_a_tap_on_a_seen_cell_places_a_nest_at_once() -> void:
	_nest(0)
	_s.tap(1)
	assert_true(_s.nests.has(1))
	_s.tap(1)
	assert_false(_s.nests.has(1))
	assert_eq(_s.ruled_out[1], 0)


func test_a_free_hint_keeps_the_flower() -> void:
	assert_not_null(_s.hint(false))
	assert_false(_s.hints_used)
