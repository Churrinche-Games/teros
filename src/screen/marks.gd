class_name Marks
extends RefCounted
## The mark of a solved board, on the trail and in the calendar: its chick, with a flower if it was
## solved without hints.


static func draw_solved(on: CanvasItem, centre: Vector2, radius: float, flower: bool) -> void:
	var box := Rect2(centre, Vector2.ZERO).grow(radius)
	on.draw_texture_rect(Birds.texture(&"chick", true), box, false)
	if flower:
		var at := centre + Vector2(radius, -radius) * 0.75
		on.draw_texture_rect(
			Birds.texture(&"flower", true), Rect2(at, Vector2.ZERO).grow(radius * 0.5), false
		)
