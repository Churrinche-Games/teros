extends "res://tests/screen/screen_test_base.gd"
## Presses sent through the viewport, as the engine does it.


func _mouse(app: App, at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	e.pressed = down
	e.position = at
	e.global_position = at
	app.get_viewport().push_input(e, true)


func _drag(app: App, to: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = to
	e.global_position = to
	app.get_viewport().push_input(e, true)


func _cell(app: App, cell: int) -> Vector2:
	var view := app.play_page().board_view()
	var n := app.play_page().state().board.n
	return (
		view.global_position + (Vector2(cell % n, cell / n) + Vector2(0.5, 0.5)) * view.cell_size()
	)


func test_tap_and_drag_on_the_board() -> void:
	var app := _app()
	await wait_process_frames(3)
	_mouse(app, _cell(app, 6), true)
	_mouse(app, _cell(app, 6), false)
	assert_eq(app.play_page().state().ruled_out[6], 1)
	_mouse(app, _cell(app, 10), true)
	_drag(app, _cell(app, 14))
	_mouse(app, _cell(app, 14), false)
	assert_eq(app.play_page().state().ruled_out.count(1), 6)


func test_pick_a_board_on_the_trail() -> void:
	_solve_first(3)
	var app := _app()
	await wait_process_frames(4)
	var trail: TrailView = app.page().find_children("*", "TrailView", true, false)[0]
	_mouse(app, trail.global_position + trail.spot(1), true)
	_mouse(app, trail.global_position + trail.spot(1), false)
	assert_not_null(app.play_page())
	assert_string_contains(_texts(app), "Nest 2")


func test_pick_a_day_in_the_calendar() -> void:
	_solve_first(1)
	var app := _app()
	app.show_calendar()
	await wait_process_frames(3)
	var month: MonthView = app.page().find_children("*", "MonthView", true, false)[0]
	var at := month.global_position + month._cell(TODAY).get_center()
	_mouse(app, at, true)
	_mouse(app, at, false)
	assert_not_null(app.play_page())
