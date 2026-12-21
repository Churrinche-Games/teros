class_name TrailView
extends Picker
## The trail across the field: a winding path with a spot per board.

const PER_ROW := 5
const ROW_H := 136.0
const RADIUS := 44.0
const LINE := Color("#4a3b2e")
const NEXT := Color("#b5532a")
const PAPER := Color("#f1e6d6")

var _store: GameStore
var _count: int


func setup(store: GameStore, count: int) -> void:
	_store = store
	_count = count
	custom_minimum_size.y = ceilf(float(count) / PER_ROW) * ROW_H
	queue_redraw()


## Rows go left to right, then right to left.
func spot(index: int) -> Vector2:
	var row := index / PER_ROW
	var column := index % PER_ROW
	if row % 2 == 1:
		column = PER_ROW - 1 - column
	return Vector2((column + 0.5) * size.x / PER_ROW, (row + 0.5) * ROW_H)


func value_at(point: Vector2) -> Variant:
	for i in _count:
		if spot(i).distance_to(point) <= RADIUS + 12.0:
			return i if i <= _store.next_board() else null
	return null


func _draw() -> void:
	if _store == null:
		return
	var next := _store.next_board()
	for i in _count - 1:
		var color := LINE if i < next else Color(LINE, 0.25)
		# Three dots halfway between two spots.
		for step: float in [0.44, 0.5, 0.56]:
			draw_circle(spot(i).lerp(spot(i + 1), step), 3.0, color, true, -1, true)
	for i in _count:
		var at := spot(i)
		draw_circle(at, RADIUS + 6.0, PAPER)
		if _store.trail_solved(i):
			Marks.draw_solved(self, at + Vector2(0, -10), 34.0, _store.trail_flower(i))
			_draw_centred(str(i + 1), at + Vector2(0, 38), 22, LINE)
		elif i == next:
			draw_circle(at, RADIUS, NEXT, true, -1, true)
			_draw_centred(str(i + 1), at, 34, PAPER)
		else:
			draw_arc(at, RADIUS - 6.0, 0, TAU, 40, Color(LINE, 0.3), 3.0, true)
			_draw_centred(str(i + 1), at, 28, Color(LINE, 0.45))
