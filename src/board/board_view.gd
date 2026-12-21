class_name BoardView
extends Control
## Draws a board: each territory's ground, the lines, the footprints, the nests and their clashes.

const LINE := Color("#3f3128")
const CLASH := Color("#c0392b")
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

var _grounds := PackedInt32Array()


func _init() -> void:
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
		draw_texture_rect(NEST, r.grow(-s * 0.09), false)
		if clashes.has(cell):
			draw_arc(r.get_center(), s * 0.44, 0, TAU, 48, CLASH, maxf(3.0, s * 0.08), true)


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
