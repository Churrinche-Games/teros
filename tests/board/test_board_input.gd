extends GutTest

var _view: BoardView
var _log: Array = []


func before_each() -> void:
	_log = []
	_view = add_child_autofree(BoardView.new())
	_view.size = Vector2(500, 500)
	_view.board = Board.parse("AABBC/BBBCC/DDDCC/DDDEC/DDEEE", PackedInt32Array([0, 2, 4, 1, 3]))
	_view.tapped.connect(func(c: int) -> void: _log.append(["tap", c]))
	_view.stroke_began.connect(func(c: int) -> void: _log.append(["begin", c]))
	_view.stroke_moved.connect(func(c: int) -> void: _log.append(["move", c]))


func _press(at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	_view._gui_input(e)


func _move(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	_view._gui_input(e)


func test_tap() -> void:
	_press(Vector2(150, 50), true)
	_move(Vector2(160, 60))
	_press(Vector2(160, 60), false)
	assert_eq(_log, [["tap", 1]])


func test_a_fast_drag_crosses_every_cell() -> void:
	_press(Vector2(50, 50), true)
	_move(Vector2(450, 50))
	_press(Vector2(450, 50), false)
	assert_eq(_log, [["begin", 0], ["move", 1], ["move", 2], ["move", 3], ["move", 4]])


func test_a_drag_can_leave_and_come_back() -> void:
	_press(Vector2(450, 50), true)
	_move(Vector2(550, 50))
	_move(Vector2(550, 150))
	_move(Vector2(450, 150))
	_press(Vector2(450, 150), false)
	assert_eq(_log, [["begin", 4], ["move", 9]])


func test_a_press_outside_does_nothing() -> void:
	_press(Vector2(550, 50), true)
	_move(Vector2(450, 50))
	_press(Vector2(450, 50), false)
	assert_eq(_log, [])


func test_locked_board_takes_no_input() -> void:
	_view.locked = true
	_press(Vector2(150, 50), true)
	_press(Vector2(150, 50), false)
	assert_eq(_log, [])
