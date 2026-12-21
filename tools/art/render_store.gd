extends SceneTree
## Rasterizes the Play store graphics from src/brand into a folder (default build/store):
##   icon-512.png                     the Play icon (opaque)
##   feature-es-419.png, feature-en-US.png   the feature graphic, 1024×500, opaque, with the name
##   cover-630x500.png                the itch.io cover: the name over the feature graphic's board
##   adaptive-preview.png             the adaptive icon's layers composed, for a look (not uploaded)
## Needs a window (the name is drawn with the game's font), so no --headless:
##   godot --path . -s tools/art/render_store.gd -- [out_dir]

const PAPER := Color("#f1e6d6")
const LINE := Color("#4a3b2e")
const TAGLINES := {
	"es-419": "Encontrá dónde anida\ncada tero",
	"en-US": "Find where each\ntero nests"
}
## The trail board in the graphics, half solved.
const BOARD := 40

var _out := "build/store"
var _frames := 0
var _views: Dictionary = {}
var _cover: SubViewport
var _failed := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_out = args[0]
	if not _out.is_absolute_path():
		_out = ProjectSettings.globalize_path("res://").path_join(_out)
	DirAccess.make_dir_recursive_absolute(_out)
	_opaque(_svg("icon.svg", 1.0)).save_png(_out.path_join("icon-512.png"))
	var preview := _svg("icon-background.svg", 1.0)
	preview.blend_rect(_svg("icon-foreground.svg", 1.0), Rect2i(0, 0, 432, 432), Vector2i.ZERO)
	preview.save_png(_out.path_join("adaptive-preview.png"))
	for lang: String in TAGLINES:
		_views[lang] = _feature(TAGLINES[lang])
	_cover = _cover_view()


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames < 4:
		return false
	for lang: String in _views:
		var image: Image = _views[lang].get_texture().get_image()
		_opaque(image).save_png(_out.path_join("feature-%s.png" % lang))
	_opaque(_cover.get_texture().get_image()).save_png(_out.path_join("cover-630x500.png"))
	print("wrote the store graphics to ", _out)
	quit(1 if _failed else 0)
	return true


func _svg(file: String, scale: float) -> Image:
	var image := Image.new()
	var text := FileAccess.get_file_as_string("res://src/brand/" + file)
	var err := image.load_svg_from_string(text, scale)
	assert(err == OK, file)
	image.convert(Image.FORMAT_RGBA8)
	return image


func _opaque(image: Image) -> Image:
	image.convert(Image.FORMAT_RGB8)
	return image


func _cover_view() -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(630, 500)
	view.transparent_bg = false
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var paper := ColorRect.new()
	paper.color = PAPER
	paper.size = view.size
	view.add_child(paper)
	view.add_child(_scene(Vector2(75, 118), Vector2(480, 366)))
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.9
	var title := Label.new()
	title.text = "Teros"
	title.add_theme_font_override("font", bold)
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", LINE)
	title.size = Vector2(630, 110)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.position = Vector2(0, 8)
	view.add_child(title)
	return view


func _feature(tagline: String) -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(1024, 500)
	view.transparent_bg = false
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var art := TextureRect.new()
	art.texture = ImageTexture.create_from_image(_svg("feature.svg", 1.0))
	view.add_child(art)
	view.add_child(_scene(Vector2(480, 30), Vector2(520, 440)))
	var bold := FontVariation.new()
	bold.base_font = ThemeDB.fallback_font
	bold.variation_embolden = 0.9
	var title := Label.new()
	title.text = "Teros"
	title.add_theme_font_override("font", bold)
	title.add_theme_font_size_override("font_size", 104)
	title.add_theme_color_override("font_color", LINE)
	title.position = Vector2(56, 110)
	view.add_child(title)
	var sub := Label.new()
	sub.text = tagline
	sub.add_theme_font_size_override("font_size", 32)
	sub.add_theme_color_override("font_color", LINE)
	sub.position = Vector2(62, 270)
	view.add_child(sub)
	# The name and the tagline stay clear of the drawing (it starts at x = 480).
	for label: Label in [title, sub]:
		var right := label.position.x + label.get_minimum_size().x
		if right > 480:
			push_error(
				"feature graphic: '%s' reaches x = %d, into the drawing" % [label.text, right]
			)
			_failed = true
	return view


## The board, with the tero standing in front of its lower left corner and a chick on the right.
func _scene(origin: Vector2, area: Vector2) -> Control:
	var scene := Control.new()
	scene.position = origin
	var side := minf(area.y, area.x * 0.78)
	var view := BoardView.new()
	view.board = BoardLibrary.new().trail(BOARD)
	var nests := PackedInt32Array()
	for row: int in [0, 1, 2, 4]:
		nests.append(row * view.board.n + view.board.solution[row])
	view.nests = nests
	view.position = Vector2(area.x - side - side * 0.05, 0)
	view.size = Vector2(side, side)
	scene.add_child(view)
	var tall := side * 0.62
	scene.add_child(_art(&"tero-calm", Rect2(0, area.y - tall, tall, tall)))
	var small := side * 0.3
	var corner := Vector2(area.x - small, area.y - small)
	scene.add_child(_art(&"chick", Rect2(corner, Vector2(small, small))))
	return scene


func _art(bird: StringName, r: Rect2) -> TextureRect:
	var t := TextureRect.new()
	t.texture = Birds.texture(bird, false)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = r.position
	t.size = r.size
	return t
