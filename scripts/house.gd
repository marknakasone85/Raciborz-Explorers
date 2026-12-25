extends "res://scripts/hall.gd"
## Simple houses to go into (asked: "simple houses to go into"): one or two plain rooms in houses that are really there; what's inside is made up. HOUSES: the door in the map's wall, along which it runs, the room behind it (x along the front, z out of the door).
##   school: a classroom with a piano (letters_game, piano_game); strzecha: the culture house's hall (town_quiz_game); bees: Pan Stach's (bees_game)

const HOUSES := {
	"school": {"d": Vector2(-114.2, 77.75), "al": Vector2(-0.959, -0.283), "room": Rect2(-4.9, -10.6, 9.8, 10.2), "high": 3.9, "ground": 11.05, "wall": Color(0.88, 0.86, 0.72), "floor": Color(0.62, 0.44, 0.27), "name": ["The school", "Szkoła"], "sign": "SZKOŁA"},
	"strzecha": {"d": Vector2(-656.1, -489.35), "al": Vector2(0.7802, 0.6255), "room": Rect2(-6.4, -8.9, 12.8, 8.5), "high": 5.0, "ground": 11.70, "wall": Color(0.80, 0.70, 0.56), "floor": Color(0.46, 0.29, 0.17), "name": ["The Strzecha", "Strzecha"], "sign": "STRZECHA"},
	"bees": {"d": Vector2(-70.9, 773.45), "al": Vector2(0.7601, 0.6498), "room": Rect2(-4.2, -7.6, 8.4, 7.2), "high": 2.9, "ground": 7.75, "wall": Color(0.93, 0.86, 0.66), "floor": Color(0.66, 0.48, 0.29), "name": ["The beekeeper's", "U pszczelarza"], "sign": "MIÓD"},
}
var id_ := ""


static func holes() -> Array:
	return HOUSES.values().map(func(h: Dictionary) -> Array: return [h["d"], h["al"], 1.7, 2.7])


static func prepare(t: Node3D) -> void:
	for h: Dictionary in HOUSES.values():
		var d: Vector2 = h["d"]
		var al: Vector2 = h["al"]
		var r: Rect2 = h["room"]
		for j in range(int((d.y - 20.0 + t.half) / t.cell), int((d.y + 20.0 + t.half) / t.cell)):
			for i in range(int((d.x - 20.0 + t.half) / t.cell), int((d.x + 20.0 + t.half) / t.cell)):
				var p := Vector2(i * t.cell - t.half, j * t.cell - t.half) - d
				var q := Vector2(p.dot(al), p.dot(Vector2(-al.y, al.x)))
				var k: int = j * t.n + i
				var far := q.distance_to(q.clamp(Vector2(r.position.x - 0.5, r.position.y - 0.5), Vector2(r.end.x + 0.5, 1.8)))
				if far < 4.0:
					t.hgt[k] = lerpf(float(h["ground"]) - 0.10, t.hgt[k], smoothstep(0.0, 4.0, far))


func build() -> void:
	var h: Dictionary = HOUSES[id_]
	kind = "house_" + id_
	F = h["ground"]
	position = Vector3(h["d"].x, F, h["d"].y)
	rotation.y = -atan2(h["al"].y, h["al"].x)
	room = h["room"]
	high = h["high"]
	door = Vector2(0, -0.1)
	_shell(h)
	call("_" + id_)
	close_up()


func _shell(h: Dictionary) -> void:
	var k := Kit.new()
	var c: Color = h["wall"]
	var x0 := room.position.x
	var x1 := room.end.x
	var z0 := room.position.y
	var z1 := room.end.y
	var w := x1 - x0
	var mx := (x0 + x1) * 0.5
	var mz := (z0 + z1) * 0.5
	k.box(Vector3(mx, -0.30, mz), Vector3(w + 0.4, 0.29, z1 - z0 + 0.4), Color(0.3, 0.25, 0.2), Kit.PAINT, 0.01)
	block(Vector3(mx, -0.15, mz), Vector3(w + 0.6, 0.30, z1 - z0 + 0.6))
	var n := int(w / 0.22)
	for i in n:                                                        # floorboards
		k.box(Vector3(x0 + (i + 0.5) * w / n, -0.012, mz), Vector3(w / n - 0.006, 0.018, z1 - z0), (h["floor"] as Color).darkened(0.05 * float(absi(hash([i, id_])) % 4)), Kit.WOOD, 0.003)
	for q: Array in [[Vector3(mx, 0, z0 - 0.10), Vector3(w + 0.4, high, 0.20)], [Vector3(x0 - 0.10, 0, mz), Vector3(0.20, high, z1 - z0)], [Vector3(x1 + 0.10, 0, mz), Vector3(0.20, high, z1 - z0)], [Vector3((x0 - 0.85) * 0.5, 0, z1 + 0.09), Vector3(-0.85 - x0, high, 0.18)], [Vector3((x1 + 0.85) * 0.5, 0, z1 + 0.09), Vector3(x1 - 0.85, high, 0.18)], [Vector3(0, 2.7, z1 + 0.09), Vector3(1.7, high - 2.7, 0.18)]]:
		wall(k, q[0], q[1], c)
	k.box(Vector3(mx, high, mz), Vector3(w + 0.4, 0.15, z1 - z0 + 0.4), Color(0.93, 0.91, 0.86), Kit.PAINT, 0.01)
	block(Vector3(mx, high + 0.1, mz), Vector3(w + 0.4, 0.2, z1 - z0 + 0.4))
	for q: Array in [[Vector3(mx, 0, z0 + 0.012), Vector3(w, 0.12, 0.02)], [Vector3(x0 + 0.012, 0, mz), Vector3(0.02, 0.12, z1 - z0)], [Vector3(x1 - 0.012, 0, mz), Vector3(0.02, 0.12, z1 - z0)]]:
		k.box(q[0], q[1], Color(0.95, 0.94, 0.90), Kit.PAINT, 0.004)
	for s: float in [-1.0, 1.0]:                                        # the doorway, both leaves open outwards against the wall; a lamp and the name
		k.box(Vector3(s * 0.90, -0.1, -0.12), Vector3(0.10, 2.8, 0.62), Color(0.50, 0.36, 0.24), Kit.WOOD, 0.01)
		block(Vector3(s * 0.90, 1.3, -0.12), Vector3(0.10, 2.8, 0.62))
		k.box(Vector3(s * 1.30, 0.02, 0.10), Vector3(0.76, 2.55, 0.05), Color(0.44, 0.26, 0.15), Kit.WOOD, 0.01)
		for y: float in [0.25, 1.35]:
			k.box(Vector3(s * 1.30, y, 0.13), Vector3(0.52, 0.90, 0.02), Color(0.50, 0.31, 0.18), Kit.WOOD, 0.012)
	k.box(Vector3(0, 2.62, 0.16), Vector3(2.6, 0.46, 0.06), Color(0.16, 0.25, 0.36), Kit.PAINT, 0.02)
	k.put(self)
	text(h["sign"], Vector3(0, 2.85, 0.20), 0.0, 0.0055, Color(0.97, 0.90, 0.70))
	for x: float in [-0.5, 0.5]:
		lamp(Vector3(mx + x * w * 0.52, high - 0.5, mz), 1.15, 8.5)


## Round the desks and the rows of chairs
func inner(from: Vector3, to: Vector3) -> Array:
	var a := _local(from)
	var b := _local(to)
	var by: Array = {"school": [Vector2(-2.3, -3.4), Vector2(-2.3, -8.6)], "strzecha": [Vector2(-1.53, -2.4), Vector2(-1.53, -5.7)], "bees": []}[id_]
	var line := -5.5 if id_ == "school" else -4.2
	if by.is_empty() or (a.z < line) == (b.z < line):
		return [from, to]
	if a.z < line:
		by.reverse()
	return [from] + by.map(func(q: Vector2) -> Vector3: return at(q.x, from.y - F, q.y)) + [to]


func _seat(k: Kit, p: Vector3, turn: float, c: Color) -> void:
	k.at_ = Transform3D(Basis(Vector3.UP, turn), p)
	for x: float in [-0.17, 0.17]:
		for z: float in [-0.17, 0.17]:
			k.box(Vector3(x, 0, z), Vector3(0.035, 0.44, 0.035), Color(0.25, 0.26, 0.28), Kit.METAL, 0.004)
	k.box(Vector3(0, 0.44, 0), Vector3(0.40, 0.03, 0.38), c, Kit.WOOD, 0.010)
	k.box(Vector3(0, 0.66, 0.19), Vector3(0.40, 0.20, 0.022), c, Kit.WOOD, 0.010)
	for x: float in [-0.17, 0.17]:
		k.box(Vector3(x, 0.44, 0.185), Vector3(0.03, 0.40, 0.02), Color(0.25, 0.26, 0.28), Kit.METAL, 0.004)
	k.at_ = Transform3D()


func _school() -> void:
	var k := Kit.new()
	looks = {"look_abc": [Vector2(3.9, -7.0), ["The alphabet", "Alfabet"], ["A Ą B C Ć D E Ę F G H I J K L Ł M N Ń O Ó P R S Ś T U W Y Z Ź Ż. Thirty-two letters! No Q, no V and no X, except in foreign words.", "A Ą B C Ć D E Ę F G H I J K L Ł M N Ń O Ó P R S Ś T U W Y Z Ź Ż. Trzydzieści dwie litery! Q, V i X są tylko w obcych słowach."]],
		"look_map": [Vector2(-3.9, -7.6), ["The map of Poland", "Mapa Polski"], ["Poland, with the sea at the top and the mountains at the bottom. Racibórz is down on the left, by the Oder, close to the Czech border.", "Polska: u góry morze, na dole góry. Racibórz leży na dole po lewej, nad Odrą, blisko granicy z Czechami."]]}
	k.box(Vector3(0.6, 1.05, -10.55), Vector3(4.4, 1.35, 0.04), Color(0.14, 0.30, 0.24), Kit.PAINT, 0.01)          # the blackboard
	for q: Array in [[Vector3(0.6, 1.00, -10.53), Vector3(4.56, 0.06, 0.09)], [Vector3(0.6, 2.40, -10.53), Vector3(4.56, 0.06, 0.06)], [Vector3(-1.65, 1.0, -10.53), Vector3(0.06, 1.46, 0.06)], [Vector3(2.85, 1.0, -10.53), Vector3(0.06, 1.46, 0.06)]]:
		k.box(q[0], q[1], Color(0.60, 0.42, 0.25), Kit.WOOD, 0.008)
	for i in 3:
		for j in 2:                                                       # desks for two, their chairs
			var p := Vector3(-0.5 + i * 2.0, 0, -7.0 + j * 1.9)
			k.box(p + Vector3(0, 0.70, 0), Vector3(1.25, 0.035, 0.52), Color(0.80, 0.64, 0.42), Kit.WOOD, 0.010)
			for x: float in [-0.56, 0.56]:
				k.box(p + Vector3(x, 0, 0), Vector3(0.05, 0.70, 0.44), Color(0.22, 0.36, 0.52), Kit.METAL, 0.008)
			for x: float in [-0.30, 0.30]:
				_seat(k, p + Vector3(x, 0, 0.55), 0.0, Color(0.80, 0.64, 0.42))
			k.box(p + Vector3(-0.3, 0.737, 0), Vector3(0.21, 0.014, 0.28), [Color(0.80, 0.22, 0.20), Color(0.20, 0.42, 0.68), Color(0.28, 0.56, 0.30)][(i + j) % 3], Kit.PAINT, 0.003)
			block(p + Vector3(0, 0.45, 0.2), Vector3(1.3, 0.9, 1.0))
	var o := Vector3(-3.95, 0, -3.6)                                      # the piano, against the left wall
	k.box(o + Vector3(-0.30, 0, 0), Vector3(0.36, 1.22, 1.46), Color(0.16, 0.09, 0.06), Kit.GLAZE, 0.012)
	k.box(o + Vector3(0.04, 0.60, 0), Vector3(0.42, 0.13, 1.44), Color(0.16, 0.09, 0.06), Kit.GLAZE, 0.012)
	k.box(o + Vector3(0.10, 0.735, 0), Vector3(0.17, 0.018, 1.26), Color(0.96, 0.95, 0.90), Kit.GLAZE, 0.003)
	for i in 36:
		if i % 7 in [0, 1, 3, 4, 5]:
			k.box(o + Vector3(0.055, 0.750, -0.60 + i * 0.035), Vector3(0.10, 0.012, 0.015), Color(0.05, 0.05, 0.05), Kit.GLAZE, 0.002)
	for z: float in [-0.66, 0.66]:
		k.box(o + Vector3(0.18, 0, z), Vector3(0.07, 0.60, 0.07), Color(0.16, 0.09, 0.06), Kit.GLAZE, 0.008)
	k.box(o + Vector3(-0.10, 0.90, 0), Vector3(0.02, 0.28, 0.42), Color(0.96, 0.94, 0.88), Kit.PAINT, 0.002)
	k.box(o + Vector3(0.62, 0.44, 0), Vector3(0.34, 0.07, 0.60), Color(0.42, 0.12, 0.12), Kit.CLOTH, 0.02)
	for z: float in [-0.24, 0.24]:
		k.box(o + Vector3(0.62, 0, z), Vector3(0.28, 0.44, 0.04), Color(0.16, 0.09, 0.06), Kit.WOOD, 0.006)
	block(o + Vector3(0.0, 0.6, 0), Vector3(1.0, 1.3, 1.5))
	k.box(Vector3(4.86, 1.30, -7.0), Vector3(0.02, 1.0, 3.2), Color(0.96, 0.94, 0.86), Kit.PAINT, 0.004)          # letters and a map on the walls
	k.box(Vector3(-4.86, 1.20, -7.6), Vector3(0.02, 1.35, 1.5), Color(0.72, 0.84, 0.90), Kit.PAINT, 0.004)
	for q: Array in [[0.0, 0.62, 0.95, 0.80, Color(0.72, 0.80, 0.50)], [0.10, 0.42, 0.75, 0.42, Color(0.80, 0.78, 0.50)], [-0.05, 0.22, 0.60, 0.30, Color(0.76, 0.62, 0.42)]]:
		k.ball(Vector3(-4.845, 1.20 + float(q[1]) + 0.05, -7.6 + float(q[0])), Vector3(0.012, float(q[3]) * 0.5, float(q[2]) * 0.5), q[4], Kit.PAINT, 22)
	k.ball(Vector3(-4.83, 1.48, -7.44), Vector3(0.014, 0.035, 0.035), Color(0.85, 0.12, 0.14), Kit.GLAZE, 12)
	k.put(self)
	text("jabłko   gołąb   żaba   źrebak", Vector3(0.6, 1.95, -10.52), 0.0, 0.0034, Color(0.95, 0.96, 0.92))
	text("dzień dobry!", Vector3(0.6, 1.45, -10.52), 0.0, 0.0040, Color(0.98, 0.90, 0.60))
	text("A Ą B C Ć D E Ę F G H\nI J K L Ł M N Ń O Ó P\nR S Ś T U W Y Z Ź Ż", Vector3(4.84, 1.80, -7.0), -PI * 0.5, 0.0030, Color(0.16, 0.24, 0.40))


func _strzecha() -> void:
	var k := Kit.new()
	looks = {"look_stage": [Vector2(-4.6, -6.2), ["The stage", "Scena"], ["People sang and acted here in Polish when it wasn't easy to. Go on: take a bow!", "Śpiewano tu i grano po polsku wtedy, gdy nie było to łatwe. No dalej: ukłoń się!"]]}
	k.box(Vector3(0, 0, -7.7), Vector3(12.6, 0.42, 2.3), Color(0.50, 0.33, 0.20), Kit.WOOD, 0.015)                  # the stage, one step up to it
	block(Vector3(0, 0.21, -7.7), Vector3(12.6, 0.42, 2.3))
	k.box(Vector3(-4.6, 0, -6.40), Vector3(1.6, 0.21, 0.36), Color(0.56, 0.38, 0.24), Kit.WOOD, 0.010)
	block(Vector3(-4.6, 0.105, -6.40), Vector3(1.6, 0.21, 0.36))
	for i in 46:                                                          # curtains
		var x := -6.25 + i * 0.278
		if absf(x) > 3.9 or i % 1 == 0 and absf(x) > 3.9:
			k.tube([Vector3(x, 0.42, -6.72 - 0.06 * float(i % 2)), Vector3(x, 4.5, -6.72 - 0.06 * float(i % 2))], 0.12, Color(0.60, 0.10, 0.13).darkened(0.10 * float(i % 2)), Kit.CLOTH, 9)
		k.ball(Vector3(x, 4.42, -6.66), Vector3(0.17, 0.42, 0.10), Color(0.62, 0.11, 0.14).darkened(0.08 * float(i % 2)), Kit.CLOTH, 12)
	k.box(Vector3(0, 0.42, -8.82), Vector3(12.4, 3.9, 0.04), Color(0.56, 0.72, 0.80), Kit.PAINT, 0.004)                # painted scenery: fields and a thatched house
	k.ball(Vector3(-2.6, 0.60, -8.78), Vector3(3.4, 0.9, 0.02), Color(0.50, 0.66, 0.34), Kit.PAINT, 26)
	k.ball(Vector3(2.8, 0.55, -8.77), Vector3(3.6, 0.7, 0.02), Color(0.78, 0.70, 0.36), Kit.PAINT, 26)
	k.box(Vector3(2.4, 0.85, -8.76), Vector3(1.5, 0.75, 0.02), Color(0.95, 0.93, 0.87), Kit.PAINT, 0.004)
	k.ball(Vector3(2.4, 1.66, -8.755), Vector3(1.05, 0.34, 0.02), Color(0.78, 0.62, 0.34), Kit.PAINT, 20)
	k.box(Vector3(2.4, 0.85, -8.745), Vector3(0.26, 0.52, 0.02), Color(0.44, 0.26, 0.15), Kit.PAINT, 0.004)
	for i in 3:                                                           # the quiz: three desks with a bell and a number
		var p := Vector3(-0.4 + i * 1.5, 0.42, -7.5)
		k.box(p, Vector3(1.0, 0.92, 0.46), [Color(0.76, 0.18, 0.18), Color(0.18, 0.40, 0.66), Color(0.90, 0.68, 0.18)][i], Kit.PAINT, 0.02)
		k.turn(p + Vector3(0.25, 0.92, 0), [[0.05, 0.0], [0.045, 0.03], [0.02, 0.05], [0.0001, 0.055]], Color(0.92, 0.76, 0.34), Kit.METAL, 16)
		block(p + Vector3(0, 0.46, 0), Vector3(1.0, 0.92, 0.46))
	for j in 3:                                                           # chairs for the audience, a way through in the middle
		for i in 8:
			var x := -4.9 + i * 0.62 + (1.4 if i > 3 else 0.0) + (0.0 if i < 4 else 0.0)
			_seat(k, Vector3(x + 0.5, 0, -4.7 + j * 1.0), 0.0, Color(0.52, 0.14, 0.16))
		block(Vector3(-3.47, 0.4, -4.7 + j * 1.0), Vector3(2.4, 0.9, 0.5))
		block(Vector3(0.41, 0.4, -4.7 + j * 1.0), Vector3(2.4, 0.9, 0.5))
	k.put(self)
	text("WIECZÓR QUIZOWY", Vector3(0.6, 3.55, -8.74), 0.0, 0.0095, Color(0.62, 0.08, 0.12))
	for i in 3:
		text(str(i + 1), Vector3(-0.4 + i * 1.5, 0.90, -7.26), 0.0, 0.006, Color.WHITE)
	lamp(Vector3(0, 3.8, -7.4), 1.6, 7.0, Color(1.0, 0.86, 0.66))


func _bees() -> void:
	var k := Kit.new()
	looks = {"look_hive": [Vector2(2.6, -6.4), ["The glass hive", "Szklany ul"], ["A hive with glass walls. In summer up to fifty thousand bees live in one like it, and one single queen. In winter they sit close together and shiver to keep warm.", "Ul ze szklanymi ścianami. Latem żyje w takim nawet pięćdziesiąt tysięcy pszczół i jedna królowa. Zimą siedzą blisko siebie i drżą, żeby się ogrzać."]],
		"look_honey": [Vector2(-3.3, -3.2), ["A shelf of honey", "Półka z miodem"], ["Pale honey is from acacia and rapeseed, golden from linden, dark from the forest and buckwheat. For one jar the bees fly round the Earth: all their trips together.", "Jasny miód jest z akacji i rzepaku, złoty z lipy, ciemny z lasu i gryki. Na jeden słoik pszczoły latają tyle, ile wynosi droga dookoła Ziemi: wszystkie razem."]]}
	for y: float in [0.45, 0.95, 1.45, 1.95]:                             # honey on the left wall
		k.box(Vector3(-4.02, y, -3.4), Vector3(0.32, 0.03, 2.6), Color(0.60, 0.42, 0.24), Kit.WOOD, 0.006)
		for i in 9:
			var p := Vector3(-4.02, y + 0.03, -4.55 + i * 0.285)
			var c: Color = [Color(0.96, 0.82, 0.40), Color(0.94, 0.66, 0.16), Color(0.52, 0.28, 0.08), Color(0.90, 0.74, 0.30)][(i + int(y * 10.0)) % 4]
			k.turn(p, [[0.055, 0.0], [0.065, 0.02], [0.065, 0.15], [0.050, 0.17], [0.0001, 0.17]], c, Kit.GLAZE, 16)
			k.turn(p + Vector3(0, 0.17, 0), [[0.056, 0.0], [0.056, 0.022], [0.0001, 0.024]], Color(0.90, 0.88, 0.82), Kit.METAL, 16)
	block(Vector3(-4.0, 1.0, -3.4), Vector3(0.4, 2.1, 2.7))
	var o := Vector3(2.6, 0, -7.25)                                        # the glass hive
	k.box(o, Vector3(1.1, 0.75, 0.45), Color(0.62, 0.44, 0.26), Kit.WOOD, 0.012)
	k.box(o + Vector3(0, 0.75, 0), Vector3(1.0, 0.05, 0.34), Color(0.52, 0.36, 0.20), Kit.WOOD, 0.008)
	k.box(o + Vector3(0, 1.55, 0), Vector3(1.1, 0.10, 0.45), Color(0.52, 0.36, 0.20), Kit.WOOD, 0.012)
	k.box(o + Vector3(0, 0.80, 0), Vector3(0.90, 0.74, 0.06), Color(0.86, 0.60, 0.18), Kit.CLOTH, 0.01)
	for i in 60:
		k.ball(o + Vector3(-0.40 + 0.8 * fposmod(i * 0.618, 1.0), 0.84 + 0.66 * fposmod(i * 0.377, 1.0), 0.045), Vector3(0.016, 0.011, 0.010), [Color(0.80, 0.52, 0.10), Color(0.20, 0.13, 0.06)][i % 2], Kit.CLOTH, 7)
	block(o + Vector3(0, 0.8, 0), Vector3(1.1, 1.6, 0.5))
	k.box(Vector3(-0.9, 0.72, -5.2), Vector3(1.7, 0.05, 0.9), Color(0.66, 0.48, 0.29), Kit.WOOD, 0.012)               # his table: a frame, a smoker, a veil hat
	for x: float in [-1.6, -0.2]:
		for z: float in [-5.5, -4.9]:
			k.box(Vector3(x, 0, z), Vector3(0.07, 0.72, 0.07), Color(0.60, 0.42, 0.25), Kit.WOOD, 0.006)
	block(Vector3(-0.9, 0.4, -5.2), Vector3(1.75, 0.8, 0.95))
	k.box(Vector3(-1.3, 0.77, -5.2), Vector3(0.50, 0.03, 0.34), Color(0.90, 0.68, 0.22), Kit.CLOTH, 0.006)
	k.turn(Vector3(-0.7, 0.77, -5.35), [[0.07, 0.0], [0.075, 0.16], [0.05, 0.22], [0.02, 0.28], [0.0001, 0.28]], Color(0.70, 0.72, 0.75), Kit.METAL, 18)
	k.turn(Vector3(-0.35, 0.77, -5.10), [[0.24, 0.0], [0.24, 0.012], [0.11, 0.02], [0.10, 0.12], [0.0001, 0.13]], Color(0.92, 0.86, 0.66), Kit.CLOTH, 24)
	_seat(k, Vector3(-0.9, 0, -4.3), 0.0, Color(0.66, 0.48, 0.29))
	for i in 2:                                                            # two hives waiting to be painted
		var p := Vector3(3.4, 0, -4.2 + i * 1.3)
		k.box(p, Vector3(0.62, 0.62, 0.62), [Color(0.30, 0.52, 0.70), Color(0.92, 0.76, 0.28)][i], Kit.PAINT, 0.012)
		k.box(p + Vector3(0, 0.62, 0), Vector3(0.74, 0.07, 0.74), Color(0.80, 0.80, 0.78), Kit.METAL, 0.012)
		k.box(p + Vector3(-0.32, 0.12, 0), Vector3(0.03, 0.03, 0.34), Color(0.08, 0.06, 0.05), Kit.PAINT, 0.003)
		block(p + Vector3(0, 0.35, 0), Vector3(0.75, 0.7, 0.75))
	k.put(self)
	pane(o + Vector3(0, 1.17, 0.10), Vector3(0.92, 0.76, 0.012))


func talk(who_: String) -> void:
	var g: Array = {"alicja": ["letters", "letters_game", ["Polish letters", "Polskie litery"], ["Good that you're here! Polish has letters with tails, strokes and dots. Shall we make friends with them?", "Dobrze, że jesteś! Polski ma litery z ogonkami, kreskami i kropkami. Zaprzyjaźnimy się z nimi?"], [["Two to choose from", "Dwie do wyboru"], ["Three that sound alike", "Trzy podobne"], ["Letters shaken up", "Rozsypane litery"]]],
		"fryderyk": ["piano", "piano_game", ["At the piano", "Przy pianinie"], ["Sit down, the stool's still warm! I play, you play it after me. That's how everybody learned, long before there were notes.", "Siadaj, stołek jeszcze ciepły! Ja gram, ty powtarzasz. Tak uczyli się wszyscy, zanim wymyślono nuty."], [["Colours, one more each time", "Kolory, za każdym razem o jeden więcej"], ["The Kitten on the Fence", "Wlazł kotek na płotek"], ["Brother John", "Panie Janie"]]],
		"teofil": ["quiz", "town_quiz_game", ["Quiz night", "Wieczór quizowy"], ["Ladies and gentlemen, a new player! Five questions about our town and our country. The hall's full. Well, almost.", "Panie i panowie, nowa twarz przy stole! Pięć pytań o nasze miasto i nasz kraj. Sala pełna. No, prawie."], [["Three answers each", "Po trzy odpowiedzi"], ["Four answers each", "Po cztery odpowiedzi"], ["Four, and a clock", "Cztery i zegar"]]],
		"stach": ["bees", "bees_game", ["The bees' dance", "Taniec pszczół"], ["Shh. She's found flowers, and now she tells her sisters where: she dances it. Can you read it?", "Cii. Znalazła kwiaty i tańcem mówi siostrom, gdzie rosną. Umiesz to odczytać?"], [["The sun's straight ahead", "Słońce na wprost"], ["The sun moves", "Słońce wędruje"], ["Near or far?", "Blisko czy daleko?"]]]}[who_]
	var s := int(town.life.stars.get(who_, 0))
	var ways: Array = []
	for i in 3:
		var mark := "★  " if s > i else "☆  "
		ways.append([mark + g[4][i][0], mark + g[4][i][1], town.hud.how.bind(g[0], town.makers.start.bind(g[1], i + 1))])
	town.hud.ask(g[2], g[3], ways)
