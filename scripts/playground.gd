extends Node3D
## The playground in Park Roth (/root/Town/Playground; asked: "make it look real"): where the real one is, inside its own fence, after the owner's photos: islands of sand with logs round them, two dark towers with a bridge, the little house with a red roof, a seesaw, tyres. What stands exactly where is a guess.
## The swing, the slide and the roundabout are just for fun (yard_ride.gd); Zuzia's hopscotch ("klasy": klasy_game.gd) and Antek's tag ("berek": in here, on your own feet) have stars; and there's something in the sand every day.
##   prepare(town) levels the ground before it's built; offer/use/talk as everywhere; task > 0 while tag's being played

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Folk := preload("res://scripts/folk.gd")
const AT := Vector2(-252.5, 674.5)                 # the real one (OpenStreetMap has its fence, the owner's photos what stands in it): at the north-west end of the park
const TURN := -0.576                               # and it lies at a slant: everything in here is counted along it (x along, y across), and loc() and w() turn that into places
const HALF := Vector2(17.0, 14.0)                  # a box round all of it
const Y := 9.05                                    # the ground there, once it's level
const FENCE := [Vector2(-11.5, -7.0), Vector2(-17.3, 3.3), Vector2(-14.6, 5.4), Vector2(-10.1, 8.3), Vector2(-3.6, 7.8), Vector2(1.8, 7.7), Vector2(8.1, 8.1), Vector2(11.5, 6.6), Vector2(15.0, -6.4), Vector2(5.3, -7.7), Vector2(-2.1, -7.8)]
const GATES := [Vector2(5.3, -7.7), Vector2(-14.6, 5.4)]          # each is this wide to both sides of its place:
const GATE := 1.25
const PATH := Rect2(3.6, -26.0, 3.6, 19.0)         # paved, from the first gate to the park's own path: Zuzia's squares are on it
const ISLES := [[Vector2(-2.6, -1.2), Vector2(5.4, 4.2)], [Vector2(8.6, -2.2), Vector2(3.9, 3.7)], [Vector2(2.4, 5.1), Vector2(1.8, 1.8)]]          # sand with short logs round it: middle, how far
const SWINGS := Vector2(-4.8, 5.35)
const SEATS := [-0.85, 0.85]                       # yours, and the one that's taken
const ROPE := 1.80
const TOP := 2.30
const DECK := 1.55
const SLIDES := [Vector2(-0.6, -2.0), Vector2(-5.4, -2.0), Vector2(8.4, -3.7)]          # steel, black, and the red one of the little house
const SLIDE := Vector2(-0.6, -2.0)
const SPIN := Vector2(8.2, 5.0)
const SAND := Vector2(2.4, 5.1)
const SAW := Vector2(-11.3, 0.4)
const HOP := Vector2(5.4, -9.4)                    # where hopscotch begins; it goes away from the gate
const ROWS := [[1], [2], [3], [4, 5], [6], [7, 8], [0]]
const STEP := 1.02                                 # from one row to the next
## Whatever tag has to go round: where from the middle, how far
const ROUND := [[Vector2(-7.3, 5.35), 1.2], [Vector2(-2.3, 5.35), 1.2], [Vector2(-4.8, 5.35), 1.5], [Vector2(-0.6, -2.0), 1.3], [Vector2(-0.6, -0.2), 0.9], [Vector2(-0.6, 1.3), 0.9], [Vector2(-0.6, 2.3), 0.8], [Vector2(-5.4, -2.0), 1.3], [Vector2(-5.4, -0.2), 0.9], [Vector2(-5.4, 1.3), 0.9],
	[Vector2(-5.4, 2.3), 0.8], [Vector2(-3.8, -2.0), 1.0], [Vector2(-2.2, -2.0), 1.0], [Vector2(-3.0, 1.0), 0.9], [Vector2(6.4, -3.9), 1.2], [Vector2(8.4, -3.7), 1.3], [Vector2(10.4, -3.9), 1.2], [Vector2(10.4, -2.3), 0.9], [Vector2(8.4, -1.9), 0.9], [Vector2(8.4, -0.4), 0.9], [Vector2(8.4, 0.6), 0.8], [Vector2(8.2, 5.0), 1.6]]
const FIELD := Rect2(-9.2, -6.3, 20.0, 13.1)       # where they run about
const SAND_HAS := [["A blue glass marble. Somebody's been looking for it for a long time.", "Niebieska szklana kulka. Ktoś jej pewnie długo szukał."], ["A snail's shell. The snail moved out, and nobody's moved in yet.", "Muszla ślimaka. Pusta: poprzedni lokator się nie zgłasza."],
	["A bottle cap. Rudi on the Rynek would be delighted!", "Kapsel. Rudi z Rynku byłby zachwycony!"], ["A little red spade without a handle. That's archaeology!", "Czerwona łopatka bez rączki. To już prawie archeologia!"],
	["A stone, quite round. The Oder rolled it smooth, for hundreds of years.", "Kamyk, zupełnie okrągły. Odra toczyła go i gładziła przez setki lat."], ["A button with an anchor on it. From a sailor? In Racibórz? Well, there are boats on the Oder.", "Guzik z kotwicą. Marynarz w Raciborzu? No cóż, po Odrze też się pływa."],
	["Another tunnel! Somebody's dug towards you from the other side.", "Drugi tunel! Ktoś kopał z naprzeciwka."], ["A dinosaur. Plastic, five centimetres long, very dangerous.", "Dinozaur. Plastikowy, pięć centymetrów długości, bardzo groźny."]]
const NAMES := ["Antek", "Tosia", "Franio", "Zuzia"]
const Heads := preload("res://scripts/heads.gd")
const KIDS := [["today", 1], ["today_w", 2], ["today", 12], ["today_w", 3]]          # (the same as people.gd's Antek and Zuzia)
var town: Node3D
var seats: Array[Node3D] = []
var disc: Node3D
var spinning := 0.0                                # (yard_ride.gd turns it when you're on it)
var riding := ""
var which := 0                                     # which slide you're at
var task := 0                                      # tag: which level
var clock := 0.0
var runners: Array = []                            # {node, p, v, breath, held, wander, name}
var _solids: Array = []
var _t := 0.0
var _others: Array[Node3D] = []                    # Tosia on the swing, Franio in the sand
var _springs: Array[Node3D] = []
var saw: Node3D                                    # the seesaw; its middle turns
var tilt := 0.22                                   # which end is down (yard_ride.gd moves it when you are on it)


static func frame() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, TURN), Vector3(AT.x, Y, AT.y))


## A place in here, for things that are put in here
static func loc(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(p.x, up, p.y)


## The same place in the town
static func w(p: Vector2, up := 0.0) -> Vector3:
	return frame() * loc(p, up)


static func into(p: Vector2) -> Vector2:
	return (p - AT).rotated(TURN)


static func _inside(q: Vector2, more := 0.0) -> bool:
	return PATH.grow(more).has_point(q) or Geometry2D.is_point_in_polygon(q, PackedVector2Array(FENCE)) or more > 0.0 and _off(q) < more


static func _off(q: Vector2) -> float:
	var d := 1e9
	for i in FENCE.size():
		d = minf(d, q.distance_to(Geometry2D.get_closest_point_to_segment(q, FENCE[i], FENCE[(i + 1) % FENCE.size()])))
	return d


static func prepare(t: Node3D) -> void:
	for j in range(int((AT.y - 40.0 + t.half) / t.cell), int((AT.y + 40.0 + t.half) / t.cell)):
		for i in range(int((AT.x - 40.0 + t.half) / t.cell), int((AT.x + 40.0 + t.half) / t.cell)):
			var p := into(Vector2(i * t.cell - t.half, j * t.cell - t.half))
			var flat := Rect2(PATH.position.x, -19.0, PATH.size.x, 12.0)
			var d := minf(p.distance_to(p.clamp(flat.position, flat.end)), 0.0 if Geometry2D.is_point_in_polygon(p, PackedVector2Array(FENCE)) else _off(p))
			if d < 9.0:
				var k: int = j * t.n + i
				t.hgt[k] = lerpf(Y, t.hgt[k], smoothstep(3.2, 9.0, d))
	t.head["trees"] = (t.head["trees"] as Array).filter(func(q: Array) -> bool: return not _inside(into(Vector2(q[0], q[1])), 1.3))
	var im: Image = t._pics[0]
	var walk: Image = t._pics[1]
	var s: float = im.get_width() / (float(t.half) * 2.0)
	for y in range(int((AT.y - 34.0 + t.half) * s), int((AT.y + 20.0 + t.half) * s) + 1):          # sand, and the paved path
		for x in range(int((AT.x - 22.0 + t.half) * s), int((AT.x + 28.0 + t.half) * s) + 1):
			var p := into(Vector2((x + 0.5) / s - t.half, (y + 0.5) / s - t.half))
			if PATH.grow(-0.2).has_point(p):
				im.set_pixel(x, y, Color(0, 0, 0, im.get_pixel(x, y).a))
				walk.set_pixel(x, y, Color(1, 0, 0, walk.get_pixel(x, y).a))
			elif Geometry2D.is_point_in_polygon(p, PackedVector2Array(FENCE)):
				im.set_pixel(x, y, Color(0, 0, 1, im.get_pixel(x, y).a))


func floor_in(x: float, z: float) -> float:
	if absf(x - AT.x) > 34.0 or absf(z - AT.y) > 34.0:
		return -999.0
	return Y if Geometry2D.is_point_in_polygon(into(Vector2(x, z)), PackedVector2Array(FENCE)) else -999.0


func _solid(p: Vector2, up: float, size: Vector3, turn := 0.0) -> void:
	_solids.append([loc(p, up + size.y * 0.5), size, turn])


func build() -> void:
	if town.map != "centre":
		return
	transform = frame()
	_fence()
	_isles()
	_swings()
	_towers()
	_house()
	_roundabout()
	_sandpit()
	_seesaw()
	_springers()
	_hopscotch()
	_round_about()
	var b := StaticBody3D.new()
	for q: Array in _solids:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		c.rotation.y = q[2]
		b.add_child(c)
	add_child(b)


const RED := Color(0.82, 0.15, 0.15)
const BLUE := Color(0.10, 0.38, 0.58)
const YELLOW := Color(0.95, 0.72, 0.12)
const GREEN := Color(0.10, 0.24, 0.18)
const TEAL := Color(0.30, 0.66, 0.62)
const WOOD := Color(0.62, 0.45, 0.27)
const TIMBER := Color(0.43, 0.27, 0.18)            # stained red-brown
const DARK := Color(0.15, 0.17, 0.20)              # boards of black plastic
const STEEL := Color(0.80, 0.82, 0.85)


## The green mesh fence, with a gap for each gate
func _fence() -> void:
	var k := Kit.new()
	var net := Kit.new()
	for i in FENCE.size():
		var a: Vector2 = FENCE[i]
		var b: Vector2 = FENCE[(i + 1) % FENCE.size()]
		var d := (b - a).normalized()
		if a in GATES:
			a += d * GATE
		if b in GATES:
			b -= d * GATE
		var long := a.distance_to(b)
		var turn := -atan2(d.y, d.x)
		var n := ceili(long / 2.5)
		for j in n + 1:
			k.at_ = Transform3D(Basis(Vector3.UP, turn), loc(a.lerp(b, float(j) / n), -0.2))
			k.box(Vector3.ZERO, Vector3(0.055, 1.42, 0.055), GREEN, Kit.PAINT, 0.006)
		k.at_ = Transform3D()
		_solid((a + b) * 0.5, -0.1, Vector3(long, 1.4, 0.10), turn)
		k.at_ = Transform3D(Basis(Vector3.UP, turn), loc((FENCE[i] + FENCE[(i + 1) % FENCE.size()]) * 0.5, -0.25))          # a kerb between the sand and the grass
		k.box(Vector3.ZERO, Vector3((FENCE[i] as Vector2).distance_to(FENCE[(i + 1) % FENCE.size()]) + 0.2, 0.285, 0.36), Color(0.52, 0.51, 0.48), Kit.BAKED, 0.015)
		k.at_ = Transform3D()
		var side := Vector3(-d.y, 0, d.x)
		for e: float in [1.0, -1.0]:
			for j in 7:
				var up := 0.05 + j * 0.185
				net.pane(loc(a, up), loc(b, up), loc(b, up + 0.010), loc(a, up + 0.010), side * e, GREEN, Kit.PAINT)
			for j in int(long / 0.075):
				var p := a + d * (j + 0.5) * 0.075
				var r := loc(d * 0.0032)
				net.pane(loc(p, 0.03) - r, loc(p, 0.03) + r, loc(p, 1.19) + r, loc(p, 1.19) - r, side * e, GREEN, Kit.PAINT)
	for x: float in [PATH.position.x, PATH.end.x]:                       # and along the path, as far as the ground's level
		k.box(loc(Vector2(x, -13.4), -0.25), Vector3(0.30, 0.275, 11.0), Color(0.52, 0.51, 0.48), Kit.BAKED, 0.015)
	k.put(self)
	net.put(self).visibility_range_end = 45.0


## Short logs on end round the sand, some old and green, some new
func _isles() -> void:
	var g := RandomNumberGenerator.new()
	g.seed = 1108
	for q: Array in ISLES:
		var k := Kit.new()
		var c: Vector2 = q[0]
		var r: Vector2 = q[1]
		var round_ := PI * (3.0 * (r.x + r.y) - sqrt((3.0 * r.x + r.y) * (r.x + 3.0 * r.y)))
		var n := int(round_ / 0.172)
		var a := 0.0
		for i in n:
			var p := c + Vector2(cos(a), sin(a)) * r
			a += round_ / n / Vector2(sin(a) * r.x, cos(a) * r.y).length()
			var col: Color = [Color(0.45, 0.38, 0.28), Color(0.40, 0.35, 0.27), Color(0.33, 0.33, 0.22), Color(0.58, 0.46, 0.29)][g.randi() % 4]
			var h := 0.42 + g.randf_range(-0.035, 0.035)
			k.at_ = Transform3D(Basis.from_euler(Vector3(g.randf_range(-0.05, 0.05), g.randf() * TAU, g.randf_range(-0.05, 0.05))), loc(p, -0.12))
			k.turn(Vector3.ZERO, [[0.084, 0.0], [0.084, h - 0.015], [0.070, h], [0.0001, h + 0.004]], col, Kit.WOOD, 9)
		k.put(self)
		var m := maxi(12, int(round_ / 0.9))
		for i in m:
			var p0 := c + Vector2.from_angle(TAU * i / m) * r
			var p1 := c + Vector2.from_angle(TAU * (i + 1) / m) * r
			_solid((p0 + p1) * 0.5, -0.1, Vector3(p0.distance_to(p1) + 0.05, 0.40, 0.17), -(p1 - p0).angle())


## How far from the logs (nought on them), for those who jump over
func _over_logs(p: Vector2) -> float:
	var up := 0.0
	for q: Array in ISLES:
		var r: Vector2 = q[1]
		var off := ((p - (q[0] as Vector2)) / r).length() - 1.0
		up = maxf(up, 0.40 * smoothstep(0.5, 0.05, absf(off) * minf(r.x, r.y)))
	return up


func _swings() -> void:
	var k := Kit.new()
	for e: float in [-2.4, 2.4]:
		for z: float in [-1.0, 1.0]:
			k.tube([loc(SWINGS + Vector2(e, z), -0.1), loc(SWINGS + Vector2(e, 0), TOP + 0.02)], 0.058, TIMBER, Kit.WOOD, 12)
			_solid(SWINGS + Vector2(e, z * 0.62), 0.0, Vector3(0.14, 1.6, 0.42))
	k.tube([loc(SWINGS + Vector2(-2.62, 0), TOP), loc(SWINGS + Vector2(2.62, 0), TOP)], 0.066, TIMBER, Kit.WOOD, 14)
	k.put(self)
	for x: float in SEATS:
		var n := Node3D.new()
		add_child(n)
		n.position = loc(SWINGS + Vector2(x, 0), TOP)
		var q := Kit.new()
		for s: float in [-0.24, 0.24]:
			q.tube([Vector3(s, 0, 0), Vector3(s, -ROPE, 0)], 0.009, Color(0.66, 0.68, 0.70), Kit.METAL, 6)
			q.ball(Vector3(s, 0, 0), Vector3.ONE * 0.035, Color(0.5, 0.5, 0.52), Kit.METAL, 10)
		q.box(Vector3(0, -ROPE - 0.03, 0), Vector3(0.52, 0.035, 0.20), RED if x > 0.0 else DARK, Kit.CLOTH, 0.014)
		q.put(n)
		seats.append(n)


## The way down a slide: k from 0 (sitting on top) to 1 (on the end of it); with the height in the middle number
static func chute(k: float, which := 0) -> Vector3:
	var s: Vector2 = SLIDES[which]
	var z := lerpf(s.y + 0.55, s.y + 4.55, k)
	var up := lerpf(DECK, 0.36, smoothstep(0.02, 0.90, k) * 0.75 + 0.25 * clampf(k / 0.86, 0.0, 1.0))
	return Vector3(s.x, up, z)


## The chute itself: what you slide on, and its two sides
func _chute(k: RefCounted, which: int, bed: Color, side: Color) -> void:
	var s: Vector2 = SLIDES[which]
	var kind: float = Kit.METAL if bed == STEEL else Kit.GLAZE
	for i in 22:
		var a := chute(i / 22.0, which)
		var b := chute((i + 1) / 22.0, which)
		var n := Vector3(0, b.z - a.z, a.y - b.y).normalized()
		var P := func(q: Vector3, x: float, up: float) -> Vector3: return q + Vector3(x, 0, 0) + n * up
		k.pane(P.call(a, -0.27, 0), P.call(a, 0.27, 0), P.call(b, 0.27, 0), P.call(b, -0.27, 0), n, bed, kind)
		k.pane(P.call(a, -0.27, -0.03), P.call(a, 0.27, -0.03), P.call(b, 0.27, -0.03), P.call(b, -0.27, -0.03), -n, bed.darkened(0.2), kind)
		for e: float in [-1.0, 1.0]:
			k.pane(P.call(a, e * 0.27, 0), P.call(a, e * 0.29, 0.17), P.call(b, e * 0.29, 0.17), P.call(b, e * 0.27, 0), Vector3(-e, 0, 0), side, Kit.GLAZE)
			k.pane(P.call(a, e * 0.31, -0.06), P.call(a, e * 0.31, 0.17), P.call(b, e * 0.31, 0.17), P.call(b, e * 0.31, -0.06), Vector3(e, 0, 0), side, Kit.GLAZE)
	for e: float in [-1.0, 1.0]:
		var rail: Array = []
		for i in 12:
			rail.append(chute(i / 11.0, which) + Vector3(e * 0.30, 0.175, 0))
		k.tube(rail, 0.018, side, Kit.GLAZE, 8)
		k.box(loc(s + Vector2(e * 0.20, 4.25), -0.05), Vector3(0.10, 0.36, 0.10), TIMBER, Kit.WOOD, 0.01)
	_solid(s + Vector2(0, 1.7), 0.0, Vector3(0.62, 1.5, 2.2))
	_solid(s + Vector2(0, 3.7), 0.0, Vector3(0.62, 0.6, 1.8))


## Four posts and a floor, and a ladder up the back
func _tower(k: RefCounted, at_: Vector2, deck: float, tall: float, half := 0.6, ladder := true) -> void:
	for x: float in [-half, half]:
		for z: float in [-half, half]:
			k.box(loc(at_ + Vector2(x, z), -0.1), Vector3(0.105, tall + 0.1, 0.105), TIMBER, Kit.WOOD, 0.014)
	for i in 6:
		k.box(loc(at_ + Vector2(0, lerpf(-half, half, (i + 0.5) / 6.0)), deck - 0.05), Vector3(half * 2.0 + 0.04, 0.045, half / 3.0 - 0.012), WOOD.darkened(0.15), Kit.WOOD, 0.006)
	for e: float in [-half, half]:
		k.box(loc(at_ + Vector2(0, e), deck - 0.17), Vector3(half * 2.0, 0.12, 0.05), TIMBER, Kit.WOOD, 0.008)
	_solid(at_, 0.0, Vector3(half * 2.0 + 0.1, 3.0, half * 2.0 + 0.1))
	if not ladder:
		return
	for x: float in [-0.27, 0.27]:
		k.tube([loc(at_ + Vector2(x, -half - 0.60), -0.05), loc(at_ + Vector2(x, -half - 0.04), deck), loc(at_ + Vector2(x, -half), deck + 0.60)], 0.026, TIMBER, Kit.WOOD, 10)
	for i in 6:
		var f := (i + 0.6) / 6.0
		var z := -half - lerpf(0.60, 0.04, f)
		k.tube([loc(at_ + Vector2(-0.27, z), deck * f), loc(at_ + Vector2(0.27, z), deck * f)], 0.020, STEEL, Kit.METAL, 8)


## The big one: two towers with black boards, a hanging bridge between them, a steel slide and a black one; and posts to jump from one to the next
func _towers() -> void:
	var k := Kit.new()
	for i in 2:
		var at_: Vector2 = SLIDES[i]
		_tower(k, at_, DECK, 2.95 if i == 0 else 2.55)
		var out := 0.60 if i == 0 else -0.60                              # (the side that isn't the bridge's)
		k.box(loc(at_ + Vector2(out, 0), DECK - 0.02), Vector3(0.022, 0.78, 1.12), DARK, Kit.PAINT, 0.006)
		k.box(loc(at_ + Vector2(out, 0), 0.10), Vector3(0.022, 0.62, 1.12), DARK, Kit.PAINT, 0.006)
		for e: float in [-0.44, 0.44]:
			k.box(loc(at_ + Vector2(e, 0.60), DECK - 0.02), Vector3(0.24, 0.72, 0.022), DARK, Kit.PAINT, 0.006)
		if i == 0:
			for z: float in [-0.60, 0.60]:                                 # (its top is a bar to hang from)
				k.tube([loc(at_ + Vector2(-0.62, z), 2.90), loc(at_ + Vector2(0.62, z), 2.90)], 0.030, STEEL, Kit.METAL, 10)
		_chute(k, i, STEEL if i == 0 else DARK, DARK)
	var a: float = SLIDES[1].x + 0.62
	var b: float = SLIDES[0].x - 0.62
	var n := 17
	for i in n:                                                          # the bridge: boards on chains, and a dark net at both sides
		var f := (i + 0.5) / n
		var sag := -0.16 * sin(PI * f)
		k.box(loc(Vector2(lerpf(a, b, f), SLIDE.y), DECK - 0.05 + sag), Vector3((b - a) / n - 0.025, 0.045, 0.86), WOOD.darkened(0.1 + 0.08 * (i % 3)), Kit.WOOD, 0.006)
		for z: float in [-0.46, 0.46]:
			k.box(loc(Vector2(lerpf(a, b, f), SLIDE.y + z * 1.05), DECK - 0.10 + sag), Vector3(0.055, 0.92, 0.022), TIMBER, Kit.WOOD, 0.005)
			for e: float in [1.0, -1.0]:
				k.pane(loc(Vector2(lerpf(a, b, float(i) / n), SLIDE.y + z), DECK + sag), loc(Vector2(lerpf(a, b, float(i + 1) / n), SLIDE.y + z), DECK + sag), loc(Vector2(lerpf(a, b, float(i + 1) / n), SLIDE.y + z), DECK + 0.70 + sag), loc(Vector2(lerpf(a, b, float(i) / n), SLIDE.y + z), DECK + 0.70 + sag), Vector3(0, 0, e), DARK.lightened(0.05), Kit.CLOTH)
	for z: float in [-0.46, 0.46]:
		var rope: Array = []
		for i in 13:
			rope.append(loc(Vector2(lerpf(a, b, i / 12.0), SLIDE.y + z), DECK + 0.80 - 0.16 * sin(PI * i / 12.0)))
		k.tube(rope, 0.020, DARK, Kit.CLOTH, 8)
	_solid(Vector2((a + b) * 0.5, SLIDE.y), 0.7, Vector3(b - a, 1.8, 1.0))
	for q: Array in [[Vector2(-3.4, 0.6), 0.62], [Vector2(-2.7, 0.7), 0.86], [Vector2(-3.1, 1.2), 1.05], [Vector2(-2.6, 1.5), 0.70], [Vector2(-3.5, 1.5), 0.48]]:
		k.tube([loc(q[0], -0.1), loc((q[0] as Vector2) + Vector2(0.03, -0.02), q[1])], 0.092, TIMBER.lightened(0.08), Kit.WOOD, 14)
		k.turn(loc((q[0] as Vector2) + Vector2(0.03, -0.02), float(q[1]) - 0.001), [[0.092, 0.0], [0.0001, 0.006]], WOOD, Kit.WOOD, 14)
	_solid(Vector2(-3.05, 1.05), 0.0, Vector3(1.1, 1.0, 1.1))
	k.put(self)


## A gable roof of boards, its ridge across
func _roof(k: RefCounted, at_: Vector2, foot: float, half: float, col: Color) -> void:
	for e: float in [-1.0, 1.0]:
		for i in 6:
			var f := (i + 0.5) / 6.0
			k.at_ = Transform3D(Basis(Vector3.FORWARD, e * 0.80), loc(at_ + Vector2(e * lerpf(half + 0.16, 0.0, f), 0), foot + lerpf(0.0, (half + 0.16) * 1.03, f)))
			k.box(Vector3(0, -0.012, 0), Vector3((half + 0.16) * 1.44 / 6.0 + 0.012, 0.024, half * 2.0 + 0.36), col.darkened(0.05 * (i % 2)), Kit.WOOD, 0.006)
	k.at_ = Transform3D()


## The little house with the red roof: a turret with a green one at each side, a red slide, a wall to climb and a ramp with ropes
func _house() -> void:
	var k := Kit.new()
	var m: Vector2 = SLIDES[2]
	_tower(k, m, DECK, 2.62)
	_roof(k, m, 2.55, 0.62, RED)
	_chute(k, 2, STEEL, RED)
	for e: float in [-0.46, 0.46]:
		k.box(loc(m + Vector2(e, 0.62), DECK + 0.02), Vector3(0.20, 0.66, 0.03), YELLOW, Kit.WOOD, 0.008)
	for i in 5:
		k.box(loc(m + Vector2(0.62, -0.46 + i * 0.23), DECK + 0.02), Vector3(0.03, 0.66, 0.19), YELLOW, Kit.WOOD, 0.008)
	for e: float in [-2.0, 2.0]:
		var at_ := m + Vector2(e, -0.2)
		_tower(k, at_, 1.12, 2.22, 0.5, false)
		_roof(k, at_, 2.16, 0.52, TEAL)
		for i in 4:
			k.box(loc(at_ + Vector2(signf(e) * 0.52, -0.36 + i * 0.24), 1.12), Vector3(0.03, 0.60, 0.20), BLUE, Kit.WOOD, 0.008)
			k.box(loc(at_ + Vector2(-0.36 + i * 0.24, -0.52), 1.12), Vector3(0.20, 0.60, 0.03), BLUE, Kit.WOOD, 0.008)
		for z: float in [-0.44, 0.44]:                                     # the ways across to the middle
			k.tube([loc(m + Vector2(signf(e) * 0.62, z - 0.1), 2.10), loc(at_ + Vector2(-signf(e) * 0.5, z), 1.95)], 0.022, STEEL, Kit.METAL, 8)
		for i in 4:
			k.box(loc(m + Vector2(signf(e) * lerpf(0.70, 1.42, i / 3.0), -0.12), lerpf(1.44, 1.10, i / 3.0)), Vector3(0.20, 0.04, 0.86), WOOD.darkened(0.1), Kit.WOOD, 0.006)
		_solid(m + Vector2(signf(e) * 1.05, -0.12), 0.7, Vector3(0.9, 1.8, 0.9))
	var up := m + Vector2(-1.06, 0.36)                                   # boards with something to hold on to
	for i in 11:
		k.box(loc(up, i * 0.150), Vector3(0.86, 0.143, 0.035), TIMBER.lightened(0.04 * (i % 2)), Kit.WOOD, 0.006)
	for i in 9:
		k.ball(loc(up + Vector2(-0.30 + 0.30 * ((i * 2) % 3), 0.035), 0.25 + i * 0.145), Vector3(0.055, 0.038, 0.035), [TEAL, RED, YELLOW, BLUE][i % 4], Kit.GLAZE, 10)
	_solid(up, 0.0, Vector3(0.86, 1.65, 0.12))
	var r := m + Vector2(2.0, 0.32)                                      # the ramp
	for i in 9:
		var f := (i + 0.5) / 9.0
		k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.56), loc(r + Vector2(0, f * 1.75), lerpf(1.10, 0.02, f)))
		k.box(Vector3(0, -0.02, 0), Vector3(0.84, 0.035, 0.215), TIMBER.lightened(0.05 * (i % 2)), Kit.WOOD, 0.006)
	k.at_ = Transform3D()
	for e: float in [-0.44, 0.44]:
		k.box(loc(r + Vector2(e, 1.66), -0.1), Vector3(0.09, 1.15, 0.09), TIMBER, Kit.WOOD, 0.012)
		k.tube([loc(r + Vector2(e, 0.05), 1.75), loc(r + Vector2(e, 0.85), 1.22), loc(r + Vector2(e, 1.66), 0.98)], 0.016, WOOD, Kit.CLOTH, 8)
	_solid(r + Vector2(0, 0.85), 0.0, Vector3(0.95, 1.3, 1.8))
	k.put(self)


## A blue one with wavy seats, a floor of chequered steel and a wheel in the middle
func _roundabout() -> void:
	disc = Node3D.new()
	add_child(disc)
	disc.position = loc(SPIN)
	var k := Kit.new()
	k.turn(Vector3(0, 0.10, 0), [[1.10, 0.0], [1.28, 0.01], [1.29, 0.045], [1.28, 0.075], [0.0001, 0.078]], Color(0.62, 0.65, 0.68), Kit.METAL, 40)
	for i in 3:
		var a := TAU * i / 3.0
		var arc := func(r: float, up: float, from: float, to: float) -> Array:
			var l: Array = []
			for j in 11:
				var b := a + lerpf(from, to, j / 10.0)
				l.append(Vector3(cos(b) * r, up, sin(b) * r))
			return l
		k.tube([Vector3(cos(a - 0.8) * 1.18, 0.17, sin(a - 0.8) * 1.18)] + (arc.call(1.18, 0.88, -0.8, 0.8) as Array) + [Vector3(cos(a + 0.8) * 1.18, 0.17, sin(a + 0.8) * 1.18)], 0.024, BLUE, Kit.GLAZE, 10)
		for j in 10:                                                        # the seat
			var b0 := a - 0.72 + j * 0.144
			var b1 := b0 + 0.144
			var i0 := 0.72 + 0.07 * cos((b0 - a) * 6.0)
			var i1 := 0.72 + 0.07 * cos((b1 - a) * 6.0)
			var p := [Vector3(cos(b0) * i0, 0.47, sin(b0) * i0), Vector3(cos(b0) * 1.13, 0.47, sin(b0) * 1.13), Vector3(cos(b1) * 1.13, 0.47, sin(b1) * 1.13), Vector3(cos(b1) * i1, 0.47, sin(b1) * i1)]
			var d := Vector3.DOWN * 0.03
			k.pane(p[0], p[1], p[2], p[3], Vector3.UP, BLUE.lightened(0.12), Kit.GLAZE)
			k.pane(p[0] + d, p[1] + d, p[2] + d, p[3] + d, Vector3.DOWN, BLUE, Kit.GLAZE)
			k.pane(p[0], p[3], p[3] + d, p[0] + d, -Vector3(cos(b0), 0, sin(b0)), BLUE, Kit.GLAZE)
		for e: float in [-0.5, 0.5]:
			k.tube([Vector3(cos(a + e) * 0.9, 0.17, sin(a + e) * 0.9), Vector3(cos(a + e) * 0.9, 0.45, sin(a + e) * 0.9)], 0.018, BLUE, Kit.GLAZE, 8)
	k.tube([Vector3(0, 0.0, 0), Vector3(0, 0.80, 0)], 0.045, BLUE, Kit.GLAZE, 14)
	k.turn(Vector3(0, 0.79, 0), [[0.24, 0.0], [0.27, 0.015], [0.24, 0.03], [0.0001, 0.035]], STEEL, Kit.METAL, 28)
	k.put(disc)
	for i in 3:                                                          # (round enough)
		_solids.append([loc(SPIN, 0.5), Vector3(2.45, 1.0, 1.0), TAU * i / 6.0])


func _sandpit() -> void:
	var k := Kit.new()
	var sand := Color(0.86, 0.68, 0.42)
	k.turn(loc(SAND, -0.02), [[1.72, 0.0], [1.70, 0.12], [0.9, 0.135], [0.0001, 0.13]], sand, Kit.BAKED, 40)
	_solid(SAND, 0.0, Vector3(2.4, 0.11, 2.4))
	for q: Array in [[Vector2(-0.9, 0.6), 0.50, 0.13], [Vector2(0.4, 1.1), 0.42, 0.08], [Vector2(0.9, -0.9), 0.42, 0.10]]:
		k.ball(loc(SAND + q[0], 0.10), Vector3(q[1], q[2], q[1] * 0.9), sand, Kit.BAKED, 20, 0.06)
	var c := SAND + Vector2(-0.2, -0.55)                                 # a castle with four towers and a flag: the Piast one, more or less
	k.box(loc(c, 0.10), Vector3(0.52, 0.17, 0.52), sand.darkened(0.06), Kit.BAKED, 0.03)
	for x: float in [-0.27, 0.27]:
		for z: float in [-0.27, 0.27]:
			k.turn(loc(c + Vector2(x, z), 0.10), [[0.095, 0.0], [0.075, 0.25], [0.0001, 0.25]], sand.darkened(0.04), Kit.BAKED, 16)
	k.tube([loc(c, 0.25), loc(c, 0.50)], 0.005, WOOD, Kit.WOOD, 6)
	k.box(loc(c + Vector2(0.06, 0), 0.455), Vector3(0.12, 0.035, 0.003), Color(0.95, 0.95, 0.93), Kit.CLOTH, 0.001)
	k.box(loc(c + Vector2(0.06, 0), 0.420), Vector3(0.12, 0.035, 0.003), RED, Kit.CLOTH, 0.001)
	k.turn(loc(SAND + Vector2(-1.0, -0.6), 0.11), [[0.070, 0.0], [0.095, 0.17], [0.090, 0.17], [0.066, 0.01], [0.0001, 0.01]], Color(0.42, 0.80, 0.16), Kit.GLAZE, 22)          # a bucket and a spade
	k.at_ = Transform3D(Basis.from_euler(Vector3(0.5, 0.8, 0)), loc(SAND + Vector2(0.75, 0.15), 0.13))
	k.box(Vector3(0, 0, 0), Vector3(0.09, 0.012, 0.13), Color(0.95, 0.30, 0.10), Kit.GLAZE, 0.005)
	k.tube([Vector3(0, 0.008, 0.05), Vector3(0, 0.02, 0.26)], 0.011, Color(0.95, 0.30, 0.10), Kit.GLAZE, 8)
	k.at_ = Transform3D()
	k.put(self)


const ARM := 2.0                                   # from the seesaw's middle to where you sit
const PIVOT := 0.66
## A long beam on two posts, a green seat at each end, and half a tyre in the sand to land on; one more tyre to jump over
func _seesaw() -> void:
	var k := Kit.new()
	for z: float in [-0.13, 0.13]:
		k.box(loc(SAW + Vector2(0, z), -0.1), Vector3(0.13, PIVOT + 0.22, 0.075), TIMBER, Kit.WOOD, 0.012)
	k.tube([loc(SAW + Vector2(0, -0.20), PIVOT), loc(SAW + Vector2(0, 0.20), PIVOT)], 0.022, STEEL, Kit.METAL, 10)
	for q: Vector2 in [SAW + Vector2(-ARM, 0), SAW + Vector2(ARM, 0), SAW + Vector2(1.0, 3.4)]:
		for e: float in [-0.055, 0.0, 0.055]:
			var arc: Array = []
			for i in 15:
				var a := PI * i / 14.0
				arc.append(loc(q + Vector2(cos(a) * 0.27, e), -0.08 + sin(a) * 0.27))
			k.tube(arc, 0.055, Color(0.07, 0.07, 0.075), Kit.CLOTH, 10)
	k.put(self)
	_solid(SAW, 0.0, Vector3(4.5, 0.9, 0.36))
	saw = Node3D.new()
	add_child(saw)
	saw.position = loc(SAW, PIVOT)
	var q := Kit.new()
	q.box(Vector3(0, -0.055, 0), Vector3(ARM * 2.0 + 0.36, 0.11, 0.115), TIMBER, Kit.WOOD, 0.02)
	for e: float in [-1.0, 1.0]:
		q.ball(Vector3(e * ARM, 0.072, 0), Vector3(0.24, 0.022, 0.12), Color(0.42, 0.80, 0.24), Kit.GLAZE, 18)
		var loop: Array = []
		for i in 13:
			var a := PI * i / 12.0
			loop.append(Vector3(e * (ARM - 0.36), 0.05 + sin(a) * 0.33, cos(a) * 0.13))
		q.tube(loop, 0.016, Color(0.06, 0.30, 0.22), Kit.GLAZE, 8)
	q.put(saw)
	saw.rotation.z = tilt


## A hen and a pink pony, each on a spring
func _springers() -> void:
	for n in 2:
		var at_: Vector2 = [Vector2(-10.4, 6.2), Vector2(-10.9, -4.2)][n]
		var k := Kit.new()
		var coil: Array = []
		for i in 41:
			var a := TAU * i / 8.0
			coil.append(loc(at_ + Vector2(cos(a), sin(a)) * 0.10, 0.02 + 0.34 * i / 40.0))
		k.tube(coil, 0.014, Color(0.86, 0.66, 0.14) if n else Color(0.30, 0.31, 0.33), Kit.METAL, 6)
		k.put(self)
		var s := Node3D.new()
		add_child(s)
		s.position = loc(at_, 0.36)
		_springs.append(s)
		var q := Kit.new()
		if n == 0:
			q.ball(Vector3(0, 0.20, 0.02), Vector3(0.13, 0.20, 0.34), Color(0.93, 0.92, 0.88), Kit.GLAZE, 22)
			q.ball(Vector3(0, 0.44, -0.27), Vector3(0.085, 0.13, 0.095), Color(0.93, 0.92, 0.88), Kit.GLAZE, 18)
			q.ball(Vector3(0, 0.38, 0.36), Vector3(0.05, 0.16, 0.07), Color(0.24, 0.52, 0.27), Kit.GLAZE, 14)
			for i in 3:
				q.ball(Vector3(0, 0.575 - absf(i - 1) * 0.02, -0.33 + i * 0.05), Vector3(0.018, 0.035, 0.028), RED, Kit.GLAZE, 10)
			q.ball(Vector3(0, 0.43, -0.385), Vector3(0.022, 0.020, 0.045), YELLOW, Kit.GLAZE, 10)
			for e: float in [-1.0, 1.0]:
				q.ball(Vector3(e * 0.070, 0.475, -0.315), Vector3.ONE * 0.016, Color(0.06, 0.06, 0.07), Kit.GLAZE, 8)
				q.ball(Vector3(e * 0.125, 0.22, 0.05), Vector3(0.025, 0.11, 0.17), YELLOW, Kit.GLAZE, 14)
		else:
			var pink := Color(0.88, 0.50, 0.56)
			for e: float in [-0.075, 0.075]:                                  # two boards sawn to a pony's shape, and a seat between
				q.ball(Vector3(e, 0.24, 0.04), Vector3(0.022, 0.15, 0.36), pink, Kit.GLAZE, 20)
				q.ball(Vector3(e, 0.44, -0.24), Vector3(0.022, 0.20, 0.10), pink, Kit.GLAZE, 16)
				q.ball(Vector3(e, 0.60, -0.33), Vector3(0.024, 0.075, 0.14), pink, Kit.GLAZE, 16)
				q.ball(Vector3(e, 0.71, -0.25), Vector3(0.018, 0.055, 0.025), pink, Kit.GLAZE, 10)
				q.ball(Vector3(e, 0.30, 0.42), Vector3(0.020, 0.15, 0.055), pink.lightened(0.35), Kit.GLAZE, 12)
				q.ball(Vector3(e * 1.32, 0.625, -0.34), Vector3.ONE * 0.017, Color(0.06, 0.06, 0.07), Kit.GLAZE, 8)
			q.box(Vector3(0, 0.36, 0.06), Vector3(0.22, 0.03, 0.26), YELLOW, Kit.GLAZE, 0.012)
		q.tube([Vector3(-0.22, 0.44, -0.17), Vector3(0.22, 0.44, -0.17)], 0.014, BLUE, Kit.GLAZE, 8)
		q.tube([Vector3(-0.24, 0.03, -0.06), Vector3(0.24, 0.03, -0.06)], 0.014, BLUE, Kit.GLAZE, 8)
		q.put(s)
		_solid(at_, 0.0, Vector3(0.36, 1.0, 0.8))


## The middle of a square of hopscotch (0 is the sky), from the playground's middle
static func square(n: int) -> Vector2:
	for i in ROWS.size():
		if n in ROWS[i]:
			return HOP + Vector2(0.0 if ROWS[i].size() == 1 else (-0.49 if ROWS[i][0] == n else 0.49), -0.5 - i * STEP)
	return HOP


func _hopscotch() -> void:
	var k := Kit.new()
	var cols := [Color(0.90, 0.34, 0.26), Color(0.96, 0.62, 0.18), Color(0.96, 0.84, 0.26), Color(0.44, 0.72, 0.36), Color(0.30, 0.60, 0.80), Color(0.56, 0.42, 0.74), Color(0.90, 0.50, 0.66), Color(0.38, 0.72, 0.70)]
	for row: Array in ROWS:
		for n: int in row:
			var c := square(n)
			if n == 0:                                                   # the sky: half a circle
				k.turn(loc(c + Vector2(0, 0.46)), [[1.02, 0.0], [1.02, 0.009], [0.0001, 0.009]], Color(0.93, 0.94, 0.94), Kit.PAINT, 40)
				k.turn(loc(c + Vector2(0, 0.46)), [[0.96, 0.0], [0.96, 0.011], [0.0001, 0.011]], Color(0.42, 0.66, 0.88), Kit.PAINT, 40)
			else:
				k.box(loc(c), Vector3(0.98, 0.013, 1.01), Color(0.93, 0.94, 0.94), Kit.PAINT, 0.002)
				k.box(loc(c), Vector3(0.90, 0.016, 0.93), cols[n - 1], Kit.PAINT, 0.002)
			var l := Label3D.new()
			l.text = str(n) if n > 0 else "NIEBO"
			l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			l.font_size = 96
			l.pixel_size = 0.0050 if n > 0 else 0.0034
			l.outline_size = 0
			l.modulate = Color(0.98, 0.98, 0.96)
			l.position = loc(c, 0.022)
			l.rotation.x = -PI * 0.5
			l.visibility_range_end = 40.0
			add_child(l)
	k.put(self)


## Benches inside the fence, a bin, the board with the rules by the gate; two more children who live round here
func _round_about() -> void:
	var k := Kit.new()
	for q: Array in [[Vector2(-6.0, -6.85), 0.0], [Vector2(0.6, -7.10), 0.0], [Vector2(5.2, 7.25), PI]]:
		k.at_ = Transform3D(Basis(Vector3.UP, q[1]), loc(q[0]))
		for e: float in [-0.7, 0.7]:
			k.box(Vector3(e, -0.12, 0), Vector3(0.08, 0.54, 0.42), Color(0.20, 0.22, 0.24), Kit.METAL, 0.01)
			k.box(Vector3(e, 0.40, -0.20), Vector3(0.06, 0.45, 0.05), Color(0.20, 0.22, 0.24), Kit.METAL, 0.01)
		for i in 4:
			k.box(Vector3(0, 0.42, -0.14 + i * 0.11), Vector3(1.7, 0.035, 0.09), WOOD, Kit.WOOD, 0.008)
		for i in 3:
			k.box(Vector3(0, 0.52 + i * 0.12, -0.17), Vector3(1.7, 0.09, 0.03), WOOD, Kit.WOOD, 0.008)
		_solid(q[0], -0.1, Vector3(1.75, 0.9, 0.5))
	k.at_ = Transform3D()
	k.turn(loc(Vector2(-7.6, -6.95), -0.02), [[0.19, 0.0], [0.21, 0.78], [0.19, 0.80], [0.17, 0.78], [0.16, 0.40], [0.0001, 0.40]], Color(0.09, 0.10, 0.11), Kit.METAL, 24)
	_solid(Vector2(-7.6, -6.95), 0.0, Vector3(0.4, 0.85, 0.4))
	var s := Vector2(3.1, -7.35)
	for e: float in [-0.45, 0.45]:
		k.box(loc(s + Vector2(e, 0), -0.2), Vector3(0.07, 2.0, 0.07), TIMBER, Kit.WOOD, 0.01)
	k.box(loc(s, 0.95), Vector3(1.0, 0.80, 0.04), Color(0.96, 0.95, 0.90), Kit.PAINT, 0.01)
	k.box(loc(s, 1.60), Vector3(1.0, 0.15, 0.045), Color(0.24, 0.52, 0.27), Kit.PAINT, 0.01)
	_solid(s, 0.0, Vector3(1.05, 1.9, 0.14))
	k.put(self)
	for q: Array in [["PLAC ZABAW", 1.675, 0.0021, Color.WHITE, 0.0245], ["Huśtamy się na zmianę.\nBut zasypany? Wysyp piasek!\nKto się przewrócił, temu pomagamy.\nBawimy się, aż mama zawoła.", 1.27, 0.00118, Color(0.14, 0.20, 0.34), 0.0225]]:
		var l := Label3D.new()
		l.text = q[0]
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		l.font_size = 48
		l.pixel_size = q[2]
		l.outline_size = 0
		l.modulate = q[3]
		l.position = loc(s, q[1]) + Vector3(0, 0, q[4])
		l.visibility_range_end = 25.0
		add_child(l)
	var tosia := _child(1)
	seats[1].add_child(tosia)
	on_swing(tosia, 0.72)
	_others.append(tosia)
	var franio := _child(2)
	add_child(franio)
	franio.position = loc(SAND + Vector2(0.75, -0.95), 0.11)
	franio.rotation.y = 1.1
	franio.low = true
	_others.append(franio)


func _child(i: int) -> Node3D:
	var f := Folk.new()
	f.setup(KIDS[i][0], KIDS[i][1])
	f.hold("")
	small(f)
	dress(f, i, i % 2 == 1, warm())
	return f


## T-shirts, or jackets?
func warm() -> bool:
	return town.life == null or int(town.life.Year.at(town.life.day)[0]) in [5, 6, 7, 8, 9]


## Another day, perhaps another season (seasons.gd)
func season(_s: String) -> void:
	for i in 2:
		dress(_others[i], i + 1, i == 0, warm())
	on_swing(_others[0], 0.72)
	for q: Array in [["antek", 0], ["zuzia", 3]]:
		if town.life.folk.has(q[0]):
			dress(town.life.folk[q[0]], q[1], q[1] == 3, warm())
	for i in town.theatre.watchers.size():
		dress(town.theatre.watchers[i], 4 + i, i == 0, warm())


## Sitting on a swing, both hands on the chains
static func on_swing(f: Node3D, tall: float) -> void:
	preload("res://scripts/summer.gd").sit_down(f)
	f.position = Vector3(0, -ROPE + 0.03 - 0.80 * tall, 0.05)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		f._leg[i].rotation = Vector3(1.30, 0, 0)
		f._shin[i].rotation = Vector3(-0.75, 0, 0)
		f._arm[i].rotation = Vector3(1.15, 0, s * 0.28)
		f._elbow[i].rotation = Vector3(1.35, 0, 0)
	f._bends()


## As tall as an eight-year-old, and a child's head is bigger for its body
static func small(f: Node3D) -> void:
	f.scale = Vector3.ONE * 0.72
	f._torso.scale = Vector3(0.90, 0.98, 0.92)
	f._wide *= 0.86
	Heads.child(f)
	for i in 2:
		f._arm[i].position.x *= 0.86
		f._leg[i].position.x *= 0.80
	f._head.position.y -= 0.062
	for c: Node3D in f._head.get_children():                              # (what's on the head: the head itself is turned afresh in every picture)
		c.transform = Transform3D(Basis.from_scale(BIG), Vector3.ZERO) * c.transform
	f.set_meta("bare", f._head.get_child_count())


const BIG := Vector3(1.26, 1.20, 1.24)
const TOPS := [Color(0.92, 0.36, 0.20), Color(0.96, 0.74, 0.16), Color(0.24, 0.60, 0.44), Color(0.80, 0.26, 0.48), Color(0.20, 0.48, 0.78), Color(0.55, 0.36, 0.68)]
## What a child wears: a bright T-shirt and shorts when it's warm, a bright jacket when it isn't. As often as you like, over whatever it had on
static func dress(f: Node3D, i: int, she: bool, warm: bool) -> void:
	var top: Color = TOPS[posmod(i, TOPS.size())]
	while f._head.get_child_count() > int(f.get_meta("bare")):              # (last winter's hat)
		var h: Node = f._head.get_child(-1)
		f._head.remove_child(h)
		h.free()
	if warm:
		preload("res://scripts/summer.gd").wear(f, top, [Color(0.14, 0.20, 0.40), Color(0.36, 0.38, 0.42), Color(0.16, 0.36, 0.34)][posmod(i, 3)], she)
		for s in 2:                                                       # (and shoes: nobody runs about barefoot here)
			f._parts[2 + 5 * s + 4].mesh = Folk.parts("today_w" if she else "today", 3)["foot"]
		preload("res://scripts/heads.gd").bare(f)                              # (and all of the hair again: a winter hat hides the top of it, and without this they went bald in May)
	else:
		preload("res://scripts/costume.gd").wear(f, "sport" if i % 3 == 1 else "warm", she)
		for j in range(int(f.get_meta("bare")), f._head.get_child_count()):
			var c: Node3D = f._head.get_child(j)
			c.transform = Transform3D(Basis.from_scale(BIG), Vector3.ZERO) * c.transform


# ------------------------------------------------------------------ what there is to do
func offer(p: Vector3) -> Array:
	if town.map != "centre" or task > 0 or absf(p.y - Y) > 2.5:
		return []
	var q := into(Vector2(p.x, p.z))
	if absf(q.x) > 19.0 or absf(q.y) > 10.0:
		return []
	if q.distance_to(SWINGS + Vector2(SEATS[0], 0)) < 1.9:
		return ["play:swing", "Sit on the swing", "Usiądź na huśtawce"]
	for i in SLIDES.size():
		if q.distance_to((SLIDES[i] as Vector2) + Vector2(0, -1.0)) < 1.7 or q.distance_to((SLIDES[i] as Vector2) + Vector2(0, 4.0)) < 1.3:
			which = i
			return ["play:slide", "Go down the slide", "Zjedź na zjeżdżalni"]
	if q.distance_to(SAW + Vector2(ARM, 0)) < 1.7 or q.distance_to(SAW - Vector2(ARM, 0)) < 1.7:
		return ["play:saw", "Sit on the seesaw", "Usiądź na huśtawce wagowej"]
	if q.distance_to(SPIN) < 2.5:
		return ["play:spin", "Get on the roundabout", "Wsiądź na karuzelę"]
	if q.distance_to(SAND) < 2.6:
		return ["play:sand", "Dig in the sand", "Pokop w piasku"]
	return []


func use(what: String) -> void:
	match what:
		"swing", "slide", "spin", "saw": game("ride", 1, what)
		"sand": _dig()


## (pool_game.gd asks for the same game again by this)
func game(which: String, level := 1, mode := "") -> void:
	var g: Control = load("res://scripts/%s.gd" % ("yard_ride" if which in ["ride", "yard_ride.gd"] else "klasy_game")).new()
	g.level = level
	if mode != "":
		g.mode = mode
	town.life.alight()
	town.hud.play(g, true)


func _dig() -> void:
	var life: Node = town.life
	if life.today.has("sand"):
		town.hud.tell("Nothing more in here today. But that's a fine hole!", "Dziś nic więcej tu nie ma. Ale dół wyszedł piękny!")
		return
	life.today["sand"] = 1
	var i := int(life.told.get("sand", 0))
	life.told["sand"] = i + 1
	life.save()
	town.walker.hands.work("Dig", 1.6)
	await get_tree().create_timer(1.6, false).timeout
	town.walker.hands.work("", 0.0)
	Sfx.near("glint")
	var q: Array = SAND_HAS[i % SAND_HAS.size()]
	town.hud.tell("In the sand: " + (q[0] as String).left(1).to_lower() + (q[0] as String).substr(1), "W piasku: " + (q[1] as String).left(1).to_lower() + (q[1] as String).substr(1))


func talk(who: String) -> void:
	var h: CanvasLayer = town.hud
	var s := int(town.life.stars.get(who, 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	if who == "zuzia":
		h.ask(["Hopscotch!", "Gramy w klasy!"], ["One foot, two feet, and never into the square with the stone. I can do it with my eyes shut. Nearly. Which round?", "Raz na jednej nodze, raz na dwóch i nigdy na pole z kamykiem. Umiem to z zamkniętymi oczami. No, prawie. Którą rundę wybierasz?"], [
			[mark.call(1) + "As slowly as you like", mark.call(1) + "Powoli, bez pośpiechu", h.how.bind("klasy", game.bind("klasy", 1))], [mark.call(2) + "To the beat", mark.call(2) + "W rytmie", h.how.bind("klasy", game.bind("klasy", 2))],
			[mark.call(3) + "Quick feet", mark.call(3) + "Szybkie nogi", h.how.bind("klasy", game.bind("klasy", 3))]])
	else:
		h.ask(["Tag!", "Gramy w berka!"], ["You're it! Run after us and touch us. Get too close and we'll run like the wind, but nobody can do that for long.", "Gonisz! Biegnij za nami i nas dotknij. Uciekamy szybko jak wiatr, ale nikt nie potrafi tak długo."], [
			[mark.call(1) + "Catch two", mark.call(1) + "Złap dwie osoby", h.how.bind("tag", start_tag.bind(1))], [mark.call(2) + "Catch three", mark.call(2) + "Złap trzy osoby", h.how.bind("tag", start_tag.bind(2))],
			[mark.call(3) + "Freeze tag: all four at once", mark.call(3) + "Berek zamrażany: cała czwórka naraz", h.how.bind("tag3", start_tag.bind(3))]])


# ------------------------------------------------------------------ tag, on your own feet
const SECS := [0.0, 45.0, 60.0, 100.0]
const FAST := [0.0, 4.0, 4.8, 5.2]

func start_tag(n: int) -> void:
	var life: Node = town.life
	life.alight()
	stop_tag()
	task = n
	clock = SECS[n]
	for i in n + 1:
		var f := _child(i)
		add_child(f)
		var p: Vector2 = [Vector2(-3.0, 3.6), Vector2(4.2, 1.4), Vector2(-8.6, -4.6), Vector2(0.6, 3.5)][i]
		f.position = loc(p)
		runners.append({"node": f, "p": p, "v": Vector2.ZERO, "breath": 3.5, "tired": 0.0, "held": false, "to": p, "name": NAMES[i]})
	_hide(true)
	town.walker.place(w(Vector2(3.8, -5.7), 0.05), TURN + PI)
	Sfx.near("whistle")
	town.hud.tell("You're it! Shift: run.", "Gonisz! Shift: biegniesz.")


## Those who play aren't in two places at once
func _hide(on: bool) -> void:
	var there := task + 1
	for who: Array in [["antek", 0], ["zuzia", 3]]:
		if town.life.folk.has(who[0]):
			town.life.folk[who[0]].visible = not (on and int(who[1]) < there)
	_others[0].visible = not (on and there > 1)
	_others[1].visible = not (on and there > 2)


func stop_tag() -> void:
	if task > 0:
		_hide(false)
	task = 0
	for r: Dictionary in runners:
		r["node"].queue_free()
	runners.clear()


func status() -> String:
	if task == 0:
		return ""
	var n := runners.filter(func(r: Dictionary) -> bool: return r["held"]).size()
	return Words.two("Tag: %d of %d" % [n, runners.size()], "Berek: %d z %d" % [n, runners.size()]) + "     %d s" % ceili(clock)


func _run_tag(dt: float) -> void:
	var you := into(Vector2(town.walker.global_position.x, town.walker.global_position.z))
	if you.length() > 36.0:                                              # (gone home, or on the bus)
		stop_tag()
		town.hud.tell("Tag's over: you ran too far away!", "Koniec berka: za daleko od placu zabaw!")
		return
	clock -= dt
	for r: Dictionary in runners:
		_run(r, you, dt)
	for r: Dictionary in runners:
		if not r["held"] and (r["p"] as Vector2).distance_to(you) < 1.15:
			r["held"] = true
			r["node"].state = "cheer" if task < 3 else "talk"
			r["node"].pace = 0.0
			Sfx.near("coin")
			town.hud.tell("Got you, %s!" % r["name"], "%s: berek!" % r["name"])
		elif task == 3 and not r["held"]:                                  # (a friend's hand sets you free again)
			for o: Dictionary in runners:
				if o["held"] and (o["p"] as Vector2).distance_to(r["p"]) < 0.95 and (o["p"] as Vector2).distance_to(you) > 3.0:
					o["held"] = false
					o["breath"] = 3.0
					o["node"].state = ""
					Sfx.near("bikebell", -6.0)
					town.hud.tell("%s is free again!" % o["name"], "%s znów biega!" % o["name"])
	var left := runners.filter(func(r: Dictionary) -> bool: return not r["held"]).size()
	if left > 0 and clock > 0.0:
		return
	var n := task
	var secs := int(SECS[n] - clock)
	stop_tag()
	var life: Node = town.life
	var had := int(life.stars.get("antek", 0))
	var got: int = life.won("antek", maxi(had, n) if left == 0 else had, [6, 8, 10][n - 1] if left == 0 else 3)
	Sfx.near("clap" if left == 0 else "whistle")
	if left == 0:
		town.hud.say("Antek", ["All of us, in %d seconds! You've got legs like a hare. Again?" % secs, "Cała ekipa w %d s! Masz nogi jak zając. Jeszcze raz?" % secs], got)
	else:
		town.hud.say("Antek", ["Time! We got away. A tip: drive us into a corner, and wait until we're out of breath.", "Koniec czasu! Udało nam się uciec. Rada: zagoń nas w róg i poczekaj, aż się zmęczymy."], got)


## One of them: away from you, round the swings, not over the edge; and out of breath after a while
func _run(r: Dictionary, you: Vector2, dt: float) -> void:
	var f: Node3D = r["node"]
	var p: Vector2 = r["p"]
	if r["held"]:
		return
	var off := p - you
	var d := off.length()
	var want := Vector2.ZERO
	var fast: float = FAST[task]
	r["tired"] = maxf(0.0, r["tired"] - dt)
	if d < 6.0:
		want = off.normalized() * (1.0 + (6.0 - d) * 0.25)
		r["breath"] -= dt
		if r["breath"] <= 0.0:
			r["breath"] = 3.6
			r["tired"] = 1.8
	else:
		r["breath"] = minf(3.6, r["breath"] + dt * 0.6)
		fast *= 0.55
		var goal: Vector2 = r["to"]
		if task == 3:                                                    # somebody to set free?
			for o: Dictionary in runners:
				if o["held"] and (o["p"] as Vector2).distance_to(you) > 6.5:
					goal = o["p"]
					fast = FAST[task] * 0.8
		if p.distance_to(goal) < 0.8:
			r["to"] = Vector2(randf_range(FIELD.position.x + 1.0, FIELD.end.x - 1.0), randf_range(FIELD.position.y + 1.0, FIELD.end.y - 1.0))
		want = (goal - p).normalized() * 0.8
	if r["tired"] > 0.0:
		fast *= 0.42
	var c := FIELD.get_center()
	for q: Array in [[p.x - FIELD.position.x, Vector2(1, 0)], [FIELD.end.x - p.x, Vector2(-1, 0)], [p.y - FIELD.position.y, Vector2(0, 1)], [FIELD.end.y - p.y, Vector2(0, -1)]]:
		if q[0] < 2.4:                                                   # along the edge, towards the side with more room
			var in_: Vector2 = q[1]
			var along := in_.orthogonal()
			if along.dot(off if off.length() > 0.1 else c - p) + 0.4 * along.dot(c - p) < 0.0:
				along = -along
			want += in_ * (2.4 - float(q[0])) * 0.55 + along * (2.4 - float(q[0])) * 0.45
	for q: Array in ROUND:
		var o: Vector2 = p - (q[0] as Vector2)
		var gap := o.length() - float(q[1])
		if gap < 1.3:
			want += o.normalized() * (1.3 - gap) * 0.9
	for o: Dictionary in runners:
		if o != r and not o["held"] and (o["p"] as Vector2).distance_to(p) < 1.2:
			want += (p - (o["p"] as Vector2)).normalized() * 0.5
	var v: Vector2 = (r["v"] as Vector2).lerp(want.limit_length(1.0) * fast, minf(1.0, dt * 6.0))
	p += v * dt
	var free := false                                                    # (never through anything: out of one may be into the next, so look again; and if there's no way out, stay)
	for i in 5:
		free = true
		for q: Array in ROUND:
			var o: Vector2 = p - (q[0] as Vector2)
			if o.length() < float(q[1]) - 0.001:
				p = (q[0] as Vector2) + o.normalized() * float(q[1])
				free = false
		p = p.clamp(FIELD.position, FIELD.end)
		if free:
			break
	if not free:
		p = r["p"]
	r["v"] = (p - (r["p"] as Vector2)) / maxf(dt, 0.001)
	r["p"] = p
	f.position = loc(p, maxf(_over_logs(p), 0.11 if p.distance_to(SAND) < 1.7 else 0.0))
	f.pace = (r["v"] as Vector2).length()
	if f.pace > 0.3:
		f.rotation.y = lerp_angle(f.rotation.y, atan2(-r["v"].x, -r["v"].y), minf(1.0, dt * 9.0))


func _physics_process(dt: float) -> void:
	if task > 0:
		_run_tag(dt)


func _process(dt: float) -> void:
	if seats.is_empty() or town.walker == null:
		return
	var d := Vector2(town.walker.global_position.x, town.walker.global_position.z).distance_to(AT)
	if d > 120.0:
		return
	_t += dt
	if _others[0].visible:
		seats[1].rotation.x = 0.42 * sin(_t * 2.2)
	else:
		seats[1].rotation.x = lerpf(seats[1].rotation.x, 0.05 * sin(_t * 2.2), minf(1.0, dt))
	if riding != "swing":
		seats[0].rotation.x = 0.03 * sin(_t * 2.0)
	if riding != "spin":
		spinning = move_toward(spinning, 0.0, dt * 0.5)
	disc.rotation.y += spinning * dt
	for i in _springs.size():
		_springs[i].rotation = Vector3(0.05 * sin(_t * 3.1 + i), 0.4 + i * 1.7, 0.03 * sin(_t * 2.3))
	saw.rotation.z = tilt
