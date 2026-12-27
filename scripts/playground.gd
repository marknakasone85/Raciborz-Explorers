extends Node3D
## The playground in Park Roth (/root/Town/Playground; asked: "which playground we like, things like that"): the real park has one, its look here is made up, and it's easy to move: AT is its middle.
## The swing, the slide and the roundabout are just for fun (yard_ride.gd); Zuzia's hopscotch ("klasy": klasy_game.gd) and Antek's tag ("berek": in here, on your own feet) have stars; and there's something in the sand every day.
##   prepare(town) levels the ground before it's built; offer/use/talk as everywhere; task > 0 while tag's being played

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Folk := preload("res://scripts/folk.gd")
const AT := Vector2(-160.0, 730.75)
const HALF := Vector2(8.5, 8.25)
const Y := 6.75                                    # the ground there, once it's level
const SWINGS := Vector2(-4.6, -4.6)                # all of these from the middle: x east, y south
const SEATS := [-0.85, 0.85]                       # yours, and the one that's taken
const ROPE := 1.80
const TOP := 2.30
const SLIDE := Vector2(5.2, -6.0)
const DECK := 1.55
const SPIN := Vector2(-5.2, 4.0)
const SAND := Vector2(5.0, 4.2)
const HOP := Vector2(-0.3, 7.4)                    # where hopscotch begins; it goes north
const ROWS := [[1], [2], [3], [4, 5], [6], [7, 8], [0]]
const STEP := 1.02                                 # from one row to the next
## Whatever tag has to go round: where from the middle, how far
const ROUND := [[Vector2(-7.1, -4.6), 1.2], [Vector2(-2.1, -4.6), 1.2], [Vector2(-4.6, -4.6), 1.5], [Vector2(5.2, -6.0), 1.2], [Vector2(5.2, -3.6), 1.1], [Vector2(-5.2, 4.0), 1.6], [Vector2(1.0, -6.4), 0.7]]
const FIELD := Rect2(-7.6, -7.4, 15.2, 14.8)       # where they run about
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
var task := 0                                      # tag: which level
var clock := 0.0
var runners: Array = []                            # {node, p, v, breath, held, wander, name}
var _solids: Array = []
var _t := 0.0
var _others: Array[Node3D] = []                    # Tosia on the swing, Franio in the sand
var _spring: Node3D


static func prepare(t: Node3D) -> void:
	var r := Rect2(AT - HALF, HALF * 2.0)
	for j in range(int((AT.y - 24.0 + t.half) / t.cell), int((AT.y + 24.0 + t.half) / t.cell)):
		for i in range(int((AT.x - 24.0 + t.half) / t.cell), int((AT.x + 24.0 + t.half) / t.cell)):
			var p := Vector2(i * t.cell - t.half, j * t.cell - t.half)
			var d := p.distance_to(p.clamp(r.position, r.end))
			if d < 8.0:
				var k: int = j * t.n + i
				t.hgt[k] = lerpf(Y - 0.05, t.hgt[k], smoothstep(2.2, 8.0, d))
	t.head["trees"] = (t.head["trees"] as Array).filter(func(q: Array) -> bool: return not r.grow(0.8).has_point(Vector2(q[0], q[1])))
	var im: Image = t._pics[0]
	var s: float = im.get_width() / (float(t.half) * 2.0)
	r = r.grow(-0.25)
	for y in range(int((r.position.y + t.half) * s), int((r.end.y + t.half) * s) + 1):          # (no grass grows through it)
		for x in range(int((r.position.x + t.half) * s), int((r.end.x + t.half) * s) + 1):
			im.set_pixel(x, y, Color(0, 1, 0, im.get_pixel(x, y).a))


func floor_in(x: float, z: float) -> float:
	return Y if absf(x - AT.x) < HALF.x and absf(z - AT.y) < HALF.y else -999.0


func w(p: Vector2, up := 0.0) -> Vector3:
	return Vector3(AT.x + p.x, Y + up, AT.y + p.y)


func _solid(p: Vector2, up: float, size: Vector3, turn := 0.0) -> void:
	_solids.append([w(p, up + size.y * 0.5), size, turn])


func build() -> void:
	if town.map != "centre":
		return
	_ground()
	_swings()
	_slide()
	_roundabout()
	_sandpit()
	_spring_hen()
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


const RED := Color(0.82, 0.17, 0.13)
const BLUE := Color(0.13, 0.36, 0.66)
const YELLOW := Color(0.95, 0.72, 0.12)
const GREEN := Color(0.24, 0.52, 0.27)
const WOOD := Color(0.62, 0.45, 0.27)


## Soft paving in two greens with a blue pond of a circle in it, and a wooden edge
func _ground() -> void:
	var k := Kit.new()
	k.box(w(Vector2.ZERO, -0.45), Vector3(HALF.x * 2.0, 0.45, HALF.y * 2.0), Color(0.36, 0.45, 0.30), Kit.CLOTH, 0.02)
	_solids.append([w(Vector2.ZERO, -0.25), Vector3(HALF.x * 2.0, 0.5, HALF.y * 2.0), 0.0])
	for q: Array in [[Vector2(-4.6, -4.4), 3.4, Color(0.62, 0.36, 0.22)], [Vector2(5.2, -4.4), 3.0, Color(0.24, 0.42, 0.56)], [Vector2(-5.2, 4.0), 2.6, Color(0.70, 0.56, 0.26)]]:
		k.turn(w(q[0]), [[q[1], -0.01], [q[1], 0.006], [0.0001, 0.006]], q[2], Kit.CLOTH, 44)
	for e: float in [-1.0, 1.0]:
		k.box(w(Vector2(0, e * (HALF.y + 0.05)), -0.10), Vector3(HALF.x * 2.0 + 0.2, 0.13, 0.12), WOOD.darkened(0.25), Kit.WOOD, 0.02)
		k.box(w(Vector2(e * (HALF.x + 0.05), 0), -0.10), Vector3(0.12, 0.13, HALF.y * 2.0 + 0.2), WOOD.darkened(0.25), Kit.WOOD, 0.02)
	k.put(self)


func _swings() -> void:
	var k := Kit.new()
	for e: float in [-2.5, 2.5]:
		for z: float in [-1.0, 1.0]:
			k.tube([w(SWINGS + Vector2(e, z)), w(SWINGS + Vector2(e, 0), TOP + 0.04)], 0.050, BLUE, Kit.GLAZE, 14)
			_solid(SWINGS + Vector2(e, z * 0.62), 0.0, Vector3(0.14, 1.6, 0.42))
		k.tube([w(SWINGS + Vector2(e, -0.62), 0.88), w(SWINGS + Vector2(e, 0.62), 0.88)], 0.030, BLUE, Kit.GLAZE, 10)
	k.tube([w(SWINGS + Vector2(-2.62, 0), TOP), w(SWINGS + Vector2(2.62, 0), TOP)], 0.055, RED, Kit.GLAZE, 14)
	k.put(self)
	for x: float in SEATS:
		var n := Node3D.new()
		add_child(n)
		n.position = w(SWINGS + Vector2(x, 0), TOP)
		var q := Kit.new()
		for s: float in [-0.24, 0.24]:
			q.tube([Vector3(s, 0, 0), Vector3(s, -ROPE, 0)], 0.009, Color(0.66, 0.68, 0.70), Kit.METAL, 6)
			q.ball(Vector3(s, 0, 0), Vector3.ONE * 0.035, Color(0.5, 0.5, 0.52), Kit.METAL, 10)
		q.box(Vector3(0, -ROPE - 0.03, 0), Vector3(0.52, 0.035, 0.20), Color(0.12, 0.12, 0.13), Kit.CLOTH, 0.014)
		q.put(n)
		seats.append(n)


## The way down the slide: k from 0 (sitting on top) to 1 (on the end of it); from the playground's middle, with the height in the middle number
static func chute(k: float) -> Vector3:
	var z := lerpf(SLIDE.y + 0.55, SLIDE.y + 4.55, k)
	var up := lerpf(DECK, 0.36, smoothstep(0.02, 0.90, k) * 0.75 + 0.25 * clampf(k / 0.86, 0.0, 1.0))
	return Vector3(SLIDE.x, up, z)


func _slide() -> void:
	var k := Kit.new()
	for x: float in [-0.6, 0.6]:
		for z: float in [-0.6, 0.6]:
			k.box(w(SLIDE + Vector2(x, z)), Vector3(0.10, 2.75, 0.10), WOOD, Kit.WOOD, 0.014)
	k.box(w(SLIDE, DECK - 0.07), Vector3(1.24, 0.07, 1.24), WOOD.lightened(0.08), Kit.WOOD, 0.01)
	for i in 5:                                                          # boards on two sides
		k.box(w(SLIDE + Vector2(-0.44 + i * 0.22, -0.60), DECK), Vector3(0.19, 0.62, 0.03), [RED, YELLOW, GREEN, BLUE, RED][i], Kit.WOOD, 0.008)
		k.box(w(SLIDE + Vector2(0.60, -0.44 + i * 0.22), DECK), Vector3(0.03, 0.62, 0.19), [BLUE, GREEN, YELLOW, RED, BLUE][i], Kit.WOOD, 0.008)
	k.at_ = Transform3D(Basis(Vector3.UP, PI * 0.25), w(SLIDE, 2.72))          # a red roof like a witch's hat
	k.turn(Vector3.ZERO, [[1.14, 0.0], [1.10, 0.05], [0.42, 0.66], [0.0001, 1.10]], RED, Kit.WOOD, 4)
	k.at_ = Transform3D()
	k.ball(w(SLIDE, 3.86), Vector3.ONE * 0.09, YELLOW, Kit.GLAZE, 14)
	for z: float in [-0.26, 0.26]:                                       # the ladder, on the west side
		k.tube([w(SLIDE + Vector2(-1.22, z)), w(SLIDE + Vector2(-0.64, z), DECK), w(SLIDE + Vector2(-0.60, z), DECK + 0.62)], 0.024, BLUE, Kit.GLAZE, 10)
	for i in 6:
		var f := (i + 0.6) / 6.0
		k.tube([w(SLIDE + Vector2(lerpf(-1.22, -0.64, f), -0.26), DECK * f), w(SLIDE + Vector2(lerpf(-1.22, -0.64, f), 0.26), DECK * f)], 0.018, YELLOW, Kit.GLAZE, 8)
	var steel := Color(0.80, 0.82, 0.85)
	for i in 22:                                                         # the chute itself
		var a := chute(i / 22.0)
		var b := chute((i + 1) / 22.0)
		var n := Vector3(0, b.z - a.z, a.y - b.y).normalized()
		var P := func(q: Vector3, x: float, up: float) -> Vector3: return w(Vector2(q.x + x, q.z), q.y) + n * up
		k.pane(P.call(a, -0.27, 0), P.call(a, 0.27, 0), P.call(b, 0.27, 0), P.call(b, -0.27, 0), n, steel, Kit.METAL)
		k.pane(P.call(a, -0.27, -0.03), P.call(a, 0.27, -0.03), P.call(b, 0.27, -0.03), P.call(b, -0.27, -0.03), -n, steel.darkened(0.2), Kit.METAL)
		for e: float in [-1.0, 1.0]:
			k.pane(P.call(a, e * 0.27, 0), P.call(a, e * 0.29, 0.17), P.call(b, e * 0.29, 0.17), P.call(b, e * 0.27, 0), Vector3(-e, 0, 0), RED, Kit.GLAZE)
			k.pane(P.call(a, e * 0.29, -0.03), P.call(a, e * 0.29, 0.17), P.call(b, e * 0.29, 0.17), P.call(b, e * 0.29, -0.03), Vector3(e, 0, 0), RED, Kit.GLAZE)
	for e: float in [-1.0, 1.0]:
		var rail: Array = []
		for i in 12:
			var q := chute(i / 11.0)
			rail.append(w(Vector2(q.x + e * 0.29, q.z), q.y + 0.175))
		k.tube(rail, 0.018, RED, Kit.GLAZE, 8)
		k.tube([w(Vector2(SLIDE.x + e * 0.24, SLIDE.y + 4.3)), w(Vector2(SLIDE.x + e * 0.24, SLIDE.y + 4.3), 0.35)], 0.022, BLUE, Kit.GLAZE, 8)
	k.put(self)
	_solid(SLIDE, 0.0, Vector3(1.3, 3.0, 1.3))
	_solid(SLIDE + Vector2(0, 1.7), 0.0, Vector3(0.62, 1.5, 2.2))
	_solid(SLIDE + Vector2(0, 3.7), 0.0, Vector3(0.62, 0.6, 1.8))


func _roundabout() -> void:
	disc = Node3D.new()
	add_child(disc)
	disc.position = w(SPIN)
	var k := Kit.new()
	k.turn(Vector3(0, 0.16, 0), [[0.95, 0.0], [1.28, 0.02], [1.30, 0.05], [1.28, 0.08], [0.0001, 0.08]], BLUE, Kit.GLAZE, 40)
	for i in 6:
		var a := TAU * i / 6.0
		var d := Vector3(cos(a), 0, sin(a))
		k.at_ = Transform3D(Basis(Vector3.UP, -a), Vector3(0, 0.242, 0))
		k.box(Vector3(0.72, 0, 0), Vector3(0.95, 0.006, 0.42), [RED, YELLOW, GREEN][i % 3], Kit.PAINT, 0.002)
		k.at_ = Transform3D()
		k.tube([d * 1.12 + Vector3.UP * 0.24, d * 1.12 + Vector3.UP * 0.92, d * 0.98 + Vector3.UP * 1.00, d * 0.12 + Vector3.UP * 0.98], 0.022, Color(0.80, 0.82, 0.84), Kit.METAL, 10)
	k.tube([Vector3(0, 0.0, 0), Vector3(0, 0.98, 0)], 0.055, Color(0.80, 0.82, 0.84), Kit.METAL, 14)
	k.turn(Vector3(0, 0.96, 0), [[0.20, 0.0], [0.21, 0.02], [0.20, 0.04], [0.0001, 0.05]], RED, Kit.GLAZE, 24)
	k.put(disc)
	for i in 3:                                                          # (round enough)
		_solids.append([w(SPIN, 0.5), Vector3(2.45, 1.0, 1.0), TAU * i / 6.0])


func _sandpit() -> void:
	var k := Kit.new()
	for e: float in [-1.0, 1.0]:
		k.box(w(SAND + Vector2(0, e * 1.8)), Vector3(3.8, 0.24, 0.22), WOOD, Kit.WOOD, 0.03)
		k.box(w(SAND + Vector2(e * 1.8, 0)), Vector3(0.22, 0.24, 3.8), WOOD, Kit.WOOD, 0.03)
		_solid(SAND + Vector2(0, e * 1.8), 0.0, Vector3(3.8, 0.24, 0.22))
		_solid(SAND + Vector2(e * 1.8, 0), 0.0, Vector3(0.22, 0.24, 3.8))
	var sand := Color(0.84, 0.72, 0.50)
	k.box(w(SAND, 0.0), Vector3(3.5, 0.11, 3.5), sand, Kit.BAKED, 0.01)
	_solid(SAND, 0.0, Vector3(3.6, 0.11, 3.6))
	for q: Array in [[Vector2(-0.9, 0.8), 0.55, 0.13], [Vector2(0.4, 1.1), 0.42, 0.08], [Vector2(1.0, -1.0), 0.5, 0.10]]:
		k.ball(w(SAND + q[0], 0.10), Vector3(q[1], q[2], q[1] * 0.9), sand, Kit.BAKED, 20, 0.06)
	var c := SAND + Vector2(-0.2, -0.55)                                 # a castle with four towers and a flag: the Piast one, more or less
	k.box(w(c, 0.10), Vector3(0.52, 0.17, 0.52), sand.darkened(0.06), Kit.BAKED, 0.03)
	for x: float in [-0.27, 0.27]:
		for z: float in [-0.27, 0.27]:
			k.turn(w(c + Vector2(x, z), 0.10), [[0.095, 0.0], [0.075, 0.25], [0.0001, 0.25]], sand.darkened(0.04), Kit.BAKED, 16)
	k.tube([w(c, 0.25), w(c, 0.50)], 0.005, WOOD, Kit.WOOD, 6)
	k.box(w(c + Vector2(0.06, 0), 0.455), Vector3(0.12, 0.035, 0.003), Color(0.95, 0.95, 0.93), Kit.CLOTH, 0.001)
	k.box(w(c + Vector2(0.06, 0), 0.420), Vector3(0.12, 0.035, 0.003), RED, Kit.CLOTH, 0.001)
	k.turn(w(SAND + Vector2(-1.1, -0.7), 0.11), [[0.070, 0.0], [0.095, 0.17], [0.090, 0.17], [0.066, 0.01], [0.0001, 0.01]], YELLOW, Kit.GLAZE, 22)          # a bucket and a spade
	k.at_ = Transform3D(Basis.from_euler(Vector3(0.5, 0.8, 0)), w(SAND + Vector2(0.75, 0.15), 0.13))
	k.box(Vector3(0, 0, 0), Vector3(0.09, 0.012, 0.13), BLUE, Kit.GLAZE, 0.005)
	k.tube([Vector3(0, 0.008, 0.05), Vector3(0, 0.02, 0.26)], 0.011, BLUE, Kit.GLAZE, 8)
	k.at_ = Transform3D()
	k.put(self)


## A hen on a spring
func _spring_hen() -> void:
	var at_ := Vector2(1.0, -6.4)
	var k := Kit.new()
	var coil: Array = []
	for i in 41:
		var a := TAU * i / 8.0
		coil.append(w(at_ + Vector2(cos(a), sin(a)) * 0.10, 0.02 + 0.34 * i / 40.0))
	k.tube(coil, 0.014, Color(0.30, 0.31, 0.33), Kit.METAL, 6)
	k.put(self)
	_spring = Node3D.new()
	add_child(_spring)
	_spring.position = w(at_, 0.36)
	var q := Kit.new()
	q.ball(Vector3(0, 0.20, 0.02), Vector3(0.13, 0.20, 0.34), Color(0.93, 0.92, 0.88), Kit.GLAZE, 22)
	q.ball(Vector3(0, 0.44, -0.27), Vector3(0.085, 0.13, 0.095), Color(0.93, 0.92, 0.88), Kit.GLAZE, 18)
	q.ball(Vector3(0, 0.38, 0.36), Vector3(0.05, 0.16, 0.07), GREEN, Kit.GLAZE, 14)
	for i in 3:
		q.ball(Vector3(0, 0.575 - absf(i - 1) * 0.02, -0.33 + i * 0.05), Vector3(0.018, 0.035, 0.028), RED, Kit.GLAZE, 10)
	q.ball(Vector3(0, 0.43, -0.385), Vector3(0.022, 0.020, 0.045), YELLOW, Kit.GLAZE, 10)
	for s: float in [-1.0, 1.0]:
		q.ball(Vector3(s * 0.070, 0.475, -0.315), Vector3.ONE * 0.016, Color(0.06, 0.06, 0.07), Kit.GLAZE, 8)
		q.ball(Vector3(s * 0.125, 0.22, 0.05), Vector3(0.025, 0.11, 0.17), YELLOW, Kit.GLAZE, 14)
	q.tube([Vector3(-0.22, 0.42, -0.17), Vector3(0.22, 0.42, -0.17)], 0.014, BLUE, Kit.GLAZE, 8)
	q.tube([Vector3(-0.24, 0.03, -0.06), Vector3(0.24, 0.03, -0.06)], 0.014, BLUE, Kit.GLAZE, 8)
	q.put(_spring)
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
				k.turn(w(c + Vector2(0, 0.46)), [[1.02, 0.0], [1.02, 0.009], [0.0001, 0.009]], Color(0.93, 0.94, 0.94), Kit.PAINT, 40)
				k.turn(w(c + Vector2(0, 0.46)), [[0.96, 0.0], [0.96, 0.011], [0.0001, 0.011]], Color(0.42, 0.66, 0.88), Kit.PAINT, 40)
			else:
				k.box(w(c), Vector3(0.98, 0.013, 1.01), Color(0.93, 0.94, 0.94), Kit.PAINT, 0.002)
				k.box(w(c), Vector3(0.90, 0.016, 0.93), cols[n - 1], Kit.PAINT, 0.002)
			var l := Label3D.new()
			l.text = str(n) if n > 0 else "NIEBO"
			l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
			l.font_size = 96
			l.pixel_size = 0.0050 if n > 0 else 0.0034
			l.outline_size = 0
			l.modulate = Color(0.98, 0.98, 0.96)
			l.position = w(c, 0.022)
			l.rotation.x = -PI * 0.5
			l.visibility_range_end = 40.0
			add_child(l)
	k.put(self)


## Benches and the board with the rules, just outside; two more children who live round here
func _round_about() -> void:
	var k := Kit.new()
	for x: float in [-3.4, 3.4]:
		var c := Vector2(x, -HALF.y - 0.75)
		for e: float in [-0.7, 0.7]:
			k.box(w(c + Vector2(e, 0), -0.12), Vector3(0.08, 0.54, 0.42), Color(0.20, 0.22, 0.24), Kit.METAL, 0.01)
			k.box(w(c + Vector2(e, -0.20), 0.40), Vector3(0.06, 0.45, 0.05), Color(0.20, 0.22, 0.24), Kit.METAL, 0.01)
		for i in 4:
			k.box(w(c + Vector2(0, -0.14 + i * 0.11), 0.42), Vector3(1.7, 0.035, 0.09), WOOD, Kit.WOOD, 0.008)
		for i in 3:
			k.box(w(c + Vector2(0, -0.17), 0.52 + i * 0.12), Vector3(1.7, 0.09, 0.03), WOOD, Kit.WOOD, 0.008)
		_solid(c, -0.1, Vector3(1.75, 0.9, 0.5))
	var s := Vector2(7.4, HALF.y + 0.5)
	for e: float in [-0.45, 0.45]:
		k.box(w(s + Vector2(e, 0), -0.2), Vector3(0.07, 2.0, 0.07), WOOD, Kit.WOOD, 0.01)
	k.box(w(s, 0.95), Vector3(1.0, 0.80, 0.04), Color(0.96, 0.95, 0.90), Kit.PAINT, 0.01)
	k.box(w(s, 1.60), Vector3(1.0, 0.15, 0.045), GREEN, Kit.PAINT, 0.01)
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
		l.position = w(s, q[1]) + Vector3(0, 0, q[4])
		l.visibility_range_end = 25.0
		add_child(l)
	var tosia := _child(1)
	seats[1].add_child(tosia)
	on_swing(tosia, 0.72)
	_others.append(tosia)
	var franio := _child(2)
	add_child(franio)
	franio.position = w(SAND + Vector2(0.75, -0.95), 0.11)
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
	else:
		preload("res://scripts/costume.gd").wear(f, "sport" if i % 3 == 1 else "warm", she)
		for j in range(int(f.get_meta("bare")), f._head.get_child_count()):
			var c: Node3D = f._head.get_child(j)
			c.transform = Transform3D(Basis.from_scale(BIG), Vector3.ZERO) * c.transform


# ------------------------------------------------------------------ what there is to do
func offer(p: Vector3) -> Array:
	if town.map != "centre" or task > 0 or absf(p.y - Y) > 2.5:
		return []
	var q := Vector2(p.x, p.z) - AT
	if absf(q.x) > 13.0 or absf(q.y) > 13.0:
		return []
	if q.distance_to(SWINGS + Vector2(SEATS[0], 0)) < 1.9:
		return ["play:swing", "Sit on the swing", "Usiądź na huśtawce"]
	if q.distance_to(SLIDE + Vector2(-0.6, 0.8)) < 2.2:
		return ["play:slide", "Go down the slide", "Zjedź na zjeżdżalni"]
	if q.distance_to(SPIN) < 2.5:
		return ["play:spin", "Get on the roundabout", "Wsiądź na karuzelę"]
	if q.distance_to(SAND) < 2.6:
		return ["play:sand", "Dig in the sand", "Pokop w piasku"]
	return []


func use(what: String) -> void:
	match what:
		"swing", "slide", "spin": game("ride", 1, what)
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
const SECS := [0.0, 45.0, 55.0, 80.0]
const FAST := [0.0, 4.0, 5.0, 5.6]

func start_tag(n: int) -> void:
	var life: Node = town.life
	life.alight()
	stop_tag()
	task = n
	clock = SECS[n]
	for i in n + 1:
		var f := _child(i)
		add_child(f)
		var p := Vector2(-2.0 + 2.4 * i, -1.6 + 1.2 * (i % 2))
		f.position = w(p)
		runners.append({"node": f, "p": p, "v": Vector2.ZERO, "breath": 3.5, "tired": 0.0, "held": false, "to": p, "name": NAMES[i]})
	_hide(true)
	town.walker.place(w(Vector2(0.4, 7.6), 0.05), 0.0)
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
	var you := Vector2(town.walker.global_position.x, town.walker.global_position.z) - AT
	if you.length() > 32.0:                                              # (gone home, or on the bus)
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
	f.position = w(p, 0.12 if absf(p.x - SAND.x) < 1.8 and absf(p.y - SAND.y) < 1.8 else 0.0)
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
	_spring.rotation = Vector3(0.05 * sin(_t * 3.1), 0.4, 0.03 * sin(_t * 2.3))
