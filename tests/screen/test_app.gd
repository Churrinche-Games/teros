extends "res://tests/screen/screen_test_base.gd"


func test_after_the_tutorial_the_app_opens_the_first_board() -> void:
	var app := _app()
	assert_not_null(app.play_page())
	assert_eq(app.play_page().state().board.text(), BoardLibrary.new().trail(0).text())


func test_later_launches_open_home() -> void:
	_solve_first(1)
	var app := _app()
	assert_null(app.play_page())
	assert_not_null(_button(app, "Play nest 2"))


func test_solving_opens_the_next_board() -> void:
	var app := _app()
	_solve(app)
	assert_string_contains(_texts(app), "The chicks have hatched!")
	assert_string_contains(_texts(app), "earned a flower")
	_press(app.sheet(), "Next nest")
	assert_null(app.sheet())
	assert_string_contains(_texts(app), "Nest 2")
	assert_true(GameStore.new(PATH).trail_flower(0))


func test_a_solved_board_takes_no_more_moves() -> void:
	var app := _app()
	_solve(app)
	var before := app.play_page().state().nests.duplicate()
	app.play_page().tap(before[0])
	assert_eq(app.play_page().state().nests, before)


func test_progress_survives_a_restart_of_the_app() -> void:
	_solve_first(3)
	var app := _app()
	_press(app, "Play nest 4")
	app.play_page().tap(2)
	var again := _app()
	_press(again, "Play nest 4")
	assert_eq(again.play_page().state().ruled_out[2], 1)


func test_closed_boards_cannot_be_opened() -> void:
	_solve_first(2)
	var app := _app()
	app.open_trail(5)
	assert_null(app.play_page())
	app.open_trail(2)
	assert_not_null(app.play_page())


func test_the_last_board_says_thanks() -> void:
	_solve_first(119)
	var app := _app()
	_press(app, "Play nest 120")
	_solve(app)
	assert_string_contains(_texts(app.sheet()), "last nest in the field")
	assert_null(_button(app.sheet(), "Next nest"))
	_press(app.sheet(), "Back to the field")
	assert_string_contains(_texts(app), "You crossed the whole field")


func test_language_change_keeps_the_board() -> void:
	var app := _app()
	app.play_page().tap(3)
	app.change_language("es")
	assert_eq(app.play_page().state().ruled_out[3], 1)
	assert_string_contains(_texts(app.play_page()), "Próximo paso")


func test_every_text_exists_in_both_languages() -> void:
	var keys := PackedStringArray()
	var file := FileAccess.open("res://src/i18n/strings.csv", FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 3:
			continue
		keys.append(row[0])
		assert_false(row[1].is_empty() or row[2].is_empty(), row[0])
		assert_eq(row[1].count("%"), row[2].count("%"), row[0])
	for why in ["ONLY", "FITS", "ROOM", "GROUP"]:
		for unit in ["ROW", "COLUMN", "TERRITORY"]:
			assert_true(keys.has("HINT_%s_%s" % [why, unit]))


func test_play_build_has_no_support() -> void:
	_solve_first(1)
	var app := _app()
	app.show_settings()
	assert_null(_button(app.sheet(), "Support"))
	assert_not_null(_button(app.sheet(), "More games"))
	var itch := _app(Vector2i(720, 1280), &"itch")
	itch.show_settings()
	assert_not_null(_button(itch.sheet(), "Support"))


func test_more_games_opens_the_sites_page() -> void:
	var app := _app()
	app.show_settings()
	var opened: Array[String] = []
	KitLinks.opener = func(url: String) -> void: opened.append(url)
	_button(app.sheet(), "More games").pressed.emit()
	KitLinks.opener = OS.shell_open
	assert_eq(
		opened,
		(
			["https://churrinche-games.github.io/mas-juegos/?game=teros&store=play&lang=en"]
			as Array[String]
		)
	)
