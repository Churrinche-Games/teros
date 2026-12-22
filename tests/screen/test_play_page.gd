extends "res://tests/screen/screen_test_base.gd"


func _ninth() -> App:
	_solve_first(8)
	var app := _app()
	app.open_trail(8)
	return app


func test_hint_shows_then_applies() -> void:
	var app := _ninth()
	_press(app, "Hint")
	assert_not_null(app.play_page().board_view().hint)
	assert_eq(app.play_page().state().ruled_out.count(1) + app.play_page().state().nests.size(), 0)
	_press(app, "Do it")
	assert_null(app.play_page().board_view().hint)
	assert_gt(app.play_page().state().ruled_out.count(1) + app.play_page().state().nests.size(), 0)


func test_a_tap_puts_the_hint_away() -> void:
	var app := _ninth()
	_press(app, "Hint")
	app.play_page().tap(3)
	assert_null(app.play_page().board_view().hint)
	assert_not_null(_button(app, "Hint"))


func test_hints_alone_solve_a_board_without_a_flower() -> void:
	var app := _ninth()
	for i in 60:
		if app.sheet():
			break
		app.play_page().press_hint()
	assert_not_null(app.sheet())
	assert_false(GameStore.new(PATH).trail_flower(8))
	assert_true(GameStore.new(PATH).trail_solved(8))


func test_restart_asks_first() -> void:
	var app := _app()
	app.play_page().tap(3)
	_press(app, "Restart")
	assert_eq(app.play_page().state().ruled_out[3], 1)
	_press(app.sheet(), "Restart")
	assert_true(app.play_page().state().is_empty())


func test_undo_button() -> void:
	var app := _app()
	assert_true(_button(app, "Undo").disabled)
	app.play_page().tap(3)
	_press(app, "Undo")
	assert_true(app.play_page().state().is_empty())


func test_keyboard() -> void:
	var page := _app().play_page()
	page.key(KEY_RIGHT)
	page.key(KEY_DOWN)
	page.key(KEY_RIGHT)
	assert_eq(page.board_view().cursor, 6)
	page.key(KEY_SPACE)
	assert_eq(page.state().ruled_out[6], 1)
	page.key(KEY_U)
	assert_eq(page.state().ruled_out[6], 0)


func test_restart_and_settings_wait_for_the_chicks() -> void:
	var app := _app()
	app.instant_win = false
	_solve(app)
	_press(app, "Restart")
	assert_null(app.sheet())
	app.show_settings()
	assert_null(app.sheet())
	app.play_page().board_view().finish_hatching()
	assert_string_contains(_texts(app.sheet()), "The chicks have hatched!")


func test_the_board_shows_what_the_nests_rule_out() -> void:
	var app := _app()
	var play := app.play_page()
	var cell := play.state().board.solution[0]
	play.tap(cell)
	play.tap(cell)
	assert_eq(play.board_view().auto_ruled, play.state().seen())
	assert_eq(play.board_view().auto_ruled[cell + play.state().board.n], 1)
