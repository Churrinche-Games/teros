extends GutTest

const PATH := "user://test_play/store.json"

var _store: GameStore


func before_each() -> void:
	for f in ["", ".tmp", ".broken"]:
		DirAccess.remove_absolute(PATH + f)
	_store = GameStore.new(PATH)


func _again() -> GameStore:
	return GameStore.new(PATH)


func test_trail_starts_at_the_first_board() -> void:
	assert_eq(_store.next_board(), 0)
	assert_false(_store.trail_solved(0))


func test_solving_opens_the_next() -> void:
	_store.solve_trail(0, false)
	assert_eq(_again().next_board(), 1)
	assert_true(_again().trail_solved(0))
	assert_false(_again().trail_flower(0))


func test_a_replay_can_earn_the_flower_and_never_loses_it() -> void:
	_store.solve_trail(0, false)
	_store.solve_trail(0, true)
	assert_true(_again().trail_flower(0))
	_store.solve_trail(0, false)
	assert_true(_again().trail_flower(0))
	assert_eq(_store.next_board(), 1)


func test_progress_is_kept_per_board() -> void:
	_store.save_progress("t3", {"nests": [1]})
	_store.save_progress("d-14", {"nests": [2]})
	assert_eq(int(_again().progress("t3").nests[0]), 1)
	assert_eq(int(_again().progress("d-14").nests[0]), 2)
	_store.clear_progress("t3")
	assert_eq(_again().progress("t3"), {})


func test_streak_counts_back_from_today_or_yesterday() -> void:
	for day in [-3, -2, -1]:
		_store.solve_day(day, false, true)
	assert_eq(_store.streak(-1), 3)
	assert_eq(_store.streak(0), 3, "today is still open")
	assert_eq(_store.streak(1), 0, "a day was missed")
	_store.solve_day(0, false, true)
	assert_eq(_again().streak(0), 4)


func test_late_days_get_a_chick_but_no_streak() -> void:
	_store.solve_day(5, false, true)
	_store.solve_day(6, true, false)
	_store.solve_day(7, false, true)
	assert_eq(_store.streak(7), 1)
	assert_true(_again().day_solved(6))
	assert_true(_again().day_flower(6))


func test_replaying_a_day_late_keeps_the_streak() -> void:
	_store.solve_day(5, false, true)
	_store.solve_day(5, true, false)
	assert_eq(_store.streak(5), 1)


func test_clock_moved_back() -> void:
	_store.solve_day(10, false, true)
	assert_eq(_store.streak(3), 0)
	assert_eq(_store.streak(10), 1)


func test_first_day_is_the_earliest_seen() -> void:
	assert_eq(_store.first_day(-14), -14)
	assert_eq(_again().first_day(3), -14)


func test_settings() -> void:
	assert_eq(_store.settings().language, "")
	_store.set_setting("language", "en")
	assert_eq(_again().settings().language, "en")


func test_nonsense_never_crashes() -> void:
	DirAccess.make_dir_recursive_absolute("user://test_play")
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	(
		file
		. store_string(
			'{"version":1,"data":{"trail":"x","days":[1],"boards":{"t0":7},"settings":3,"first_day":"a"}}'
		)
	)
	file.close()
	var store := _again()
	assert_eq(store.next_board(), 0)
	assert_eq(store.streak(0), 0)
	assert_eq(store.progress("t0"), {})
	assert_eq(store.settings().language, "")
	assert_eq(store.first_day(4), 4)
	store.solve_trail(0, true)
	assert_eq(store.next_board(), 1)


func test_the_tutorial_is_remembered() -> void:
	var store := GameStore.new(PATH)
	assert_false(store.tutorial_done())
	store.set_tutorial_done(true)
	assert_true(GameStore.new(PATH).tutorial_done())
