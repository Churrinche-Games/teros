extends GutTest


func test_unique_board_has_no_other_solution() -> void:
	var b := Board.parse("AABBC/BBBCC/DDDCC/DDDEC/DDEEE", PackedInt32Array([0, 2, 4, 1, 3]))
	assert_eq(Solver.other_solution(b), PackedInt32Array())


func test_finds_the_other_solution() -> void:
	var b := Board.parse("AABBC/ABBCC/ADDCC/DDDEC/DDEEE", PackedInt32Array([0, 2, 4, 1, 3]))
	assert_eq(Solver.other_solution(b), PackedInt32Array([2, 0, 3, 1, 4]))
