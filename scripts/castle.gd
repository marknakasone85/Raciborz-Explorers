extends Node3D
## Tworków (/root/Town/Castle, the southern map; asked: "the White Lady of Tworków: a gentle ghost story at the castle ruins"): the ruin with its real outline (OpenStreetMap way 372801373), a tower to go up, the park, the church and a few cottages.
## True: three wings round a courtyard that's open to the south, arcades on two floors, a renaissance house of 1567 rebuilt in 1872-74, a clock with four faces of 1876 (by Weiss of Głogówek), the fire in the night of 8 to 9 January 1931, seen 60 km away, another in 1945, the tower open since 2020;
## the legend: a White Lady whose coming foretold something bad, last seen on Christmas Eve 1930. That she only wanted to warn people, and likes hide-and-seek, is this game's own idea. Heights, windows, the round tower's look, the well, the church's and the cottages' looks are guesses.
## Games: hide-and-seek (in here, on your own feet, as playground.gd's tag), clock_game.gd (Pan Wincenty's wooden clock).

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Walls := preload("res://scripts/walls.gd")
const Made := preload("res://scripts/data/made.gd")
const Folk := preload("res://scripts/folk.gd")
const Costume := preload("res://scripts/costume.gd")
const Y := 8.0
const T := 1.15                                    # how thick the walls are
## The outline, clockwise from the north-west corner
const POLY := [Vector2(-33.9, -16.9), Vector2(-30.1, -30.7), Vector2(-17.7, -27.1), Vector2(-18.9, -23.3), Vector2(3.1, -18.6), Vector2(26.8, -16.9), Vector2(28.7, -6.1), Vector2(27.7, 13.7), Vector2(14.4, 13.8), Vector2(13.3, 9.4), Vector2(13.5, -2.4), Vector2(10.6, -5.1), Vector2(-0.6, -6.2), Vector2(-16.6, -10.4),
	Vector2(-20.6, -8.6), Vector2(-25.0, 9.2), Vector2(-25.0, 19.8), Vector2(-25.2, 30.2), Vector2(-38.0, 30.4), Vector2(-37.5, 9.3), Vector2(-30.3, -16.3)]
const COURT := [9, 11, 12, 14]                     # the sides with arcades
const HIGH := {0: 12.0, 1: 12.4, 2: 12.0, 3: 12.2, 4: 11.8, 5: 10.6, 6: 8.6, 7: 7.6, 8: 7.0, 9: 8.0, 10: 9.0, 11: 9.4, 12: 9.8, 13: 9.2, 14: 8.2, 15: 7.4, 16: 7.6, 17: 7.2, 18: 6.6, 19: 8.4, 20: 9.6}
const DOORS := {4: [12.5, 2.6, 3.5], 6: [9.0, 1.9, 2.8], 17: [6.4, 1.9, 2.8], 19: [12.0, 1.9, 2.8], 7: [6.6, 2.0, 2.9], 16: [6.8, 1.9, 2.8]}
const CROSS := [[Vector2(-10.4, -20.9), Vector2(-9.2, -8.9), 7.0], [Vector2(8.2, -17.7), Vector2(7.6, -5.9), 8.4], [Vector2(13.9, 2.4), Vector2(27.9, 2.2), 6.0], [Vector2(-33.6, -2.6), Vector2(-22.6, -1.6), 6.4], [Vector2(-37.0, 19.2), Vector2(-25.4, 19.4), 5.4], [Vector2(-19.2, -22.6), Vector2(-17.4, -11.0), 8.0]]
const TOWER := Vector2(-20.3, 15.4)
const HALF := 4.35
const UP := 19.4
const DOOR := Vector2(-14.7, 15.4)                 # where you press F to go up
const RAIL := 16
const CLOCK := Vector2(-9.6, 22.6)                 # Pan Wincenty's
const WELL := Vector2(6.6, 5.6)
## Where she hides: [where, how high over the ground, what's there]. Never in sight from the middle of the courtyard
const HIDES := [[Vector2(22.6, -12.4), 0.0, ["in the corner room", "w narożnej komnacie"]], [Vector2(-7.5, -17.0), 0.0, ["in the great hall", "w wielkiej sali"]], [Vector2(23.8, 9.6), 0.0, ["in the last room of the east wing", "w ostatniej komnacie wschodniego skrzydła"]], [Vector2(-30.4, 14.6), 0.0, ["in the armoury", "w zbrojowni"]],
	[Vector2(-26.6, -21.4), 0.0, ["in the north-west room", "w północno-zachodniej komnacie"]], [Vector2(-34.2, 26.6), 0.0, ["in the farthest corner", "w najdalszym kącie"]], [Vector2(9.7, -13.2), 0.0, ["by the north gate", "przy północnej bramie"]], [Vector2(18.5, 15.3), 0.0, ["behind the round tower", "za okrągłą wieżą"]],
	[Vector2(-25.4, -32.2), 0.0, ["behind the north-west corner", "za północno-zachodnim narożnikiem"]], [Vector2(20.4, -22.6), 0.0, ["under the north wall", "pod północnym murem"]], [Vector2(-42.4, 4.0), 0.0, ["behind the west wing", "za zachodnim skrzydłem"]], [Vector2(32.6, 3.0), 0.0, ["behind the east wing", "za wschodnim skrzydłem"]]]
const NEED := [0, 3, 4, 5]
const SECS := [0.0, 300.0, 240.0, 210.0]
const SAYS := [["Hee hee! You found me. Nobody's looked for me for so long!", "Hi, hi! Mam cię... to znaczy: ty masz mnie! Tak dawno nikt mnie nie szukał!"], ["Under these arches we used to dance. The floor was so smooth that even I slipped.", "Pod tymi arkadami się tańczyło. Podłoga była taka śliska, że nawet ja się przewracałam."], ["The clock in the tower had four faces, one for every side. I never knew which one to believe.", "Zegar na wieży miał cztery tarcze, na każdą stronę świata. Nigdy nie wiedziałam, której wierzyć."],
	["Two suits of armour stood by the stairs. I used to hide in the left one. Clonk!", "Przy schodach stały dwie zbroje. Chowałam się w tej lewej. Brzdęk!"], ["You're good! Even the owl hasn't found me here.", "Dobrze ci idzie! Tu nawet sowa mnie nie znalazła."], ["Brrr, are your hands cold as well? That's me. Sorry!", "Brrr, tobie też zimno w ręce? To przeze mnie. Przepraszam!"]]
var town: Node3D
var blocks: Array = []
var task := 0                                       # hide-and-seek: which level
var clock := 0.0
var got := 0
var lady: Node3D
var candle: Node3D
var here_ := -1                                     # where she is now (HIDES)
var _was: Array = []
var _flame: Node3D
var _light: OmniLight3D
var _hum := 0.0
var _move := 0.0
var _show_t := -1.0                                 # she's been found, and is dancing
var _t := 0.0
var _solids: Array = []
var _mat: ShaderMaterial
var _veil: ShaderMaterial
var _look_t := 0.0
var _start := Vector3.ZERO
var _hands: Node3D


func build() -> void:
	_mat = Walls.brick()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sills := Kit.new()
	var n := POLY.size()
	for i in n:
		var a: Vector2 = POLY[i]
		var b: Vector2 = POLY[(i + 1) % n]
		var d := (b - a).normalized()
		var inn := Vector2(-d.y, d.x)                              # (clockwise with z to the south: the inside's on the right hand)
		var l := a.distance_to(b)
		var holes: Array = []
		var top: float = HIGH[i]
		if i in COURT:                                             # arches below, arches above
			var k := maxi(1, int((l - 0.8) / 3.2))
			for j in k:
				var s := l * 0.5 + (j - (k - 1) * 0.5) * 3.2
				holes.append([s, -0.6, 2.4, 4.0, true])
				holes.append([s, 4.5, 2.2, 3.0, true])
		elif l > 4.0 and i != 15:
			var k := int((l - 1.6) / 3.3)
			for j in k:
				var s := l * 0.5 + (j - (k - 1) * 0.5) * 3.3
				for f in (3 if top > 10.0 else 2):
					if f == 0 and DOORS.has(i) and absf(s - float(DOORS[i][0])) < float(DOORS[i][1]) * 0.5 + 1.0:
						continue
					holes.append([s, 1.25 + f * 3.75, 1.25, 1.95, false])
					var p := a + d * s - inn * 0.06
					sills.at_ = Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), Vector3(p.x, Y + 1.13 + f * 3.75, p.y))
					if minf(_top(top, s - 0.8, i), _top(top, s + 0.8, i)) > 1.2 + f * 3.75:
						sills.box(Vector3(0, 0, 0), Vector3(1.6, 0.13, 0.30), Color(0.62, 0.57, 0.48), Kit.BAKED, 0.02)
					if minf(_top(top, s - 0.85, i), minf(_top(top, s, i), _top(top, s + 0.85, i))) > 3.6 + f * 3.75:
						sills.box(Vector3(0, 2.07, 0), Vector3(1.7, 0.18, 0.24), Color(0.62, 0.57, 0.48), Kit.BAKED, 0.02)
		elif i == 13 or i == 10:                                   # the cut-off corners of the courtyard: ways in
			holes.append([l * 0.5, -0.6, minf(2.2, l - 1.0), 3.6, true])
		if DOORS.has(i):
			holes.append([DOORS[i][0], -0.6, DOORS[i][1], float(DOORS[i][2]) + 0.6, true])
		_wall(st, a + inn * T * 0.5, b + inn * T * 0.5, T, top, holes, 0.50 if i in COURT else 0.43, i)
	sills.at_ = Transform3D()
	for i in CROSS.size():
		var q: Array = CROSS[i]
		_wall(st, q[0], q[1], 0.8, q[2], [[(q[0] as Vector2).distance_to(q[1]) * 0.5, -0.6, 2.0, 3.5, true]], 0.47, 40 + i)
	_square_tower(st, sills)
	_round_tower(st)
	st.index()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = _mat
	mi.name = "Ruin"
	add_child(mi)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	cs.shape = mi.mesh.create_trimesh_shape()
	(cs.shape as ConcavePolygonShape3D).backface_collision = true
	body.add_child(cs)
	add_child(body)
	sills.put(self)
	_things()
	_church()
	for i in (town.head["houses"] as Array).size():
		_cottage(town.head["houses"][i], i)
	var b := StaticBody3D.new()
	for q: Array in _solids:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.transform = q[0]
		b.add_child(c)
	add_child(b)


## A wall from a to b with holes in it: [how far along its middle is, from what height, how wide, how high, arched]. Its top has crumbled
func _wall(st: SurfaceTool, a: Vector2, b: Vector2, thick: float, high: float, holes: Array, plaster: float, seed_: int, whole := false) -> void:
	var d := (b - a).normalized()
	var l := a.distance_to(b)
	var no := Vector2(d.y, -d.x)
	var cuts: Array = [-thick * 0.5, l + thick * 0.5]
	var s := 0.0
	while s < l:
		cuts.append(s)
		s += 0.75
	for h: Array in holes:
		var k := 10 if h[4] else 1
		for j in k + 1:
			cuts.append(float(h[0]) - float(h[2]) * 0.5 + float(h[2]) * j / k)
	cuts.sort()
	for i in cuts.size() - 1:
		var s0: float = cuts[i]
		var s1: float = cuts[i + 1]
		if s1 - s0 < 0.02:
			continue
		var m := (s0 + s1) * 0.5
		var top := high
		if not whole:
			top = _top(high, m, seed_)
		top = roundf(top / 0.097) * 0.097
		var parts: Array = [[-0.6, top]]
		for h: Array in holes:
			var x := absf(m - float(h[0]))
			if x >= float(h[2]) * 0.5:
				continue
			var y1: float = float(h[1]) + float(h[3])
			if h[4]:
				var r := float(h[2]) * 0.5
				y1 = y1 - r + sqrt(maxf(0.0, r * r - x * x))
			var next: Array = []
			for p: Array in parts:
				if h[1] > p[0] + 0.01:
					next.append([p[0], minf(p[1], h[1])])
				if y1 < p[1] - 0.05:
					next.append([maxf(p[0], y1), p[1]])
			parts = next
		var pa := a + d * s0
		var pb := a + d * s1
		if parts.is_empty() or float(parts[0][0]) > 0.5:
			pass
		else:
			var pm := a + d * m
			if blocks.is_empty() or Vector2(blocks[-1][0], blocks[-1][1]).distance_to(pm) > 0.5:
				blocks.append([pm.x, pm.y, thick * 0.5 + 0.15])
		for p: Array in parts:
			var y0: float = p[0]
			var y1: float = p[1]
			if y1 - y0 < 0.02:
				continue
			st.set_color(Color(0.0, 0.0, plaster, 1.0))
			for e: float in [1.0, -1.0]:
				var o := no * thick * 0.5 * e
				Walls._quad(st, [Vector3(pa.x + o.x, Y + y0, pa.y + o.y), Vector3(pb.x + o.x, Y + y0, pb.y + o.y), Vector3(pb.x + o.x, Y + y1, pb.y + o.y), Vector3(pa.x + o.x, Y + y1, pa.y + o.y)], Vector3(no.x, 0, no.y) * e, [Vector2(s0 + seed_ * 0.37, y0), Vector2(s1 + seed_ * 0.37, y0), Vector2(s1 + seed_ * 0.37, y1), Vector2(s0 + seed_ * 0.37, y1)])
			var o := no * thick * 0.5
			for v: Array in [[y1, Vector3.UP], [y0, Vector3.DOWN]]:
				if v[1] == Vector3.DOWN and y0 < 0.0:
					continue
				Walls._quad(st, [Vector3(pa.x + o.x, Y + v[0], pa.y + o.y), Vector3(pb.x + o.x, Y + v[0], pb.y + o.y), Vector3(pb.x - o.x, Y + v[0], pb.y - o.y), Vector3(pa.x - o.x, Y + v[0], pa.y - o.y)], v[1], [Vector2(0, s0), Vector2(0, s1), Vector2(thick, s1), Vector2(thick, s0)])
			for e in 2:
				var q := pa if e == 0 else pb
				Walls._quad(st, [Vector3(q.x + o.x, Y + y0, q.y + o.y), Vector3(q.x - o.x, Y + y0, q.y - o.y), Vector3(q.x - o.x, Y + y1, q.y - o.y), Vector3(q.x + o.x, Y + y1, q.y + o.y)], Vector3(d.x, 0, d.y) * (-1.0 if e == 0 else 1.0), [Vector2(0, y0), Vector2(thick, y0), Vector2(thick, y1), Vector2(0, y1)])


## How high a wall still is, so far along
static func _top(high: float, s: float, seed_: int) -> float:
	var c := int(floorf(s / 1.5))
	return high * (0.80 + 0.20 * float(absi(hash([seed_, c / 3])) % 100) / 100.0) - 0.10 * float(absi(hash([seed_, c, 5])) % 9) - (1.3 if absi(hash([seed_, c, 9])) % 7 == 0 else 0.0)


## The clock tower: whole again, with a platform on top
func _square_tower(st: SurfaceTool, k: Kit) -> void:
	var c: Array = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for i in 4:
		var a: Vector2 = TOWER + c[i] * (HALF - 0.5)
		var b: Vector2 = TOWER + c[(i + 1) % 4] * (HALF - 0.5)
		var holes: Array = []
		for f in 2:
			holes.append([HALF - 0.5, 9.4 + f * 3.0 - 0.8 * f, 0.9, 1.7, true] if f == 0 else [HALF - 0.5, 4.9, 0.9, 1.7, true])
		_wall(st, a, b, 1.0, UP + 0.02, holes, 0.50, 60 + i, true)
	k.box(Vector3(TOWER.x, Y + UP - 0.16, TOWER.y), Vector3(HALF * 2.0 + 0.5, 0.24, HALF * 2.0 + 0.5), Color(0.62, 0.58, 0.50), Kit.BAKED, 0.03)          # the platform's floor
	_solid(Vector3(TOWER.x, Y + UP - 0.05, TOWER.y), Vector3(HALF * 2.0 + 0.5, 0.26, HALF * 2.0 + 0.5))
	var red := Color(0.46, 0.20, 0.14)
	for i in 4:
		var d: Vector2 = c[i]
		var side := Vector3(1, 0, 0) if i % 2 == 0 else Vector3(0, 0, 1)
		var out: Vector2 = [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)][i]
		var m := Vector3(TOWER.x + out.x * (HALF + 0.02), Y + UP + 0.08, TOWER.y + out.y * (HALF + 0.02))
		k.box(m, side.abs() * (HALF * 2.0 + 0.4) + Vector3(0.34, 0.70, 0.34) - side.abs() * 0.34, red, Kit.BAKED, 0.015)
		for j in 6:                                                    # battlements, as on the postcards
			k.box(m + side * (-HALF + 0.28 + j * (HALF * 2.0 - 0.56) / 5.0) + Vector3.UP * 0.70, side.abs() * 0.52 + Vector3(0.34, 0.62, 0.34), red.lightened(0.06 * float(j % 2)), Kit.BAKED, 0.015)
		var f := Vector3(TOWER.x + out.x * (HALF + 0.01), Y + 15.4, TOWER.y + out.y * (HALF + 0.01))          # where the clock's faces were: an empty ring on every side
		k.at_ = Transform3D(Basis(Quaternion(Vector3.UP, Vector3(out.x, 0, out.y))), f)
		k.turn(Vector3.ZERO, [[1.30, 0.0], [1.30, 0.10], [1.08, 0.10], [1.05, 0.03], [0.0001, 0.03, Color(0.20, 0.16, 0.14)]], Color(0.70, 0.65, 0.55), Kit.BAKED, 40)
		k.at_ = Transform3D()
	k.box(Vector3(TOWER.x + HALF + 0.02, Y, TOWER.y), Vector3(0.10, 2.35, 1.35), Color(0.24, 0.17, 0.11), Kit.WOOD, 0.02)          # the door, and the stone of 1567 beside it
	for j in 4:
		k.box(Vector3(TOWER.x + HALF + 0.08, Y + 0.25 + j * 0.60, TOWER.y), Vector3(0.03, 0.07, 1.25), Color(0.10, 0.10, 0.11), Kit.METAL, 0.005)
	k.box(Vector3(TOWER.x + HALF + 0.03, Y + 1.25, TOWER.y - 1.7), Vector3(0.10, 0.50, 0.90), Color(0.68, 0.62, 0.51), Kit.BAKED, 0.02)
	_word("1567", Vector3(TOWER.x + HALF + 0.09, Y + 1.50, TOWER.y - 1.7), PI * 0.5, 0.0042, Color(0.24, 0.20, 0.16))
	var body := StaticBody3D.new()                                     # what keeps you from falling
	body.collision_layer = RAIL
	body.collision_mask = 0
	for out: Vector2 in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]:
		var cs := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = Vector3(0.3 if out.x != 0.0 else HALF * 2.2, 3.4, 0.3 if out.y != 0.0 else HALF * 2.2)
		cs.shape = x
		cs.position = Vector3(TOWER.x + out.x * (HALF - 0.05), Y + UP + 1.7, TOWER.y + out.y * (HALF - 0.05))
		body.add_child(cs)
	add_child(body)
	for u in range(-5, 6, 2):
		for v in range(-5, 6, 2):
			blocks.append([TOWER.x + u * 0.85, TOWER.y + v * 0.85, 0.95])


func _round_tower(st: SurfaceTool) -> void:
	var o := Vector2(13.6, 13.9)
	const N := 32
	const R := 2.45
	st.set_color(Color(0.0, 0.0, 0.50, 1.0))
	var tops: Array = range(N).map(func(i: int) -> float: return roundf((10.6 - 0.5 * float(absi(hash([i / 3, 4])) % 5)) / 0.097) * 0.097)
	for i in N:
		var a := Vector2.from_angle(TAU * i / N)
		var b := Vector2.from_angle(TAU * (i + 1) / N)
		var m := Vector2.from_angle(TAU * (i + 0.5) / N)
		var y: float = tops[i]
		var p := func(d: Vector2, r: float, h: float) -> Vector3: return Vector3(o.x + d.x * r, Y + h, o.y + d.y * r)
		for e: Array in [[R, 1.0], [R - 0.7, -1.0]]:
			Walls._quad(st, [p.call(a, e[0], -0.6), p.call(b, e[0], -0.6), p.call(b, e[0], y), p.call(a, e[0], y)], Vector3(m.x, 0, m.y) * e[1], [Vector2(TAU * R * i / N, -0.6), Vector2(TAU * R * (i + 1) / N, -0.6), Vector2(TAU * R * (i + 1) / N, y), Vector2(TAU * R * i / N, y)])
		Walls._quad(st, [p.call(a, R, y), p.call(b, R, y), p.call(b, R - 0.7, y), p.call(a, R - 0.7, y)], Vector3.UP, [Vector2(0, i * 0.5), Vector2(0, i * 0.5 + 0.5), Vector2(0.7, i * 0.5 + 0.5), Vector2(0.7, i * 0.5)])
		for q: Array in [[a, posmod(i - 1, N)], [b, (i + 1) % N]]:
			if float(tops[q[1]]) < y:
				var d: Vector2 = q[0]
				Walls._quad(st, [p.call(d, R, tops[q[1]]), p.call(d, R - 0.7, tops[q[1]]), p.call(d, R - 0.7, y), p.call(d, R, y)], Vector3(q[0].x - m.x, 0, q[0].y - m.y).normalized(), [Vector2(0, tops[q[1]]), Vector2(0.7, tops[q[1]]), Vector2(0.7, y), Vector2(0, y)])
	blocks.append([o.x, o.y, 2.7])


func _solid(at_: Vector3, size: Vector3, turn := Basis()) -> void:
	_solids.append([Transform3D(turn, at_), size])


func _word(s: String, p: Vector3, turn: float, px: float, col: Color, far := 40.0) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.outline_size = 0
	l.modulate = col
	l.double_sided = false
	l.visibility_range_end = far
	add_child(l)
	l.position = p
	l.rotation.y = turn
	return l


# ------------------------------------------------------------------ what stands about
func _things() -> void:
	var k := Kit.new()
	var stone := Color(0.60, 0.56, 0.48)
	var wood := Color(0.42, 0.29, 0.18)
	var w := Vector3(WELL.x, Y, WELL.y)                                    # the well: two posts, a little roof, a bucket
	k.turn(w + Vector3(0, -0.2, 0), [[1.05, 0.0], [1.05, 1.0], [0.98, 1.06], [0.80, 1.06], [0.78, 0.3], [0.0001, 0.3, Color(0.05, 0.07, 0.09)]], stone, Kit.BAKED, 30)
	for e: float in [-0.92, 0.92]:
		k.box(w + Vector3(e, 0.6, 0), Vector3(0.12, 1.75, 0.12), wood, Kit.WOOD, 0.012)
	k.tube([w + Vector3(-0.98, 1.85, 0), w + Vector3(0.98, 1.85, 0)], 0.055, wood.lightened(0.1), Kit.WOOD, 12)
	k.tube([w + Vector3(0.1, 1.85, 0.05), w + Vector3(0.1, 1.28, 0.05)], 0.012, Color(0.66, 0.54, 0.34), Kit.CLOTH, 6)
	k.turn(w + Vector3(0.1, 0.98, 0.05), [[0.12, 0.0], [0.15, 0.26], [0.14, 0.26], [0.0001, 0.05]], wood.lightened(0.15), Kit.WOOD, 20)
	for e: float in [-1.0, 1.0]:
		k.at_ = Transform3D(Basis(Vector3.RIGHT, e * 0.72), w + Vector3(0, 2.52, e * 0.42))
		k.box(Vector3.ZERO, Vector3(2.4, 0.05, 1.15), Color(0.40, 0.19, 0.13), Kit.WOOD, 0.01)
		k.at_ = Transform3D()
	_solid(w + Vector3(0, 0.45, 0), Vector3(1.9, 1.3, 1.9))
	blocks.append([WELL.x, WELL.y, 1.2])
	for q: Array in [[Vector2(-4.6, 24.0), 0.0], [Vector2(9.6, 24.4), 0.2], [Vector2(-12.4, 2.6), 1.35]]:          # benches
		var o := Vector3(q[0].x, town.height(q[0].x, q[0].y), q[0].y)
		var turn := Basis(Vector3.UP, q[1])
		k.at_ = Transform3D(turn, o)
		for i in 3:
			k.box(Vector3(0, 0.44, -0.14 + i * 0.14), Vector3(1.7, 0.045, 0.125), wood.lightened(0.12), Kit.WOOD, 0.01)
		for e: float in [-0.65, 0.65]:
			k.box(Vector3(e, 0, 0), Vector3(0.10, 0.44, 0.38), stone.darkened(0.2), Kit.BAKED, 0.015)
		k.at_ = Transform3D()
		_solid(o + Vector3(0, 0.24, 0), Vector3(1.7, 0.5, 0.42), turn)
		blocks.append([q[0].x, q[0].y, 0.95])
	for i in 26:                                                              # bricks that have come down
		var h := absi(hash([i, 77]))
		var at: Vector2 = [Vector2(24.8, -9.8), Vector2(-13.8, -19.0), Vector2(17.4, 11.2), Vector2(-31.6, 6.0)][i % 4]
		var a := h % 628 / 100.0
		var p := at + Vector2.from_angle(a) * (0.2 + 0.9 * float(h % 71) / 71.0)
		k.at_ = Transform3D(Basis.from_euler(Vector3(0.3 * sin(i), a, 0.25 * cos(i * 2.0))), Vector3(p.x, Y - 0.02 + 0.07 * float(h % 3), p.y))
		k.box(Vector3.ZERO, Vector3(0.28, 0.09, 0.14), Color(0.50, 0.23, 0.15).darkened(0.08 * float(h % 4)), Kit.BAKED, 0.012)
	k.at_ = Transform3D()
	# Pan Wincenty's wooden clock on its stand
	var c := Vector3(CLOCK.x, town.height(CLOCK.x, CLOCK.y), CLOCK.y)
	var turn := Basis(Vector3.UP, 0.5)
	k.at_ = Transform3D(turn, c)
	for e: float in [-0.62, 0.62]:
		k.box(Vector3(e, 0, 0), Vector3(0.09, 1.7, 0.09), wood, Kit.WOOD, 0.01)
		k.box(Vector3(e, 0, 0), Vector3(0.10, 0.09, 0.75), wood, Kit.WOOD, 0.01)
	k.at_ = Transform3D(turn * Basis(Vector3.RIGHT, PI * 0.5), c + Vector3(0, 1.45, 0))
	k.turn(Vector3(0, -0.04, 0), [[0.76, 0.0], [0.78, 0.04], [0.76, 0.09], [0.70, 0.09], [0.0001, 0.085, Color(0.95, 0.92, 0.82)]], Color(0.50, 0.31, 0.17), Kit.WOOD, 44)
	k.at_ = Transform3D(turn, c + Vector3(0, 1.45, 0))
	for i in 12:
		var d := Vector3(sin(TAU * i / 12.0), cos(TAU * i / 12.0), 0)
		k.ball(d * 0.60 + Vector3(0, 0, 0.055), Vector3(0.030, 0.030, 0.010) * (1.4 if i % 3 == 0 else 1.0), Color(0.16, 0.13, 0.12), Kit.PAINT, 10)
	k.tube([Vector3(0, 0, 0.075), Vector3(0.24, 0.20, 0.075)], [0.030, 0.012], Color(0.70, 0.12, 0.10), Kit.PAINT, 10)
	k.tube([Vector3(0, 0, 0.095), Vector3(-0.30, 0.42, 0.095)], [0.022, 0.009], Color(0.12, 0.16, 0.34), Kit.PAINT, 10)
	k.ball(Vector3(0, 0, 0.09), Vector3(0.05, 0.05, 0.03), Color(0.84, 0.66, 0.28), Kit.METAL, 14)
	k.at_ = Transform3D()
	_solid(c + Vector3(0, 1.1, 0), Vector3(1.6, 2.2, 0.35), turn)
	blocks.append([CLOCK.x, CLOCK.y, 1.0])
	k.put(self)
	_board(Vector2(3.8, 40.0), "ZAMEK W TWORKOWIE\n1567 · 1874 · 1931")
	_board(Vector2(-286.0, -40.0), "STAW TRZECIOK")
	var l := _word("WIEŻA  ↑", Vector3(TOWER.x + HALF + 0.12, Y + 2.75, TOWER.y), PI * 0.5, 0.0042, Color(0.98, 0.93, 0.80))
	l.outline_size = 10
	l.outline_modulate = Color(0.10, 0.07, 0.05)


func _board(p: Vector2, s: String) -> void:
	var o := Vector3(p.x, town.height(p.x, p.y), p.y)
	var k := Kit.new()
	var wood := Color(0.36, 0.25, 0.16)
	for e: float in [-0.75, 0.75]:
		k.box(o + Vector3(e, -0.3, 0), Vector3(0.10, 2.1, 0.10), wood, Kit.WOOD, 0.012)
	k.box(o + Vector3(0, 0.95, 0), Vector3(1.7, 0.75, 0.05), wood.lightened(0.15), Kit.WOOD, 0.012)
	k.put(self)
	var l := _word(s, o + Vector3(0, 1.33, 0.035), 0.0, 0.0021, Color(0.97, 0.92, 0.78), 30.0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_solid(o + Vector3(0, 0.9, 0), Vector3(1.7, 1.8, 0.14))
	blocks.append([p.x - 0.5, p.y, 0.6])
	blocks.append([p.x + 0.5, p.y, 0.6])


## The church of Peter and Paul, from the baroque: a nave, a tower with a dome by the street
func _church() -> void:
	var o := Vector3(-107.0, town.height(-107.0, 364.0), 364.0)
	var turn := Basis(Vector3.UP, 0.21)
	var k := Kit.new()
	k.at_ = Transform3D(turn, o)
	var wall := Color(0.93, 0.84, 0.62)
	var white := Color(0.95, 0.94, 0.90)
	k.box(Vector3(-3.0, -0.8, 0), Vector3(25.0, 10.0, 11.0), wall, Kit.PAINT, 0.04)
	k.box(Vector3(-18.0, -0.8, 0), Vector3(6.0, 8.6, 7.6), wall, Kit.PAINT, 0.04)
	k.box(Vector3(13.0, -0.8, 0), Vector3(7.0, 20.0, 7.0), wall, Kit.PAINT, 0.04)
	for y: float in [8.9, 19.0]:
		k.box(Vector3(13.0, y, 0), Vector3(7.5, 0.35, 7.5), white, Kit.PAINT, 0.04)
	k.box(Vector3(-3.0, 8.9, 0), Vector3(25.4, 0.35, 11.4), white, Kit.PAINT, 0.04)
	for e: float in [-1.0, 1.0]:
		for i in 6:                                                        # pilasters, windows between them
			k.box(Vector3(-15.0 + i * 4.8, -0.3, e * 5.53), Vector3(0.55, 9.2, 0.12), white, Kit.PAINT, 0.02)
			if i < 5:
				k.box(Vector3(-12.6 + i * 4.8, 2.6, e * 5.54), Vector3(1.5, 3.6, 0.10), white, Kit.PAINT, 0.02)
				k.box(Vector3(-12.6 + i * 4.8, 2.75, e * 5.60), Vector3(1.2, 3.3, 0.06), Color(0.24, 0.32, 0.40), Kit.GLAZE, 0.02)
		k.at_ = Transform3D(turn, o) * Transform3D(Basis(Vector3.RIGHT, e * 0.80), Vector3(-3.0, 12.15, e * 2.95))          # the roof
		k.box(Vector3.ZERO, Vector3(26.2, 0.20, 8.6), Color(0.55, 0.24, 0.17), Kit.BAKED, 0.03)
		k.at_ = Transform3D(turn, o)
		for i in 30:                                                       # its gables
			var f := i / 30.0
			k.box(Vector3(-3.0 + e * 12.4, 9.1 + 6.0 * f, 0), Vector3(0.24, 0.21, 11.2 * (1.0 - f)), wall, Kit.PAINT, 0.01)
		k.box(Vector3(13.0, 12.0, e * 3.53), Vector3(1.5, 3.0, 0.10), Color(0.22, 0.17, 0.13), Kit.WOOD, 0.02)          # where the bells are
	k.box(Vector3(16.52, 12.0, 0), Vector3(0.10, 3.0, 1.5), Color(0.22, 0.17, 0.13), Kit.WOOD, 0.02)
	k.box(Vector3(16.54, -0.1, 0), Vector3(0.14, 3.4, 2.1), Color(0.34, 0.21, 0.12), Kit.WOOD, 0.03)
	k.box(Vector3(16.50, -0.1, 0), Vector3(0.10, 3.9, 2.7), white, Kit.PAINT, 0.03)
	k.turn(Vector3(13.0, 19.3, 0), [[3.5, 0.0], [3.6, 0.3], [3.1, 1.6], [2.0, 2.7], [1.1, 3.2], [1.0, 4.2], [1.35, 4.5], [1.2, 5.4], [0.35, 6.3], [0.08, 7.4], [0.0001, 7.6]], Color(0.30, 0.46, 0.38), Kit.METAL, 24)
	k.box(Vector3(13.0, 26.7, 0), Vector3(0.10, 1.5, 0.10), Color(0.84, 0.66, 0.28), Kit.METAL, 0.01)
	k.box(Vector3(13.0, 27.5, 0), Vector3(0.10, 0.10, 0.85), Color(0.84, 0.66, 0.28), Kit.METAL, 0.01)
	k.at_ = Transform3D(turn, o) * Transform3D(Basis(), Vector3(-18.0, 7.8, 0))
	k.turn(Vector3.ZERO, [[4.9, 0.0], [0.0001, 4.2]], Color(0.55, 0.24, 0.17), Kit.BAKED, 4)
	k.at_ = Transform3D()
	k.put(self)
	for q: Array in [[Vector3(-3.0, 4.0, 0), Vector3(25.0, 10.0, 11.0)], [Vector3(-18.0, 4.0, 0), Vector3(6.0, 10.0, 7.6)], [Vector3(13.0, 8.0, 0), Vector3(7.0, 20.0, 7.0)]]:
		_solid(o + turn * (q[0] as Vector3), q[1], turn)
		for u in range(int(-q[1].x * 0.5), int(q[1].x * 0.5) + 1, 2):
			for v in range(int(-q[1].z * 0.5), int(q[1].z * 0.5) + 1, 2):
				var p: Vector3 = o + turn * ((q[0] as Vector3) + Vector3(u, 0, v))
				blocks.append([p.x, p.z, 1.3])


func _cottage(q: Array, i: int) -> void:
	var o := Vector3(q[0], town.height(q[0], q[1]), q[1])
	var turn := Basis(Vector3.UP, deg_to_rad(q[2]))
	var wx: float = q[3]
	var wz: float = q[4]
	var k := Kit.new()
	k.at_ = Transform3D(turn, o)
	var wall: Color = [Color(0.94, 0.90, 0.80), Color(0.90, 0.80, 0.62), Color(0.84, 0.86, 0.82), Color(0.92, 0.84, 0.74), Color(0.62, 0.34, 0.26)][i % 5]
	var roof: Color = [Color(0.50, 0.21, 0.15), Color(0.40, 0.17, 0.13), Color(0.34, 0.33, 0.34)][i % 3]
	k.box(Vector3(0, -0.8, 0), Vector3(wx + 0.2, 1.3, wz + 0.2), Color(0.52, 0.49, 0.45), Kit.BAKED, 0.03)
	k.box(Vector3(0, 0.5, 0), Vector3(wx, 3.0, wz), wall, Kit.PAINT if i % 5 != 4 else Kit.BAKED, 0.03)
	for e: float in [-1.0, 1.0]:
		for j in 3:
			if e > 0.0 and j == 1:
				k.box(Vector3(wx * 0.5 + 0.03, 0.1, 0), Vector3(0.08, 2.35, 1.1), [Color(0.26, 0.36, 0.24), Color(0.44, 0.20, 0.14), Color(0.20, 0.30, 0.46)][i % 3], Kit.WOOD, 0.02)
				continue
			k.box(Vector3(e * (wx * 0.5 + 0.02), 1.30, (j - 1) * wz * 0.31), Vector3(0.06, 1.35, 1.25), Color(0.95, 0.94, 0.92), Kit.PAINT, 0.01)
			for s: float in [-0.29, 0.29]:
				k.box(Vector3(e * (wx * 0.5 + 0.05), 1.38, (j - 1) * wz * 0.31 + s), Vector3(0.03, 1.19, 0.50), Color(0.20, 0.27, 0.33), Kit.GLAZE, 0.005)
			k.box(Vector3(e * (wx * 0.5 + 0.14), 1.12, (j - 1) * wz * 0.31), Vector3(0.22, 0.16, 1.2), Color(0.48, 0.30, 0.18), Kit.WOOD, 0.01)          # flowers on the sill
			for f in 5:
				k.ball(Vector3(e * (wx * 0.5 + 0.14), 1.34, (j - 1) * wz * 0.31 - 0.48 + f * 0.24), Vector3(0.10, 0.09, 0.11), Color(0.82, 0.16, 0.18) if (f + i) % 2 == 0 else Color(0.28, 0.46, 0.20), Kit.SOFT, 8)
		k.at_ = Transform3D(turn, o) * Transform3D(Basis(Vector3.BACK, -e * 0.82), Vector3(e * wx * 0.265, 3.5 + wx * 0.285, 0))
		k.box(Vector3.ZERO, Vector3(wx * 0.80, 0.16, wz + 0.9), roof, Kit.BAKED, 0.03)
		k.at_ = Transform3D(turn, o)
		for j in 26:
			var f := j / 26.0
			k.box(Vector3(0, 3.5 + wx * 0.52 * f, e * (wz * 0.5 - 0.1)), Vector3(wx * (1.0 - f) - 0.1, wx * 0.021, 0.18), wall, Kit.PAINT if i % 5 != 4 else Kit.BAKED, 0.01)
		k.box(Vector3(0, 4.1, e * (wz * 0.5 + 0.01)), Vector3(0.9, 1.1, 0.06), Color(0.95, 0.94, 0.92), Kit.PAINT, 0.01)
		k.box(Vector3(0, 4.2, e * (wz * 0.5 + 0.04)), Vector3(0.7, 0.9, 0.03), Color(0.20, 0.27, 0.33), Kit.GLAZE, 0.005)
	k.box(Vector3(wx * 0.12, 3.5 + wx * 0.30, wz * 0.22), Vector3(0.6, wx * 0.36, 0.6), Color(0.52, 0.26, 0.19), Kit.BAKED, 0.02)
	k.at_ = Transform3D()
	k.put(self)
	_solid(o + Vector3(0, 2.0, 0), Vector3(wx, 5.0, wz), turn)
	for u in range(int(-wx * 0.5), int(wx * 0.5) + 1, 2):
		for v in range(int(-wz * 0.5), int(wz * 0.5) + 1, 2):
			var p: Vector3 = o + turn * Vector3(u, 0, v)
			blocks.append([p.x, p.z, 1.3])


# ------------------------------------------------------------------ up the tower
func up(p: Vector3) -> bool:
	return absf(p.x - TOWER.x) < HALF + 0.6 and absf(p.z - TOWER.y) < HALF + 0.6 and p.y > Y + UP - 2.0


func offer(p: Vector3) -> Array:
	if up(p):
		return ["castle:down", "Climb down", "Zejdź na dół"]
	if Vector2(p.x, p.z).distance_to(DOOR) < 2.0:
		return ["castle:up", "Climb the tower", "Wejdź na wieżę"]
	return []


func use(what: String) -> void:
	var w: CharacterBody3D = town.walker
	town.life.alight()
	w.collision_mask |= RAIL
	Sfx.near("step_wood")
	if what == "up":
		w.place(Vector3(TOWER.x, Y + UP + 0.25, TOWER.y), -PI * 0.75)
		if not town.life.told.has("tworkow_tower"):
			town.life.told["tworkow_tower"] = true
			town.hud.tell("In 1931 the fire could be seen from sixty kilometres away. And from here you see the ponds, the park and the church!", "Pożar w 1931 roku było widać z odległości sześćdziesięciu kilometrów. A stąd widać stawy, park i kościół!")
	else:
		w.place(Vector3(DOOR.x, town.floor_at(DOOR.x, DOOR.y) + 0.1, DOOR.y), -PI * 0.5)


func floor_in(_x: float, _z: float) -> float:
	return -999.0


func season(_s: String) -> void:
	pass


# ------------------------------------------------------------------ talk
func talk(who: String) -> void:
	var h: CanvasLayer = town.hud
	var s := int(town.life.stars.get(who, 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	if who == "wincenty":
		h.ask(["Pan Wincenty's clock", "Zegar pana Wincentego"], ["The tower had a clock with four faces once. The fire took it. So I've made this one, out of wood. It only goes if somebody sets it! Can you tell the time?", "Na wieży był kiedyś zegar z czterema tarczami. Zabrał go pożar. Zrobiłem więc ten, z drewna. Chodzi tylko wtedy, kiedy ktoś go nastawi! Znasz się na zegarze?"], [
			[mark.call(1) + "Full hours and quarters", mark.call(1) + "Pełne godziny i kwadranse", h.how.bind("clock", game.bind("clock", 1))], [mark.call(2) + "Half past: \"wpół do\"", mark.call(2) + "Wpół do której?", h.how.bind("clock", game.bind("clock", 2))],
			[mark.call(3) + "To the minute", mark.call(3) + "Co do minuty", h.how.bind("clock", game.bind("clock", 3))]])
		return
	if task > 0:
		h.ask(["Hide-and-seek", "Zabawa w chowanego"], ["She's still hiding! Shall we stop?", "Ona wciąż się chowa! Kończymy?"], [["No, I'll find her!", "Nie, znajdę ją!", func() -> void: pass], ["Yes, stop", "Tak, kończymy", stop]])
		return
	h.ask(["The White Lady", "Biała Dama"], ["People used to be afraid of her: when she came, something bad happened. I think she only wanted to warn us. Do you know what she likes best? Hide-and-seek! Take this candle. When she's near, its flame turns blue.", "Dawniej ludzie się jej bali: gdy się zjawiała, działo się coś złego. A ja myślę, że ona chciała nas tylko ostrzec. Wiesz, co lubi najbardziej? Zabawę w chowanego! Weź tę świecę. Kiedy Dama jest blisko, płomień robi się niebieski."], [
		[mark.call(1) + "Find her three times", mark.call(1) + "Znajdź ją trzy razy", h.how.bind("dama", start.bind(1))], [mark.call(2) + "Four times: the flame doesn't point", mark.call(2) + "Cztery razy: płomień nie pokazuje drogi", h.how.bind("dama", start.bind(2))],
		[mark.call(3) + "Five times, and she won't keep still", mark.call(3) + "Pięć razy, a ona zmienia kryjówki", h.how.bind("dama", start.bind(3))]])


func game(which: String, level := 1) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % which.trim_suffix(".gd").trim_suffix("_game")).new()
	g.level = level
	town.life.alight()
	town.hud.play(g)


# ------------------------------------------------------------------ hide-and-seek, on your own feet
func start(n: int) -> void:
	stop()
	town.life.alight()
	if up(town.walker.global_position):
		use("down")
	task = n
	got = 0
	clock = SECS[n]
	_was.clear()
	town.life.mood = 1246.0                                                  # dusk, for as long as it lasts
	town.life.paint_sky()
	if lady == null:
		_make_lady()
	_make_candle()
	_hide_her()
	Sfx.near("lull", -4.0)
	town.hud.tell("She's hiding! Watch the flame.", "Schowała się! Obserwuj płomień.")


func stop() -> void:
	if task == 0:
		return
	task = 0
	_show_t = -1.0
	here_ = -1
	town.life.mood = -1.0
	town.life.paint_sky()
	if lady:
		lady.visible = false
	if candle:
		candle.queue_free()
		candle = null


func status() -> String:
	if task == 0:
		return ""
	return Words.two("The White Lady: %d of %d" % [got, NEED[task]], "Biała Dama: %d z %d" % [got, NEED[task]]) + "     %d:%02d" % [int(clock) / 60, int(clock) % 60]


func _spot(i: int) -> Vector3:
	var p: Vector2 = HIDES[i][0]
	return Vector3(p.x, town.height(p.x, p.y) + float(HIDES[i][1]), p.y)


func _hide_her() -> void:
	var w: Vector3 = town.walker.global_position
	var free: Array = range(HIDES.size()).filter(func(i: int) -> bool: return not i in _was and i != here_ and _spot(i).distance_to(w) > 11.0)
	if task == 1:                                                            # (close by, to begin with)
		free.sort_custom(func(a: int, b: int) -> bool: return _spot(a).distance_to(w) < _spot(b).distance_to(w))
		free = free.slice(0, 4)
	here_ = free[randi() % free.size()]
	_was.append(here_)
	lady.visible = true
	lady.global_position = _spot(here_)
	_show_t = -1.0
	_look_t = 0.0
	_move = 34.0
	_hum = 1.2


func _make_lady() -> void:
	lady = Node3D.new()
	add_child(lady)
	var f := Folk.new()
	f.painted = true
	f.setup("today_w", 26)
	f.hold("")
	Costume.wear(f, "silesia", true)
	lady.add_child(f)
	f.state = "talk"
	_hands = f
	for q: Node3D in f._leg:                                                  # (she floats)
		q.visible = false
	var k := Kit.new()                                                        # her veil: from her hair down her back, open before her face
	k.turn(Vector3(0, 0.20, 0.150), [[0.44, 0.0], [0.36, 0.50], [0.27, 1.02], [0.205, 1.28], [0.165, 1.42], [0.130, 1.515], [0.070, 1.575], [0.0001, 1.59]], Color.WHITE, Kit.CLOTH, 34, Vector2(1.0, 0.62), 0.02)
	k.turn(Vector3(0, 0.10, 0.0), [[0.43, 0.0], [0.38, 0.25], [0.33, 0.50], [0.26, 0.75]], Color.WHITE, Kit.CLOTH, 34, Vector2(1.0, 0.92), 0.03)          # and her skirt, long
	k.put(lady)
	_veil = ShaderMaterial.new()
	_veil.shader = Made.shader("lady")
	for q: Node in lady.find_children("*", "MeshInstance3D", true, false):
		(q as MeshInstance3D).material_override = _veil
		(q as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(q as MeshInstance3D).layers = 4                                       # (her own glow is for the walls round her, not for herself)
	k = Kit.new()                                                            # and a smile, so that nobody has to be afraid
	var ink := Color(0.16, 0.24, 0.52)
	for e: float in [-1.0, 1.0]:
		k.tube(range(7).map(func(i: int) -> Vector3: return Vector3(e * 0.036 + cos(PI * i / 6.0) * 0.017, 0.118 + sin(PI * i / 6.0) * 0.011, -0.1000 + absf(cos(PI * i / 6.0)) * 0.002)), 0.0030, ink, Kit.GLOW, 6)
		k.ball(Vector3(e * 0.052, 0.082, -0.0850), Vector3(0.014, 0.009, 0.006), Color(0.86, 0.62, 0.80), Kit.GLOW, 10)
	k.tube(range(9).map(func(i: int) -> Vector3: return Vector3(cos(PI + PI * i / 8.0) * 0.026, 0.060 + sin(PI + PI * i / 8.0) * 0.013, -0.1060 + absf(cos(PI * i / 8.0)) * 0.006)), 0.0032, ink, Kit.GLOW, 6)
	k.put(f._head)
	var l := OmniLight3D.new()
	l.light_color = Color(0.66, 0.82, 1.0)
	l.light_energy = 1.1
	l.light_cull_mask &= ~4
	l.omni_range = 5.0
	l.position = Vector3(0, 1.3, 0)
	lady.add_child(l)
	lady.visible = false


func _make_candle() -> void:
	candle = Node3D.new()
	town.walker.cam.add_child(candle)
	candle.position = Vector3(0.25, -0.31, -0.66)
	candle.scale = Vector3.ONE * 0.8
	var k := Kit.new()
	k.turn(Vector3.ZERO, [[0.055, 0.0], [0.060, 0.010], [0.022, 0.016], [0.022, 0.034], [0.0001, 0.034]], Color(0.76, 0.60, 0.28), Kit.METAL, 20)
	k.turn(Vector3(0, 0.03, 0), [[0.015, 0.0], [0.015, 0.11], [0.010, 0.115], [0.0001, 0.112]], Color(0.95, 0.92, 0.82), Kit.SOFT, 14)
	k.tube([Vector3(0, 0.14, 0), Vector3(0, 0.155, 0)], 0.0018, Color(0.05, 0.05, 0.05), Kit.CLOTH, 5)
	k.put(candle)
	_flame = Node3D.new()
	candle.add_child(_flame)
	_flame.position = Vector3(0, 0.152, 0)
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.0115
	s.height = 0.062
	s.radial_segments = 12
	s.rings = 8
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.72, 0.28)
	s.material = mat
	m.mesh = s
	m.name = "Fire"
	m.position = Vector3(0, 0.026, 0)
	_flame.add_child(m)
	_light = OmniLight3D.new()
	_light.omni_range = 9.0
	_light.light_energy = 1.3
	_light.position = Vector3(-0.15, 0.45, -0.55)
	candle.add_child(_light)


## How near she is, 0 to 1: that's how blue the flame is
func near_() -> float:
	return 0.0 if here_ < 0 else 1.0 - smoothstep(5.0, 32.0, lady.global_position.distance_to(town.walker.global_position))


func _seek(dt: float) -> void:
	var w: CharacterBody3D = town.walker
	var you: Vector3 = w.global_position
	if Vector2(you.x, you.z).length() > 95.0:                                    # (gone off, or on the bus)
		stop()
		town.hud.tell("The candle's gone out: you walked too far from the castle.", "Świeca zgasła: za daleko od zamku.")
		return
	clock -= dt
	var to: Vector3 = lady.global_position + Vector3.UP * 1.2 - w.cam.global_position
	var far: float = to.length()
	lady.rotation.y = lerp_angle(lady.rotation.y, atan2(-to.x, -to.z) + PI, dt * 3.0)
	_hands.state = "talk"
	if _show_t >= 0.0:                                                          # found: she whirls round, up and away
		_show_t += dt
		lady.rotation.y += dt * 7.0
		lady.global_position = _spot(here_) + Vector3(0, 0.25 + maxf(0.0, _show_t - 1.6) ** 2 * 1.6, 0)
		_veil.set_shader_parameter("k", 1.5 - maxf(0.0, _show_t - 2.0) * 1.2)
		if _show_t > 3.4:
			if got >= NEED[task]:
				_won()
			else:
				_hide_her()
		return
	lady.global_position = _spot(here_) + Vector3(0, 0.12 + 0.06 * sin(_t * 1.7), 0)
	var n := near_()
	_veil.set_shader_parameter("k", 0.55 + 0.45 * sin(_t * 1.3) * 0.4 + 0.3 * n)
	var blue := Color(1.0, 0.66, 0.30).lerp(Color(0.25, 0.55, 1.0), n)
	_light.light_color = blue
	_light.light_energy = 1.0 + 0.15 * sin(_t * 11.0) + 0.08 * sin(_t * 27.0)
	(_flame.get_node("Fire") as MeshInstance3D).mesh.material.albedo_color = Color(1.0, 0.56, 0.12).lerp(Color(0.10, 0.36, 1.0), n)
	var lean := Vector3.UP
	if task == 1:                                                               # it leans towards her
		var d: Vector3 = w.cam.global_basis.inverse() * Vector3(to.x, 0, to.z).normalized()
		lean = (Vector3.UP + d * 0.9).normalized()
	lean = (lean + Vector3(sin(_t * 5.0), 0, cos(_t * 6.3)) * 0.07).normalized()
	_flame.quaternion = _flame.quaternion.slerp(Quaternion(Vector3.UP, lean), minf(1.0, dt * 5.0))
	_hum -= dt
	if _hum <= 0.0:
		_hum = 5.0 - 2.4 * n
		Sfx.at("lull", lady.global_position + Vector3.UP * 1.4)
	if task == 3:
		_move -= dt
		if _move <= 0.0 and far > 9.0:                                           # (nobody's close: somewhere else, then)
			_was.pop_back()
			Sfx.at("giggle", lady.global_position + Vector3.UP * 1.4)
			_hide_her()
			town.hud.tell("Hush! She's somewhere else now.", "Cicho! Zmieniła kryjówkę.")
			return
	var seen: Variant = far < 3.2
	if not seen and far < 11.0 and (-w.cam.global_basis.z).dot(to / far) > 0.955:
		var q := PhysicsRayQueryParameters3D.create(w.cam.global_position, lady.global_position + Vector3.UP * 1.3, 1, [w.get_rid()])
		seen = get_world_3d().direct_space_state.intersect_ray(q).is_empty()
	_look_t = _look_t + dt if seen else 0.0
	if _look_t > 0.35:
		got += 1
		_show_t = 0.0
		clock = maxf(clock, 6.0)
		Sfx.at("giggle", lady.global_position + Vector3.UP * 1.4)
		town.hud.say(Words.two("The White Lady", "Biała Dama"), SAYS[(got - 1 + (town.life.day + task) * 2) % SAYS.size()] if got > 1 or task > 1 else SAYS[0])
		return
	if clock <= 0.0:
		var g := got
		var need_: int = NEED[task]
		stop()
		town.life.won("klementyna", int(town.life.stars.get("klementyna", 0)), 2)
		town.hud.card(["The candle's burnt down", "Świeca się wypaliła"], ["You found her %d times. She's still sitting in her corner and giggling. Next time stand still now and then, and listen!" % g, "Do tej pory udało się ją znaleźć: %d z %d. A ona wciąż siedzi w swoim kącie i chichocze. Następnym razem przystań czasem i posłuchaj!" % [g, need_]])


func _won() -> void:
	var n := task
	stop()
	var life: Node = town.life
	var pay: int = life.won("klementyna", maxi(int(life.stars.get("klementyna", 0)), n), [0, 6, 9, 12][n])
	Sfx.near("clap")
	town.hud.card(["Found her!", "Znaleziona!"], [["\"You weren't afraid of me! On Christmas Eve in 1930 I went through all the rooms and wanted to say: mind the fire! But everybody ran away.\"  + %d zł" % pay, "„Ty się mnie nie boisz! W Wigilię 1930 roku chodziłam po wszystkich komnatach i chciałam powiedzieć: uważajcie na ogień! A wszyscy uciekali”.  + %d zł" % pay],
		["\"Two weeks after that Christmas Eve the castle burned, and people saw it sixty kilometres away. Now only the owl and I live here. And you come and play with me!\"  + %d zł" % pay, "„Dwa tygodnie po tamtej Wigilii zamek spłonął. Łunę było widać z sześćdziesięciu kilometrów. Teraz mieszkamy tu tylko we dwie: sowa i ja. A ty przychodzisz się ze mną bawić!”  + %d zł" % pay],
		["\"Nobody's ever found me in so many hiding places! If you ever feel that you should warn somebody, do it, even if they laugh. And come again. I've got time.\"  + %d zł" % pay, "„Jeszcze nikt nie znalazł mnie w tylu kryjówkach! Jeśli kiedyś poczujesz, że trzeba kogoś ostrzec, zrób to, nawet gdy się śmieją. I wracaj tu. Ja mam czas”.  + %d zł" % pay]][n - 1])


func _process(dt: float) -> void:
	_t += dt
	if task > 0:
		_seek(minf(dt, 0.05))
