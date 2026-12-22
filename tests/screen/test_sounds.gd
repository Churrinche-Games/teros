extends "res://tests/screen/screen_test_base.gd"

var _played: Array[StringName] = []


func _listen(app: App) -> void:
	_played = []
	app.sound.played.connect(func(effect: StringName) -> void: _played.append(effect))


func test_every_effect_has_a_file() -> void:
	for effect in App.effects():
		assert_true(ResourceLoader.exists("res://src/sound/%s.wav" % effect), effect)
	assert_true(ResourceLoader.exists("res://src/sound/milonga.ogg"))


func test_steps_take_turns_so_no_two_in_a_row_sound_the_same() -> void:
	var app := _app()
	_listen(app)
	var page := app.play_page()
	for cell in 7:
		page.tap(cell)
	assert_eq(
		_played,
		(
			[&"mark_1", &"mark_2", &"mark_3", &"mark_4", &"mark_5", &"mark_6", &"mark_1"]
			as Array[StringName]
		)
	)


func test_marks_nests_and_the_scream() -> void:
	var app := _app()
	_listen(app)
	var page := app.play_page()
	page.tap(0)
	page.tap(0)
	assert_eq(_played, [&"mark_1", &"nest"] as Array[StringName])
	page.tap(1)
	page.tap(1)
	assert_string_starts_with(_played[-1], "scream_")
	assert_true(page.board_view().is_screaming())


func test_a_wrong_nest_that_breaks_no_rule_stays_quiet() -> void:
	var app := _app()
	_listen(app)
	var page := app.play_page()
	var b := page.state().board
	var wrong := 0 if not b.is_solution_cell(0) else 1
	page.tap(wrong)
	page.tap(wrong)
	assert_eq(_played[-1], &"nest")
	assert_false(page.board_view().is_screaming())


func test_undoing_into_a_clash_does_not_scream() -> void:
	var app := _app()
	var page := app.play_page()
	for cell in [0, 0, 1, 1, 1]:
		page.tap(cell)
	page.board_view().advance(5.0)
	_listen(app)
	page.undo()
	assert_eq(_played, [&"undo"] as Array[StringName])


func test_hatching_chirps_and_then_the_win() -> void:
	var app := _app()
	app.instant_win = false
	_listen(app)
	_solve(app)
	assert_null(app.sheet(), "the sheet waits for the chicks")
	app.play_page().board_view().advance(5.0)
	assert_not_null(app.sheet())
	assert_true(_played.has(&"chirp_1"))
	assert_true(_played.has(&"chirp_5"))
	assert_eq(_played[-1], &"win")


func test_leaving_during_the_hatching_opens_no_sheet() -> void:
	var app := _app()
	app.instant_win = false
	_solve(app)
	app.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_null(app.play_page())
	assert_null(app.sheet())
	assert_true(GameStore.new(PATH).trail_solved(0), "but the win is saved")


func test_switches_and_mute() -> void:
	_solve_first(1)
	var app := _app()
	assert_true(app.sound.music_on and app.sound.effects_on)
	app.toggle_mute()
	assert_false(app.sound.music_on or app.sound.effects_on)
	assert_true(GameStore.new(PATH).settings().muted)
	app.toggle_mute()
	app.show_settings()
	for check: CheckButton in app.sheet().find_children("*", "CheckButton", true, false):
		if check.text == "Music":
			check.button_pressed = false
	assert_false(app.sound.music_on)
	assert_true(app.sound.effects_on)
	assert_false(GameStore.new(PATH).settings().music)
