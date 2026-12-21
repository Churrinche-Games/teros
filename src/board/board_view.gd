class_name BoardView
extends Control
## Draws a board: each territory's ground, the lines, the footprints, the nests and their clashes.

signal tapped(cell: int)
## A drag: the cell it started on, then every cell it crosses.
signal stroke_began(cell: int)
signal stroke_moved(cell: int)

const LINE := Color("#3f3128")
const CLASH := Color("#c0392b")
## Over everything a hint is not about.
const SHADE := Color("#3f3128", 0.5)
const TARGET := Color("#b5532a")
const SHAKE_TIME := 0.45
const NEST: Texture2D = preload("res://src/board/art/nest.svg")
const FOOTPRINT: Texture2D = preload("res://src/board/art/footprint.svg")

var board: Board:
	set(value):
		board = value
		_grounds = Grounds.assign(board) if board else PackedInt32Array()
		queue_redraw()
var nests := PackedInt32Array():
	set(value):
		nests = value
		queue_redraw()
## 1 for each ruled-out cell, or empty.
var ruled_out := PackedByteArray():
	set(value):
		ruled_out = value
		queue_redraw()
## The nests that break a rule.
var clashes := PackedInt32Array():
	set(value):
		clashes = value
		queue_redraw()

## The hint on show, or null: its cells stay lit and the rest is shaded.
var hint: Hint:
	set(value):
		hint = value
		queue_redraw()
## The keyboard's cell, or -1.
var cursor := -1:
	set(value):
		cursor = value
		queue_redraw()
## A solved board takes no taps.
var locked := false

var _grounds := PackedInt32Array()
var _pressed_cell := -1
var _stroking := false
var _last_point := Vector2.ZERO
var _last_cell := -1
var _shake_left := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(false)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func cell_size() -> float:
	return minf(size.x, size.y) / board.n if board else 0.0


## The cell under a point in local coordinates, or -1 outside the board.
func cell_at(local: Vector2) -> int:
	if board == null:
		return -1
	var s := cell_size()
	var side := s * board.n
	if local.x < 0 or local.y < 0 or local.x >= side or local.y >= side:
		return -1
	return int(local.y / s) * board.n + int(local.x / s)


func _gui_input(event: InputEvent) -> void:
	if locked or board == null:
		_pressed_cell = -1
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pressed_cell = cell_at(event.position)
			_stroking = false
			_last_point = event.position
			_last_cell = _pressed_cell
		else:
			if _pressed_cell >= 0 and not _stroking:
				tapped.emit(_pressed_cell)
			_pressed_cell = -1
	elif event is InputEventMouseMotion and _pressed_cell >= 0:
		_drag_to(event.position)


## Walks from the last point to this one, so a fast finger never skips a cell.
func _drag_to(point: Vector2) -> void:
	var steps := maxi(1, ceili(_last_point.distance_to(point) / (cell_size() / 4.0)))
	for i in range(1, steps + 1):
		var cell := cell_at(_last_point.lerp(point, float(i) / steps))
		if cell < 0 or cell == _last_cell:
			continue
		if not _stroking:
			_stroking = true
			stroke_began.emit(_pressed_cell)
		_last_cell = cell
		stroke_moved.emit(cell)
	_last_point = point


## The clashing nests tremble for a moment.
func shake() -> void:
	_shake_left = SHAKE_TIME
	set_process(true)


func _process(delta: float) -> void:
	_shake_left = maxf(0.0, _shake_left - delta)
	set_process(_shake_left > 0.0)
	queue_redraw()


func _cell_rect(cell: int) -> Rect2:
	var s := cell_size()
	return Rect2(Vector2(cell % board.n, cell / board.n) * s, Vector2(s, s))


func _draw() -> void:
	if board == null:
		return
	var s := cell_size()
	for cell in board.n * board.n:
		_draw_ground(cell)
	_draw_lines(s)
	for cell in ruled_out.size():
		if ruled_out[cell] and not nests.has(cell):
			draw_texture_rect(
				FOOTPRINT, _cell_rect(cell).grow(-s * 0.14), false, Color(1, 1, 1, 0.85)
			)
	for cell in nests:
		var r := _cell_rect(cell)
		if clashes.has(cell) and _shake_left > 0.0:
			r.position.x += sin(_shake_left * 60.0) * s * 0.09 * _shake_left / SHAKE_TIME
		draw_texture_rect(NEST, r.grow(-s * 0.09), false)
		if clashes.has(cell):
			draw_arc(r.get_center(), s * 0.44, 0, TAU, 48, CLASH, maxf(3.0, s * 0.08), true)
	_draw_hint(s)
	if cursor >= 0:
		draw_rect(_cell_rect(cursor).grow(-s * 0.06), LINE, false, maxf(3.0, s * 0.06))


func _draw_hint(s: float) -> void:
	if hint == null:
		return
	for cell in board.n * board.n:
		if not hint.cells.has(cell) and not hint.because.has(cell):
			draw_rect(_cell_rect(cell), SHADE)
	for cell in hint.cells:
		draw_rect(_cell_rect(cell).grow(-s * 0.07), TARGET, false, maxf(4.0, s * 0.09))


## A ground's tile covers 2x2 cells, so that it doesn't look stamped cell by cell.
func _draw_ground(cell: int) -> void:
	var texture := Grounds.texture(_grounds[board.territories[cell]])
	var half := texture.get_size() / 2.0
	var part := Vector2(cell % board.n % 2, cell / board.n % 2) * half
	draw_texture_rect_region(texture, _cell_rect(cell), Rect2(part, half))


func _draw_lines(s: float) -> void:
	var n := board.n
	var thin := maxf(1.0, s * 0.015)
	var thick := maxf(3.0, s * 0.065)
	for pass_thick: bool in [false, true]:
		for cell in n * n:
			var o := _cell_rect(cell).position
			for across: bool in [true, false]:
				if across and cell % n == n - 1 or not across and cell / n == n - 1:
					continue
				var border := not board.same_territory(cell, cell + 1 if across else cell + n)
				if border != pass_thick:
					continue
				var from := o + (Vector2(s, 0) if across else Vector2(0, s))
				var along := Vector2(0, s) if across else Vector2(s, 0)
				var width := thick if border else thin
				# Thick lines reach past their ends so that corners close.
				var cap := along.normalized() * thick / 2 if border else Vector2.ZERO
				var color := LINE if border else Color(LINE, 0.35)
				draw_line(from - cap, from + along + cap, color, width)
	draw_rect(Rect2(Vector2.ZERO, Vector2(s, s) * n), LINE, false, thick)
