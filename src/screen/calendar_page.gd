class_name CalendarPage
extends Page
## The daily boards, a month at a time, from the first launch to today.

signal day_picked(day: int)

var _store: GameStore
var _today: int
## The day number of the month's first day.
var _first: int
var _view: MonthView
var _earlier: Button
var _later: Button


## Opens on the month of `day`.
func setup(store: GameStore, today: int, day: int) -> void:
	_store = store
	_today = today
	_first = _month_start(day)
	_add_header("", true)
	_view = MonthView.new()
	_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_view.picked.connect(day_picked.emit)
	add_child(_view)
	var row := _add_row(BUTTON_H)
	_earlier = _new_button("", turn.bind(-1))
	_later = _new_button("", turn.bind(1))
	for b: Button in [_earlier, _later]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
	_refresh()


func turn(months: int) -> void:
	var to := _next_month(_first) if months > 0 else _month_start(_first - 1)
	if to > _today or _next_month(to) <= _store.first_day(_today):
		return
	_first = to
	_refresh()


## Where the calendar is, to come back to it.
func first_day_shown() -> int:
	return _first


func _refresh() -> void:
	_title.text = Dates.month(self, _first)
	_view.setup(_store, _today, _first, _next_month(_first) - _first)
	_earlier.text = Dates.month(self, _first - 1)
	_earlier.disabled = _first <= _store.first_day(_today)
	_later.text = Dates.month(self, _next_month(_first))
	_later.disabled = _next_month(_first) > _today


static func _month_start(day: int) -> int:
	return day - int(BoardLibrary.date_of(day).day) + 1


static func _next_month(first: int) -> int:
	return _month_start(first + 31)
