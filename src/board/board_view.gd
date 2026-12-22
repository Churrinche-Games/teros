class_name BoardView
extends Control
## Draws a board: each territory's ground, the lines, the footprints, the nests and their clashes.

signal tapped(cell: int)
## A drag: the cell it started on, then every cell it crosses.
signal stroke_began(cell: int)
signal stroke_moved(cell: int)
## An egg hatched, counting from 0; then, once, all of them have.
signal chirped(index: int)
signal hatched

const LINE := Color("#3f3128")
const CLASH := Color("#c0392b")
## Over everything a hint is not about.
const SHADE := Color("#3f3128", 0.5)
const TARGET := Color("#b5532a")
## How long the screaming teros stay.
## The footprints the nests make by themselves.
const AUTO_ALPHA := 0.4
const SCREAM_TIME := 1.1
## Hatching: from one egg to the next, a chick coming out, and a look at all of them.
const HATCH_EVERY := 0.13
const HATCH_TIME := 0.45
const HATCH_HOLD := 0.6
const SHELL := Color("#f1e6d6")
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
## 1 for each cell the nests rule out by themselves: drawn fainter than the player's footprints.
var auto_ruled := PackedByteArray():
	set(value):
		auto_ruled = value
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
var _screaming := PackedInt32Array()
var _scream_left := 0.0
## Seconds into the hatching; -1 before it.
var _hatch_age := -1.0
var _hatching := false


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
		if event is InputEventMouseButton and event.pressed:
			finish_hatching()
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


## The teros of these nests jump up, shaking and screaming.
func scream(cells: PackedInt32Array) -> void:
	_screaming = cells
	_scream_left = SCREAM_TIME
	set_process(true)


func is_screaming() -> bool:
	return _scream_left > 0.0


## Every nest's chick comes out, one after another.
func hatch() -> void:
	_scream_left = 0.0
	_hatch_age = 0.0
	_hatching = true
	set_process(true)


func is_hatching() -> bool:
	return _hatching


func finish_hatching() -> void:
	if _hatching:
		_hatching = false
		_hatch_age = hatch_length(nests.size())
		queue_redraw()
		hatched.emit()


static func hatch_length(count: int) -> float:
	return (count - 1) * HATCH_EVERY + HATCH_TIME + HATCH_HOLD


## Moves the shows on by dt seconds (every frame; tests call it directly).
func advance(dt: float) -> void:
	_scream_left = maxf(0.0, _scream_left - dt)
	if _hatching:
		var before := ceili(_hatch_age / HATCH_EVERY)
		_hatch_age += dt
		for i in range(before, mini(ceili(_hatch_age / HATCH_EVERY), nests.size())):
			chirped.emit(i)
		if _hatch_age >= hatch_length(nests.size()):
			finish_hatching()
	queue_redraw()


func _process(delta: float) -> void:
	advance(delta)
	set_process(_hatching or _scream_left > 0.0)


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
	for cell in board.n * board.n:
		if nests.has(cell):
			continue
		var alpha := 0.0
		if cell < ruled_out.size() and ruled_out[cell]:
			alpha = 0.85
		elif cell < auto_ruled.size() and auto_ruled[cell]:
			alpha = AUTO_ALPHA
		if alpha > 0.0:
			draw_texture_rect(
				FOOTPRINT, _cell_rect(cell).grow(-s * 0.14), false, Color(1, 1, 1, alpha)
			)
	for cell in nests:
		var r := _cell_rect(cell)
		draw_texture_rect(NEST, r.grow(-s * 0.09), false)
		if clashes.has(cell):
			draw_arc(r.get_center(), s * 0.44, 0, TAU, 48, CLASH, maxf(3.0, s * 0.08), true)
	_draw_chicks(s)
	_draw_hint(s)
	_draw_scream(s)
	if cursor >= 0:
		draw_rect(_cell_rect(cursor).grow(-s * 0.06), LINE, false, maxf(3.0, s * 0.06))


func _draw_chicks(s: float) -> void:
	if _hatch_age < 0.0:
		return
	var order := nests.duplicate()
	order.sort()
	for i in order.size():
		var age := clampf((_hatch_age - i * HATCH_EVERY) / HATCH_TIME, 0.0, 1.0)
		if age <= 0.0:
			continue
		var centre := _cell_rect(order[i]).get_center()
		# The eggs are gone: the nest's dark hollow sets the pale chick off.
		draw_circle(centre, s * 0.265, LINE, true, -1, true)
		# Out of the nest with a little overshoot.
		var grown := 1.0 + 2.2 * pow(age - 1.0, 3) + 1.2 * pow(age - 1.0, 2)
		var tall := s * 0.92 * grown
		var foot := centre + Vector2(0, s * 0.4)
		draw_texture_rect(
			Birds.texture(&"chick", s < 110.0),
			Rect2(foot - Vector2(tall / 2.0, tall), Vector2(tall, tall)),
			false
		)
		if age < 1.0:
			_draw_shell(centre, s, age)


## Three bits of shell fly off.
func _draw_shell(centre: Vector2, s: float, age: float) -> void:
	for k in 3:
		var way := Vector2.from_angle(-PI / 2 + (k - 1) * 0.9)
		var at := centre + way * s * 0.6 * age + Vector2(0, s * 0.45 * age * age)
		var bit := PackedVector2Array()
		for corner in 3:
			bit.append(at + Vector2.from_angle(age * 5.0 + k + corner * TAU / 3.0) * s * 0.08)
		draw_colored_polygon(bit, SHELL)
		bit.append(bit[0])
		draw_polyline(bit, LINE, maxf(1.5, s * 0.02), true)


func _draw_scream(s: float) -> void:
	if _scream_left <= 0.0:
		return
	var age := SCREAM_TIME - _scream_left
	var tall := s * 1.35 * minf(1.0, age / 0.12) * minf(1.0, _scream_left / 0.12)
	var side := s * board.n
	for cell in _screaming:
		var at := _cell_rect(cell).get_center() + Vector2(sin(age * 55.0) * s * 0.05, -s * 0.1)
		var corner := at - Vector2(tall, tall) / 2.0
		corner = corner.clamp(Vector2.ZERO, Vector2(side - tall, side - tall))
		draw_texture_rect(
			Birds.texture(&"tero-scream", s < 90.0), Rect2(corner, Vector2(tall, tall)), false
		)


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
