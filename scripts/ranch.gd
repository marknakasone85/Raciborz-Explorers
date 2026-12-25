extends Node3D
## The ranch beside the bison farm (/root/Town/Ranch, the eastern map; asked: "a horse riding thing... designing a track... riding the horse and jumping things Western style"). Made up. A sand arena with a rail round it, a chestnut called Kasztan, and Pani Ruta in a
## hat. 1: the barrel race, three barrels like at a rodeo. 2: lay out your own track (track_page.gd) and ride it. 3: a longer one, without knocking anything down, against the clock.
## Kasztan: W faster, S slower, A and D turn, Shift gallop, Space jump. He stays in the arena.

const Kit := preload("res://scripts/kit.gd")
const Words := preload("res://scripts/data/words.gd")
const Folk := preload("res://scripts/folk.gd")
const Page := preload("res://scripts/track_page.gd")
const Bison := preload("res://scripts/bison.gd")
const R := Rect2(1880.0, 32.0, 54.0, 38.0)
const GATE := 1893.0                          # where you go in, in the south rail
const HORSE := Vector2(1888.0, 64.5)
const CLOVER := [["barrel", 2, 2, 0], ["barrel", 6, 2, 0], ["barrel", 4, 0, 0], ["poles", 4, 4, 0]]
var town: Node3D
var blocks: Array = []
var horse: Node3D
var task := 0
var course: Array = []                        # [what, where, across (the way you ride through), node, label]
var at := 0
var clock := 0.0
var downs := 0
var going := false
var _arrow: Node3D
var _side := 0.0
var _round := 0.0
var _angle := INF
var _t := 0.0


static func prepare(t: Node3D) -> void:
	var near_ := func(q: Array) -> bool: return not R.grow(3.0).has_point(Vector2(q[0], q[1]))
	for what: String in ["trees", "cars", "lamps"]:
		if t.head.get(what) is Array:
			t.head[what] = (t.head[what] as Array).filter(near_)
	var y := 0.0
	var n := 0
	for j in range(int((R.position.y + t.half) / t.cell), int((R.end.y + t.half) / t.cell) + 1):
		for i in range(int((R.position.x + t.half) / t.cell), int((R.end.x + t.half) / t.cell) + 1):
			y += t.hgt[j * t.n + i]
			n += 1
	y /= n
	for j in range(int((R.position.y - 14.0 + t.half) / t.cell), int((R.end.y + 14.0 + t.half) / t.cell)):          # level, and gently back to how the ground lies
		for i in range(int((R.position.x - 14.0 + t.half) / t.cell), int((R.end.x + 14.0 + t.half) / t.cell)):
			var p := Vector2(i * t.cell - t.half, j * t.cell - t.half)
			var d := p.distance_to(p.clamp(R.position - Vector2.ONE, R.end + Vector2.ONE))
			if d < 11.0:
				t.hgt[j * t.n + i] = lerpf(y, t.hgt[j * t.n + i], smoothstep(0.0, 11.0, d))
	var im: Image = t._pics[0]
	var s: float = im.get_width() / (float(t.half) * 2.0)
	for yy in range(int((R.position.y + t.half) * s), int((R.end.y + t.half) * s) + 1):          # sand
		for x in range(int((R.position.x + t.half) * s), int((R.end.x + t.half) * s) + 1):
			im.set_pixel(x, yy, Color(0, 0, 1, im.get_pixel(x, yy).a))


func _at(x: float, z: float) -> Vector3:
	return Vector3(x, town.height(x, z), z)


func cell(c: int, r: int) -> Vector3:
	return _at(R.position.x + 3.0 + c * 6.0, R.position.y + 4.0 + r * 6.0)


func _solid(on: Node3D, boxes: Array) -> void:
	var b := StaticBody3D.new()
	for q: Array in boxes:
		var c := CollisionShape3D.new()
		var x := BoxShape3D.new()
		x.size = q[1]
		c.shape = x
		c.position = q[0]
		b.add_child(c)
	on.add_child(b)


func _text(s: String, on: Node3D, p: Vector3, turn: float, px: float, col := Color.WHITE) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.position = p
	l.rotation.y = turn
	on.add_child(l)
	return l


func build() -> void:
	var k := Kit.new()
	var boxes: Array = []
	var wood := Color(0.50, 0.33, 0.19)
	var corners := [R.position, Vector2(R.end.x, R.position.y), R.end, Vector2(R.position.x, R.end.y)]
	for s in 4:
		var a: Vector2 = corners[s]
		var b: Vector2 = corners[(s + 1) % 4]
		var n := int(a.distance_to(b) / 3.0)
		for i in n:
			var p := _at(lerpf(a.x, b.x, float(i) / n), lerpf(a.y, b.y, float(i) / n))
			var q := _at(lerpf(a.x, b.x, float(i + 1) / n), lerpf(a.y, b.y, float(i + 1) / n))
			k.tube([p - Vector3.UP * 0.3, p + Vector3.UP * 1.35], 0.085, wood.darkened(0.06 * float(i % 3)), Kit.WOOD, 8)
			if s != 2 or absf(p.x - GATE) > 4.0:                        # (a little inside the rail: the net's squares are 5 m, and people stand just outside)
				blocks.append([p.x, p.z - (1.0 if s == 2 else 0.0), 0.7])
			if s == 2 and absf((p.x + q.x) * 0.5 - GATE) < 1.6:
				k.tube([q - Vector3.UP * 0.3, q + Vector3.UP * 3.6], 0.12, wood, Kit.WOOD, 10)          # the gate: a beam on two high posts
				k.tube([p + Vector3.UP * 1.0, p + Vector3.UP * 3.6], 0.12, wood, Kit.WOOD, 10)
				k.tube([p + Vector3(0.5, 3.45, 0), q + Vector3(-0.5, 3.45, 0)], 0.13, wood, Kit.WOOD, 10)
				k.box((p + q) * 0.5 + Vector3.UP * 2.70, Vector3(2.7, 0.62, 0.07), wood.lightened(0.15), Kit.WOOD, 0.02)
				for f: float in [0.0, PI]:
					_text("RANCHO", self, (p + q) * 0.5 + Vector3(0, 3.02, 0.045 * (1.0 if f == 0.0 else -1.0)), f, 0.0068, Color(0.98, 0.88, 0.62)).double_sided = false
				continue
			for y: float in [0.55, 1.10]:
				k.tube([p + Vector3.UP * y, q + Vector3.UP * y], 0.055, wood.lightened(0.06), Kit.WOOD, 7)
			boxes.append([(p + q) * 0.5 + Vector3.UP * 0.9, Vector3(absf(p.x - q.x) + 0.15, 2.0, absf(p.z - q.z) + 0.15)])
	# outside, by the gate: bales, a trough, a wheel, a wooden cactus with a hat
	var o := _at(1929.4, 33.2)          # (in the far corner: by the gate they stood in the way)
	for i in 5:
		k.box(o + Vector3(i % 3 * 1.05, 0.62 * float(i / 3), 0), Vector3(1.0, 0.60, 0.8), Color(0.82, 0.68, 0.34).darkened(0.05 * float(i % 3)), Kit.CLOTH, 0.04)
	boxes.append([o + Vector3(1.05, 0.6, 0), Vector3(3.2, 1.3, 0.9)])
	var w := _at(1906.8, 71.2)
	for i in 12:
		var a0 := TAU * i / 12.0
		var a1 := TAU * (i + 1) / 12.0
		k.tube([w + Vector3(cos(a0) * 0.62, 0.62 + sin(a0) * 0.62, 0), w + Vector3(cos(a1) * 0.62, 0.62 + sin(a1) * 0.62, 0)], 0.05, wood.darkened(0.2), Kit.WOOD, 7)
		if i % 2 == 0:
			k.tube([w + Vector3.UP * 0.62, w + Vector3(cos(a0) * 0.60, 0.62 + sin(a0) * 0.60, 0)], 0.028, wood.darkened(0.1), Kit.WOOD, 6)
	var c := _at(1887.6, 72.4)
	var green := Color(0.24, 0.48, 0.24)
	k.limb([c, c + Vector3.UP * 0.9, c + Vector3.UP * 1.75, c + Vector3.UP * 1.9], [0.16, 0.18, 0.15, 0.03], green, Kit.PAINT, 14)
	for e: float in [-1.0, 1.0]:
		k.limb([c + Vector3(0, 0.9 + 0.15 * e, 0), c + Vector3(e * 0.36, 0.92 + 0.15 * e, 0), c + Vector3(e * 0.40, 1.35 + 0.15 * e, 0)], [0.09, 0.09, 0.05], green, Kit.PAINT, 10)
	_hat(k, c + Vector3.UP * 1.80, 1.35, Color(0.62, 0.42, 0.22))
	boxes.append([c + Vector3.UP * 0.9, Vector3(0.4, 1.8, 0.4)])
	k.put(self)
	_solid(self, boxes)
	horse = Folk.new()
	horse.setup("today", 4)
	horse.only_horse()
	add_child(horse)
	_saddle(horse._hbody)
	horse.global_position = _at(HORSE.x, HORSE.y)
	horse.rotation.y = 2.2
	_arrow = Node3D.new()
	add_child(_arrow)
	k = Kit.new()
	k.turn(Vector3.ZERO, [[0.0001, 0.0], [0.55, 0.75], [0.22, 0.75], [0.22, 1.5], [0.0001, 1.5]], Color(1.0, 0.80, 0.20), Kit.GLOW, 20)
	k.put(_arrow)
	_arrow.visible = false


static func _hat(k: Kit, p: Vector3, s: float, col: Color) -> void:          # a cowboy hat
	k.turn(p, [[0.0001, 0.0], [0.13 * s, 0.0], [0.19 * s, 0.012 * s], [0.20 * s, 0.020 * s], [0.12 * s, 0.016 * s], [0.0001, 0.016 * s]], col, Kit.CLOTH, 26, Vector2(0.85, 1.15))
	k.turn(p + Vector3.UP * 0.012 * s, [[0.108 * s, 0.0], [0.105 * s, 0.05 * s], [0.090 * s, 0.10 * s], [0.055 * s, 0.115 * s], [0.0001, 0.095 * s]], col, Kit.CLOTH, 24, Vector2(0.88, 1.08))
	k.turn(p + Vector3.UP * 0.016 * s, [[0.1095 * s, 0.0], [0.1090 * s, 0.022 * s]], Color(0.24, 0.12, 0.08), Kit.CLOTH, 24, Vector2(0.885, 1.085))


static func _saddle(on: Node3D) -> void:
	var k := Kit.new()
	var hide := Color(0.44, 0.22, 0.10)
	for e: float in [-1.0, 1.0]:
		k.limb([Vector3(e * 0.10, 1.32, 0.02), Vector3(e * 0.27, 1.16, 0.02), Vector3(e * 0.30, 0.92, 0.0)], [0.05, 0.05, 0.03], Color(0.72, 0.20, 0.16), Kit.CLOTH, 9)          # the blanket
		k.limb([Vector3(e * 0.12, 1.33, 0.02), Vector3(e * 0.31, 1.02, 0.0), Vector3(e * 0.33, 0.74, -0.02)], [0.05, 0.035, 0.020], hide, Kit.CLOTH, 9)
	k.limb([Vector3(0, 1.36, -0.26), Vector3(0, 1.33, 0.0), Vector3(0, 1.42, 0.26)], [0.08, 0.13, 0.10], hide, Kit.CLOTH, 13)
	k.limb([Vector3(0, 1.38, -0.25), Vector3(0, 1.50, -0.29)], [0.028, 0.036], hide.darkened(0.2), Kit.CLOTH, 10)          # the horn
	k.put(on)


# ------------------------------------------------------------------ what stands in the arena
func _clear() -> void:
	for q: Array in course:
		if is_instance_valid(q[3]):
			q[3].queue_free()
	course.clear()
	_arrow.visible = false


func _lay(track: Array) -> void:
	_clear()
	for i in track.size():
		var q: Array = track[i]
		var n := Node3D.new()
		add_child(n)
		n.global_position = cell(q[1], q[2])
		n.rotation.y = -PI * 0.5 * int(q[3])          # (unturned you ride through along x)
		var k := Kit.new()
		var red := Color(0.86, 0.20, 0.16)
		var white := Color(0.95, 0.95, 0.93)
		match q[0]:
			"barrel":
				k.turn(Vector3.ZERO, [[0.30, 0.0], [0.31, 0.03], [0.33, 0.30], [0.33, 0.60], [0.31, 0.87], [0.30, 0.90], [0.0001, 0.89]], [Color(0.20, 0.42, 0.68), Color(0.82, 0.24, 0.18), Color(0.90, 0.72, 0.20)][i % 3], Kit.METAL, 24)
				for y: float in [0.28, 0.60]:
					k.turn(Vector3(0, y, 0), [[0.335, 0.0], [0.345, 0.015], [0.335, 0.03]], white, Kit.METAL, 24)
				_solid(n, [[Vector3(0, 0.45, 0), Vector3(0.55, 0.9, 0.55)]])
			"poles":
				for z: float in [-1.7, 1.7]:
					for j in 5:
						k.tube([Vector3(0, j * 0.4, z), Vector3(0, j * 0.4 + 0.4, z)], 0.045, red if j % 2 == 0 else white, Kit.PAINT, 9)
			"jump":
				for z: float in [-1.8, 1.8]:
					k.box(Vector3(0, 0, z), Vector3(0.12, 1.1, 0.12), Color(0.50, 0.33, 0.19), Kit.WOOD, 0.01)
					k.box(Vector3(0, 0, z), Vector3(0.7, 0.10, 0.14), Color(0.50, 0.33, 0.19), Kit.WOOD, 0.01)
				for j in 6:
					k.tube([Vector3(0, 0.50, -1.74 + j * 0.58), Vector3(0, 0.50, -1.16 + j * 0.58)], 0.05, red if j % 2 == 0 else white, Kit.PAINT, 9)
			"bales":
				for j in 3:
					k.box(Vector3(0, 0, -1.1 + j * 1.1), Vector3(0.62, 0.52, 1.05), Color(0.84, 0.70, 0.36).darkened(0.05 * j), Kit.CLOTH, 0.04)
					for e: float in [-0.25, 0.25]:
						k.box(Vector3(0, -0.004, -1.1 + j * 1.1 + e), Vector3(0.63, 0.53, 0.025), Color(0.52, 0.36, 0.18), Kit.CLOTH, 0.004)
			"water":
				k.box(Vector3(0, 0.0, 0), Vector3(1.7, 0.05, 3.7), Color(0.60, 0.58, 0.54), Kit.PAINT, 0.01)
				k.box(Vector3(0, 0.03, 0), Vector3(1.45, 0.035, 3.45), Color(0.22, 0.50, 0.72), Kit.GLAZE, 0.004)
		k.put(n)
		var l := _text(str(i + 1), n, Vector3(0, 2.35 if q[0] != "barrel" else 1.55, 0), 0.0, 0.010, Color(1, 1, 1))
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.outline_size = 14
		l.outline_modulate = Color(0.10, 0.20, 0.45)
		course.append([q[0], n.global_position, Vector3(1, 0, 0).rotated(Vector3.UP, n.rotation.y), n, l])


## Ready: the things stand there, you go and get on
func start(level: int, track: Array) -> void:
	task = level
	at = 0
	clock = 0.0
	downs = 0
	going = false
	_lay(track)
	_next()
	if town.walker.ride != "horse":
		town.hud.tell("Kasztan's waiting in the arena. Go up to him and get on!", "Kasztan czeka na ujeżdżalni. Podejdź do niego i wsiądź!")
		town.life.lead([["Kasztan the horse", "Koń Kasztan"], horse.global_position])


## How long it may take on the third level
func par() -> float:
	var s := 12.0
	var p := cell(0, 5)
	for q: Array in course:
		s += p.distance_to(q[1]) / 4.6 + (5.0 if q[0] == "barrel" else 1.0)
		p = q[1]
	return ceilf(s)


func _next() -> void:
	_round = 0.0
	_angle = INF
	_side = 0.0
	if at < course.size():
		_arrow.visible = true
		_arrow.global_position = course[at][1] + Vector3.UP * 3.0


func status() -> String:
	if task == 0:
		return ""
	var s := Words.two("Obstacle %d of %d" % [mini(at + 1, course.size()), course.size()], "Przeszkoda %d z %d" % [mini(at + 1, course.size()), course.size()])
	if task == 3:
		s += "     %d s" % maxi(0, ceili(par() - clock))
	elif going:
		s += "     %d s" % int(clock)
	if downs > 0:
		s += Words.two("     knocked: %d" % downs, "     zrzutki: %d" % downs)
	return s


# ------------------------------------------------------------------ on and off
func offer(p: Vector3) -> Array:
	if horse and horse.visible and horse.global_position.distance_to(p) < 2.6 and town.walker.ride == "":
		return ["ranch:mount", "Get on Kasztan", "Wsiądź na Kasztana"]
	return []


func use(what: String) -> void:
	if what == "mount":
		var w: CharacterBody3D = town.walker
		town.life.lead([])
		w.global_position = horse.global_position + Vector3.UP * 0.05
		w.rotation.y = horse.rotation.y
		horse.visible = false
		var m := Folk.new()
		m.setup("today", 4)
		m.only_horse()
		_saddle(m._hbody)
		w.mount_up("horse", 4, m)
		Sfx.near("step_grass")
		town.hud.tell("W: go. A and D: turn. Shift: gallop. Space: jump! F: get off.", "W: naprzód. A i D: skręcaj. Shift: galop. Spacja: skok! F: zsiądź.")


func dismount() -> void:
	var w: CharacterBody3D = town.walker
	if w.ride != "horse":
		return
	var p := w.global_position
	var y := w.rotation.y
	w.get_off()
	horse.visible = true
	horse.global_position = Vector3(p.x, town.floor_at(p.x, p.z), p.z)
	horse.rotation.y = y
	w.step_down(1.0, 1.6)
	going = false


func _process(dt: float) -> void:
	_t += dt
	var w: CharacterBody3D = town.walker
	if w == null:
		return
	if _arrow.visible:
		_arrow.global_position.y = course[at][1].y + 2.9 + 0.25 * sin(_t * 4.0) if at < course.size() else -50.0
		_arrow.rotation.y = _t * 2.0
	if w.ride != "horse":
		return
	var p := w.global_position
	if not R.grow(2.0).has_point(Vector2(p.x, p.z)):                   # he won't leave the arena
		w.place(cell(1, 5) + Vector3.UP * 0.1, w.rotation.y)
		town.hud.tell("Kasztan doesn't like to leave his arena.", "Kasztan nie lubi wychodzić ze swojej ujeżdżalni.")
		return
	if task == 0 or at >= course.size() or town.hud.paused():
		return
	if not going and absf(w.speed) > 1.0:
		going = true
	if going:
		clock += dt
	var q: Array = course[at]
	var d: Vector3 = p - q[1]
	if q[0] == "barrel":
		if Vector2(d.x, d.z).length() < 8.0:
			var a := atan2(d.z, d.x)
			if _angle != INF:
				_round += angle_difference(_angle, a)
			_angle = a
			if absf(_round) > 4.6:                                        # nearly all the way round
				_done()
		else:
			_angle = INF
			_round = 0.0
		return
	var along: float = d.dot(q[2])
	var across: float = absf(d.dot((q[2] as Vector3).cross(Vector3.UP)))
	if _side != 0.0 and signf(along) != signf(_side) and absf(along) < 1.5:
		if across < (1.6 if q[0] == "poles" else 1.9):
			var up: float = p.y - town.height(p.x, p.z)
			if q[0] in Page.JUMPS and up < (0.22 if q[0] == "water" else 0.30):
				_down(q)
			_done()
			return
	if absf(along) > 0.05:
		_side = along if absf(along) < 6.0 and across < 4.0 else 0.0


func _down(q: Array) -> void:
	downs += 1
	Sfx.near("thunk")
	var n: Node3D = q[3]
	if q[0] == "water":
		Sfx.near("splash")
	else:
		create_tween().tween_property(n, "rotation:z" if q[0] == "jump" else "scale:y", 0.5 if q[0] == "jump" else 0.7, 0.3)


func _done() -> void:
	Sfx.near("coin" if at < course.size() - 1 else "clap", -4.0)
	(course[at][4] as Label3D).modulate = Color(0.5, 1.0, 0.5)
	at += 1
	if at < course.size():
		_next()
		return
	_arrow.visible = false
	var lv := task
	task = 0
	if has_meta("feast"):
		remove_meta("feast")
		town.feasts.rode()
		return
	var good: bool = lv == 1 or (lv == 2 and downs <= 2) or (lv == 3 and downs == 0 and clock <= par())
	if not good:
		var why := ["Knocked down: %d. You may knock down %d. Jump a little earlier!" % [downs, 2 if lv == 2 else 0], "Zrzutki: %d. Może być najwyżej %d. Skacz odrobinę wcześniej!" % [downs, 2 if lv == 2 else 0]] if downs > (2 if lv == 2 else 0) else ["Right through, but it took %d s. Try it in %d: gallop with Shift!" % [int(clock), int(par())], "Udało się, ale w %d s. Spróbuj w %d: galopuj z Shiftem!" % [int(clock), int(par())]]
		town.hud.card(["Nearly!", "Prawie!"], why, "", again.bind(lv))
		return
	var had := int(town.life.stars.get("ruta", 0))
	var got: int = town.life.won("ruta", maxi(had, lv), 6 + 3 * lv)
	town.hud.card(["Yee-haw!", "Ihaaa!"], [["%d seconds, + %d zł. Barrel racing comes from America's rodeos. The course is a clover leaf: three barrels, once round each.", "%d s, + %d zł. Wyścigi wokół beczek wymyślono na amerykańskich rodeo. Trasa wygląda jak listek koniczyny: trzy beczki, każdą objeżdża się raz."],
		["Your own track in %d seconds! + %d zł. A horse sees almost all the way round, but not right in front of its nose. So it has to trust you when it jumps.", "Twój własny tor w %d s! + %d zł. Koń widzi prawie wszystko dookoła, tylko nie to, co ma tuż przed nosem. Dlatego przy skoku musi ci zaufać."],
		["Clean, in %d seconds! + %d zł. Poland is famous for its horses: Arab horses bred in Janów Podlaski are sold all over the world.", "Bezbłędnie, w %d s! + %d zł. Polska słynie z koni: araby z Janowa Podlaskiego trafiają na cały świat."]][lv - 1].map(func(s: String) -> String: return s % [int(clock), got]), "")


## Easter Monday (feasts.gd): five gates, at a walk, round "the fields"
func procession() -> void:
	set_meta("feast", true)
	town.hud.card(["The procession on horseback", "Procesja konna"], ["Kasztan has ribbons in his mane today. Ride through the five gates, one after another, slowly and with dignity. We're asking for a good harvest!", "Kasztan ma dziś wstążki w grzywie. Przejedź przez pięć bramek, jedna po drugiej, powoli i z godnością. Prosimy o dobre plony!"], "", start.bind(1, [["poles", 2, 3, 0], ["poles", 5, 4, 0], ["poles", 7, 2, 1], ["poles", 5, 1, 0], ["poles", 2, 1, 0]]))


func again(lv: int) -> void:
	start(lv, CLOVER if lv == 1 else Page.good(town.life.told.get("track", [])))


func talk(_who: String) -> void:
	if has_meta("feast"):
		remove_meta("feast")
	var s := int(town.life.stars.get("ruta", 0))
	var ways: Array = []
	for i in 3:
		var mark := "★  " if s > i else "☆  "
		ways.append([mark + ["The barrel race", "Lay out your own track", "A long track, clean and quick"][i], mark + ["Wyścig wokół beczek", "Ułóż własny tor", "Długi tor, bezbłędnie i na czas"][i], town.hud.how.bind("ranch%d" % (i + 1), start.bind(1, CLOVER) if i == 0 else _page.bind(i + 1))])
	town.hud.ask(["Pani Ruta's ranch", "Rancho pani Ruty"], ["Howdy, partner! This is Kasztan. He's gentle as a lamb and jumps like a frog. What'll it be?", "Witaj na rancho! To jest Kasztan. Łagodny jak baranek, a skacze jak żaba. Co robimy?"], ways)


func _page(lv: int) -> void:
	var g: Control = Page.new()
	g.level = lv
	town.hud.play(g, true)
