class_name Grounds
extends RefCounted
## The ten engraved grounds, and which one each territory of a board gets.

const COUNT := 10
const NAMES: Array[StringName] = [
	&"grass",
	&"reeds",
	&"ploughed",
	&"water",
	&"clover",
	&"straw",
	&"sand",
	&"stones",
	&"sunflowers",
	&"mud",
]
## Grounds with close tones: never side by side.
const SIMILAR: Array[Vector2i] = [
	Vector2i(0, 1),
	Vector2i(0, 4),
	Vector2i(1, 4),
	Vector2i(5, 8),
	Vector2i(5, 6),
	Vector2i(2, 9),
]

## Loaded once and kept: a texture that nothing holds is freed before the frame draws it.
static var _textures := {}


static func texture(ground: int) -> Texture2D:
	if not _textures.has(ground):
		_textures[ground] = load("res://src/board/art/ground-%s.svg" % NAMES[ground])
	return _textures[ground]


static func look_alike(a: int, b: int) -> bool:
	return Vector2i(mini(a, b), maxi(a, b)) in SIMILAR


## A different ground for each territory, always the same for the same board.
static func assign(b: Board) -> PackedInt32Array:
	var borders := {}
	for cell in b.n * b.n:
		for next in b.neighbours(cell):
			borders[Vector2i(b.territories[cell], b.territories[next])] = true
	var seed := 0
	for column in b.solution:
		seed = seed * 10 + column
	var order := Mulberry32.shuffle(range(COUNT), Mulberry32.new(seed))
	var out := PackedInt32Array()
	if not _next(b.n, borders, order, out):
		out = PackedInt32Array(order.slice(0, b.n))
	return out


static func _next(n: int, borders: Dictionary, order: Array, out: PackedInt32Array) -> bool:
	var territory := out.size()
	if territory == n:
		return true
	for ground: int in order:
		if out.has(ground):
			continue
		var clear := true
		for other in territory:
			if borders.has(Vector2i(territory, other)) and look_alike(ground, out[other]):
				clear = false
		if not clear:
			continue
		out.append(ground)
		if _next(n, borders, order, out):
			return true
		out.remove_at(territory)
	return false
