extends Node
## How to get there (/root/Town/Ways): a net of squares over the whole map, streets easiest, grass harder, houses and water shut, bridges open. Made on a thread while you're already playing.
##   route(from, to) -> the way, corner by corner (Vector3s), or [] if there's none yet

const W := 800                          # squares along a side: 3 m in the town, 5 m on the eastern map
var town: Node3D
var grid := AStarGrid2D.new()
## The arboretum again in squares of a metre: 5 m is too coarse for fences with gates, hedges and trees
var FINE := Rect2i(355, -1945, 205, 365)               # (in the town: the pools, up to their bus stop)
var fine: AStarGrid2D
var ready_ := false
var _job := -1
var _side := 3.0


func _ready() -> void:
	_side = town.half * 2.0 / W
	var pics: Array[Image] = []
	for i in 4:
		pics.append(town._pics[i].duplicate())
	var cars: Array = []
	var street: Node = town.get_node_or_null("Street")
	if street:
		for p: Dictionary in street.parked:
			for e: float in [0.0, 2.3, -2.3]:              # its middle is shut, and round its two ends it's better to go wide
				var o: Vector3 = p["t"] * Vector3(0, 0, e)
				cars.append(Vector3(o.x, absf(e), o.z))
	var shut: Array = []                                  # things built by hand: the seats and trees on the Rynek, the castle's walls, what stands in the arboretum
	if town.rynek:
		shut = town.Rynek.blocks(0)
		shut.append([-1.0, 3.5, 4.5])
		shut.append_array(town.lido.blocks)
		for h: Node3D in _halls():
			shut.append_array(h.blocks)
		shut.append_array(town.fishing.blocks)
		shut.append_array((town.sights.blocks if town.sights else []) + (town.finds.blocks if town.finds else []) + (town.walls.blocks if town.walls else []))
		shut.append_array(town.feasts.blocks if town.feasts else [])
		var sh: Array = town._shell_place()                      # the concert shell in Park Roth
		for i in 9:
			var o := Vector2(sh[0], sh[1]) + Vector2(cos(sh[2]), -sin(sh[2])) * (i - 4) * 1.15
			shut.append([o.x, o.y, 0.6])
		for i in 21:
			shut.append([90.3, -413.0 + i * 1.5, 0.75])
			shut.append([19.5, -412.0 + i * 1.9, 0.75])
		for i in 14:
			shut.append([83.6 + i * 1.5, -420.9, 0.7])
			shut.append([83.6 + i * 1.5, -414.0, 0.7])
	elif town.arboretum:
		shut = town.arboretum.blocks + (town.forest.blocks if town.forest else []) + (town.dam.blocks if town.dam else []) + (town.bison.blocks if town.bison else []) + (town.ranch.blocks if town.ranch else []) + (town.fishing.blocks if town.fishing else [])
	elif town.reserve:
		shut = town.reserve.blocks + town.rails.blocks
	elif town.castle:
		shut = town.castle.blocks
	if town.map == "centre":
		FINE = Rect2i(-92, -746, 172, 138)
	elif town.map == "north":
		FINE = Rect2i(-262, 4, 76, 92)                                        # (the tower and the hide by the ponds)
	elif town.map == "south":
		FINE = Rect2i(-48, -38, 86, 84)                                       # (the castle)
	_job = WorkerThreadPool.add_task(_make.bind(pics, cars, shut), false, "ways")


func _exit_tree() -> void:
	if _job >= 0:
		WorkerThreadPool.wait_for_task_completion(_job)


func cell(x: float, z: float) -> Vector2i:
	return Vector2i(clampi(int((x + town.half) / _side), 0, W - 1), clampi(int((z + town.half) / _side), 0, W - 1))


func _mid(c: Vector2i) -> Vector2:
	return (Vector2(c) + Vector2.ONE * 0.5) * _side - Vector2.ONE * town.half


func _make_fine(houses: Image, cars: Array, shut: Array) -> void:
	var g := AStarGrid2D.new()
	g.region = FINE
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.update()
	var n := houses.get_width()
	for z in range(FINE.position.y, FINE.end.y):
		for x in range(FINE.position.x, FINE.end.x):
			for q: Vector2 in [Vector2(-0.4, -0.4), Vector2(0.4, -0.4), Vector2(-0.4, 0.4), Vector2(0.4, 0.4)]:
				if houses.get_pixel(clampi(int((x + q.x + town.half) / (town.half * 2.0) * n), 0, n - 1), clampi(int((z + q.y + town.half) / (town.half * 2.0) * n), 0, n - 1)).r > 0.1:
					g.set_point_solid(Vector2i(x, z))
					break
	for w: Dictionary in town.head["water"]:
		for c: Array in w["cells"]:
			var o := Vector2(float(c[0]) * town.cell - town.half, float(c[1]) * town.cell - town.half)
			for v in int(ceilf(town.cell)) + 1:
				for u in int(ceilf(town.cell)) + 1:
					var q := Vector2i(roundi(o.x + u), roundi(o.y + v))
					if FINE.has_point(q):
						g.set_point_solid(q)
	for q: Array in shut + cars.map(func(p: Vector3) -> Array: return [p.x, p.z, 1.0]):
		var r: float = float(q[2]) + 0.45 if q.size() > 2 else 1.4
		for v in range(int(floorf(q[1] - r)), int(ceilf(q[1] + r)) + 1):
			for u in range(int(floorf(q[0] - r)), int(ceilf(q[0] + r)) + 1):
				if Vector2(u - q[0], v - q[1]).length() < r and FINE.has_point(Vector2i(u, v)):
					g.set_point_solid(Vector2i(u, v))
	fine = g


func _make(pics: Array[Image], cars: Array, shut: Array) -> void:
	if town.arboretum or town.lido or town.reserve or town.castle:
		var h: Image = pics[3].duplicate()
		var run: Array = town.arboretum.RUN.map(func(q: Vector2) -> Array: return [q.x, q.y]) if town.arboretum else []
		for q: Array in town.head["stops"]:                     # (and the shelters at the bus stops)
			for i in 5:
				run.append([q[1] + cos(q[3]) * (i - 2) * 0.9 - sin(q[3]) * 0.5, q[2] - sin(q[3]) * (i - 2) * 0.9 - cos(q[3]) * 0.5, 0.5])
		_make_fine(h, cars, shut + run)
		if town.reserve or town.castle:                              # (on the small maps in the north and the south the big squares are fine enough to go round a shelter)
			shut = shut + run
	var b: Array[PackedByteArray] = []
	for im in pics:
		im.clear_mipmaps()
		im.convert(Image.FORMAT_RGBA8)
		im.resize(W, W, Image.INTERPOLATE_TRILINEAR if im.get_width() > W * 2 else Image.INTERPOLATE_BILINEAR)
		b.append(im.get_data())
	grid.region = Rect2i(0, 0, W, W)
	grid.cell_size = Vector2(_side, _side)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for j in W:
		for i in W:
			var k := (j * W + i) * 4
			if b[3][k] > 40:
				grid.set_point_solid(Vector2i(i, j))
				continue
			var hard := maxi(b[0][k], maxi(b[0][k + 1], maxi(int(b[0][k + 2] * 0.9), int(b[1][k] * 0.8))))          # asphalt, pavement, paths, yards
			if hard < 100:
				grid.set_point_weight_scale(Vector2i(i, j), 2.6)
	for w: Dictionary in town.head["water"]:
		for c: Array in w["cells"]:
			var o := Vector2(float(c[0]) * town.cell - town.half, float(c[1]) * town.cell - town.half)
			for v in int(ceilf(town.cell / _side)) + 1:
				for u in int(ceilf(town.cell / _side)) + 1:
					grid.set_point_solid(cell(minf(o.x + u * _side, o.x + town.cell - 0.1), minf(o.y + v * _side, o.y + town.cell - 0.1)))
	for d: Dictionary in town.head["decks"]:
		if d.get("rail", false):
			continue
		var pts: Array = d["pts"]
		for i in pts.size() - 1:
			var a := Vector2(pts[i][0], pts[i][2])
			var e := Vector2(pts[i + 1][0], pts[i + 1][2])
			if i == 0:                                          # (and a little further than the bridge at both ends: its ramps, and the bank)
				a += (a - e).normalized() * 12.0
			if i == pts.size() - 2:
				e += (e - a).normalized() * 12.0
			for s in int(a.distance_to(e) / 1.0) + 1:
				var wide := maxf(0.0, float(d["w"]) * 0.5 - 1.2)          # (as wide as you can walk on it: a chain of single squares has no way across its corners)
				for o in int(wide * 2.0 / 1.5) + 1:
					var p := a.move_toward(e, s * 1.0) + (e - a).normalized().orthogonal() * (o * 1.5 - wide)
					grid.set_point_solid(cell(p.x, p.y), false)
					grid.set_point_weight_scale(cell(p.x, p.y), 1.0)
	for p: Vector3 in cars:
		var c := cell(p.x, p.z)
		if p.y == 0.0:
			grid.set_point_solid(c)
		elif not grid.is_point_solid(c):
			grid.set_point_weight_scale(c, 7.0)
	if town.arboretum:                                       # (the toboggan run has sides)
		for q: Vector2 in town.arboretum.RUN:
			shut.append([q.x, q.y])
	for d: Dictionary in town.head["decks"]:                               # a railway bridge over a street that isn't dug out as deep as it really is: too low to walk under, too high to step onto. Round it
		if not d.get("rail", false):
			continue
		var pts: Array = d["pts"]
		for i in pts.size() - 1:
			var a := Vector3(pts[i][0], pts[i][1], pts[i][2])
			var bb := Vector3(pts[i + 1][0], pts[i + 1][1], pts[i + 1][2])
			var long := Vector2(bb.x - a.x, bb.z - a.z).length()
			var side := Vector2(bb.z - a.z, a.x - bb.x).normalized()
			for j in ceili(long) + 1:
				var o := a.lerp(bb, float(j) / ceili(long))
				for k: float in [-2.9, -1.9, -1.0, 0.0, 1.0, 1.9, 2.9]:
					var u := o.x + side.x * k
					var v := o.z + side.y * k
					var over: float = o.y - town.height(u, v)
					if over > 0.45 and over < 3.0:
						grid.set_point_solid(cell(u, v))
	for q: Array in shut + SNAGS[town.map]:
		grid.set_point_solid(cell(q[0], q[1]))
	for q: Vector2 in OPEN if town.map == "centre" else []:
		grid.set_point_solid(cell(q.x, q.y), false)
	_feel_first.call_deferred()


## Something solid that no picture shows (tests/roads.gd found them: its "stuck at", and the square ahead of it)
## Places full of small things (the column, seats, huts at Christmas, the piece of town wall, the cemetery): there every square is felt for with the hand, once everything stands: whatever's solid within 1.2 m of its middle shuts it
const FEEL := {"centre": [Rect2(-30, -36, 66, 96), Rect2(4, 300, 48, 32), Rect2(234, -720, 34, 34), Rect2(-76, 610, 42, 56), Rect2(43, 14, 26, 24), Rect2(-110, 60, 32, 32), Rect2(-122, 762, 23, 20), Rect2(-272, 654, 40, 36), Rect2(-37, -362, 14, 12), Rect2(-704, -478, 21, 20), Rect2(58, -636, 20, 20), Rect2(98, -138, 38, 18), Rect2(138, -70, 26, 50), Rect2(120, 242, 44, 36), Rect2(-194, 220, 26, 22), Rect2(-218, -268, 14, 48), Rect2(-206, -264, 64, 24)], "east": [], "north": [], "south": []}
var _felt: Array = []
func _feel_first() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	feel()
	ready_ = true


func feel() -> void:
	for c: Vector2i in _felt:
		grid.set_point_solid(c, false)
	_felt.clear()
	var q := PhysicsShapeQueryParameters3D.new()
	var y := CylinderShape3D.new()
	y.radius = 1.2
	y.height = 1.0
	q.shape = y
	if town.walker:
		q.exclude = [town.walker.get_rid()]
	var space := town.get_world_3d().direct_space_state
	for r: Rect2 in FEEL[town.map]:
		y.radius = 1.2 if r.size.x > 60.0 else (1.0 if r.position.y < -600.0 or r.position.y > 650.0 or r.position.y < -400.0 else (1.2 if r.size.x < 40.0 and r.position.y < 100.0 else 1.55))          # (the piece of town wall runs between two squares; the cemetery's paths are narrow, and its wall lies on their middles)
		var a := cell(r.position.x, r.position.y)
		var b := cell(r.end.x, r.end.y)
		for i in range(a.x, b.x + 1):
			for j in range(a.y, b.y + 1):
				var c := Vector2i(i, j)
				if grid.is_point_solid(c):
					continue
				var m := _mid(c)
				q.transform.origin = Vector3(m.x, town.floor_at(m.x, m.y) + 1.15, m.y)
				if not space.intersect_shape(q, 1).is_empty():
					_felt.append(c)
	for c: Vector2i in _felt:
		grid.set_point_solid(c)
	for r: Rect2 in FEEL[town.map]:                                       # pockets nobody can walk into (behind a hedge of beds, say) are shut as well
		var a := cell(r.position.x, r.position.y) - Vector2i.ONE * 2
		var b := cell(r.end.x, r.end.y) + Vector2i.ONE * 2
		var seen := {}
		var todo: Array[Vector2i] = []
		for i in range(a.x, b.x + 1):
			for j in range(a.y, b.y + 1):
				var c := Vector2i(i, j)
				if (i in [a.x, b.x] or j in [a.y, b.y]) and grid.region.has_point(c) and not grid.is_point_solid(c):
					seen[c] = true
					todo.append(c)
		while not todo.is_empty():
			var c: Vector2i = todo.pop_back()
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var e := c + d
				if e.x >= a.x and e.y >= a.y and e.x <= b.x and e.y <= b.y and grid.region.has_point(e) and not seen.has(e) and not grid.is_point_solid(e):
					seen[e] = true
					todo.append(e)
		for i in range(a.x, b.x + 1):
			for j in range(a.y, b.y + 1):
				var c := Vector2i(i, j)
				if grid.region.has_point(c) and not grid.is_point_solid(c) and not seen.has(c):
					grid.set_point_solid(c)
					_felt.append(c)


const SNAGS := {"centre": [[-676.2, -618.8]], "east": [[-55.5, -758.4], [-120.0, 371.5]], "north": [], "south": []}
## Gateways narrower than a square
const OPEN := [Vector2(112, -417.4), Vector2(108, -417.4), Vector2(104, -417.3), Vector2(100, -417.3), Vector2(96, -417.3), Vector2(92, -417.2), Vector2(89, -417.2), Vector2(86, -417.2), Vector2(83, -417.2), Vector2(80, -417.2)]


func _open(c: Vector2i, grid: AStarGrid2D = self.grid) -> Vector2i:                     # the nearest open square
	for r in 14:
		var best := Vector2i(-1, -1)
		var far := 1e9
		for i in range(-r, r + 1):
			for j in range(-r, r + 1):
				var q := c + Vector2i(i, j)
				if maxi(absi(i), absi(j)) == r and grid.region.has_point(q) and not grid.is_point_solid(q) and Vector2(i, j).length() < far:
					far = Vector2(i, j).length()
					best = q
		if best.x >= 0:
			return best
	return c


## The open square for somebody who stands on a shut one: the nearest that has nothing solid in between (not the far side of the table you're standing at)
func _beside(p: Vector3) -> Vector2i:
	var c := cell(p.x, p.z)
	if grid.region.has_point(c) and not grid.is_point_solid(c):
		return c
	var space := town.get_world_3d().direct_space_state
	var usual := _open(c)
	if not _between(space, p, usual):
		return usual
	var best := Vector2i(-1, -1)
	var far := 1e9
	for i in range(-3, 4):
		for j in range(-3, 4):
			var q := c + Vector2i(i, j)
			if not grid.region.has_point(q) or grid.is_point_solid(q):
				continue
			var m := _mid(q)
			var d := Vector2(p.x, p.z).distance_to(m)
			if d >= far:
				continue
			if _between(space, p, q):
				d += 7.0
			if d < far:
				far = d
				best = q
	return best if best.x >= 0 else usual


## Is there something solid between here and the middle of that square?
func _blocked(a: Vector3, b: Vector3) -> bool:                            # as wide as you are, up to 12 m
	var space := town.get_world_3d().direct_space_state
	var d := (b - a) * Vector3(1, 0, 1)
	if d.length() < 0.2:
		return false
	var e := a + d.limit_length(12.0)
	var side := d.normalized().cross(Vector3.UP) * 0.34
	for s: float in [-1.0, 1.0]:
		var r := PhysicsRayQueryParameters3D.create(a + side * s + Vector3.UP * 0.6, Vector3(e.x, town.floor_at(e.x, e.z), e.z) + side * s + Vector3.UP * 0.6, 1)
		if town.walker:
			r.exclude = [town.walker.get_rid()]
		if not space.intersect_ray(r).is_empty():
			return true
	return false


func _between(space: PhysicsDirectSpaceState3D, p: Vector3, q: Vector2i) -> bool:
	var m := _mid(q)
	var r := PhysicsRayQueryParameters3D.create(Vector3(p.x, town.floor_at(p.x, p.z) + 0.6, p.z), Vector3(m.x, town.floor_at(m.x, m.y) + 0.6, m.y), 1)
	if town.walker:
		r.exclude = [town.walker.get_rid()]
	return not space.intersect_ray(r).is_empty()


func _clear(a: Vector2i, b: Vector2i, most: float, grid: AStarGrid2D = self.grid) -> bool:
	var n := int(Vector2(b - a).length() * 2.0) + 1
	for i in n + 1:
		var p := Vector2(a).lerp(Vector2(b), float(i) / n)
		var c := Vector2i(roundi(p.x), roundi(p.y))
		if grid.is_point_solid(c) or grid.get_point_weight_scale(c) > most:
			return false
	return true


func _in_fine(p: Vector3) -> bool:
	return fine != null and FINE.grow(-3).has_point(Vector2i(roundi(p.x), roundi(p.z)))


func _halls() -> Array:
	return ([town.sowa, town.museum, town.geo] + town.houses).filter(func(h: Variant) -> bool: return h != null)


func _within(k: String, from: Vector3, to: Vector3) -> Array:          # inside one house: straight, or the way its hall says
	return [from, to] if not k.begins_with("hall:") else town.get_node(k.substr(5)).inner(from, to)


## Just outside a shop's door, and just inside it; [] if that isn't in a shop
func _door(p: Vector3) -> Array:
	if town.fishing and town.fishing.floor_in(p.x, p.z) > -900.0:          # a jetty: on at its beginning, never through the water beside it
		return ["jetty"] + town.fishing.doorway(p.y)
	for h: Node3D in _halls():
		if h.holds(Vector3(p.x, h.F + 1.0, p.z)):
			return ["hall:" + h.name] + h.doorway(p.y)
	var k: String = town.rooms.inside(p + Vector3.UP * 0.5) if town.rooms else ""
	if not k.begins_with("shop_") or k == "shop_brewery":
		return []
	var c: Dictionary = town.rooms.shop_plan(k.trim_prefix("shop_"))
	var out: Array = [k]
	for u: float in [-1.5, 1.3]:
		var q: Vector2 = c["door"] + c["x"] * u
		out.append(Vector3(q.x, p.y, q.y))
	return out


func route(from: Vector3, to: Vector3) -> Array:
	if not ready_:
		return []
	var a := _door(from)
	var b := _door(to)
	if not a.is_empty() and not b.is_empty() and a[0] == b[0]:
		return _within(a[0], from, to)
	if a.is_empty() and b.is_empty():
		return _outside(from, to)
	var way := _outside(from if a.is_empty() else a[1], to if b.is_empty() else b[1])          # (in and out by the door, never through the wall beside it)
	if way.is_empty():
		return way
	var leave_: Array = [] if a.is_empty() else _within(a[0], from, a[2])
	var enter: Array = [] if b.is_empty() else _within(b[0], b[2], to)
	return leave_ + way + enter


func _outside(from: Vector3, to: Vector3) -> Array:
	if _in_fine(from) and _in_fine(to):
		return _route_fine(from, to)
	var out := _route(from, to)
	if out.size() > 2 and _in_fine(to):                       # from outside: the streets as far as the wood, and from there the fine squares
		for i in range(1, out.size() - 1):
			if _in_fine(out[i]):
				var rest := _route_fine(out[i], to)
				return out.slice(0, i) + rest if not rest.is_empty() else out
	if out.size() > 2 and _in_fine(from):
		for i in range(out.size() - 2, 0, -1):
			if _in_fine(out[i]):
				var first := _route_fine(from, out[i])
				return first + out.slice(i + 1) if not first.is_empty() else out
	return out


func _route_fine(from: Vector3, to: Vector3) -> Array:
	var ids: Array[Vector2i] = fine.get_id_path(_open(Vector2i(roundi(from.x), roundi(from.z)), fine), _open(Vector2i(roundi(to.x), roundi(to.z)), fine))
	if ids.is_empty():
		return []
	var out: Array = [from]
	var i := 0
	while i < ids.size() - 1:
		var j := i + 1
		while j + 1 < ids.size() and j - i < 40 and _clear(ids[i], ids[j + 1], 9.0, fine):
			j += 1
		out.append(Vector3(ids[j].x, town.floor_at(ids[j].x, ids[j].y), ids[j].y))
		i = j
	if out.size() > 1 and Vector2(out[-1].x - to.x, out[-1].z - to.z).length() < 1.0:
		out.pop_back()
	out.append(to)
	return out


func _route(from: Vector3, to: Vector3) -> Array:
	var a := _beside(from)
	var b := _beside(to)
	var ids: Array[Vector2i] = grid.get_id_path(a, b)
	if ids.is_empty():
		return []
	var out: Array = [from]
	var i := 0
	while i < ids.size() - 1:                             # as far as you can see from each corner, without going onto anything harder
		var most := grid.get_point_weight_scale(ids[i])
		var j := i + 1
		while j + 1 < ids.size() and j - i < 40:
			most = maxf(most, grid.get_point_weight_scale(ids[j + 1]))
			if not _clear(ids[i], ids[j + 1], maxf(1.0, minf(most, 2.6))):
				break
			j += 1
		var p := _mid(ids[j])
		out.append(Vector3(p.x, town.floor_at(p.x, p.y), p.y))
		i = j
	if out.size() > 1 and _blocked(from, out[1]):         # (first clear of whatever you're standing at: the nearest open square from which you can go on)
		var best := Vector3.INF
		var far := 1e9
		for i_ in range(-2, 3):
			for j_ in range(-2, 3):
				var q := cell(from.x, from.z) + Vector2i(i_, j_)
				if not grid.region.has_point(q) or grid.is_point_solid(q):
					continue
				var m := _mid(q)
				var v := Vector3(m.x, town.floor_at(m.x, m.y), m.y)
				var d := v.distance_to(from) + v.distance_to(out[1])
				if d < far and not _blocked(from, v) and not _blocked(v, out[1]):
					far = d
					best = v
		if best != Vector3.INF:
			out.insert(1, best)
	if out.size() > 1 and Vector2(out[-1].x - to.x, out[-1].z - to.z).length() < _side:          # (the middle of the last square isn't where you're going)
		out.pop_back()
	out.append(to)
	return out


static func length(r: Array) -> float:
	var l := 0.0
	for i in r.size() - 1:
		l += Vector2(r[i].x - r[i + 1].x, r[i].z - r[i + 1].z).length()
	return l
