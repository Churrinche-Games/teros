class_name Birds
extends RefCounted
## The drawings of the tero, its chick and the mburucuyá, at two levels of detail.

static var _textures := {}


## `simple` is for small sizes, about 40 dp and below. Pictures stay loaded, as the grounds do.
static func texture(id: StringName, simple: bool) -> Texture2D:
	var file := "res://src/birds/art/%s-%s.svg" % [id, "simple" if simple else "full"]
	if not _textures.has(file):
		_textures[file] = load(file)
	return _textures[file]
