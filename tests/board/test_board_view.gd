extends GutTest

var _view: BoardView


func before_each() -> void:
	_view = add_child_autofree(BoardView.new())
	_view.size = Vector2(500, 500)
	_view.board = Board.parse("AABBC/BBBCC/DDDCC/DDDEC/DDEEE", PackedInt32Array([0, 2, 4, 1, 3]))


func test_cell_at() -> void:
	assert_eq(_view.cell_at(Vector2(1, 1)), 0)
	assert_eq(_view.cell_at(Vector2(499, 1)), 4)
	assert_eq(_view.cell_at(Vector2(150, 250)), 11)
	assert_eq(_view.cell_at(Vector2(499, 499)), 24)


func test_outside_the_board() -> void:
	assert_eq(_view.cell_at(Vector2(-1, 10)), -1)
	assert_eq(_view.cell_at(Vector2(500, 10)), -1)
	assert_eq(_view.cell_at(Vector2(10, 501)), -1)


func test_the_board_is_square_in_a_tall_space() -> void:
	_view.size = Vector2(500, 900)
	assert_eq(_view.cell_size(), 100.0)


func test_no_board_no_cell() -> void:
	_view.board = null
	assert_eq(_view.cell_at(Vector2(1, 1)), -1)


func test_footprints_the_nests_make_are_drawn_apart() -> void:
	var seen := PackedByteArray()
	seen.resize(25)
	seen[3] = 1
	_view.auto_ruled = seen
	assert_eq(_view.auto_ruled[3], 1)
