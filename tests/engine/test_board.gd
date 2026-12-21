extends GutTest

const EASY := "AABBC/BBBCC/DDDCC/DDDEC/DDEEE"
const SOLUTION: Array[int] = [0, 2, 4, 1, 3]


func _easy() -> Board:
	return Board.parse(EASY, PackedInt32Array(SOLUTION))


func test_parse_reads_size_and_territories() -> void:
	var b := _easy()
	assert_eq(b.n, 5)
	assert_eq(b.territories[0], b.territories[1])
	assert_ne(b.territories[1], b.territories[2])
	assert_eq(b.text(), EASY)


func test_connected() -> void:
	assert_true(_easy().territories_connected())
	var split := Board.parse("ABA/BBC/CCC", PackedInt32Array([0, 1, 2]))
	assert_false(split.territories_connected())


func test_sees() -> void:
	var b := _easy()
	assert_true(b.sees(0, 4), "row")
	assert_true(b.sees(0, 20), "column")
	assert_true(b.sees(2, 5), "territory B")
	assert_true(b.sees(18, 24), "diagonal")
	assert_false(b.sees(0, 7))
	assert_false(b.sees(0, 0), "not itself")


func test_units_are_rows_columns_and_territories() -> void:
	var units := _easy().units()
	assert_eq(units.size(), 15)
	assert_eq(units[0], PackedInt32Array([0, 1, 2, 3, 4]))
	assert_eq(units[5], PackedInt32Array([0, 5, 10, 15, 20]))
	assert_eq(units[10], PackedInt32Array([0, 1]))


func test_canonical_ignores_rotation_mirror_and_labels() -> void:
	var b := _easy()
	var mirrored := PackedInt32Array()
	var turned := PackedInt32Array()
	for r in 5:
		for c in 5:
			mirrored.append(4 - b.territories[r * 5 + 4 - c])
			turned.append(b.territories[(4 - c) * 5 + r])
	assert_eq(Board.create(5, mirrored, b.solution).canonical(), b.canonical())
	assert_eq(Board.create(5, turned, b.solution).canonical(), b.canonical())
	var other := Board.parse("AABBC/ABBCC/ADDCC/DDDEC/DDEEE", b.solution)
	assert_ne(other.canonical(), b.canonical())
