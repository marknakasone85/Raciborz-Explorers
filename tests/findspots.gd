extends Node
## Looks for places among the blocks of flats for small surprises (--test=findspots, no window, a minute): open ground beside a big house, far from everything there is already, with a way there from the Rynek. Prints them, and the wall beside each.
var town: Node3D
func _ready() -> void:
	while not town.ways.ready_:
		await get_tree().create_timer(0.1).timeout
	var P := preload("res://scripts/data/places.gd")
	var busy: Array = []
	for q: Array in P.LIST:
		if q[0] == "centre":
			busy.append(Vector2(q[2], q[3]))
	for k: String in town.life.People.LIST:
		if str(town.life.People.LIST[k].get("map", "centre")) == "centre":
			busy.append(town.life.People.LIST[k]["at"])
	var good: Array = []
	var space := town.get_world_3d().direct_space_state
	for x in range(-1080, 1081, 12):
		for z in range(-1080, 1081, 12):
			var p := Vector2(x, z)
			if town.pixel(3, x, z).r > 0.02 or town.pixel(0, x, z).r > 0.3 or busy.any(func(b: Vector2) -> bool: return b.distance_to(p) < 75.0):
				continue
			var n := 0                                              # how much of what's round here is houses
			for i in range(-4, 5):
				for j in range(-4, 5):
					n += int(town.pixel(3, x + i * 9, z + j * 9).r > 0.05)
			if n < 16:
				continue
			var c: Vector2i = town.ways.cell(x, z)
			if town.ways.grid.is_point_solid(c):
				continue
			var y: float = town.height(x, z)
			var flat_ := true
			for d: Vector2 in [Vector2(3, 0), Vector2(-3, 0), Vector2(0, 3), Vector2(0, -3)]:
				flat_ = flat_ and absf(town.height(x + d.x, z + d.y) - y) < 0.25
			if not flat_:
				continue
			var best: Array = []                                    # the widest flat wall within 9 m
			for a in 16:
				var d := Vector3(sin(TAU * a / 16.0), 0, -cos(TAU * a / 16.0))
				var from := Vector3(x, y + 2.0, z)
				var h := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, from + d * 9.0, 1))
				if h.is_empty() or absf(h["normal"].y) > 0.1 or not str(h["collider"].get_path()).contains("Town"):
					continue
				var nn: Vector3 = h["normal"]
				var side := nn.cross(Vector3.UP)
				var ok := true
				for q: Vector2 in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, 3.5), Vector2(-3, 3.5), Vector2(3, 3.5)]:
					var t: Vector3 = h["position"] + side * q.x + Vector3.UP * q.y
					var g := space.intersect_ray(PhysicsRayQueryParameters3D.create(t + nn * 1.5, t - nn * 0.3, 1))
					ok = ok and not g.is_empty() and absf((g["position"] - h["position"]).dot(nn)) < 0.06
				if ok and (best.is_empty() or from.distance_to(h["position"]) < best[2]):
					best = [h["position"], nn, from.distance_to(h["position"])]
			if best.is_empty() or best[2] < 2.0:
				continue
			good.append([p, n, best])
	print("candidates ", good.size())
	good.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	var out: Array = []
	for q: Array in good:
		if out.size() >= 26 or out.any(func(o: Array) -> bool: return o[0].distance_to(q[0]) < 140.0):
			continue
		var r: Array = town.ways.route(town.start_place(), Vector3(q[0].x, town.height(q[0].x, q[0].y), q[0].y))
		if r.size() < 2 or Vector2(r[-1].x - q[0].x, r[-1].z - q[0].y).length() > 2.5 or Vector2(r[-2].x - r[-1].x, r[-2].z - r[-1].z).length() > 160.0:
			continue
		out.append(q)
		print("SPOT %d  %.0f, %.0f  houses %d  wall at %.2f, %.2f, %.2f  facing %.3f, %.3f  %.1f m away" % [out.size(), q[0].x, q[0].y, q[1], q[2][0].x, q[2][0].y, q[2][0].z, q[2][1].x, q[2][1].z, q[2][2]])
	print("RESULT ALL GOOD")
	get_tree().quit()
