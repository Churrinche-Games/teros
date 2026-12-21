extends GutTest


func test_every_shipped_board_gets_clear_grounds() -> void:
	var library := BoardLibrary.new()
	var similar := 0
	for i in library.trail_count() + BoardLibrary.DAYS:
		var b := (
			library.trail(i)
			if i < library.trail_count()
			else library.daily(i - library.trail_count())
		)
		var grounds := Grounds.assign(b)
		var used := {}
		for g in grounds:
			used[g] = true
		if used.size() != b.n:
			fail_test("board %d repeats a ground" % i)
		for cell in b.n * b.n:
			for next in b.neighbours(cell):
				if b.same_territory(cell, next):
					continue
				if Grounds.look_alike(grounds[b.territories[cell]], grounds[b.territories[next]]):
					similar += 1
	assert_eq(similar, 0, "neighbours never look alike")


func test_the_same_board_always_looks_the_same() -> void:
	var b := BoardLibrary.new().trail(50)
	assert_eq(Grounds.assign(b), Grounds.assign(b))


func test_every_ground_has_a_picture() -> void:
	for g in Grounds.COUNT:
		assert_not_null(Grounds.texture(g))


func test_pictures_stay_loaded() -> void:
	var id := Grounds.texture(3).get_instance_id()
	assert_true(is_instance_id_valid(id))
