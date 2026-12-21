extends GutTest

const TRAIL := {5: 8, 6: 17, 7: 25, 8: 30, 9: 25, 10: 15}
const WEEK: Array[int] = [6, 7, 7, 8, 8, 9, 9]

var _library := BoardLibrary.new()
var _all: Array[Board] = []
var _hardest := PackedInt32Array()
var _unique := PackedByteArray()
var _canonical := PackedStringArray()


## Every shipped board is checked once, on all cores.
func before_all() -> void:
	for i in _library.trail_count():
		_all.append(_library.trail(i))
	for day in BoardLibrary.DAYS:
		_all.append(_library.daily(day))
	_hardest.resize(_all.size())
	_unique.resize(_all.size())
	_canonical.resize(_all.size())
	var task := WorkerThreadPool.add_group_task(_inspect, _all.size(), 4, true)
	WorkerThreadPool.wait_for_group_task_completion(task)


func _inspect(i: int) -> void:
	var b := _all[i]
	_hardest[i] = Logic.hardest(b)
	_unique[i] = 1 if Solver.other_solution(b).is_empty() and b.territories_connected() else 0
	_canonical[i] = b.canonical()


func test_trail_sizes() -> void:
	assert_eq(_library.trail_count(), 120)
	var sizes := {}
	var last := 0
	for i in _library.trail_count():
		var n := _library.trail(i).n
		assert_true(n >= last)
		last = n
		sizes[n] = sizes.get(n, 0) + 1
	assert_eq(sizes, TRAIL)


func test_every_board_is_fair() -> void:
	assert_eq(_all.size(), 848)
	assert_eq(_unique.count(1), 848)
	assert_eq(_hardest.count(0), 0)


func test_no_board_is_repeated() -> void:
	var seen := {}
	for text in _canonical:
		seen[text] = true
	assert_eq(seen.size(), 848)


func test_stored_grades_are_right() -> void:
	var wrong := 0
	for i in _all.size():
		var stored := (
			_library.trail_grade(i)
			if i < _library.trail_count()
			else _library.daily_grade(i - _library.trail_count())
		)
		if stored != Logic.grade(_hardest[i]):
			wrong += 1
	assert_eq(wrong, 0)


func test_trail_difficulty_order() -> void:
	assert_eq(_hardest[0], 1, "the first board only needs 'one cell left'")
	assert_eq(_library.trail_grade(105), &"easy", "the first 10x10 is easy")
	for i in range(1, _library.trail_count()):
		if _library.trail_grade(i - 1) == &"hard":
			assert_eq(_library.trail_grade(i), &"easy", "board %d follows a hard one" % i)


func test_daily_week() -> void:
	for day in BoardLibrary.DAYS:
		if _library.daily(day).n != WEEK[day % 7]:
			fail_test("day %d has the wrong size" % day)
		if day % 7 == 6 and _library.daily_grade(day) != &"hard":
			fail_test("Sunday %d is not hard" % day)
	assert_eq(BoardLibrary.DAYS, 728)


func test_day_numbers() -> void:
	assert_eq(BoardLibrary.day_number(2027, 1, 4), 0)
	assert_eq(BoardLibrary.day_number(2027, 3, 1), 56)
	assert_eq(BoardLibrary.day_number(2026, 12, 19), -16)


func test_days_before_and_after_the_list() -> void:
	assert_eq(_library.daily(-16).n, 9, "Saturday 2026-12-19")
	assert_eq(_library.daily(728).text(), _library.daily(0).text())
	assert_eq(_library.daily_grade(-1), &"hard", "a Sunday")


func test_dates_go_back_and_forth() -> void:
	assert_eq(BoardLibrary.date_of(0), {"year": 2027, "month": 1, "day": 4, "weekday": 0})
	assert_eq(BoardLibrary.date_of(-16), {"year": 2026, "month": 12, "day": 19, "weekday": 5})
	for day in range(-800, 1600, 37):
		var d := BoardLibrary.date_of(day)
		assert_eq(BoardLibrary.day_number(d.year, d.month, d.day), day)
