class_name BoardLibrary
extends RefCounted
## The boards that ship with the game, made by tools/boards/build_boards.gd: the trail, and one
## board per day. Published boards never change; new ones are added at the end.

const PATH := "res://src/boards/boards.json"
## Daily boards, whole weeks starting on a Monday; then they repeat.
const DAYS := 728
const SECONDS_PER_DAY := 86400
## 2027-01-04, a Monday, in days since 1970.
const FIRST_DAY := 20822

var _trail: Array
var _daily: Array


func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	_trail = data.trail
	_daily = data.daily


func trail_count() -> int:
	return _trail.size()


func trail(index: int) -> Board:
	return _board(_trail[index])


func trail_grade(index: int) -> StringName:
	return StringName(_trail[index][2])


func daily(day: int) -> Board:
	return _board(_daily[posmod(day, DAYS)])


func daily_grade(day: int) -> StringName:
	return StringName(_daily[posmod(day, DAYS)][2])


## Days since 2027-01-04 for a date; negative before it.
static func day_number(year: int, month: int, day: int) -> int:
	var date := {"year": year, "month": month, "day": day, "hour": 0, "minute": 0, "second": 0}
	return int(Time.get_unix_time_from_datetime_dict(date)) / SECONDS_PER_DAY - FIRST_DAY


## The date of a day number: {"year", "month", "day"} (and the weekday, 0 = Monday).
static func date_of(day: int) -> Dictionary:
	var date := Time.get_date_dict_from_unix_time((day + FIRST_DAY) * SECONDS_PER_DAY)
	return {"year": date.year, "month": date.month, "day": date.day, "weekday": posmod(day, 7)}


## Today, by this device's clock.
static func today() -> int:
	var now := Time.get_date_dict_from_system()
	return day_number(now.year, now.month, now.day)


static func _board(entry: Array) -> Board:
	var nests := PackedInt32Array()
	for digit: String in entry[1]:
		nests.append(int(digit))
	return Board.parse(entry[0], nests)
