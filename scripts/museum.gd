extends "res://scripts/hall.gd"
## The museum (/root/Town/Museum; asked), in the old church of the Holy Spirit in ul. Rzeźnicza, where it really is: the church of 1334 belonged to the nuns of St Dominic, and it's been the town's museum since 1927. The door is the real one, in the low
## part of the church, under its left window. Inside is made up, but for what it really has: the Egyptian lady of the 22nd dynasty, lying since 1983 in a room made like a tomb, and one of Europe's great collections of old dentists' tools.
## Pani Klara, who mends old things, has two puzzles: secret signs (signs_game.gd), a broken vase (vase_game.gd).

const D := Vector2(-197.34, -143.18)          # the door, in the wall
const AL := Vector2(0.8018, 0.5976)           # along the wall
const FLOOR := 11.32
const WALLS := "res://scripts/egypt_wall.gd"
var _flames: Array = []
var _t := 0.0


static func hole() -> Array:                         # for rooms.gd: where, along what, how wide, how high above the ground
	return [D, AL, 1.7, 2.9]


static func _of(p: Vector2) -> Vector2:              # its own directions: x along the front, z out of the door
	var q := p - D
	return Vector2(q.dot(AL), q.dot(Vector2(-AL.y, AL.x)))


static func prepare(t: Node3D) -> void:
	for j in range(int((D.y - 24.0 + t.half) / t.cell), int((D.y + 24.0 + t.half) / t.cell)):
		for i in range(int((D.x - 24.0 + t.half) / t.cell), int((D.x + 24.0 + t.half) / t.cell)):
			var q := _of(Vector2(i * t.cell - t.half, j * t.cell - t.half))
			var k: int = j * t.n + i
			var d := q.distance_to(q.clamp(Vector2(-18.0, -11.0), Vector2(2.4, 0.2)))
			if d < 4.0:
				t.hgt[k] = lerpf(FLOOR - 0.10, t.hgt[k], smoothstep(0.0, 4.0, d))


func build() -> void:
	kind = "museum"
	who = "klara"
	F = FLOOR
	position = Vector3(D.x, F, D.y)
	rotation.y = -atan2(AL.y, AL.x)
	room = Rect2(-17.0, -10.1, 18.6, 9.65)
	high = 6.6
	door = Vector2(0, -0.1)
	games = {"signs": [Vector2(-13.7, -8.6), "signs", "Secret signs", "Tajemne znaki"], "vase": [Vector2(-1.4, -8.3), "vase", "A broken vase", "Rozbita waza"]}
	looks = {
		"look_lady": [Vector2(-13.7, -5.2), ["The lady from Egypt", "Egipcjanka"], ["She lived in Egypt about 2,800 years ago. A baron from the Rothschild family brought her here in the 1860s, and he gave her to the school in Racibórz. Doctors have looked inside with X-rays. We speak softly here: she was a person, just like you.",
			"Żyła w Egipcie około 2800 lat temu. W latach sześćdziesiątych XIX wieku przywiózł ją baron z rodziny Rothschildów i podarował szkole w Raciborzu. Lekarze zajrzeli do środka promieniami Roentgena. Mówimy tu cicho: ona też była człowiekiem, tak jak ty."]],
		"look_chair": [Vector2(-8.6, -8.4), ["The old dentist's chair", "Stary fotel dentystyczny"], ["This museum has one of the greatest collections of old dentists' tools in Europe. This drill was turned by foot, like a sewing machine! Be glad you live today. And brush your teeth.",
			"To muzeum ma jedną z największych w Europie kolekcji dawnych narzędzi dentystycznych. Tę wiertarkę napędzało się nogą, jak maszynę do szycia! Dobrze, że żyjemy dzisiaj. I myj zęby."]],
		"look_nuns": [Vector2(-5.6, -8.4), ["The nuns' church", "Kościół sióstr"], ["This church is nearly 700 years old: it was blessed in 1334. Nuns lived beside it, and one of them was Ofka, a real duke's daughter. She gave up the castle for this.",
			"Ten kościół ma prawie 700 lat: poświęcono go w 1334 roku. Obok mieszkały siostry dominikanki. Jedną z nich była Ofka, prawdziwa córka księcia. Wolała klasztor niż zamek."]],
		"look_town": [Vector2(-4.5, -5.0), ["The town long ago", "Dawne miasto"], ["Racibórz as it might have looked six hundred years ago: a wall all round, a market square in the middle, and the castle across the river. Can you find the Rynek?",
			"Tak mógł wyglądać Racibórz sześćset lat temu: dookoła mury, w środku rynek, a zamek po drugiej stronie rzeki. Znajdziesz Rynek?"]],
		"look_knight": [Vector2(-8.6, -2.0), ["A knight's things", "Skarby rycerza"], ["A helmet, a sword and a shield. A sword like this weighed little more than a kilogram: knights had to fight with it all day long. (Made for the game: the real museum shows other things.)",
			"Hełm, miecz i tarcza. Taki miecz ważył niewiele ponad kilogram, bo rycerz musiał nim władać cały dzień. (To rekwizyty z gry, prawdziwe muzeum pokazuje inne rzeczy.)"]]}
	_shell()
	_tomb()
	_things()
	close_up()


func _shell() -> void:
	var k := Kit.new()
	var white := Color(0.74, 0.69, 0.60)
	var oak := Color(0.36, 0.23, 0.13)
	var x0 := room.position.x
	var x1 := room.end.x
	var z0 := room.position.y
	var z1 := room.end.y
	var w := x1 - x0
	var mx := (x0 + x1) * 0.5
	var mz := (z0 + z1) * 0.5
	k.box(Vector3(mx, -0.30, mz), Vector3(w + 0.4, 0.30, z1 - z0 + 0.4), Color(0.42, 0.36, 0.30), Kit.PAINT, 0.01)
	block(Vector3(mx, -0.15, mz), Vector3(w + 0.6, 0.30, z1 - z0 + 0.6))
	for i in 19:                                               # old brick tiles
		for j in 10:
			k.box(Vector3(x0 + 0.49 + i * 0.98, 0.0, z0 + 0.48 + j * 0.965), Vector3(0.965, 0.008, 0.95), Color(0.62, 0.36, 0.24).darkened(0.04 * float(absi(hash([i, j])) % 5)), Kit.BAKED, 0.004)
	wall(k, Vector3(mx, 0, z0 - 0.12), Vector3(w, high, 0.24), white)
	wall(k, Vector3(x0 - 0.12, 0, mz), Vector3(0.24, high, z1 - z0), white)
	wall(k, Vector3(x1 + 0.12, 0, mz), Vector3(0.24, high, z1 - z0), white)
	wall(k, Vector3((x0 - 0.85) * 0.5, 0, z1 + 0.10), Vector3(-0.85 - x0, high, 0.20), white)
	wall(k, Vector3((x1 + 0.85) * 0.5, 0, z1 + 0.10), Vector3(x1 - 0.85, high, 0.20), white)
	wall(k, Vector3(0, 2.9, z1 + 0.10), Vector3(1.7, high - 2.9, 0.20), white)
	k.box(Vector3(mx, high, mz), Vector3(w, 0.2, z1 - z0), Color(0.44, 0.30, 0.18), Kit.WOOD, 0.01)
	for i in 10:                                               # beams, on stone corbels
		var x := x0 + 0.9 + i * 1.86
		k.box(Vector3(x, high - 0.34, mz), Vector3(0.26, 0.34, z1 - z0), oak, Kit.WOOD, 0.02)
		for z: float in [z0 + 0.12, z1 - 0.12]:
			k.box(Vector3(x, high - 0.62, z), Vector3(0.34, 0.28, 0.24), Color(0.62, 0.58, 0.52), Kit.PAINT, 0.03)
	for x: float in [-14.6, -9.4, -4.2]:                       # pointed windows, high up in the south wall, and their light
		_window(k, Vector3(x, 2.7, z1 - 0.01), 0.55, 2.0, PI)
	# the doorway: brick, a pointed arch of stone, both leaves open
	var stone := Color(0.66, 0.60, 0.52)
	for s: float in [-1.0, 1.0]:
		k.box(Vector3(s * 0.90, -0.3, -0.10), Vector3(0.12, 3.2, 0.85), Color(0.46, 0.27, 0.20), Kit.BAKED, 0.01)
		block(Vector3(s * 0.90, 1.4, -0.10), Vector3(0.12, 3.2, 0.85))
		for i in 3:
			k.tube([Vector3(s * (0.92 + i * 0.13), -0.25, 0.10 + i * 0.09), Vector3(s * (0.92 + i * 0.13), 2.05, 0.10 + i * 0.09)], 0.075, stone.darkened(0.06 * i), Kit.PAINT, 10)
	for i in 3:
		var r := 0.92 + i * 0.13
		var pts: Array = []
		for j in 17:
			var a := lerpf(0.0, 1.0472, j / 8.0) if j <= 8 else lerpf(1.0472, 0.0, (j - 8) / 8.0)
			pts.append(Vector3((-r + 2.0 * r * (1.0 - cos(a)) if j <= 8 else r - 2.0 * r * (1.0 - cos(a))), 2.05 + 2.0 * r * sin(a) * 0.80, 0.10 + i * 0.09))
		k.tube(pts, 0.075, stone.darkened(0.06 * i), Kit.PAINT, 10)
	k.box(Vector3(0, 2.86, 0.06), Vector3(1.9, 0.75, 0.10), Color(0.40, 0.24, 0.18), Kit.BAKED, 0.01)
	for s: float in [-1.0, 1.0]:
		k.at_ = Transform3D(Basis(Vector3.UP, s * 1.42), Vector3(s * 0.82, 0, -0.55))
		k.box(Vector3(-s * 0.41, 0.03, 0), Vector3(0.80, 2.75, 0.06), oak, Kit.WOOD, 0.01)
		for y: float in [0.5, 1.4, 2.3]:
			k.box(Vector3(-s * 0.41, y, 0.035 * s), Vector3(0.74, 0.07, 0.02), Color(0.12, 0.12, 0.13), Kit.METAL, 0.005)
		k.at_ = Transform3D()
	k.box(Vector3(-1.78, 1.45, 0.13), Vector3(0.72, 0.48, 0.04), Color(0.97, 0.96, 0.92), Kit.PAINT, 0.01)
	k.put(self)
	text("MUZEUM\nW RACIBORZU", Vector3(-1.78, 1.69, 0.155), 0.0, 0.0016, Color(0.45, 0.10, 0.10))
	text("Dawny kościół św. Ducha, 1334", Vector3(-1.3, 3.9, z0 + 0.03), 0.0, 0.0034, Color(0.45, 0.28, 0.18))
	for q: Vector3 in [Vector3(-1.5, 4.7, -3.0), Vector3(-6.8, 4.7, -5.2), Vector3(-1.8, 4.7, -7.8)]:
		lamp(q, 1.05, 9.5)
	lamp(Vector3(-13.7, 3.0, -5.3), 1.3, 7.0, Color(1.0, 0.74, 0.44))


func _window(k: Kit, p: Vector3, half: float, h: float, turn: float) -> void:
	k.at_ = Transform3D(Basis(Vector3.UP, turn), p)
	for i in 5:
		for j in 7:
			var y := j * h / 7.0
			k.box(Vector3(-half + half * 0.2 + i * half * 0.4, y, 0.0), Vector3(half * 0.37, h / 7.0 - 0.025, 0.02), [Color(0.74, 0.86, 0.92), Color(0.86, 0.90, 0.78), Color(0.92, 0.84, 0.62), Color(0.70, 0.82, 0.80)][absi(hash([i, j])) % 4], Kit.GLOW, 0.002)
	for j in 6:                                                 # the point of the arch
		var f := (j + 0.5) / 6.0
		var w := half * 2.0 * (1.0 - f * f) * 0.95
		k.box(Vector3(0, h + j * 0.13, 0), Vector3(w, 0.115, 0.02), Color(0.80, 0.88, 0.90), Kit.GLOW, 0.002)
	k.at_ = Transform3D()


## Behind a wall of its own: painted walls, a sky of stars, the lady in her coffin under glass
func _tomb() -> void:
	var k := Kit.new()
	var sand := Color(0.80, 0.66, 0.44)
	var x := -10.6                                                # the wall between
	var x0 := room.position.x
	var z0 := room.position.y
	var z1 := room.end.y
	var top := 3.5
	for s: Array in [[z0, -6.5], [-4.1, z1]]:
		wall(k, Vector3(x, 0, (s[0] + s[1]) * 0.5), Vector3(0.45, top + 0.5, s[1] - s[0]), sand, Kit.PAINT)
	wall(k, Vector3(x, 2.5, -5.3), Vector3(0.45, top - 2.0, 2.4), sand, Kit.PAINT)
	k.box(Vector3(x + 0.06, 2.42, -5.3), Vector3(0.52, 0.16, 2.7), Color(0.18, 0.36, 0.56), Kit.PAINT, 0.01)
	for i in 9:
		k.box(Vector3(x + 0.30, 3.4, -9.6 + i * 1.09), Vector3(0.12, 0.45, 0.55), [Color(0.18, 0.36, 0.56), Color(0.66, 0.27, 0.17), Color(0.92, 0.76, 0.35)][i % 3], Kit.PAINT, 0.01)
	k.box(Vector3((x0 + x) * 0.5, top, (z0 + z1) * 0.5), Vector3(x - x0, 0.12, z1 - z0), Color(0.07, 0.11, 0.28), Kit.PAINT, 0.01)
	for i in 90:
		k.ball(Vector3(lerpf(x0 + 0.3, x - 0.4, fposmod(i * 0.618, 1.0)), top - 0.01, lerpf(z0 + 0.3, z1 - 0.3, fposmod(i * 0.377, 1.0))), Vector3(0.035, 0.008, 0.035), Color(1.0, 0.86, 0.42), Kit.GLOW, 6)
	k.box(Vector3((x0 + x) * 0.5 - 0.1, 0.005, (z0 + z1) * 0.5), Vector3(x - x0 - 0.4, 0.012, z1 - z0 - 0.1), Color(0.76, 0.62, 0.40), Kit.PAINT, 0.003)
	# the painted walls
	for q: Array in [[Vector3((x0 + x) * 0.5 - 0.1, top * 0.5, z0 + 0.03), 0.0, x - x0 - 0.3, 3], [Vector3((x0 + x) * 0.5 - 0.1, top * 0.5, z1 - 0.03), PI, x - x0 - 0.3, 7], [Vector3(x0 + 0.03, top * 0.5, (z0 + z1) * 0.5), PI * 0.5, z1 - z0, 12]]:
		var v := SubViewport.new()
		v.size = Vector2i(int(q[2] * 160.0), int(top * 160.0))
		v.disable_3d = true
		v.render_target_update_mode = SubViewport.UPDATE_ONCE
		var c: Control = load(WALLS).new()
		c.seed_ = q[3]
		c.size = v.size
		v.add_child(c)
		add_child(v)
		var m := StandardMaterial3D.new()
		m.albedo_texture = v.get_texture()
		m.roughness = 0.95
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		var mi := MeshInstance3D.new()
		var pm := QuadMesh.new()
		pm.size = Vector2(q[2], top)
		pm.material = m
		mi.mesh = pm
		mi.position = q[0]
		mi.rotation.y = q[1]
		mi.visibility_range_end = 40.0
		add_child(mi)
	# the lady: a painted coffin, open, the wrapped shape in it; glass over her
	var o := Vector3(-13.7, 0, -5.3)
	k.box(o, Vector3(1.5, 0.62, 3.0), Color(0.24, 0.17, 0.12), Kit.WOOD, 0.03)
	block(o + Vector3.UP * 0.8, Vector3(1.55, 1.6, 3.05))
	_coffin(k, Transform3D(Basis(), o + Vector3(0, 0.64, 0)), false)
	k.limb([o + Vector3(0, 0.88, -0.86), o + Vector3(0, 0.90, -0.62), o + Vector3(0, 0.93, -0.40), o + Vector3(0, 0.90, 0.10), o + Vector3(0, 0.87, 0.60), o + Vector3(0, 0.88, 0.84), o + Vector3(0, 0.96, 0.92)], [0.10, 0.12, 0.20, 0.18, 0.12, 0.09, 0.07], Color(0.76, 0.67, 0.50), Kit.CLOTH, 16)
	for i in 26:                                                # her bandages
		var z := -0.80 + i * 0.064
		var r := 0.125 + 0.085 * exp(-pow((z + 0.30) / 0.42, 2.0))
		k.tube([o + Vector3(-r, 0.90, z), o + Vector3(-r * 0.7, 0.90 + r * 0.76, z + 0.02), o + Vector3(0, 0.90 + r * 1.03, z + 0.03), o + Vector3(r * 0.7, 0.90 + r * 0.76, z + 0.045), o + Vector3(r, 0.90, z + 0.06)], 0.008, Color(0.66, 0.56, 0.40).lightened(0.08 * float(i % 3)), Kit.CLOTH, 5)
	for y: float in [0.64, 1.42]:
		for e: float in [-1.0, 1.0]:
			k.box(o + Vector3(e * 0.72, y, 0), Vector3(0.03, 0.03, 2.9), Color(0.80, 0.66, 0.30), Kit.METAL, 0.005)
			k.box(o + Vector3(0, y, e * 1.45), Vector3(1.46, 0.03, 0.03), Color(0.80, 0.66, 0.30), Kit.METAL, 0.005)
	_coffin(k, Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5 - 0.10), Vector3(-16.45, 1.12, -2.3)), true)          # its lid stands against the wall
	block(Vector3(-16.4, 1.0, -2.3), Vector3(0.8, 2.0, 0.9))
	for i in 4:                                                 # four jars with heads
		var p := Vector3(-16.4, 0.7, -8.9 + i * 0.52)
		k.turn(p, [[0.09, 0.0], [0.13, 0.10], [0.14, 0.26], [0.11, 0.34], [0.0001, 0.35]], Color(0.90, 0.84, 0.70), Kit.GLAZE, 18)
		k.ball(p + Vector3(0, 0.42, 0), Vector3(0.085, 0.095, 0.085), [Color(0.62, 0.38, 0.22), Color(0.36, 0.26, 0.20), Color(0.22, 0.22, 0.24), Color(0.74, 0.62, 0.36)][i], Kit.GLAZE, 14)
		if i > 0:
			for e: float in [-1.0, 1.0]:
				k.limb([p + Vector3(0.0, 0.48, e * 0.05), p + Vector3(0.0, 0.58, e * 0.06)], [0.026, 0.006], [Color(0.62, 0.38, 0.22), Color(0.36, 0.26, 0.20), Color(0.22, 0.22, 0.24), Color(0.74, 0.62, 0.36)][i], Kit.GLAZE, 7)
	k.box(Vector3(-16.4, 0, -8.1), Vector3(0.6, 0.7, 2.3), Color(0.66, 0.52, 0.32), Kit.PAINT, 0.02)
	block(Vector3(-16.4, 0.6, -8.1), Vector3(0.6, 1.2, 2.3))
	for z: float in [-9.2, -1.4]:                               # bowls of light
		k.turn(Vector3(-11.4, 0, z), [[0.20, 0.0], [0.18, 0.05], [0.05, 0.12], [0.045, 1.15], [0.22, 1.30], [0.24, 1.38], [0.21, 1.37], [0.0001, 1.29]], Color(0.66, 0.44, 0.18), Kit.METAL, 20)
		k.ball(Vector3(-11.4, 1.40, z), Vector3(0.13, 0.17, 0.13), Color(1.0, 0.66, 0.22), Kit.GLOW, 14)
		block(Vector3(-11.4, 0.7, z), Vector3(0.4, 1.4, 0.4))
	# the table with the papyrus
	k.box(Vector3(-13.7, 0, -9.55), Vector3(2.4, 0.86, 0.75), Color(0.40, 0.27, 0.16), Kit.WOOD, 0.02)
	block(Vector3(-13.7, 0.5, -9.55), Vector3(2.4, 1.0, 0.75))
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(-13.7, 0.95, -9.55))
	k.box(Vector3.ZERO, Vector3(1.5, 0.02, 0.62), Color(0.88, 0.76, 0.50), Kit.CLOTH, 0.004)
	for e: float in [-1.0, 1.0]:
		k.tube([Vector3(e * 0.76, 0.03, -0.33), Vector3(e * 0.76, 0.03, 0.33)], 0.035, Color(0.82, 0.68, 0.42), Kit.CLOTH, 12)
	for i in 4:
		for j in 9:
			if absi(hash([i, j])) % 5 != 0:
				k.box(Vector3(-0.60 + j * 0.15, 0.021, -0.21 + i * 0.14), Vector3(0.05 + 0.04 * float(absi(hash([j, i])) % 2), 0.003, 0.05), Color(0.26, 0.15, 0.08), Kit.PAINT, 0.001)
	k.at_ = Transform3D()
	k.put(self)
	pane(o + Vector3(0, 1.03, 0), Vector3(1.44, 0.78, 2.88))
	text("W DOMU OZYRYSA", Vector3(x + 0.33, 2.98, -5.3), PI * 0.5, 0.0046, Color(0.40, 0.18, 0.08))
	k = Kit.new()
	sign_(k, "TAJEMNE ZNAKI", Vector3(-12.1, 0, -8.7), 0.5)
	sign_(k, "EGIPCJANKA\nsprzed 2800 lat", Vector3(-12.55, 0, -3.5), 0.9)
	k.put(self)


func _coffin(k: Kit, t: Transform3D, lid: bool) -> void:
	k.at_ = t
	var blue := Color(0.14, 0.32, 0.52)
	var gold := Color(0.90, 0.68, 0.26)
	var ring: Array = [[-1.12, 0.20], [-0.98, 0.29], [-0.72, 0.29], [-0.58, 0.40], [-0.10, 0.37], [0.60, 0.25], [0.95, 0.22], [1.12, 0.26]]
	for i in ring.size() - 1:
		var a: Array = ring[i]
		var b: Array = ring[i + 1]
		var n := 4
		for j in n:
			var f := (j + 0.5) / n
			var z: float = lerpf(a[0], b[0], f)
			var w: float = lerpf(a[1], b[1], f)
			var col: Color = [gold, blue, Color(0.88, 0.82, 0.66), Color(0.68, 0.28, 0.17)][(i * n + j) % 4]
			if lid:
				k.turn(Vector3(0, 0, z), [[w, 0.0], [w * 0.92, 0.10], [w * 0.62, 0.17], [0.0001, 0.20]], col, Kit.GLAZE, 18, Vector2(1.0, 0.16))
				k.box(Vector3(0, 0.0, z), Vector3(w * 2.0, 0.10, (b[0] - a[0]) / n + 0.004), col, Kit.GLAZE, 0.01)
			else:
				k.box(Vector3(0, 0, z), Vector3(w * 2.0, 0.05, (b[0] - a[0]) / n + 0.004), Color(0.36, 0.22, 0.12), Kit.WOOD, 0.004)
				for e: float in [-1.0, 1.0]:
					k.box(Vector3(e * w, 0, z), Vector3(0.05, 0.36, (b[0] - a[0]) / n + 0.004), col, Kit.GLAZE, 0.004)
	if lid:                                                   # a painted face, a great collar
		k.ball(Vector3(0, 0.20, -0.86), Vector3(0.24, 0.13, 0.27), blue, Kit.GLAZE, 20)
		k.ball(Vector3(0, 0.27, -0.84), Vector3(0.145, 0.10, 0.185), Color(0.80, 0.56, 0.32), Kit.GLAZE, 20)
		for e: float in [-1.0, 1.0]:
			k.ball(Vector3(e * 0.055, 0.355, -0.875), Vector3(0.036, 0.010, 0.014), Color(0.97, 0.96, 0.92), Kit.GLAZE, 10)
			k.ball(Vector3(e * 0.055, 0.363, -0.875), Vector3(0.014, 0.008, 0.013), Color(0.05, 0.04, 0.04), Kit.GLAZE, 9)
			k.tube([Vector3(e * 0.02, 0.358, -0.90), Vector3(e * 0.06, 0.352, -0.915), Vector3(e * 0.10, 0.338, -0.90)], 0.006, Color(0.05, 0.04, 0.04), Kit.GLAZE, 5)
			k.limb([Vector3(e * 0.20, 0.20, -0.95), Vector3(e * 0.23, 0.22, -0.65), Vector3(e * 0.19, 0.20, -0.44)], [0.06, 0.07, 0.05], blue, Kit.GLAZE, 9)
		k.ball(Vector3(0, 0.37, -0.83), Vector3(0.018, 0.016, 0.035), Color(0.80, 0.56, 0.32), Kit.GLAZE, 9)
		k.ball(Vector3(0, 0.355, -0.765), Vector3(0.035, 0.008, 0.012), Color(0.62, 0.24, 0.18), Kit.GLAZE, 9)
	k.at_ = Transform3D()


## A glass case on a wooden foot
func _case(k: Kit, p: Vector3, size: Vector2, turn := 0.0) -> void:
	var s := size if turn == 0.0 else Vector2(size.y, size.x)
	k.box(p, Vector3(s.x, 0.78, s.y), Color(0.34, 0.22, 0.13), Kit.WOOD, 0.02)
	k.box(p + Vector3.UP * 0.78, Vector3(s.x - 0.04, 0.02, s.y - 0.04), Color(0.50, 0.12, 0.14), Kit.CLOTH, 0.005)
	for a: float in [-1.0, 1.0]:
		for b: float in [-1.0, 1.0]:
			k.box(p + Vector3(a * (s.x * 0.5 - 0.02), 0.78, b * (s.y * 0.5 - 0.02)), Vector3(0.03, 0.80, 0.03), Color(0.80, 0.66, 0.30), Kit.METAL, 0.004)
	k.box(p + Vector3.UP * 1.56, Vector3(s.x, 0.04, s.y), Color(0.34, 0.22, 0.13), Kit.WOOD, 0.008)
	pane(p + Vector3.UP * 1.18, Vector3(s.x - 0.06, 0.76, s.y - 0.06))
	block(p + Vector3.UP * 0.8, Vector3(s.x, 1.6, s.y))


func _things() -> void:
	var k := Kit.new()
	var steel := Color(0.72, 0.74, 0.77)
	var gold := Color(0.90, 0.70, 0.26)
	# the mending table: what's left of a vase, brushes, a lamp
	var t := Vector3(-1.4, 0, -9.45)
	k.box(t + Vector3(0, 0.84, 0), Vector3(2.6, 0.06, 0.95), Color(0.60, 0.42, 0.25), Kit.WOOD, 0.012)
	for a: float in [-1.2, 1.2]:
		for b: float in [-0.38, 0.38]:
			k.box(t + Vector3(a, 0, b), Vector3(0.09, 0.84, 0.09), Color(0.50, 0.34, 0.20), Kit.WOOD, 0.01)
	block(t + Vector3.UP * 0.5, Vector3(2.6, 1.0, 0.95))
	k.box(t + Vector3(0, 0.902, 0), Vector3(1.5, 0.008, 0.75), Color(0.92, 0.91, 0.86), Kit.CLOTH, 0.003)
	k.turn(t + Vector3(-0.35, 0.91, -0.05), [[0.09, 0.0], [0.10, 0.02], [0.06, 0.06], [0.16, 0.22], [0.19, 0.36], [0.185, 0.36], [0.05, 0.07], [0.0001, 0.06]], Color(0.82, 0.48, 0.28), Kit.BAKED, 28)
	k.turn(t + Vector3(-0.35, 1.12, -0.05), [[0.161, 0.0], [0.169, 0.03], [0.172, 0.05]], Color(0.20, 0.36, 0.54), Kit.BAKED, 28)
	for i in 9:
		k.at_ = Transform3D(Basis.from_euler(Vector3(0.1 * sin(i * 3.0), i * 1.3, 0.12 * cos(i * 2.0))), t + Vector3(0.12 + 0.17 * (i % 4), 0.915, -0.24 + 0.22 * (i / 4)))
		k.box(Vector3.ZERO, Vector3(0.10 + 0.02 * (i % 3), 0.014, 0.075), Color(0.82, 0.48, 0.28) if i % 3 != 0 else Color(0.20, 0.36, 0.54), Kit.BAKED, 0.004)
	k.at_ = Transform3D()
	k.turn(t + Vector3(1.05, 0.90, -0.25), [[0.10, 0.0], [0.09, 0.03], [0.015, 0.05]], Color(0.12, 0.30, 0.24), Kit.GLAZE, 18)
	k.tube([t + Vector3(1.05, 0.93, -0.25), t + Vector3(1.12, 1.35, -0.28), t + Vector3(0.75, 1.55, -0.16)], 0.014, steel, Kit.METAL, 8)
	k.turn(t + Vector3(0.72, 1.44, -0.15), [[0.12, 0.0], [0.05, 0.10], [0.0001, 0.12]], Color(0.12, 0.30, 0.24), Kit.GLAZE, 18)
	k.ball(t + Vector3(0.72, 1.44, -0.15), Vector3.ONE * 0.045, Color(1.0, 0.92, 0.70), Kit.GLOW, 10)
	k.turn(t + Vector3(-1.05, 0.90, -0.2), [[0.05, 0.0], [0.055, 0.12], [0.05, 0.12], [0.0001, 0.02]], Color(0.90, 0.89, 0.84), Kit.GLAZE, 16)
	for i in 4:
		k.tube([t + Vector3(-1.05 + 0.02 * sin(i * 2.0), 0.95, -0.2 + 0.02 * cos(i * 2.0)), t + Vector3(-1.05 + 0.06 * sin(i * 2.0), 1.16, -0.2 + 0.05 * cos(i * 2.0))], 0.006, Color(0.72, 0.50, 0.28), Kit.WOOD, 6)
	sign_(k, "ROZBITA WAZA", Vector3(0.35, 0, -8.6), 0.0)
	# the dentist's chair, with the drill you turn by foot
	var c := Vector3(-8.6, 0, -9.3)
	var red := Color(0.52, 0.12, 0.13)
	k.turn(c, [[0.34, 0.0], [0.30, 0.05], [0.09, 0.10], [0.08, 0.46], [0.16, 0.50]], Color(0.16, 0.17, 0.18), Kit.METAL, 22)
	k.cushion(c + Vector3(0, 0.56, 0.05), Vector3(0.52, 0.14, 0.54), red)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.28), c + Vector3(0, 0.62, -0.26))
	k.cushion(Vector3(0, 0.36, 0), Vector3(0.48, 0.72, 0.13), red)
	k.cushion(Vector3(0, 0.84, 0.02), Vector3(0.24, 0.15, 0.10), red)
	k.at_ = Transform3D()
	for e: float in [-1.0, 1.0]:
		k.tube([c + Vector3(e * 0.32, 0.56, -0.22), c + Vector3(e * 0.32, 0.80, -0.20), c + Vector3(e * 0.32, 0.82, 0.22)], 0.025, Color(0.80, 0.80, 0.78), Kit.METAL, 9)
	k.box(c + Vector3(0, 0.20, 0.52), Vector3(0.40, 0.04, 0.24), Color(0.16, 0.17, 0.18), Kit.METAL, 0.01)
	k.tube([c + Vector3(0, 0.30, 0.05), c + Vector3(0, 0.22, 0.5)], 0.03, Color(0.16, 0.17, 0.18), Kit.METAL, 8)
	block(c + Vector3(0, 0.6, 0), Vector3(0.8, 1.2, 1.2))
	var r := c + Vector3(1.0, 0, -0.1)
	k.turn(r, [[0.22, 0.0], [0.20, 0.03], [0.03, 0.06], [0.025, 1.55], [0.0001, 1.57]], Color(0.16, 0.17, 0.18), Kit.METAL, 16)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), r + Vector3(0, 0.62, 0.02))
	k.turn(Vector3.ZERO, [[0.27, 0.0], [0.27, 0.03], [0.23, 0.03], [0.23, 0.0]], Color(0.24, 0.24, 0.26), Kit.METAL, 30)
	k.at_ = Transform3D()
	for i in 5:
		k.tube([r + Vector3(0, 0.62, 0), r + Vector3(cos(i * TAU / 5.0) * 0.24, 0.62 + sin(i * TAU / 5.0) * 0.24, 0)], 0.010, Color(0.24, 0.24, 0.26), Kit.METAL, 6)
	k.tube([r + Vector3(0, 1.52, 0), r + Vector3(-0.25, 1.72, 0.06), r + Vector3(-0.52, 1.50, 0.16), r + Vector3(-0.50, 1.22, 0.22)], 0.014, Color(0.30, 0.22, 0.16), Kit.CLOTH, 8)
	k.tube([r + Vector3(-0.50, 1.22, 0.22), r + Vector3(-0.48, 1.06, 0.24)], [0.016, 0.004], steel, Kit.METAL, 8)
	block(r + Vector3(0, 0.8, 0), Vector3(0.4, 1.6, 0.4))
	sign_(k, "U DENTYSTY", Vector3(-7.75, 0, -8.35), -0.2)
	# a nun's habit on a stand, between two old stones
	var h := Vector3(-5.6, 0, -9.5)
	k.turn(h, [[0.36, 0.0], [0.30, 0.5], [0.20, 1.05], [0.23, 1.28], [0.10, 1.40], [0.0001, 1.42]], Color(0.94, 0.92, 0.86), Kit.CLOTH, 24, Vector2(1.0, 0.75), 0.02)
	k.turn(h + Vector3(0, 0.12, -0.03), [[0.42, 0.0], [0.34, 0.6], [0.27, 1.10], [0.17, 1.30]], Color(0.10, 0.10, 0.12), Kit.CLOTH, 24, Vector2(1.0, 0.7), 0.03)
	k.box(h + Vector3(0, 0.15, 0.27), Vector3(0.20, 1.15, 0.02), Color(0.96, 0.95, 0.90), Kit.CLOTH, 0.005)
	k.ball(h + Vector3(0, 1.52, 0), Vector3(0.12, 0.15, 0.12), Color(0.10, 0.10, 0.12), Kit.CLOTH, 18)
	k.ball(h + Vector3(0, 1.51, 0.03), Vector3(0.095, 0.125, 0.105), Color(0.94, 0.92, 0.86), Kit.CLOTH, 18)
	block(h + Vector3.UP * 0.8, Vector3(0.9, 1.6, 0.7))
	for e: float in [-1.0, 1.0]:
		k.box(h + Vector3(e * 0.98, 0, -0.42), Vector3(0.72, 1.7, 0.14), Color(0.62, 0.58, 0.52), Kit.PAINT, 0.03)
		k.tube([h + Vector3(e * 0.98, 0.35, -0.34), h + Vector3(e * 0.98, 1.45, -0.34)], 0.03, Color(0.52, 0.48, 0.43), Kit.PAINT, 7)
		k.tube([h + Vector3(e * 0.98 - 0.2, 1.12, -0.34), h + Vector3(e * 0.98 + 0.2, 1.12, -0.34)], 0.03, Color(0.52, 0.48, 0.43), Kit.PAINT, 7)
	sign_(k, "SIOSTRY\nDOMINIKANKI", Vector3(-4.75, 0, -8.65), -0.2)
	# the town long ago, on a table under glass
	var m := Vector3(-6.4, 0, -5.0)
	_case(k, m, Vector2(2.2, 1.8))
	k.box(m + Vector3.UP * 0.80, Vector3(2.1, 0.02, 1.7), Color(0.44, 0.52, 0.28), Kit.PAINT, 0.004)
	k.tube([m + Vector3(-1.0, 0.82, -0.62), m + Vector3(-0.3, 0.82, -0.50), m + Vector3(0.4, 0.82, -0.58), m + Vector3(1.0, 0.82, -0.46)], 0.045, Color(0.30, 0.50, 0.66), Kit.GLAZE, 9)
	for i in 26:                                                # the wall, with towers
		var a := TAU * i / 26.0
		var p := m + Vector3(cos(a) * 0.62, 0.82, 0.18 + sin(a) * 0.52)
		k.at_ = Transform3D(Basis(Vector3.UP, -a + PI * 0.5), p)
		k.box(Vector3.ZERO, Vector3(0.155, 0.055, 0.022), Color(0.66, 0.40, 0.28), Kit.BAKED, 0.003)
		if i % 5 == 0:
			k.box(Vector3.ZERO, Vector3(0.055, 0.11, 0.055), Color(0.66, 0.40, 0.28), Kit.BAKED, 0.003)
			k.turn(Vector3(0, 0.11, 0), [[0.042, 0.0], [0.0001, 0.06]], Color(0.36, 0.20, 0.14), Kit.PAINT, 8)
		k.at_ = Transform3D()
	for i in 70:                                                # houses round an empty square
		var hsh := absi(hash([i, 9]))
		var q := Vector2(float(hsh % 101) / 100.0 - 0.5, float((hsh / 101) % 97) / 96.0 - 0.5) * Vector2(1.10, 0.92)
		if (q / Vector2(0.56, 0.46)).length() > 0.96 or maxf(absf(q.x) / 0.15, absf(q.y) / 0.12) < 1.0:
			continue
		k.at_ = Transform3D(Basis(Vector3.UP, 0.15 * sin(i)), m + Vector3(q.x, 0.82, 0.18 + q.y))
		k.box(Vector3.ZERO, Vector3(0.055, 0.035, 0.045), [Color(0.92, 0.86, 0.72), Color(0.80, 0.62, 0.42), Color(0.72, 0.52, 0.36)][i % 3], Kit.PAINT, 0.003)
		k.turn(Vector3(0, 0.035, 0), [[0.040, 0.0], [0.0001, 0.035]], Color(0.62, 0.26, 0.16), Kit.BAKED, 4, Vector2(1.0, 0.85))
		k.at_ = Transform3D()
	k.box(m + Vector3(0.18, 0.82, 0.02), Vector3(0.06, 0.09, 0.14), Color(0.72, 0.42, 0.28), Kit.BAKED, 0.003)
	k.turn(m + Vector3(0.18, 0.91, -0.04), [[0.03, 0.0], [0.0001, 0.13]], Color(0.26, 0.42, 0.36), Kit.PAINT, 8)
	for q: Array in [[0.10, -0.76, 0.14], [0.26, -0.72, 0.09], [0.20, -0.62, 0.07]]:           # the castle over the river
		k.box(m + Vector3(q[0], 0.82, q[1]), Vector3(0.10, q[2], 0.06), Color(0.74, 0.46, 0.32), Kit.BAKED, 0.003)
	# a knight's things
	var g := Vector3(-8.6, 0, -1.05)
	_case(k, g, Vector2(2.4, 0.85))
	k.turn(g + Vector3(-0.75, 0.80, 0), [[0.15, 0.0], [0.155, 0.10], [0.145, 0.22], [0.09, 0.32], [0.0001, 0.37]], steel, Kit.METAL, 24, Vector2(0.85, 1.0))
	k.box(g + Vector3(-0.75, 0.96, 0.13), Vector3(0.20, 0.018, 0.06), Color(0.06, 0.06, 0.07), Kit.PAINT, 0.003)
	k.box(g + Vector3(-0.75, 0.84, 0.145), Vector3(0.02, 0.28, 0.02), gold, Kit.METAL, 0.003)
	k.tube([g + Vector3(-0.35, 0.83, 0.12), g + Vector3(0.45, 0.83, 0.05)], [0.022, 0.006], steel.lightened(0.15), Kit.METAL, 6)
	k.tube([g + Vector3(-0.36, 0.83, 0.02), g + Vector3(-0.34, 0.83, 0.22)], 0.014, gold, Kit.METAL, 8)
	k.tube([g + Vector3(-0.35, 0.83, 0.12), g + Vector3(-0.52, 0.83, 0.135)], 0.016, Color(0.28, 0.16, 0.10), Kit.CLOTH, 8)
	k.ball(g + Vector3(-0.54, 0.83, 0.137), Vector3.ONE * 0.026, gold, Kit.METAL, 10)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 1.25), g + Vector3(0.82, 1.08, -0.12))
	k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.20, 0.0], [0.21, 0.02], [0.16, 0.04], [0.0001, 0.05]], Color(0.12, 0.30, 0.62), Kit.PAINT, 26, Vector2(1.0, 1.25))
	k.turn(Vector3(0, 0.045, 0), [[0.09, 0.0], [0.0001, 0.02]], gold, Kit.METAL, 5)
	k.at_ = Transform3D()
	sign_(k, "SKARBY RYCERZA", Vector3(-7.1, 0, -1.3), PI)
	# where you come in: a desk with post cards, a rope, a bench
	k.box(Vector3(-3.6, 0, -1.25), Vector3(1.9, 1.0, 0.65), Color(0.40, 0.26, 0.15), Kit.WOOD, 0.02)
	k.box(Vector3(-3.6, 1.0, -1.25), Vector3(2.0, 0.05, 0.75), Color(0.52, 0.36, 0.21), Kit.WOOD, 0.012)
	block(Vector3(-3.6, 0.55, -1.25), Vector3(2.0, 1.1, 0.75))
	for i in 10:
		k.at_ = Transform3D(Basis(Vector3.RIGHT, -0.35), Vector3(-4.25 + 0.15 * i, 1.05, -1.3 - 0.0 * i))
		k.box(Vector3.ZERO, Vector3(0.12, 0.17, 0.006), Color.from_hsv(fposmod(i * 0.21, 1.0), 0.40, 0.85), Kit.PAINT, 0.002)
	k.at_ = Transform3D()
	for i in 3:                                                 # pictures
		var p := Vector3(1.55, 1.7, -3.0 - i * 2.2)
		k.box(p, Vector3(0.06, 1.0, 1.35), gold.darkened(0.15), Kit.METAL, 0.02)
		k.box(p + Vector3(-0.02, 0.09, 0), Vector3(0.05, 0.82, 1.17), [Color(0.40, 0.56, 0.72), Color(0.62, 0.52, 0.34), Color(0.36, 0.46, 0.34)][i], Kit.PAINT, 0.004)
		for j in 7:
			var hh := 0.10 + 0.05 * float(absi(hash([i, j])) % 6)
			k.box(p + Vector3(-0.045, 0.12, -0.48 + j * 0.16), Vector3(0.012, hh, 0.13), [Color(0.72, 0.46, 0.32), Color(0.86, 0.78, 0.62), Color(0.52, 0.34, 0.26)][(i + j) % 3], Kit.PAINT, 0.002)
	k.box(Vector3(1.15, 0.42, -5.2), Vector3(0.42, 0.06, 1.8), Color(0.48, 0.32, 0.18), Kit.WOOD, 0.012)
	for z: float in [-0.75, 0.75]:
		k.box(Vector3(1.15, 0, -5.2 + z), Vector3(0.36, 0.42, 0.07), Color(0.40, 0.26, 0.15), Kit.WOOD, 0.01)
	block(Vector3(1.15, 0.25, -5.2), Vector3(0.42, 0.5, 1.8))
	k.put(self)


## Round the model of the town and through the tomb's door
func inner(from: Vector3, to: Vector3) -> Array:
	var a := _local(from)
	var b := _local(to)
	var way: Array = [from]
	var west_a := a.x < -10.6
	var west_b := b.x < -10.6
	var gate := [Vector3(-9.4, 0, -5.3), Vector3(-11.9, 0, -5.3)]
	var hall := func(p: Vector3, q: Vector3) -> Array:           # in the big room: north or south of the model
		if Geometry2D.segment_intersects_segment(Vector2(p.x, p.z), Vector2(q.x, q.z), Vector2(-7.9, -5.0), Vector2(-4.9, -5.0)) == null and absf(p.z - q.z) > 2.6 and minf(p.x, q.x) > -4.7:
			return []
		var side := -7.0 if (p.z + q.z) * 0.5 < -5.0 else -2.9
		var out: Array = []
		if minf(p.x, q.x) < -4.9 and maxf(p.x, q.x) > -7.9:
			var pts: Array = [Vector3(-4.3, 0, side), Vector3(-8.5, 0, side)]
			if p.x < q.x:
				pts.reverse()
			for s: Vector3 in pts:
				if s.x > minf(p.x, q.x) - 0.2 and s.x < maxf(p.x, q.x) + 0.2:
					out.append(s)
		return out
	var tomb := func(p: Vector3) -> Array:                       # round the lady
		if p.z < -7.6:
			return [Vector3(-12.3, 0, -7.7)]
		return []
	var mid: Array = []
	if west_a and not west_b:
		mid = tomb.call(a) + [gate[1], gate[0]] + hall.call(gate[0], b)
	elif west_b and not west_a:
		var t: Array = tomb.call(b)
		t.reverse()
		mid = hall.call(a, gate[0]) + [gate[0], gate[1]] + t
	elif not west_a:
		mid = hall.call(a, b)
	for p: Vector3 in mid:
		var q := at(p.x, 0, p.z)
		way.append(Vector3(q.x, from.y, q.z))
	return way + [to]


func _process(_dt: float) -> void:
	near_you()


func talk(_who: String) -> void:
	var n := all_done()
	town.hud.say("Pani Klara", [["Hello! I mend old things here. On my table there's a vase in pieces, and in the room like a tomb a papyrus nobody's read for me yet. Go up to them and press F.", "Dzień dobry! Naprawiam tu zabytki. Na moim stole leży waza w kawałkach, a w komnacie urządzonej jak grobowiec czeka papirus do odczytania. Podejdź i naciśnij F."],
		["That's %d of 6. You've got patient hands!" % n, "Już %d z 6. Masz cierpliwe ręce!" % n], ["All six! You could work here.", "Wszystkie sześć! Moglibyśmy tu razem pracować."]][0 if n == 0 else (1 if n < 6 else 2)])
