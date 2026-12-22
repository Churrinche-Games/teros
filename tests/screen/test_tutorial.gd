extends "res://tests/screen/screen_test_base.gd"


func _fresh() -> App:
	GameStore.new(PATH).set_tutorial_done(false)
	return _app()


func _finish(page: TutorialPage) -> void:
	for i in 60:
		var step := page.lesson().step()
		match step.kind:
			&"done":
				return
			&"show":
				page.press_continue()
			&"place", &"clash":
				page.tap(step.cells[0])
			&"rule_out":
				for cell in step.cells:
					page.tap(cell)


func test_the_first_launch_opens_the_tutorial() -> void:
	var app := _fresh()
	assert_not_null(app.tutorial_page())
	assert_string_contains(_texts(app), "territories")


func test_skip_goes_to_the_first_board_and_is_remembered() -> void:
	var app := _fresh()
	_press(app, "Skip")
	assert_not_null(app.play_page())
	assert_true(GameStore.new(PATH).tutorial_done())
	assert_null(_app().tutorial_page())


func test_finishing_hatches_then_leads_to_the_first_board() -> void:
	var app := _fresh()
	_finish(app.tutorial_page())
	assert_string_contains(_texts(app.sheet()), "You know how to play")
	_press(app.sheet(), "Play nest 1")
	assert_not_null(app.play_page())
	assert_true(GameStore.new(PATH).tutorial_done())


func test_a_tap_outside_the_step_does_nothing() -> void:
	var app := _fresh()
	var page := app.tutorial_page()
	while page.lesson().step().kind == &"show":
		page.press_continue()
	var target: int = page.lesson().step().cells[0]
	page.tap((target + 7) % 25)
	assert_true(page.lesson().state.is_empty())
	assert_string_contains(_texts(page), "Not here")


func test_how_to_play_opens_it_again_and_back_goes_home() -> void:
	_solve_first(2)
	var app := _app()
	app.show_settings()
	_press(app.sheet(), "How to play")
	assert_not_null(app.tutorial_page())
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_null(app.tutorial_page())
	assert_null(app.play_page())


func test_the_first_boards_give_free_next_steps() -> void:
	var app := _app()
	assert_not_null(_button(app, "Next step"))
	for i in 60:
		if app.sheet():
			break
		app.play_page().press_hint()
	assert_true(GameStore.new(PATH).trail_flower(0), "next steps keep the flower")


func test_board_nine_has_the_normal_hint() -> void:
	_solve_first(8)
	var app := _app()
	app.open_trail(8)
	assert_not_null(_button(app, "Hint"))
	assert_null(_button(app, "Next step"))
