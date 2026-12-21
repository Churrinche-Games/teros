class_name Marks
extends RefCounted
## The mark of a solved board, on the trail and in the calendar.

const NEST: Texture2D = preload("res://src/board/art/nest.svg")
const FLOWER := Color("#7b4b94")
const FLOWER_HEART := Color("#f4cf88")


static func draw_solved(on: CanvasItem, centre: Vector2, radius: float, flower: bool) -> void:
	on.draw_texture_rect(NEST, Rect2(centre, Vector2.ZERO).grow(radius), false)
	if not flower:
		return
	var at := centre + Vector2(radius, -radius) * 0.72
	var petal := radius * 0.2
	for i in 6:
		on.draw_circle(
			at + Vector2.from_angle(TAU * i / 6.0) * petal, petal, FLOWER, true, -1, true
		)
	on.draw_circle(at, petal * 0.8, FLOWER_HEART, true, -1, true)
