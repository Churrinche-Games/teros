extends "res://tests/screen/screen_test_base.gd"

var _left := false


func _back(app: App) -> void:
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)


func test_back_puts_a_hint_away_then_goes_home_then_asks() -> void:
	_solve_first(1)
	var app := _app()
	app.quit_handler = func() -> void: _left = true
	app.open_trail(1)
	_press(app, "Next step")
	_back(app)
	assert_null(app.play_page().board_view().hint)
	_back(app)
	assert_null(app.play_page())
	_back(app)
	assert_string_contains(_texts(app.sheet()), "Leave Teros?")
	assert_false(_left)
	_press(app.sheet(), "Leave")
	assert_true(_left)


func test_back_on_the_win_sheet_goes_home() -> void:
	var app := _app()
	_solve(app)
	_back(app)
	assert_null(app.sheet())
	assert_null(app.play_page())


func test_back_from_the_calendar_and_from_a_day_opened_there() -> void:
	_solve_first(1)
	var app := _app()
	app.show_calendar()
	app.calendar_page().day_picked.emit(TODAY)
	_back(app)
	assert_not_null(app.calendar_page(), "back to where the day was picked")
	_back(app)
	assert_null(app.calendar_page())


func test_back_closes_a_sheet() -> void:
	_solve_first(1)
	var app := _app()
	app.show_settings()
	_back(app)
	assert_null(app.sheet())
