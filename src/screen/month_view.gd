class_name MonthView
extends Picker
## A month of daily boards, Monday first.

const LINE := Color("#4a3b2e")
const TODAY := Color("#b5532a")
const HEAD_H := 56.0
const MAX_ROW_H := 110.0

var _store: GameStore
var _today: int
var _first: int
var _days: int


## `first` is the day number of the month's first day.
func setup(store: GameStore, today: int, first: int, days: int) -> void:
	_store = store
	_today = today
	_first = first
	_days = days
	queue_redraw()


func value_at(point: Vector2) -> Variant:
	for day in range(_first, _first + _days):
		if _cell(day).has_point(point):
			return day if is_open(day) else null
	return null


func is_open(day: int) -> bool:
	return day <= _today and day >= _store.first_day(_today)


func _cell(day: int) -> Rect2:
	var i := posmod(_first, 7) + day - _first
	var cell := Vector2(size.x / 7.0, minf(MAX_ROW_H, (size.y - HEAD_H) / 6.0))
	return Rect2(Vector2(i % 7, i / 7) * cell + Vector2(0, HEAD_H), cell)


func _draw() -> void:
	if _store == null:
		return
	var names := tr("WEEKDAYS").split("|")
	for i in 7:
		_draw_centred(names[i], Vector2((i + 0.5) * size.x / 7.0, HEAD_H / 2), 24, LINE)
	for day in range(_first, _first + _days):
		var r := _cell(day)
		var number := str(day - _first + 1)
		var radius := minf(r.size.x, r.size.y) / 2.0 - 8.0
		if _store.day_solved(day):
			Marks.draw_solved(
				self, r.get_center() + Vector2(0, -10), radius - 8.0, _store.day_flower(day)
			)
			_draw_centred(number, r.get_center() + Vector2(0, radius - 4.0), 20, LINE)
		else:
			_draw_centred(number, r.get_center(), 30, LINE if is_open(day) else Color(LINE, 0.3))
		if day == _today:
			draw_arc(r.get_center(), radius + 4.0, 0, TAU, 48, TODAY, 4.0, true)
