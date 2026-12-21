extends SceneTree
## Screenshots of the game in one language, rendered at a device's size whatever this screen is.
##   $GODOT --path . -s tools/shots/screenshots.gd -- <out_dir> <es|en> [WxH ...]
## Writes <out_dir>/<W>x<H>-<scene>.png. Needs a window (no --headless).

const BASE := Vector2(720, 1280)
const SCENES: Array[StringName] = [&"home", &"lesson", &"play", &"hint", &"calendar", &"win"]
const PATH := "user://shots/store.json"
## 2026-12-23, a Wednesday.
const TODAY := -12


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var sizes: Array[Vector2i] = []
	for a in args.slice(2):
		sizes.append(Vector2i(int(a.get_slice("x", 0)), int(a.get_slice("x", 1))))
	if sizes.is_empty():
		sizes = [Vector2i(1080, 1920)]
	DirAccess.make_dir_recursive_absolute(args[0])
	_run.call_deferred(args[0], args[1], sizes)


func _run(out: String, language: String, sizes: Array[Vector2i]) -> void:
	for px in sizes:
		for scene in SCENES:
			var image := await _shot(px, language, scene)
			image.convert(Image.FORMAT_RGB8)
			image.save_png(out.path_join("%dx%d-%s.png" % [px.x, px.y, scene]))
	quit()


func _shot(px: Vector2i, language: String, scene: StringName) -> Image:
	DirAccess.remove_absolute(PATH)
	var store := GameStore.new(PATH)
	store.set_setting("language", language)
	store.first_day(TODAY - 40)
	if scene != &"lesson":
		for i in 63:
			store.solve_trail(i, i % 3 != 1)
		for day in range(TODAY - 30, TODAY):
			if day % 6 != 0:
				store.solve_day(day, day % 2 == 0, true)
	var view := SubViewport.new()
	view.size = px
	var scale := minf(px.x / BASE.x, px.y / BASE.y)
	view.size_2d_override = Vector2i((Vector2(px) / scale).round())
	view.size_2d_override_stretch = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var app: App = load("res://src/screen/app.tscn").instantiate()
	app.store_path = PATH
	app.store_override = &"play"
	app.today_source = func() -> int: return TODAY
	app.win_delay = 0.0
	view.add_child(app)
	await process_frame
	_act(app, scene)
	for i in 8:
		await process_frame
	var image := view.get_texture().get_image()
	view.queue_free()
	await process_frame
	return image


func _act(app: App, scene: StringName) -> void:
	match scene:
		&"play", &"hint":
			app.open_trail(63)
			for i in 9 if scene == &"play" else 4:
				app.play_page().press_hint()
				app.play_page().press_hint()
			if scene == &"hint":
				app.play_page().press_hint()
		&"calendar":
			app.show_calendar()
		&"win":
			app.open_day(TODAY)
			var s := app.play_page().state()
			for r in s.board.n:
				app.play_page().tap(r * s.board.n + s.board.solution[r])
				app.play_page().tap(r * s.board.n + s.board.solution[r])
