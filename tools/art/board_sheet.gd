extends SceneTree
## Renders two half-played boards with a clash as a PNG, for art reviews.
## Opens a window briefly (textures need a renderer).
##   $GODOT --path . -s tools/art/board_sheet.gd -- <out.png> [width]
## Left: the first hard 10x10 board. Right: a 7x7. Below: the same two in greyscale.

const PAPER := Color("#f1e6d6")
const PAD := 40


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var width := int(args[1]) if args.size() > 1 else 1080
	var library := BoardLibrary.new()
	var vp := SubViewport.new()
	vp.size = Vector2i(width * 2, width)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var paper := ColorRect.new()
	paper.color = PAPER
	paper.size = Vector2(vp.size)
	vp.add_child(paper)
	var x := 0
	for index: int in [112, 40]:
		var b := library.trail(index)
		var view := BoardView.new()
		view.board = b
		view.position = Vector2(x + PAD, PAD)
		view.size = Vector2(width - PAD * 2, width - PAD * 2)
		_half_played(view, b)
		vp.add_child(view)
		x += width
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	var colour := vp.get_texture().get_image()
	colour.convert(Image.FORMAT_RGB8)
	var grey := colour.duplicate() as Image
	grey.convert(Image.FORMAT_L8)
	grey.convert(Image.FORMAT_RGB8)
	var sheet := Image.create(width * 2, width * 2, false, Image.FORMAT_RGB8)
	sheet.blit_rect(colour, Rect2i(Vector2i.ZERO, colour.get_size()), Vector2i.ZERO)
	sheet.blit_rect(grey, Rect2i(Vector2i.ZERO, grey.get_size()), Vector2i(0, width))
	quit(0 if sheet.save_png(args[0]) == OK else 1)


## Half the nests, what they rule out, and one nest that touches another.
func _half_played(view: BoardView, b: Board) -> void:
	var nests := PackedInt32Array()
	var marks := PackedByteArray()
	marks.resize(b.n * b.n)
	for row in b.n / 2:
		nests.append(row * b.n + b.solution[row])
	for cell in b.n * b.n:
		for nest in nests:
			if b.sees(nest, cell):
				marks[cell] = 1
	var last := nests[-1]
	var wrong := last + b.n + (1 if last % b.n < b.n - 1 else -1)
	nests.append(wrong)
	view.nests = nests
	view.ruled_out = marks
	view.clashes = PackedInt32Array([last, wrong])
