class_name GameStore
extends RefCounted
## Everything Teros keeps between sessions, in one versioned file: the boards solved, the ones half
## done, and the settings. Trail boards and days are looked up by their number as text.

const VERSION := 1
const SOLVED := 1
## Solved without hints.
const FLOWER := 2
## A daily board solved on its own day.
const ON_TIME := 4
const NEVER := 1 << 30
const DEFAULT_SETTINGS := {
	"language": "", "music": true, "effects": true, "muted": false, "tutorial": false
}

var _store: SaveStore
var _trail: Dictionary
var _days: Dictionary
var _boards: Dictionary
var _settings: Dictionary
var _first_day := NEVER


func _init(path: String = "user://teros.json") -> void:
	_store = SaveStore.new(path, VERSION)
	var data := _store.load_data({})
	_trail = _flags(data.get("trail"))
	_days = _flags(data.get("days"))
	_boards = data.boards if data.get("boards") is Dictionary else {}
	_settings = DEFAULT_SETTINGS.duplicate()
	var saved: Variant = data.get("settings")
	for key: String in DEFAULT_SETTINGS:
		if saved is Dictionary and typeof(saved.get(key)) == typeof(DEFAULT_SETTINGS[key]):
			_settings[key] = saved[key]
	if _is_number(data.get("first_day")):
		_first_day = int(data.first_day)


# --- the trail ------------------------------------------------------------------------------------


## The first board not solved yet (one past the last when all are).
func next_board() -> int:
	var i := 0
	while trail_solved(i):
		i += 1
	return i


func trail_solved(index: int) -> bool:
	return _has(_trail, index, SOLVED)


func trail_flower(index: int) -> bool:
	return _has(_trail, index, FLOWER)


func solve_trail(index: int, flower: bool) -> void:
	_add(_trail, index, SOLVED | (FLOWER if flower else 0))


# --- the days -------------------------------------------------------------------------------------


func day_solved(day: int) -> bool:
	return _has(_days, day, SOLVED)


func day_flower(day: int) -> bool:
	return _has(_days, day, FLOWER)


func solve_day(day: int, flower: bool, on_time: bool) -> void:
	_add(_days, day, SOLVED | (FLOWER if flower else 0) | (ON_TIME if on_time else 0))


## Days in a row solved on their own day, up to today; today still open doesn't break it.
func streak(today: int) -> int:
	var day := today if _has(_days, today, ON_TIME) else today - 1
	var count := 0
	while _has(_days, day, ON_TIME):
		count += 1
		day -= 1
	return count


## The first day the game was opened: the calendar starts there.
func first_day(today: int) -> int:
	if today < _first_day:
		_first_day = today
		_save()
	return _first_day


# --- half-done boards and settings ----------------------------------------------------------------


func progress(id: String) -> Dictionary:
	return _boards[id] if _boards.get(id) is Dictionary else {}


func save_progress(id: String, data: Dictionary) -> void:
	_boards[id] = data
	_save()


func clear_progress(id: String) -> void:
	if _boards.erase(id):
		_save()


func tutorial_done() -> bool:
	return _settings.tutorial


func set_tutorial_done(done: bool) -> void:
	set_setting("tutorial", done)


func settings() -> Dictionary:
	return _settings.duplicate()


func set_setting(key: String, value: Variant) -> void:
	_settings[key] = value
	_save()


static func _has(flags: Dictionary, number: int, flag: int) -> bool:
	return flags.get(str(number), 0) & flag != 0


func _add(flags: Dictionary, number: int, flag: int) -> void:
	flags[str(number)] = flags.get(str(number), 0) | flag
	_save()


static func _flags(saved: Variant) -> Dictionary:
	var out := {}
	if saved is Dictionary:
		for key: Variant in saved:
			if _is_number(saved[key]):
				out[str(key)] = int(saved[key])
	return out


static func _is_number(value: Variant) -> bool:
	return value is int or value is float


func _save() -> void:
	var data := {"trail": _trail, "days": _days, "boards": _boards, "settings": _settings}
	if _first_day != NEVER:
		data.first_day = _first_day
	var err := _store.save_data(data)
	if err != OK:
		push_warning("Teros: could not save (%s)" % error_string(err))
