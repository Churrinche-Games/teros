extends SceneTree
## Writes src/boards/boards.json: the trail and the daily boards, each with the grade its place
## asks for. Every place has its own seed, so the file is the same on every run and machine.
##   $GODOT --headless --path . -s tools/boards/build_boards.gd [-- --out <path>]

const WEEK := [
	[6, "easy"],
	[7, "easy"],
	[7, "medium"],
	[8, "medium"],
	[8, "medium"],
	[9, "medium"],
	[9, "hard"],
]
## Size, how many, and the opening; after it the grades repeat as CYCLE.
const TRAIL := [
	[5, 8, "EEEEEMEM"],
	[6, 17, "EEEM"],
	[7, 25, "EEEM"],
	[8, 30, "EEEM"],
	[9, 25, "EEEM"],
	[10, 15, "EEEM"],
]
const CYCLE := "EMMH"
const GRADES := {"E": "easy", "M": "medium", "H": "hard"}
const SEED := 20270104

var _places: Array = []
var _made: Array = []


func _init() -> void:
	for group: Array in TRAIL:
		for i: int in group[1]:
			var opening: String = group[2]
			var letter := opening[i] if i < opening.length() else CYCLE[(i - opening.length()) % 4]
			_places.append([group[0], GRADES[letter]])
	var trail_size := _places.size()
	for day in BoardLibrary.DAYS:
		_places.append(WEEK[day % 7])
	_made.resize(_places.size())
	# Godot's default share of the cores: with more, the threads wait on each other and it takes
	# twice as long (56 s against 100 s with six threads on an 8-core Mac).
	var task := WorkerThreadPool.add_group_task(_make.bind(0), _places.size())
	WorkerThreadPool.wait_for_group_task_completion(task)
	var again := _replace_repeats()
	var data := {"trail": _made.slice(0, trail_size), "daily": _made.slice(trail_size)}
	var args := OS.get_cmdline_user_args()
	var out := args[1] if args.size() == 2 and args[0] == "--out" else BoardLibrary.PATH
	var file := FileAccess.open(out, FileAccess.WRITE)
	if file == null:
		printerr("can't write ", out)
		quit(1)
		return
	file.store_string(_json(data))
	file.close()
	print("wrote %d trail and %d daily boards (%d repeats remade)" % [
		trail_size, BoardLibrary.DAYS, again
	])
	quit()


func _make(place: int, attempt: int) -> void:
	var rng := Mulberry32.new(SEED + place * 7919 + attempt * 104729)
	var wanted: String = _places[place][1]
	while true:
		var b := Generator.generate(_places[place][0], rng)
		var technique := Logic.hardest(b)
		var fits := technique == 1 if place == 0 else technique > 0
		if fits and String(Logic.grade(technique)) == wanted:
			var digits := ""
			for column in b.solution:
				digits += str(column)
			_made[place] = [b.text(), digits, wanted]
			return


func _replace_repeats() -> int:
	var seen := {}
	var again := 0
	for place in _made.size():
		var attempt := 1
		while seen.has(_canonical(place)):
			_make(place, attempt)
			attempt += 1
			again += 1
		seen[_canonical(place)] = true
	return again


func _canonical(place: int) -> String:
	return Board.parse(_made[place][0], PackedInt32Array()).canonical()


## One board per line, so changes show in a diff.
func _json(data: Dictionary) -> String:
	var parts := PackedStringArray()
	for key: String in data:
		var lines := PackedStringArray()
		for entry: Array in data[key]:
			lines.append(JSON.stringify(entry))
		parts.append('"%s": [\n%s\n]' % [key, ",\n".join(lines)])
	return "{%s}\n" % ",\n".join(parts)
