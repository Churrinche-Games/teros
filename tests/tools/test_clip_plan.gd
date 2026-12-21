extends GutTest
## The gameplay clip's script (tools/clip): the scream at once, then a win, with short captions in
## both languages (docs: kit gameplay-clip.md).

const Plan := preload("res://tools/clip/clip_plan.gd")


## Plays the moves on the rules; the times of the first clash and of the win.
func _play() -> Dictionary:
	var s := PlayState.start(Plan.board())
	for cell in Plan.start_nests():
		s.tap(cell)
		s.tap(cell)
	var out := {"clash": -1.0, "win": -1.0, "last": -1.0}
	for move: Dictionary in Plan.moves():
		assert_gt(float(move.at), float(out.last), "in order")
		out.last = move.at
		match move.kind:
			&"tap":
				s.tap(move.cell)
			&"begin":
				s.stroke_begin(move.cell)
			&"move":
				s.stroke_to(move.cell)
		if s.clashes().size() > 0 and out.clash < 0.0:
			out.clash = move.at
		if s.is_solved() and out.win < 0.0:
			out.win = move.at
	return out


func test_the_teros_scream_within_two_seconds() -> void:
	assert_between(float(_play().clash), 0.0, 2.0)


func test_the_last_move_wins_with_time_for_the_chicks_and_the_sheet() -> void:
	var played := _play()
	assert_eq(played.win, played.last)
	assert_lt(float(played.win) + BoardView.hatch_length(Plan.board().n) + 2.0, Plan.LENGTH)


func test_the_clip_is_15_to_30_seconds() -> void:
	assert_between(Plan.LENGTH, 15.0, 30.0)


func test_captions_are_short_in_both_languages_and_never_overlap() -> void:
	var last_end := 0.0
	for c: Dictionary in Plan.CAPTIONS:
		assert_gte(float(c.from), last_end)
		assert_gt(float(c.to), float(c.from))
		assert_lte(float(c.to), Plan.LENGTH)
		last_end = c.to
		for lang in ["es", "en"]:
			assert_between(String(c[lang]).length(), 1, 32)


func test_caption_at_picks_the_caption_showing_then() -> void:
	var first: Dictionary = Plan.CAPTIONS[0]
	assert_eq(Plan.caption_at(float(first.from)), first)
	assert_eq(Plan.caption_at(Plan.LENGTH + 1.0), {})
