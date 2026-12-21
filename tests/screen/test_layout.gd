extends "res://tests/screen/screen_test_base.gd"


func _check(app: App, what: String) -> void:
	await wait_process_frames(3)
	var canvas := Rect2(Vector2.ZERO, app.size).grow(0.5)
	for node: Control in app.page().find_children("*", "Control", true, false):
		if not node.is_visible_in_tree() or _in_scroll(node):
			continue
		assert_true(canvas.encloses(node.get_global_rect()), "%s: %s fits" % [what, node])
		if node is Label:
			var room: float = node.get_parent_control().size.y
			assert_true(
				node.get_minimum_size().y <= room + 0.5, "%s: all of '%s'" % [what, node.text]
			)
	for b: Button in app.page().find_children("*", "Button", true, false):
		if b.is_visible_in_tree():
			assert_true(b.size.y >= 71.0, "%s: '%s' is tall enough" % [what, b.text])


func _in_scroll(node: Node) -> bool:
	var up := node.get_parent()
	while up:
		if up is ScrollContainer:
			return true
		up = up.get_parent()
	return node is ScrollBar


func test_every_page_fits_every_screen_in_both_languages() -> void:
	_solve_first(105)
	GameStore.new(PATH).first_day(TODAY - 40)
	for size in SIZES:
		for language: String in ["es", "en"]:
			var app := _app(size)
			app.change_language(language)
			await _check(app, "home %s %s" % [size, language])
			app.show_calendar()
			await _check(app, "calendar %s %s" % [size, language])
			for lesson in 3:
				app.open_trail(lesson)
				await _check(app, "lesson %d %s %s" % [lesson + 1, size, language])
			app.open_trail(105)
			app.play_page().press_hint()
			await _check(app, "play %s %s" % [size, language])
			var view := app.play_page().board_view()
			var side := view.cell_size() * 10
			assert_true(side <= view.size.x + 0.5 and side <= view.size.y + 0.5)
			if size == Vector2i(720, 1280):
				assert_gt(view.cell_size(), 66.0, "33 dp at least on a small phone")
			app.get_parent().queue_free()
