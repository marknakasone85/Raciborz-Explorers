extends Node3D
## The old town wall (/root/Town/Walls; asked: "the town walls: find the pieces that are left, and draw the line between them on the map"). Eight stretches of it still stand, 243 m of about 1750.
## True (R. Turakiewicz, "Fortyfikacje miejskie Raciborza w świetle badań archeologicznych", Eunomia 1(96)/2019): how long, how high and how thick each piece is, the two bonds, the fingers' grooves in the bricks, eleven towers, three gates, seven million bricks of 5.5 kg.
## Where they stand: "tower", "podwale" and "drzymaly" as OpenStreetMap has them; the others near where the article puts them, in the nearest open place. The clay tiles on them, and Pani Cecylia, are made up.
## A tile on each: rub_game.gd (paper and crayon). Then it's red on the map; all eight, and ring_game.gd draws the line between them. Pani Cecylia's own game: brick_game.gd. life.told["walls"]: which you've found.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Made := preload("res://scripts/data/made.gd")
const Look := preload("res://scripts/battle/look.gd")
## line: from one end to the other; high: how high, at even distances along it; thick; wend: laid two long, one short; tile: how far along the tile hangs, which side (1: to the left of the line)
const PIECES := {
	"tower": {"line": [Vector2(13.4, 311.1), Vector2(42.7, 317.2)], "high": [5.0, 4.7, 3.5, 3.2, 3.2, 3.1, 3.2, 3.0, 2.9, 2.2], "thick": 0.7, "wend": true, "tile": [19.0, 1.0], "mark": "fingers", "name": ["by the prison tower", "przy Baszcie Więziennej"],
		"fact": ["Look at the bricks from close by. Some have grooves, as if somebody had drawn a hand over them. Somebody did! About seven hundred years ago brickmakers smoothed the wet clay with their fingers. Put yours in!", "Przyjrzyj się cegłom z bliska. Na niektórych są rowki, jakby ktoś przejechał po nich dłonią. Bo przejechał! Jakieś siedemset lat temu strycharze wygładzali mokrą glinę palcami. Przyłóż swoje!"]},
	"podwale": {"line": [Vector2(158.7, -24.7), Vector2(155.0, -39.4), Vector2(154.3, -41.5), Vector2(145.5, -60.3), Vector2(143.6, -64.1)], "high": [1.2, 2.4, 2.9, 3.3, 3.2, 3.3, 3.0, 2.6, 2.9, 1.8], "thick": 1.6, "wend": false, "tile": [15.0, 1.0], "mark": "key", "name": ["by the car park on ul. Podwale", "przy parkingu na ulicy Podwale"],
		"fact": ["The first piece that was mended, in 1988. \"Podwale\" means \"below the rampart\": the street still remembers what stood here.", "Ten kawałek naprawiono jako pierwszy, w 1988 roku. „Podwale” znaczy „pod wałem”: ulica wciąż pamięta, co tu stało."]},
	"houses": {"line": [Vector2(103.5, -132.0), Vector2(130.0, -127.0)], "high": [4.0, 5.2, 6.4, 6.7, 6.3, 5.9, 5.4, 4.3], "thick": 1.1, "wend": true, "tile": [13.0, 1.0], "mark": "sun", "name": ["between the houses near ul. Podwale", "między domami niedaleko ulicy Podwale"],
		"fact": ["The highest piece: almost seven metres. For a long time nobody knew it was there. It was hidden inside old houses, and came out in 1996 when they were pulled down.", "Najwyższy kawałek: prawie siedem metrów. Długo nikt o nim nie wiedział. Ukrywał się w ścianach starych domów i wyszedł na jaw w 1996 roku, kiedy je rozebrano."]},
	"drzymaly": {"line": [Vector2(126.0, 272.2), Vector2(140.5, 261.6), Vector2(157.4, 249.0)], "high": [2.9, 3.6, 4.4, 4.65, 4.3, 3.9, 3.6, 4.2, 3.3], "thick": 1.4, "wend": false, "tile": [19.0, 1.0], "mark": "fish", "name": ["in the green between ul. Drzymały and ul. Zborowa", "na skwerze między Drzymały a Zborową"],
		"fact": ["Here you can see five different times in one wall. It was built, burnt in 1426, mended, made higher, burnt again in 1637, and mended again. Whoever lived here never gave up.", "Tu w jednym murze widać pięć różnych epok. Zbudowano go, spłonął w 1426 roku, naprawiono go, podwyższono, spłonął znów w 1637 i znów go naprawiono. Tutaj nikt się nie poddawał."]},
	"browarna": {"line": [Vector2(-186.0, 226.6), Vector2(-175.6, 233.7)], "high": [1.0, 2.2, 3.3, 2.8, 1.6], "thick": 2.1, "wend": false, "tile": [6.0, 1.0], "mark": "bell", "name": ["at the end of ul. Browarna", "na końcu ulicy Browarnej"],
		"fact": ["Short and battered, but look how thick it is: more than two metres! Lie down across it, and your feet won't reach the other side.", "Krótki i poobijany, ale jaki gruby: ponad dwa metry! Możesz się na nim położyć w poprzek i nogi ci nie wystaną."]},
	"school": {"line": [Vector2(-212.5, -227.0), Vector2(-209.5, -261.6)], "high": [2.6, 3.9, 4.5, 4.3, 3.4, 4.1, 3.0], "thick": 1.5, "wend": false, "tile": [17.0, 1.0], "mark": "hand", "name": ["behind the school on ul. Gimnazjalna", "za szkołą przy ulicy Gimnazjalnej"],
		"fact": ["A brick for this wall weighed five and a half kilos, and it was shaped by hand. For the whole wall they needed about seven million of them!", "Jedna cegła na ten mur ważyła pięć i pół kilo, a każdą formowano ręcznie. Na cały mur było ich trzeba około siedmiu milionów!"]},
	"convent": {"line": [Vector2(-204.0, -256.5), Vector2(-147.0, -247.0)], "high": [2.0, 2.9, 3.6, 3.4, 3.0, 3.5, 3.2, 2.6, 3.1, 2.7, 1.5], "thick": 1.2, "wend": false, "tile": [30.0, -1.0], "mark": "flower", "name": ["behind the museum", "za muzeum"],
		"fact": ["The longest piece that's left: 58 metres. The nuns' convent stood close to the wall. The museum with the mummy was their church.", "Najdłuższy zachowany kawałek: 58 metrów. Tuż przy murze stał klasztor sióstr dominikanek. Muzeum z mumią to ich dawny kościół."]},
	"baszta": {"at": Vector2(9.67, 305.89), "out": Vector2(0.203, -0.979), "mark": "crown", "name": ["on the prison tower itself", "na samej Baszcie Więziennej"],
		"fact": ["The tower's a piece of the wall, too, and the only one left of eleven. It's older than it looks: the lower nine metres are from the 14th century. The pretty top came much later. Towards the town it was open, like a stage.", "Baszta to też kawałek muru i jedyna, która została z jedenastu. Jest starsza, niż się wydaje: dolne dziewięć metrów pochodzi z XIV wieku. Ozdobną górę dodano dużo później. Od strony miasta była otwarta jak scena w teatrze."]}}
const ALL := ["baszta", "tower", "drzymaly", "podwale", "houses", "convent", "school", "browarna"]
## The whole ring, clockwise from the Oder Gate: known points and pieces, and between them as the streets run (the article's map of 1742)
const RING := [Vector2(58, -157), Vector2(80, -146), Vector2(103, -132), Vector2(130, -127), Vector2(140, -95), Vector2(143.6, -64), Vector2(158.7, -24.7), Vector2(178, 30), Vector2(194, 90), Vector2(200, 150), Vector2(190, 205), Vector2(157, 249), Vector2(126, 272), Vector2(86, 304), Vector2(42.7, 317.2), Vector2(9, 310), Vector2(-34, 294),
	Vector2(-75, 281), Vector2(-122, 264), Vector2(-175.6, 233.7), Vector2(-207, 205), Vector2(-232, 150), Vector2(-250, 95), Vector2(-268, 40), Vector2(-290, -20), Vector2(-303, -80), Vector2(-305, -135), Vector2(-296, -180), Vector2(-256, -214), Vector2(-212.5, -227), Vector2(-209.5, -261.6), Vector2(-147, -247), Vector2(-100, -222), Vector2(-50, -196), Vector2(5, -178)]
## The three gates: where on the ring, name, when they were pulled down
const GATES := [[Vector2(58, -157), ["The Oder Gate", "Brama Odrzańska"], 1828], [Vector2(-296, -180), ["The Great Gate", "Brama Wielka"], 1818], [Vector2(-34, 294), ["The New Gate", "Brama Nowa"], 1825]]
var town: Node3D
var blocks: Array = []
var _solids: Array = []
var _tiles := {}                                   # id -> its transform (its middle, +z away from the wall)
var _spark := {}
var _mat: ShaderMaterial
var _t := 0.0


func build() -> void:
	if town.map != "centre":
		return
	for id: String in ALL:
		_piece(id)
	var b := StaticBody3D.new()
	for q: Array in _solids:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.transform = q[0]
		b.add_child(c)
	add_child(b)
	_bench_of_bricks()


static func brick() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Made.shader("oldbrick")
	m.set_shader_parameter("noise_tex", Look.noise_texture())
	return m


static func length_of(line: Array) -> float:
	var l := 0.0
	for i in line.size() - 1:
		l += (line[i] as Vector2).distance_to(line[i + 1])
	return l


## A spot so far along: [where, which way the line goes there]
static func along(line: Array, s: float) -> Array:
	for i in line.size() - 1:
		var d: float = (line[i] as Vector2).distance_to(line[i + 1])
		if s <= d or i == line.size() - 2:
			return [(line[i] as Vector2).lerp(line[i + 1], s / d), ((line[i + 1] as Vector2) - (line[i] as Vector2)).normalized()]
		s -= d
	return [line[0], Vector2.RIGHT]


func _piece(id: String) -> void:
	var q: Dictionary = PIECES[id]
	if q.has("at"):
		var o: Vector2 = q["at"] + q["out"] * 0.02
		_tiles[id] = Transform3D(Basis(Vector3.UP, atan2(q["out"].x, q["out"].y)), Vector3(o.x, town.height(o.x, o.y) + 1.50, o.y))
		_tile(id)
		return
	var line: Array = q["line"]
	var long := length_of(line)
	var n := maxi(4, roundi(long / 0.46))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var high: Array = q["high"]
	var t: float = float(q["thick"]) * 0.5
	var low := 999.0
	for i in n + 1:
		var p: Vector2 = along(line, long * i / n)[0]
		low = minf(low, town.height(p.x, p.y))
	var tops: Array[float] = []
	var foot: Array[float] = []
	for i in n:
		var f := (i + 0.5) / n
		var p: Vector2 = along(line, long * f)[0]
		var g: float = town.height(p.x, p.y)
		var k := f * (high.size() - 1)
		var y: float = lerpf(high[int(k)], high[mini(int(k) + 1, high.size() - 1)], smoothstep(0.0, 1.0, fposmod(k, 1.0)))
		y += (float(absi(hash([id, i / 2])) % 5) - 2.0) * 0.10 * clampf(y / 3.0, 0.3, 1.0)                # (time has nibbled at it)
		tops.append(roundf((g + y - low) / 0.097) * 0.097 + low)
		foot.append(g)
	for i in n:
		var a: Array = along(line, long * i / n)
		var b: Array = along(line, long * (i + 1) / n)
		var na := _miter(line, long * i / n) * t
		var nb := _miter(line, long * (i + 1) / n) * t
		var y0 := foot[i] - 0.7
		st.set_color(Color(1.0 if q["wend"] else 0.0, clampf((foot[i] - low) / 8.0, 0.0, 1.0), 0, 1))
		for s: float in [1.0, -1.0]:
			var pa := Vector3(a[0].x + na.x * s, 0, a[0].y + na.y * s)
			var pb := Vector3(b[0].x + nb.x * s, 0, b[0].y + nb.y * s)
			var out := Vector3(na.x, 0, na.y).normalized() * s
			_quad(st, [pa + Vector3.UP * y0, pb + Vector3.UP * y0, pb + Vector3.UP * tops[i], pa + Vector3.UP * tops[i]], out, [Vector2(long * i / n, y0 - low), Vector2(long * (i + 1) / n, y0 - low), Vector2(long * (i + 1) / n, tops[i] - low), Vector2(long * i / n, tops[i] - low)])
		var l0 := Vector3(a[0].x + na.x, tops[i], a[0].y + na.y)
		var r0 := Vector3(a[0].x - na.x, tops[i], a[0].y - na.y)
		var l1 := Vector3(b[0].x + nb.x, tops[i], b[0].y + nb.y)
		var r1 := Vector3(b[0].x - nb.x, tops[i], b[0].y - nb.y)
		_quad(st, [l0, l1, r1, r0], Vector3.UP, [Vector2(0, long * i / n), Vector2(0, long * (i + 1) / n), Vector2(t * 2.0, long * (i + 1) / n), Vector2(t * 2.0, long * i / n)])
		for e: int in [0, 1]:                                          # the steps up and down, and both ends
			var other: float = (tops[i - 1] if i > 0 else y0) if e == 0 else (tops[i + 1] if i < n - 1 else y0)
			if other >= tops[i] - 0.001:
				continue
			var l := l0 if e == 0 else l1
			var r := r0 if e == 0 else r1
			var d := Vector3(a[1].x, 0, a[1].y) * (-1.0 if e == 0 else 1.0)
			_quad(st, [Vector3(l.x, other, l.z), Vector3(r.x, other, r.z), r, l], d, [Vector2(0, other - low), Vector2(t * 2.0, other - low), Vector2(t * 2.0, tops[i] - low), Vector2(0, tops[i] - low)])
	st.index()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	if _mat == null:
		_mat = brick()
	mi.material_override = _mat
	add_child(mi)
	var parts := maxi(1, ceili(long / 3.0))
	for i in parts:
		var a: Vector2 = along(line, long * i / parts)[0]
		var b: Vector2 = along(line, long * (i + 1) / parts)[0]
		var top := -99.0
		var under := 999.0
		for j in range(int(n * i / float(parts)), mini(n, ceili(n * (i + 1) / float(parts)))):
			top = maxf(top, tops[j])
			under = minf(under, foot[j])
		var m := (a + b) * 0.5
		var d := b - a
		_solids.append([Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(m.x, (under - 0.6 + top) * 0.5, m.y)), Vector3(d.length() + 0.12, top - under + 0.6, t * 2.0)])
	for i in ceili(long / 0.8) + 1:
		var p: Vector2 = along(line, minf(long, i * 0.8))[0]
		blocks.append([p.x, p.y, t + 0.35])
	# the clay tile
	var at: Array = along(line, q["tile"][0])
	var side: float = q["tile"][1]
	var no := Vector2(at[1].y, -at[1].x) * side
	var spot: Vector2 = at[0] + no * (t + 0.012)
	var top_here := tops[clampi(int(float(q["tile"][0]) / long * n), 0, n - 1)]
	var g: float = maxf(town.height(spot.x, spot.y), town.height(spot.x + no.x, spot.y + no.y))
	_tiles[id] = Transform3D(Basis(Vector3.UP, atan2(no.x, no.y)), Vector3(spot.x, minf(g + 1.50, top_here - 0.32), spot.y))
	_tile(id)


## Square to the wall; where it bends, halfway between
static func _miter(line: Array, s: float) -> Vector2:
	var a: Vector2 = along(line, maxf(0.0, s - 0.3))[1]
	var b: Vector2 = along(line, s + 0.3)[1]
	var d := (a + b).normalized()
	return Vector2(d.y, -d.x)


static func _quad(st: SurfaceTool, v: Array, out: Vector3, uv: Array) -> void:
	var o := [0, 1, 2, 0, 2, 3]
	if ((v[1] as Vector3) - v[0]).cross((v[2] as Vector3) - v[0]).dot(out) > 0.0:
		o = [0, 2, 1, 0, 3, 2]
	for i: int in o:
		st.set_normal(out)
		st.set_uv(uv[i])
		st.add_vertex(v[i])


func _tile(id: String) -> void:
	var n := Node3D.new()
	add_child(n)
	n.transform = _tiles[id]
	var k := Kit.new()
	var clay := Color(0.72, 0.42, 0.27)
	k.box(Vector3(0, -0.20, 0.012), Vector3(0.44, 0.40, 0.030), clay, Kit.BAKED, 0.012)
	k.box(Vector3(0, -0.165, 0.030), Vector3(0.37, 0.33, 0.006), clay.lightened(0.10), Kit.BAKED, 0.004)
	for l: Array in picture(PIECES[id]["mark"]):                              # the same lines the crayon finds
		if (l as Array).size() == 1:
			k.ball(Vector3((l[0] as Vector2).x * 0.16, -(l[0] as Vector2).y * 0.145, 0.034), Vector3.ONE * 0.011, clay.darkened(0.35), Kit.BAKED, 8)
		else:
			k.tube(l.map(func(p: Vector2) -> Vector3: return Vector3(p.x * 0.16, -p.y * 0.145, 0.035)), 0.0075, clay.darkened(0.35), Kit.BAKED, 7)
	k.put(n)
	var s := MeshInstance3D.new()                                             # a little light over the ones you haven't got yet
	var b := SphereMesh.new()
	b.radius = 0.035
	b.height = 0.07
	b.radial_segments = 10
	b.rings = 6
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.82, 0.30)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.72, 0.20)
	m.emission_energy_multiplier = 2.2
	b.material = m
	s.mesh = b
	s.layers = town.snaps.HIDE if town.snaps else s.layers
	n.add_child(s)
	s.position = Vector3(0, 0.30, 0.06)
	s.visibility_range_end = 60.0
	_spark[id] = s


## What's on a tile: lines in a square from -1 to 1 (y down); a line of one point is a dot
static func picture(what: String) -> Array:
	var arc := func(c: Vector2, r: Vector2, a := 0.0, b := TAU, n := 18) -> Array:
		return range(n + 1).map(func(i: int) -> Vector2: return c + Vector2(cos(lerpf(a, b, float(i) / n)) * r.x, sin(lerpf(a, b, float(i) / n)) * r.y))
	var out: Array = []
	match what:
		"fingers":                                                            # what's on the bricks themselves
			for i in 4:
				out.append([Vector2(-0.8, -0.42 + i * 0.28), Vector2(-0.3, -0.48 + i * 0.28), Vector2(0.3, -0.40 + i * 0.28), Vector2(0.8, -0.44 + i * 0.28)])
		"key":
			out = [arc.call(Vector2(-0.5, 0), Vector2(0.28, 0.28)), [Vector2(-0.22, 0), Vector2(0.75, 0)], [Vector2(0.50, 0), Vector2(0.50, 0.30)], [Vector2(0.72, 0), Vector2(0.72, 0.36)]]
		"sun":
			out = [arc.call(Vector2.ZERO, Vector2(0.34, 0.34))]
			for i in 8:
				var d := Vector2.from_angle(TAU * i / 8.0)
				out.append([d * 0.50, d * 0.82])
		"fish":
			out = [arc.call(Vector2(-0.12, 0), Vector2(0.55, 0.34)), [Vector2(0.42, 0), Vector2(0.80, -0.34), Vector2(0.80, 0.34), Vector2(0.42, 0)], [Vector2(-0.42, -0.08)], arc.call(Vector2(-0.30, 0), Vector2(0.18, 0.26), -1.1, 1.1, 8)]
		"bell":
			out = [[Vector2(-0.62, 0.42), Vector2(-0.42, 0.22), Vector2(-0.36, -0.20), Vector2(-0.20, -0.52), Vector2(0, -0.60), Vector2(0.20, -0.52), Vector2(0.36, -0.20), Vector2(0.42, 0.22), Vector2(0.62, 0.42), Vector2(-0.62, 0.42)], arc.call(Vector2(0, 0.50), Vector2(0.14, 0.16), 0.0, PI, 8), arc.call(Vector2(0, -0.72), Vector2(0.11, 0.11))]
		"hand":
			out = [[Vector2(-0.34, 0.75), Vector2(-0.42, 0.25), Vector2(-0.78, -0.10), Vector2(-0.66, -0.24), Vector2(-0.36, 0.0), Vector2(-0.40, -0.58), Vector2(-0.24, -0.62), Vector2(-0.14, -0.10), Vector2(-0.10, -0.78), Vector2(0.08, -0.78), Vector2(0.10, -0.10), Vector2(0.22, -0.66), Vector2(0.38, -0.62), Vector2(0.32, -0.04), Vector2(0.52, -0.38), Vector2(0.66, -0.30), Vector2(0.44, 0.30), Vector2(0.30, 0.75)]]
		"flower":
			for i in 6:
				out.append(arc.call(Vector2.from_angle(TAU * i / 6.0) * 0.44, Vector2(0.22, 0.22), 0.0, TAU, 12))
			out.append(arc.call(Vector2.ZERO, Vector2(0.18, 0.18)))
		"crown":
			out = [[Vector2(-0.70, 0.45), Vector2(-0.78, -0.35), Vector2(-0.36, 0.05), Vector2(0, -0.55), Vector2(0.36, 0.05), Vector2(0.78, -0.35), Vector2(0.70, 0.45), Vector2(-0.70, 0.45)], [Vector2(-0.68, 0.26), Vector2(0.68, 0.26)], [Vector2(-0.78, -0.50)], [Vector2(0, -0.70)], [Vector2(0.78, -0.50)]]
	return out


## Pani Cecylia's place: a heap of old bricks, a bucket, a trowel
const YARD := Vector2(36.8, 311.2)
func _bench_of_bricks() -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(YARD.x, town.height(YARD.x, YARD.y), YARD.y)
	n.rotation.y = -0.2
	var k := Kit.new()
	for r in 4:
		for i in 4 - r / 2:
			for z in 2:
				var c := Color(0.58, 0.27, 0.18).darkened(0.10 * float(absi(hash([r, i, z])) % 3))
				k.box(Vector3(-0.45 + i * 0.30 + 0.05 * float(r % 2) + 0.10 * float(r / 2), r * 0.092, -0.08 + z * 0.16), Vector3(0.275, 0.088, 0.135), c, Kit.BAKED, 0.006)
	k.turn(Vector3(0.95, 0, 0.1), [[0.13, 0.0], [0.17, 0.26], [0.165, 0.26], [0.150, 0.20], [0.0001, 0.20, Color(0.62, 0.59, 0.53)]], Color(0.40, 0.42, 0.45), Kit.METAL, 22)
	k.box(Vector3(0.95, 0.20, 0.06), Vector3(0.10, 0.008, 0.15), Color(0.66, 0.68, 0.70), Kit.METAL, 0.002)
	k.tube([Vector3(0.95, 0.21, 0.14), Vector3(0.95, 0.27, 0.20), Vector3(0.95, 0.28, 0.30)], 0.014, Color(0.55, 0.36, 0.20), Kit.WOOD, 8)
	k.put(n)
	var p := n.position
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var x := BoxShape3D.new()
	x.size = Vector3(1.9, 0.6, 0.5)
	c.shape = x
	b.add_child(c)
	add_child(b)
	b.position = p + Vector3(0.2, 0.3, 0.0)
	blocks.append([p.x - 0.3, p.z, 0.6])
	blocks.append([p.x + 0.9, p.z, 0.5])


func _process(dt: float) -> void:
	_t += dt
	if _spark.is_empty() or town.life == null:
		return
	var h := have()
	for id: String in _spark:
		_spark[id].visible = not id in h
		_spark[id].position.y = 0.30 + 0.03 * sin(_t * 2.4)


# ------------------------------------------------------------------ what you do
func have() -> Array:
	var d: Variant = town.life.told.get("walls")
	return d if d is Array else []


## Where you stand before a tile
func where(id: String) -> Vector3:
	var p: Vector3 = _tiles[id] * Vector3(0, 0, 1.0)
	return Vector3(p.x, town.height(p.x, p.z), p.z)


func offer(p: Vector3) -> Array:
	for id: String in _tiles:
		if where(id).distance_to(p) < 1.9:
			return ["walls:" + id, "Rub over the clay tile", "Odrysuj glinianą płytkę"] if not id in have() else ["walls:" + id, "Look at the clay tile", "Obejrzyj glinianą płytkę"]
	return []


func use(id: String) -> void:
	if id in have():
		town.hud.card(["The town wall", "Mur miejski"], PIECES[id]["fact"])
		return
	town.life.alight()
	town.hud.how("walls", _rub.bind(id))


func _rub(id: String) -> void:
	var g: Control = preload("res://scripts/rub_game.gd").new()
	g.piece = id
	town.hud.play(g)


## The picture's on your paper
func found(id: String) -> void:
	var l := have()
	if not id in l:
		l.append(id)
		town.life.told["walls"] = l
		town.life.money += 2
		Sfx.near("glint")
		var n := l.size()
		town.life._star("walls", 2 if n >= 6 else (1 if n >= 3 else 0), false)
		town.life.save()
	var n := l.size()
	town.hud.card(["A piece of the wall: %d of %d" % [n, ALL.size()], "Kawałek muru: %d z %d" % [n, ALL.size()]], PIECES[id]["fact"])
	if n == ALL.size() and not town.life.told.has("ring"):
		town.hud.card(["All eight!", "Wszystkie osiem!"], ["They're red on your map (M) now. But how did the wall go from one to the next? Pani Cecylia by the prison tower has the old plan. She's waiting for you!", "Na twojej mapie (M) są teraz zaznaczone na czerwono. Tylko jak mur biegł od jednego do drugiego? Pani Cecylia przy Baszcie Więziennej ma stary plan. Czeka na ciebie!"])


## The nearest you haven't found
func nearest(p: Vector3) -> String:
	var best := ""
	for id: String in _tiles:
		if not id in have() and (best == "" or where(id).distance_to(p) < where(best).distance_to(p)):
			best = id
	return best


func ring_done() -> void:
	town.life.told["ring"] = true
	town.life._star("walls", 3, false)
	town.life.save()


func talk(who: String) -> void:
	var h: CanvasLayer = town.hud
	if who == "baltazar":
		_watchman()
		return
	var s := int(town.life.stars.get("cecylia", 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	var n := have().size()
	var ways: Array = [
		[mark.call(1) + "Long, short, long, short", mark.call(1) + "Długa, krótka, długa, krótka", h.how.bind("bricks", play.bind(1))], [mark.call(2) + "Two long, one short", mark.call(2) + "Dwie długie, jedna krótka", h.how.bind("bricks", play.bind(2))],
		[mark.call(3) + "No joint above a joint", mark.call(3) + "Spoina nigdy nad spoiną", h.how.bind("bricks", play.bind(3))]]
	if n < ALL.size():
		ways.append(["Where are the old pieces? (%d of %d)" % [n, ALL.size()], "Gdzie są stare kawałki muru? (%d z %d)" % [n, ALL.size()], _show_one])
	else:
		ways.append([("★  " if town.life.told.has("ring") else "☆  ") + "The old plan: where did the wall run?", ("★  " if town.life.told.has("ring") else "☆  ") + "Stary plan: którędy biegł mur?", h.how.bind("ring", _ring)])
	h.ask(["Pani Cecylia's bricks", "Cegły pani Cecylii"], ["I'm a mason, and I mend old walls. Once there was a wall right round the town: 1750 metres, three gates, eleven towers. Eight pieces are still there. Lend me a hand, or go and find them!", "Jestem murarką i naprawiam stare mury. Kiedyś całe miasto otaczał mur: 1750 metrów, trzy bramy, jedenaście baszt. Zostało osiem kawałków. Pomożesz mi murować czy idziesz ich szukać?"], ways)


func _show_one() -> void:
	var id := nearest(town.walker.global_position)
	if id != "":
		var nm: Array = PIECES[id]["name"]
		town.life.lead([["A piece of the wall", "Kawałek muru"], where(id)])
		town.hud.tell("The nearest one is %s. Follow the golden trail!" % nm[0], "Najbliższy jest %s. Idź za złotym śladem!" % nm[1])


func _ring() -> void:
	town.hud.play(preload("res://scripts/ring_game.gd").new())


func play(level := 1) -> void:
	var g: Control = preload("res://scripts/brick_game.gd").new()
	g.level = level
	town.life.alight()
	town.hud.play(g)


func _watchman() -> void:
	var h: CanvasLayer = town.hud
	var s := int(town.life.stars.get("baltazar", 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	h.ask(["The watchman's round", "Obchód z latarnią"], ["I look after the tower. Every evening I go up with my lantern, and every evening something up there is different. Either I'm getting old, or somebody's playing tricks. Your eyes are better than mine: coming?", "Pilnuję baszty. Co wieczór wchodzę na górę z latarnią i co wieczór coś tam jest inaczej. Albo się starzeję, albo ktoś mi robi psikusy. Masz lepsze oczy niż ja: idziemy?"], [
		[mark.call(1) + "Six things, a bright lantern", mark.call(1) + "Sześć rzeczy i jasna latarnia", h.how.bind("tower", game.bind("tower", 1))], [mark.call(2) + "Nine things", mark.call(2) + "Dziewięć rzeczy", h.how.bind("tower", game.bind("tower", 2))],
		[mark.call(3) + "Twelve things, a small light", mark.call(3) + "Dwanaście rzeczy i małe światełko", h.how.bind("tower", game.bind("tower", 3))], ["Only up on the roof, to look at the town", "Tylko na dach, popatrzeć na miasto", game.bind("tower", 0)]])


func game(which: String, level := 1) -> void:                             # (pool_game.gd: once more)
	var g: Control = load("res://scripts/%s_game.gd" % which.trim_suffix(".gd").trim_suffix("_game")).new()
	g.level = level
	town.life.alight()
	town.hud.play(g, true)
