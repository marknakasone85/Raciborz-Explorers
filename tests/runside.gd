extends "res://tests/play10.gd"
## The toboggan run (--test=runside --map=east --part=across): walk over it from both sides, at many places
func across() -> void:
	var l_: Array = town.arboretum.run_line()
	var bad := 0
	var n := 0
	for i in range(4, l_.size() - 4, 5):
		var d: Vector2 = (l_[i + 1] - l_[i]).normalized().orthogonal()
		for e: float in [-1.0, 1.0]:
			var a: Vector2 = l_[i] + d * 2.6 * e
			var p := Vector3(a.x, town.floor_at(a.x, a.y) + 0.1, a.y)
			if not w.fits(p):
				continue
			n += 1
			w.place(p, 0.0)
			w.drive = Vector3(-d.x * e, 0, -d.y * e) * 4.0
			await wait(1.5)
			w.drive = Vector3.INF
			if (Vector2(w.global_position.x, w.global_position.z) - l_[i]).dot(d * e) > -0.8:
				bad += 1
				print("stopped at %s" % w.global_position)
	ok(bad == 0 and n > 10, "across the run %d times, stopped %d times" % [n, bad])
