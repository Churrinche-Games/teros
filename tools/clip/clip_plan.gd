extends RefCounted
## The gameplay clip's script: a nest goes in too close to another and the teros scream, it moves, the
## rest of the field is worked out row by row, and the chicks hatch. Captions for a muted autoplay.
## Nothing is random, so every run is the same.

## The trail board played, a 7x7, and the rows already solved when the clip starts.
const BOARD := 40
const START_ROWS := 2
## Seconds: the wrong nest, taking it out, the first row, and from row to row.
const WRONG_AT := 0.7
const UNDO_AT := 2.4
const ROWS_AT := 3.2
const ROW_EVERY := 1.8
const STEP := 0.07
const LENGTH := 16.5
const CAPTIONS: Array[Dictionary] = [
	{
		"from": 0.0,
		"to": 3.0,
		"es": "¡Muy cerca! Los teros gritan",
		"en": "Too close! The teros scream"
	},
	{"from": 3.2, "to": 7.4, "es": "Un nido por territorio", "en": "One nest per territory"},
	{
		"from": 7.6,
		"to": 11.6,
		"es": "Uno por fila y por columna",
		"en": "One per row and per column"
	},
	{"from": 11.8, "to": 13.2, "es": "¡Nacen los pichones!", "en": "And the chicks hatch!"},
]


static func board() -> Board:
	return BoardLibrary.new().trail(BOARD)


static func start_nests() -> PackedInt32Array:
	var b := board()
	var out := PackedInt32Array()
	for row in START_ROWS:
		out.append(row * b.n + b.solution[row])
	return out


## The cell that touches the last nest placed, on the row below.
static func wrong_cell() -> int:
	var b := board()
	var last := start_nests()[-1]
	for side: int in [1, -1]:
		var cell := last + b.n + side
		if cell / b.n == START_ROWS and not b.is_solution_cell(cell):
			return cell
	return -1


## Every move in order: {"at", "kind" (tap, begin or move), "cell"}.
static func moves() -> Array[Dictionary]:
	var b := board()
	var wrong := wrong_cell()
	var out: Array[Dictionary] = [
		# The last nest already rules it out, so one tap places the nest.
		{"at": WRONG_AT, "kind": &"tap", "cell": wrong},
		{"at": UNDO_AT, "kind": &"tap", "cell": wrong},
	]
	for row in range(START_ROWS, b.n):
		var at := ROWS_AT + (row - START_ROWS) * ROW_EVERY
		var begun := false
		for column in b.n:
			at += STEP
			if column != b.solution[row]:
				out.append(
					{"at": at, "kind": &"move" if begun else &"begin", "cell": row * b.n + column}
				)
				begun = true
		for tap in 2:
			at += 0.3
			out.append({"at": at, "kind": &"tap", "cell": row * b.n + b.solution[row]})
	return out


## The caption on screen at time t; {} between captions.
static func caption_at(t: float) -> Dictionary:
	for c: Dictionary in CAPTIONS:
		if t >= float(c.from) and t < float(c.to):
			return c
	return {}
