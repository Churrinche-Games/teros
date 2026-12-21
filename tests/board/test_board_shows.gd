extends GutTest
## The board's two shows: the teros' scream and the hatching.

var _view: BoardView
var _chirps: Array = []
var _hatched := 0


func before_each() -> void:
	_chirps = []
	_hatched = 0
	_view = add_child_autofree(BoardView.new())
	_view.size = Vector2(500, 500)
	_view.board = Board.parse("AABBC/BBBCC/DDDCC/DDDEC/DDEEE", PackedInt32Array([0, 2, 4, 1, 3]))
	_view.nests = PackedInt32Array([0, 7, 14, 16, 23])
	_view.set_process(false)
	_view.chirped.connect(func(i: int) -> void: _chirps.append(i))
	_view.hatched.connect(func() -> void: _hatched += 1)


func test_the_scream_ends() -> void:
	_view.scream(PackedInt32Array([0, 7]))
	assert_true(_view.is_screaming())
	_view.advance(BoardView.SCREAM_TIME + 0.01)
	assert_false(_view.is_screaming())


func test_every_egg_hatches_in_turn_within_two_and_a_half_seconds() -> void:
	_view.hatch()
	var time := 0.0
	while _hatched == 0 and time < 5.0:
		_view.advance(0.05)
		time += 0.05
	assert_lt(time, 2.5)
	assert_eq(_chirps, [0, 1, 2, 3, 4])
	_view.advance(1.0)
	assert_eq(_hatched, 1, "once")


func test_the_biggest_board_hatches_in_time_too() -> void:
	assert_lt(BoardView.hatch_length(10), 2.5)


func test_a_tap_skips_the_hatching() -> void:
	_view.locked = true
	_view.hatch()
	_view.advance(0.1)
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = Vector2(50, 50)
	_view._gui_input(press)
	assert_eq(_hatched, 1)


func test_every_bird_has_both_pictures() -> void:
	for id: StringName in [&"tero-calm", &"tero-scream", &"chick", &"flower"]:
		assert_not_null(Birds.texture(id, true))
		assert_not_null(Birds.texture(id, false))
