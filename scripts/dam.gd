extends Node3D
## The Racibórz Dolny flood reservoir (/root/Town/Dam, the eastern map; asked): the front dam lies where it really is and as it was measured, 17 m high and dead straight, with the lakes behind it. The structure with the gates, where the
## river goes through, is built by hand: that it's there is real, how it looks is a guess. It's a dry reservoir: the river runs right through, and only a flood is held back. First used on 15 September 2024.
## Ewa (channels and valves: pipes_game.gd), Pan Adam (the flood watch: flood_game.gd), Kasia (counting birds: birds_game.gd), Wiktor (a bicycle ride along the crest, here).

const Kit := preload("res://scripts/kit.gd")
const Lido := preload("res://scripts/lido.gd")
const Words := preload("res://scripts/data/words.gd")
const TOP := 17.08
const LINE := [Vector2(-1950, 1671), Vector2(-1100, 1603.5), Vector2(-560, 1563), Vector2(-375, 1551), Vector2(-225, 1548), Vector2(-150, 1554), Vector2(-75, 1564), Vector2(0, 1578.5), Vector2(75, 1602)]
const FLAT := [Vector2(-1126, -1046), Vector2(-576, -544)]            # from x to x: where the crest is widened, for people to stand on
const STOP := ["Zbiornik Racibórz Dolny", -1056.0, 1594.2, 0.0]
const FROM := -1036.0                    # the ride: from here
const TO := -96.0
const GATES := 10
const SECS := [0, 0, 150, 160]
var town: Node3D
var blocks: Array = []
var task := 0
var clock := 0.0
var passed := 0
var _arches: Array = []
var _gates: Array = []
var _t := 0.0


static func crest(x: float) -> float:
	for i in LINE.size() - 1:
		if x <= LINE[i + 1].x:
			return lerpf(LINE[i].y, LINE[i + 1].y, clampf((x - LINE[i].x) / (LINE[i + 1].x - LINE[i].x), 0.0, 1.0))
	return LINE[-1].y


static func prepare(t: Node3D) -> void:
	t.head["decks"] = (t.head["decks"] as Array).filter(func(d: Dictionary) -> bool: return not (d["pts"] as Array).any(func(q: Array) -> bool: return q[0] > -1350.0 and q[0] < -1280.0 and q[2] > 1600.0 and q[2] < 1640.0))
	t.head["decks"].append({"pts": [[-1326.0, 17.20, 1621.4], [-1233.0, 17.35, 1614.1], [-1142.0, 17.20, 1606.8]], "w": 7.0})
	t._floors.append([t.head["decks"][-1], Rect2(-1332.0, 1598.0, 196.0, 34.0)])
	for j in range(int((1530.0 + t.half) / t.cell), int((1640.0 + t.half) / t.cell)):
		for i in range(int((-1145.0 + t.half) / t.cell), int((-530.0 + t.half) / t.cell)):
			var p := Vector2(i * t.cell - t.half, j * t.cell - t.half)
			for q: Vector2 in FLAT:
				var dx := maxf(0.0, maxf(q.x - p.x, p.x - q.y))
				var dz := maxf(0.0, absf(p.y - crest(p.x)) - 9.0)
				var d := Vector2(dx, dz).length()
				if d < 13.0:
					var k: int = j * t.n + i
					t.hgt[k] = lerpf(TOP - 0.02, t.hgt[k], smoothstep(0.0, 13.0, d))
	var near_ := func(q: Array) -> bool: return not (q[0] > -1345.0 and q[0] < 70.0 and absf(q[1] - crest(q[0])) < 12.0)
	for what: String in ["trees", "cars", "lamps"]:
		if t.head.get(what) is Array:
			t.head[what] = (t.head[what] as Array).filter(near_)
	var im: Image = t._pics[0]
	var s: float = im.get_width() / (float(t.half) * 2.0)
	for x in range(int((-1800.0 + t.half) * s), int((70.0 + t.half) * s)):          # the asphalt path along the crest
		var wx := x / s - float(t.half)
		var wide := 1.7
		var col := Color(1, 0, 0)
		for q: Vector2 in FLAT:
			if wx > q.x and wx < q.y:
				wide = 8.0
				col = Color(0, 1, 0)
		for y in range(int((crest(wx) - wide + t.half) * s), int((crest(wx) + wide + t.half) * s) + 1):
			im.set_pixel(x, y, Color(col.r, col.g, col.b, im.get_pixel(x, y).a))


func build() -> void:
	_structure()
	_hub()
	_hide()
	_reeds()
	for i in 3:                                                      # (round the shelter at the stop, not through it)
		blocks.append([STOP[1] - 1.6 + i * 1.6, STOP[2] - 0.6, 0.6])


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


## Eight piers, seven bays with steel gates in them, the houses of the winches over them
func _structure() -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(-1233.0, 0, 1614.1)
	n.rotation.y = 0.0794
	var ck := Kit.new()
	var k := Kit.new()
	var boxes: Array = []
	var steel := Color(0.24, 0.40, 0.58)
	for i in 8:
		var u := -68.0 + i * 17.0
		ck.box(Vector3(u, -5.0, 1.0), Vector3(3.0, 21.2, 27.0), Color.WHITE, Kit.PAINT, 0.2)
		ck.turn(Vector3(u, -5.0, 14.5), [[1.5, 0.0], [1.5, 21.2], [0.0001, 21.2]], Color.WHITE, Kit.PAINT, 22)
		ck.box(Vector3(u, 16.2, 7.6), Vector3(3.4, 6.4, 6.0), Color.WHITE, Kit.PAINT, 0.05)
		k.box(Vector3(u, 22.6, 7.6), Vector3(4.0, 0.35, 6.6), Color(0.22, 0.26, 0.32), Kit.PAINT, 0.03)
		for z: float in [5.6, 7.6, 9.6]:
			for e: float in [-1.0, 1.0]:
				k.box(Vector3(u + e * 1.72, 19.6, z), Vector3(0.05, 1.3, 1.1), Color(0.16, 0.24, 0.34), Kit.GLAZE, 0.01)
		boxes.append([Vector3(u, 8.8, 1.0), Vector3(3.0, 16.2, 27.0)])
		boxes.append([Vector3(u, 19.4, 7.6), Vector3(3.4, 6.4, 6.0)])
	ck.box(Vector3(0, -5.2, 1.0), Vector3(136.0, 4.2, 34.0), Color.WHITE, Kit.PAINT, 0.1)          # the sill under the water
	for e: float in [-1.0, 1.0]:                                      # walls at both ends, holding the bank
		ck.box(Vector3(e * 72.0, -4.0, 1.0), Vector3(6.0, 20.2, 27.0), Color.WHITE, Kit.PAINT, 0.1)
		boxes.append([Vector3(e * 72.0, 6.0, 1.0), Vector3(6.0, 20.4, 27.0)])
	for i in 7:
		var u := -59.5 + i * 17.0
		var g := Node3D.new()
		g.position = Vector3(u, 6.0 if i != 3 else 3.0, 9.0)
		n.add_child(g)
		var q := Kit.new()
		q.box(Vector3(0, 0, 0), Vector3(13.8, 7.5, 0.35), steel, Kit.METAL, 0.03)
		for y in 5:
			q.box(Vector3(0, 0.3 + y * 1.7, -0.35), Vector3(13.8, 0.25, 0.45), steel.darkened(0.2), Kit.METAL, 0.02)
		for x in 6:
			q.box(Vector3(-6.2 + x * 2.48, 0, -0.30), Vector3(0.25, 7.5, 0.35), steel.darkened(0.12), Kit.METAL, 0.02)
		q.put(g)
		_gates.append(g)
		k.box(Vector3(u, 20.6, 7.6), Vector3(14.0, 0.9, 1.6), Color(0.34, 0.44, 0.54), Kit.METAL, 0.04)          # the beam the gate hangs from
		for x: float in [-5.0, 5.0]:
			k.tube([Vector3(u + x, 20.6, 9.0), Vector3(u + x, 13.0, 9.0)], 0.07, Color(0.20, 0.22, 0.24), Kit.METAL, 7)
	for i in 34:                                                     # the gauge on a pier: how high the water stands
		ck.box(Vector3(-15.46, 0.0 + i * 0.5, 13.2), Vector3(0.05, 0.25, 0.6), Color.WHITE, Kit.PAINT, 0.005)
	for s: float in [-1.0, 1.0]:                                      # nobody falls off the bridge
		boxes.append([Vector3(-1.0, 18.3, s * 3.55), Vector3(186.0, 2.6, 0.15)])
	for s: float in [-1.0, 1.0]:                                      # railings
		for y: float in [0.45, 0.80, 1.12]:
			k.tube([Vector3(-93.0, 17.2 + y, s * 3.45), Vector3(0, 17.35 + y, s * 3.45), Vector3(91.0, 17.2 + y, s * 3.45)], 0.028 if y > 1.0 else 0.018, Color(0.62, 0.65, 0.68), Kit.METAL, 7)
		for i in 62:
			var x := -93.0 + i * 3.0
			k.tube([Vector3(x, 17.1, s * 3.45), Vector3(x, 18.45, s * 3.45)], 0.024, Color(0.62, 0.65, 0.68), Kit.METAL, 6)
	k.put(n)
	var cm := ck.put(n)
	var m: ShaderMaterial = Lido._mat("concrete")
	m.set_shader_parameter("c", Color(0.66, 0.65, 0.62))
	cm.material_override = m
	_solid(n, boxes)


func _text(t: String, at_: Vector3, turn: float, px: float, col := Color.WHITE) -> void:
	var l := Label3D.new()
	l.text = t
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.font_size = 64
	l.pixel_size = px
	l.modulate = col
	l.outline_size = 0
	l.position = at_
	l.rotation.y = turn
	add_child(l)


## By the bridge: the control house, a board that says what this is, benches
func _hub() -> void:
	var k := Kit.new()
	var ck := Kit.new()
	var boxes: Array = []
	var h := Vector3(-1117.0, TOP, crest(-1117.0) - 5.4)
	ck.box(h, Vector3(8.0, 3.3, 4.6), Color.WHITE, Kit.PAINT, 0.03)
	k.box(h + Vector3(0, 3.3, 0), Vector3(8.8, 0.25, 5.4), Color(0.22, 0.26, 0.32), Kit.PAINT, 0.03)
	k.box(h + Vector3(0.6, 1.0, 2.32), Vector3(5.4, 1.5, 0.05), Color(0.16, 0.26, 0.36), Kit.GLAZE, 0.01)
	k.box(h + Vector3(-3.1, 0, 2.32), Vector3(1.0, 2.2, 0.06), Color(0.24, 0.40, 0.58), Kit.PAINT, 0.02)
	k.tube([h + Vector3(3.2, 3.5, 0), h + Vector3(3.2, 8.5, 0)], 0.05, Color(0.75, 0.77, 0.8), Kit.METAL, 9)
	boxes.append([h + Vector3.UP * 1.7, Vector3(8.0, 3.5, 4.6)])
	for i in 3:
		blocks.append([h.x - 3.0 + i * 3.0, h.z, 1.2])
	_text("STEROWNIA", h + Vector3(0.6, 2.85, 2.35), 0.0, 0.0046, Color(0.10, 0.20, 0.36))
	var b := Vector3(-1088.0, TOP, crest(-1088.0) - 7.2)
	for x: float in [-1.7, 1.7]:
		k.tube([b + Vector3(x, 0, 0), b + Vector3(x, 2.5, 0)], 0.05, Color(0.45, 0.32, 0.20), Kit.WOOD, 9)
	k.box(b + Vector3(0, 0.9, 0), Vector3(3.6, 1.6, 0.07), Color(0.12, 0.36, 0.56), Kit.PAINT, 0.02)
	boxes.append([b + Vector3.UP * 1.2, Vector3(3.8, 2.4, 0.3)])
	blocks.append([b.x, b.z, 1.6])
	_text("ZBIORNIK RACIBÓRZ DOLNY\n185 milionów m³ wody\nsuchy zbiornik przeciwpowodziowy\npierwszy raz zadziałał we wrześniu 2024", b + Vector3(0, 1.72, 0.045), 0.0, 0.0034)
	for x: float in [-1098.0, -1076.0]:
		var o := Vector3(x, TOP, crest(x) + 6.6)
		k.box(o + Vector3(0, 0.42, 0), Vector3(1.8, 0.06, 0.42), Color(0.56, 0.38, 0.22), Kit.WOOD, 0.015)
		for e: float in [-0.7, 0.7]:
			k.box(o + Vector3(e, 0, 0), Vector3(0.08, 0.42, 0.38), Color(0.30, 0.32, 0.34), Kit.METAL, 0.01)
		boxes.append([o + Vector3.UP * 0.25, Vector3(1.8, 0.5, 0.42)])
	k.put(self)
	var cm := ck.put(self)
	var m: ShaderMaterial = Lido._mat("concrete")
	m.set_shader_parameter("c", Color(0.82, 0.81, 0.78))
	cm.material_override = m
	_solid(self, boxes)


## The hide over the lakes: a wooden hut with a slit to look through, and a telescope
func _hide() -> void:
	var k := Kit.new()
	var o := Vector3(-560.0, TOP, crest(-560.0) + 6.2)
	var wood := Color(0.50, 0.36, 0.22)
	k.box(o + Vector3(0, 0, 1.3), Vector3(5.0, 1.15, 0.10), wood, Kit.WOOD, 0.01)
	k.box(o + Vector3(0, 1.75, 1.3), Vector3(5.0, 0.65, 0.10), wood, Kit.WOOD, 0.01)
	for e: float in [-2.45, 2.45]:
		k.box(o + Vector3(e, 0, 0), Vector3(0.10, 2.4, 2.6), wood.darkened(0.08), Kit.WOOD, 0.01)
	k.at_ = Transform3D(Basis(Vector3.RIGHT, 0.14), o + Vector3(0, 2.45, 0))
	k.box(Vector3.ZERO, Vector3(5.6, 0.10, 3.4), wood.darkened(0.3), Kit.WOOD, 0.01)
	k.at_ = Transform3D()
	k.box(o + Vector3(-0.9, 0.42, 0.7), Vector3(2.6, 0.05, 0.36), wood.lightened(0.1), Kit.WOOD, 0.01)
	k.tube([o + Vector3(1.6, 0, 0.6), o + Vector3(1.6, 1.25, 0.6)], 0.04, Color(0.3, 0.32, 0.35), Kit.METAL, 9)
	k.limb([o + Vector3(1.6, 1.33, 0.3), o + Vector3(1.6, 1.38, 0.95)], [0.045, 0.065], Color(0.12, 0.30, 0.24), Kit.GLAZE, 14)
	k.put(self)
	_solid(self, [[o + Vector3(0, 1.2, 1.3), Vector3(5.0, 2.4, 0.15)], [o + Vector3(-2.45, 1.2, 0), Vector3(0.15, 2.4, 2.6)], [o + Vector3(2.45, 1.2, 0), Vector3(0.15, 2.4, 2.6)], [o + Vector3(-0.9, 0.25, 0.7), Vector3(2.6, 0.5, 0.36)]])
	blocks.append([o.x, o.z + 0.6, 2.4])


func _reeds() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var k := Kit.new()
	for i in 9:
		var a := i * 0.7
		var o := Vector3(cos(i * 2.4) * 0.25 * sqrt(i), 0, sin(i * 2.4) * 0.25 * sqrt(i))
		k.limb([o, o + Vector3(cos(a) * 0.08, 1.0, sin(a) * 0.08), o + Vector3(cos(a) * 0.3, 1.9 + 0.1 * (i % 4), sin(a) * 0.3)], [0.010, 0.012, 0.003], Color(0.48, 0.54, 0.24).lightened(0.05 * (i % 3)), Kit.SOFT, 5)
		if i % 3 == 0:
			k.limb([o + Vector3(cos(a) * 0.20, 1.55, sin(a) * 0.20), o + Vector3(cos(a) * 0.24, 1.78, sin(a) * 0.24)], 0.024, Color(0.30, 0.18, 0.10), Kit.CLOTH, 8)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = k.mesh()
	var spots: Array = []
	for i in 6000:
		var p := Vector2(r.randf_range(-1000, 50), r.randf_range(1770, 1960))
		var h: float = town.height(p.x, p.y)
		if h > 4.15 and h < 4.75:
			spots.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.8, 1.25)), Vector3(p.x, h - 0.05, p.y)))
		if spots.size() >= 900:
			break
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 420.0
	add_child(mi)


# ------------------------------------------------------------------ the people
func talk(who: String) -> void:
	var s := int(town.life.stars.get(who, 0))
	var mark := func(i: int) -> String: return "★  " if s >= i else "☆  "
	var three := func(id: String, f: Callable, names: Array) -> Array:
		var out: Array = []
		for i in 3:
			out.append([mark.call(i + 1) + names[i][0], mark.call(i + 1) + names[i][1], town.hud.how.bind(id, f.bind(i + 1))])
		return out
	match who:
		"ewa": town.hud.ask(["Channels and valves", "Kanały i zasuwy"], ["I'm an engineer: I tell the water where to go. Will you help me?", "Jestem inżynierką: mówię wodzie, dokąd ma płynąć. Pomożesz mi?"], three.call("valves", _game.bind("pipes"), [["One field", "Jedno pole"], ["Two fields, no leaks", "Dwa pola, bez przecieków"], ["Three fields and a village", "Trzy pola i wieś"]]))
		"adam": town.hud.ask(["The flood watch", "Dyżur przeciwpowodziowy"], ["A flood's coming down the Oder. You sit at the gates: the town mustn't be flooded, and the basin mustn't overflow.", "Odrą idzie fala powodziowa. Siadasz przy zasuwach: miasta nie może zalać, a zbiornik nie może się przelać."], three.call("flood", _game.bind("flood"), [["One wave", "Jedna fala"], ["Two waves", "Dwie fale"], ["A great flood, and slow gates", "Wielka powódź i powolne zasuwy"]]))
		"kasia": town.hud.ask(["Counting birds", "Liczenie ptaków"], ["They only fly past for a moment. Sharp eyes?", "Przelatują tylko na chwilę. Masz bystre oko?"], three.call("birds", _game.bind("birds"), [["How many birds?", "Ile ptaków?"], ["Only the swans", "Tylko łabędzie"], ["Quick, and which way?", "Szybko, i w którą stronę?"]]))
		"wiktor": town.hud.ask(["Along the dam", "Rowerem po zaporze"], ["Nearly a kilometre, straight as a ruler! The red bicycles stand over there.", "Prawie kilometr, prosto jak od linijki! Czerwone rowery stoją obok."], three.call("ride", start_ride, [["All ten gates, no hurry", "Wszystkie dziesięć bramek, bez pośpiechu"], ["In 150 seconds", "W 150 sekund"], ["Slalom, in 160 seconds", "Slalom w 160 sekund"]]))


## (the level comes first, because three.call() binds it last)
func _game(level: int, which: String) -> void:
	var g: Control = load("res://scripts/%s_game.gd" % which).new()
	g.level = level
	town.hud.play(g, true)


# ------------------------------------------------------------------ the ride
func _gate_at(i: int) -> Vector3:
	var x := lerpf(FROM + 60.0, TO, float(i) / (GATES - 1))
	var side := 0.0 if task < 3 else (1.25 if i % 2 == 0 else -1.25)
	var z := crest(x) + side
	return Vector3(x, town.floor_at(x, z), z)


func start_ride(n: int) -> void:
	stop_ride()
	task = n
	clock = 0.0
	passed = 0
	for i in GATES:
		var a := Node3D.new()
		add_child(a)
		a.global_position = _gate_at(i)
		var k := Kit.new()
		var w := 1.5 if n < 3 else 0.95
		var col := Color(0.88, 0.16, 0.14) if i < GATES - 1 else Color(0.98, 0.78, 0.16)
		for e: float in [-w, w]:
			k.tube([Vector3(0, 0, e), Vector3(0, 2.3, e)], 0.03, Color(0.95, 0.95, 0.94), Kit.PAINT, 8)
			k.box(Vector3(0, 1.75, e * 1.0 + signf(e) * 0.22), Vector3(0.02, 0.5, 0.42), col, Kit.CLOTH, 0.005)
		k.box(Vector3(0, 2.25, 0), Vector3(0.03, 0.34, w * 2.0), col, Kit.CLOTH, 0.005)
		k.put(a)
		_arches.append(a)
	town.hud.tell("Get on a bicycle, and ride through the first gate!", "Wsiadaj na rower i przejedź przez pierwszą bramkę!")
	town.life.lead([["The first gate", "Pierwsza bramka"], _gate_at(0)])


## Given up: you've gone right away from the dam (it hid what everything else on this map was about)
func gone_away() -> bool:
	var p: Vector3 = town.walker.global_position
	return task > 0 and Vector2(p.x - clampf(p.x, FROM - 40.0, TO + 40.0), p.z - crest(clampf(p.x, FROM, TO))).length() > 160.0


func stop_ride() -> void:
	for a: Node3D in _arches:
		a.queue_free()
	_arches.clear()
	task = 0


func status() -> String:
	if task == 0:
		return ""
	var s := Words.two("Gates: %d of %d" % [passed, GATES], "Bramki: %d z %d" % [passed, GATES])
	if task > 1:
		s += "     %d s" % maxi(0, ceili(SECS[task] - clock))
	return s


func _process(dt: float) -> void:
	_t += dt
	for i in _gates.size():
		_gates[i].position.y = (6.0 if i != 3 else 3.2) + 0.9 * sin(_t * 0.05 + i * 1.7)
	if task == 0 or town.walker == null or town.hud.paused():
		return
	if gone_away():
		stop_ride()
		if not town.life.guide.is_empty() and town.life.guide[0][0] in ["The first gate", "The next gate"]:
			town.life.lead([])
		return
	if passed > 0:
		clock += dt
	var p: Vector3 = town.walker.global_position
	var g := _gate_at(passed)
	if absf(p.x - g.x) < 1.6 and absf(p.z - g.z) < (1.9 if task < 3 else 1.35):
		if town.walker.ride != "bike":
			return
		_arches[passed].visible = false
		passed += 1
		Sfx.near("bikebell" if passed == GATES else "coin", -6.0)
		if passed >= GATES:
			_there()
			return
		town.life.lead([["The next gate", "Następna bramka"], _gate_at(passed)])
	elif p.x > g.x + 6.0 and passed > 0 and task == 3:
		town.hud.tell("You've missed a gate! Turn round.", "Ominięta bramka! Zawróć.")


func _there() -> void:
	var n := task
	var secs := int(ceilf(clock))
	stop_ride()
	town.life.lead([])
	if n > 1 and clock > SECS[n]:
		town.hud.say("Wiktor", ["%d seconds! You need %d. Hold Shift on the straight: it's all straight here!" % [secs, SECS[n]], "Twój czas: %d s! Potrzeba %d. Na prostej trzymaj Shift, a tu wszędzie jest prosto!" % [secs, SECS[n]]])
		return
	var got: int = town.life.won("wiktor", maxi(int(town.life.stars.get("wiktor", 0)), n), [6, 8, 10][n - 1])
	Sfx.near("clap")
	town.hud.say("Wiktor", [["All ten! Have you seen the lakes on the right?", "Wszystkie dziesięć! A widać było jeziorka po prawej?"], ["%d seconds! You flew!" % secs, "%d s! Co za tempo!" % secs], ["Like a racing cyclist: %d seconds!" % secs, "Jak zawodowy kolarz: %d s!" % secs]][n - 1], got)
